#!/usr/bin/env python3
"""Build the six Latin-language Controller Lab manuals and quick-starts.

Run from any directory: python3 manuals/build_manuals.py
Optional: --languages en,pt,es,fr,de,it

The Japanese files are deliberately never rewritten by this builder. Their
maintained generator is build_japanese_manuals.py, whose HTML-to-Markdown
conversion is shared here. Dependencies: PyMuPDF, fontTools, lxml, Noto Sans.
Only manuals/ and tmp/pdfs/multilingual/ are written; no network access is used.
"""
from __future__ import annotations

import argparse
import hashlib
import html
import json
import re
import unicodedata
from pathlib import Path

import fitz
from fontTools import subset
from fontTools.ttLib import TTFont
from lxml import html as lhtml

from build_japanese_manuals import to_md

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
TMP = ROOT / "tmp" / "pdfs" / "multilingual"
FONTS = TMP / "fonts"
CONFIG = json.loads((HERE / "manual_locales.json").read_text(encoding="utf-8"))
LANGUAGES = ("en", "pt", "es", "fr", "de", "it")
FONT_ROOT = Path("/usr/share/fonts/truetype/noto")
REPO = "https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced"

CSS = """
@font-face {font-family:NotoManual; src:url(fonts/NotoSans-Regular.ttf);}
@font-face {font-family:NotoManual; src:url(fonts/NotoSans-Bold.ttf); font-weight:bold;}
* {box-sizing:border-box;}
body {font-family:NotoManual; font-size:10pt; line-height:1.43; color:#202635; margin:0;}
h1 {font-size:27pt; line-height:1.18; color:#182337; margin:0 0 10pt; font-weight:bold;}
h2 {font-size:17pt; line-height:1.23; color:#243049; margin:0 0 11pt; font-weight:bold;}
h3 {font-size:12.1pt; line-height:1.32; color:#a51d60; margin:12pt 0 5pt; font-weight:bold;}
p {margin:0 0 8pt;}
ol,ul {margin:4pt 0 9pt; padding-left:19pt;}
li {margin:0 0 5pt;}
strong,b {font-weight:bold;}
a {color:#963064; text-decoration:underline;}
code,kbd {font-family:NotoManual; font-size:9.2pt; color:#15556c;}
.kicker {font-size:9pt; color:#a51d60; letter-spacing:1.2pt; font-weight:bold; margin:0 0 7pt;}
.subtitle {font-size:12pt; color:#45546b; margin:0 0 10pt;}
.notice {background-color:#fff1f7; border-left:3pt solid #b92770; padding:9pt 11pt; margin:0 0 11pt; font-size:9.3pt; line-height:1.43;}
.note {background-color:#edf5f8; border-left:3pt solid #27728b; padding:8pt 10pt; margin:8pt 0; font-size:9.2pt; line-height:1.42;}
.small {font-size:8.5pt; color:#5c6678; line-height:1.43;}
.figure {text-align:center; margin:9pt 0 9pt;}
.figure img {margin:0;}
.caption {font-size:8.1pt; color:#616b7b; margin:5pt 0 0; text-align:left; line-height:1.4;}
table {border-collapse:collapse; width:100%; table-layout:fixed; margin:5pt 0 9pt; font-size:9pt; line-height:1.36;}
th {text-align:left; font-weight:bold; color:#243049; background-color:#edf1f7; padding:6pt 7pt; border:0.5pt solid #28354b;}
td {padding:5.5pt 7pt; vertical-align:top; border:0.5pt solid #dce2e9;}
td code {font-size:8.5pt;}
.compact table {font-size:8.7pt; line-height:1.3;}
.compact td {padding:4.5pt 6.5pt;}
.compact td code {font-size:8.3pt;}
.compact ol,.compact ul {margin-top:3pt; margin-bottom:7pt;}
.compact li {margin-bottom:3pt;}
.dense {font-size:9.6pt; line-height:1.4;}
.resources ul {padding-left:16pt; font-size:8.9pt; margin-top:3pt;}
.resources li {margin-bottom:4pt;}
"""


def e(value: str) -> str:
    return html.escape(value, quote=True)


def section(data, title_key, body_key, level=2):
    return f"<h{level}>{e(data[title_key])}</h{level}>" + data[body_key]


def figure(data, name, alt_key, caption_key, width=475):
    path = ROOT / "assets" / name
    if not path.is_file():
        raise FileNotFoundError(path)
    return (f'<div class="figure"><img src="assets/{name}" width="{width}" alt="{e(data[alt_key])}">'
            f'<p class="caption">{e(data[caption_key])}</p></div>')


def connection_figure(data, lang, width=500):
    return figure(data, f"connections-{lang}.png", "connections_alt", "connections_caption", width)


def full_markdown(data, local, lang):
    parts = ["# Controller Lab — " + local["manual_title"],
             data["language_name"] + " | " + local["date"], data["intro"],
             to_md(data["version_note"]), "## " + data["changes_title"], to_md(data["changes_html"])]
    groups = [
        ("start_title", "start_html"), ("legacy_title", "legacy_html"),
        ("connections_title", None), ("usb_title", "usb_html"),
        ("blisster_title", "blisster_html"), ("gpa_title", "gpa_html"),
        ("snac_title", "snac_html"), ("menu_title", "menu_html"),
        ("dashboard_title", "dashboard_html"), ("unplug_title", "unplug_html"),
        ("n64_title", "n64_html"), ("tests_title", None),
        ("buttons_title", "buttons_html"), ("analog_title", "analog_html"),
        ("autofire_title", "autofire_html"), ("rumble_title", "rumble_html"),
        ("advanced_title", "advanced_html"), ("firmware_title", "firmware_html"),
        ("help_title", "help_html"), ("resources_title", "resources_html"),
        ("support_title", "support_html")]
    assets = {"menu_title": ("menu.png", "menu_alt", "menu_caption"),
              "dashboard_title": ("dashboard.png", "dashboard_alt", "dashboard_caption"),
              "unplug_title": ("unplug.png", "unplug_alt", "unplug_caption"),
              "n64_title": ("n64.png", "n64_alt", "n64_caption")}
    for title, body in groups:
        parts.append("## " + data[title])
        if title == "connections_title":
            parts += [data["connections_intro"], to_md(data["shared_port_note"]),
                      f'![{data["connections_alt"]}](../assets/connections-{lang}.png)', data["connections_caption"]]
        if body:
            parts.append(to_md(data[body]))
        if title in assets:
            name, alt, cap = assets[title]
            parts += [f"![{data[alt]}](../assets/{name})", data[cap]]
    parts += ["---", data["footer"]]
    return "\n\n".join(parts) + "\n"


def table(headers, rows):
    return ('<table><thead><tr>' + ''.join('<th>' + h + '</th>' for h in headers)
            + '</tr></thead><tbody>' + ''.join('<tr>' + ''.join('<td>' + c + '</td>' for c in r) + '</tr>' for r in rows)
            + '</tbody></table>')


def quick_parts(data, local, lang):
    connections = table(local["connection_headers"], [
        ["<strong>USB</strong>", local["usb"]],
        ["<strong>BlisSTer</strong>", local["blisster"]],
        ["<strong>GamerPro Advanced</strong>", local["gpa"]],
        ["<strong>SNAC</strong>", local["snac"]]])
    menus = table(local["menu_headers"], [
        [local["native_label"], '<code>Connections → User port</code>', local["native_new"]],
        [local["source_label"], '<code>Controllers → Edit port → Source: User port / MiSTer USB</code>', local["source_new"]],
        [local["adapter_label"], local["adapter_old"], local["adapter_new"]],
        [local["test_label"], '<code>Analog</code> / <code>Autofire</code> / <code>Rumble</code>',
         '<code>Analog calibration</code> / <code>Autofire tests</code> / <code>Rumble tests</code>']])
    links = local["quick_links_html"].replace("FULL_MANUAL", f"Controller-Lab-Manual-{lang}.pdf")
    return {"connections": connections, "menus": menus, "links": links}


def quick_markdown(data, local, lang, q):
    parts = ["# Controller Lab — " + local["quick_title"], data["language_name"] + " | " + local["date"],
             to_md(local["quick_version_html"]), "## " + data["start_title"], to_md(local["quick_install_html"]),
             "## " + data["connections_title"], f'![{data["connections_alt"]}](../assets/connections-{lang}.png)',
             data["connections_caption"], to_md(q["connections"]), to_md(data["shared_port_note"]),
             "## " + local["quick_menu_title"], to_md(q["menus"]),
             "## " + local["quick_tests_title"], to_md(local["quick_tests_html"]),
             "## " + local["quick_readings_title"], to_md(local["quick_readings_html"]),
             "## " + local["quick_support_title"], to_md(q["links"]), data["footer"]]
    return "\n\n".join(parts) + "\n"


def manual_pages(data, local, lang):
    return [
        (local["overview_header"], '<p class="kicker">ULTIMATE MISTER · CONTROLLER LAB</p>'
         '<h1>Controller Lab</h1>' + f'<p class="subtitle">{e(local["manual_title"])} · {e(data["language_name"])}</p>'
         f'<p>{e(data["intro"])}</p><div class="notice">{data["version_note"]}</div>'
         + figure(data, "dashboard.png", "dashboard_alt", "dashboard_caption", 345)
         + '<div class="compact">' + section(data, "changes_title", "changes_html", 3) + '</div>'),
        (data["start_title"], section(data, "start_title", "start_html")
         + '<div class="compact">' + section(data, "legacy_title", "legacy_html", 3) + '</div>'),
        (data["connections_title"], f'<h2>{e(data["connections_title"])}</h2>'
         f'<p>{e(data["connections_intro"])}</p><div class="note">{data["shared_port_note"]}</div>'
         + section(data, "usb_title", "usb_html", 3) + section(data, "blisster_title", "blisster_html", 3)
         + section(data, "gpa_title", "gpa_html", 3)),
        (data["snac_title"], section(data, "snac_title", "snac_html") + connection_figure(data, lang)),
        (data["menu_title"], section(data, "menu_title", "menu_html")
         + figure(data, "menu.png", "menu_alt", "menu_caption", 425)),
        (data["dashboard_title"], section(data, "dashboard_title", "dashboard_html")
         + section(data, "unplug_title", "unplug_html", 3)
         + figure(data, "unplug.png", "unplug_alt", "unplug_caption", 345)),
        (data["tests_title"], '<div class="compact dense">' + f'<h2>{e(data["tests_title"])}</h2>'
         + section(data, "buttons_title", "buttons_html", 3) + section(data, "analog_title", "analog_html", 3)
         + section(data, "autofire_title", "autofire_html", 3) + section(data, "rumble_title", "rumble_html", 3) + '</div>'),
        (local["advanced_header"], '<div class="compact dense">' + section(data, "advanced_title", "advanced_html")
         + section(data, "firmware_title", "firmware_html", 3) + section(data, "n64_title", "n64_html", 3)
         + figure(data, "n64.png", "n64_alt", "n64_caption", 420) + '</div>'),
        (data["help_title"], '<div class="compact">' + section(data, "help_title", "help_html") + '</div>'
         + section(data, "support_title", "support_html", 3)
         + '<div class="resources">' + section(data, "resources_title", "resources_html", 3) + '</div>'
         + f'<p class="small">{e(data["footer"])}</p>')]


def quick_pages(data, local, lang, q):
    return [
        (local["quick_connect_header"], '<div class="dense"><p class="kicker">ULTIMATE MISTER · CONTROLLER LAB</p>'
         f'<h1>{e(local["quick_title"])}</h1><p class="subtitle">{e(data["language_name"])} / {e(local["quick_subtitle"])}</p>'
         f'<div class="notice">{local["quick_version_html"]}</div><h3>{e(data["start_title"])}</h3>'
         + local["quick_install_html"] + connection_figure(data, lang, 400)
         + f'<div class="note">{data["shared_port_note"]}</div>'
         + f'<h3>{e(local["quick_readings_title"])}</h3>' + local["quick_readings_html"] + '</div>'),
        (local["quick_test_header"], f'<h2>{e(local["quick_test_header"])}</h2>'
         f'<h3>{e(data["connections_title"])}</h3><div class="compact">' + q["connections"] + '</div>'
         f'<h3>{e(local["quick_menu_title"])}</h3><div class="compact">' + q["menus"] + '</div>'
         f'<h3>{e(local["quick_tests_title"])}</h3><div class="compact dense">' + local["quick_tests_html"] + '</div>'
         + '<div class="note">' + q["links"] + '</div>'
         + f'<p class="small">{e(local["version_footer"])} · {e(local["date"])}</p>')]


def prepare_fonts(text):
    FONTS.mkdir(parents=True, exist_ok=True)
    for weight in ("Regular", "Bold"):
        face = TTFont(FONT_ROOT / f"NotoSans-{weight}.ttf")
        face.recalcTimestamp = False
        options = subset.Options(retain_gids=True)
        options.layout_features = [f for f in options.layout_features if f not in {"liga", "clig", "dlig", "hlig"}]
        options.notdef_glyph = True
        options.notdef_outline = True
        sub = subset.Subsetter(options=options)
        sub.populate(text=text)
        sub.subset(face)
        face.save(FONTS / f"NotoSans-{weight}.ttf")
        face.close()


def build_pdf(filename, title, pages, data, local, lang, archive):
    pdf = fitz.open()
    layout = []
    width, height = fitz.paper_size("a4")
    for idx, (page_title, body) in enumerate(pages, 1):
        body = body.replace(f'href="Controller-Lab-Manual-{lang}.pdf"',
                            f'href="{REPO}/blob/main/docs/controller-lab/manuals/Controller-Lab-Manual-{lang}.pdf"')
        page = pdf.new_page(width=width, height=height)
        page.draw_rect(fitz.Rect(0, 0, width, 7), color=None, fill=(0.69, 0.12, 0.37))
        page.draw_line(fitz.Point(42, 48), fitz.Point(width - 42, 48), color=(0.84, 0.87, 0.91), width=0.6)
        short_title = re.sub(r"^\d+\.\s*", "", page_title)
        header = f'<p style="font-size:8pt;color:#5d687a;">CONTROLLER LAB / {e(data["language_name"])} &nbsp; · &nbsp; {e(short_title)}</p>'
        header_fit = page.insert_htmlbox(fitz.Rect(42, 20, width - 42, 46), header, css=CSS, archive=archive, scale_low=0.98)
        result = page.insert_htmlbox(fitz.Rect(42, 64, width - 42, height - 46),
                                     f'<html lang="{lang}"><body>' + body + '</body></html>',
                                     css=CSS, archive=archive, scale_low=0.94)
        layout.append({"page": idx, "title": page_title, "spare_pt": round(result[0], 2), "scale": result[1]})
        if result[0] < 0 or header_fit[0] < 0:
            raise RuntimeError(f"Content does not fit {filename} page {idx}: {page_title}, {result}")
        page.draw_line(fitz.Point(42, height - 34), fitz.Point(width - 42, height - 34), color=(0.84, 0.87, 0.91), width=0.6)
        footer = f'<p style="font-size:7.6pt;color:#667185;">Ultimate MiSTer · {e(local["version_footer"])} &nbsp; | &nbsp; {idx} / {len(pages)}</p>'
        page.insert_htmlbox(fitz.Rect(42, height - 28, width - 42, height - 8), footer, css=CSS, archive=archive)
    pdf.set_metadata({"title": title, "author": "Ultimate MiSTer", "subject": local["version_footer"],
                      "keywords": f"MiSTer, Controller Lab, {data['language_name']}, LLAPI, SNAC, USB"})
    pdf.set_toc([[1, page_title, idx] for idx, (page_title, _) in enumerate(pages, 1)])
    dest = HERE / filename
    pdf.save(str(dest), garbage=4, deflate=True, no_new_id=True)
    pdf.close()
    html_pages = ''.join(f'<section>{body}</section>' for _, body in pages)
    (TMP / (Path(filename).stem + ".html")).write_text(
        f'<!doctype html><html lang="{lang}"><meta charset="utf-8"><title>' + e(title) + '</title><style>' + CSS
        + 'section{page-break-after:always}</style><body>' + html_pages + '</body></html>', encoding="utf-8")
    return {"file": str(dest), "pages": len(pages), "bytes": dest.stat().st_size,
            "sha256": hashlib.sha256(dest.read_bytes()).hexdigest(), "layout": layout}


def validate_full_content(data, path):
    def norm(text):
        return re.sub(r"\s+", "", unicodedata.normalize("NFKC", text))
    with fitz.open(path) as doc:
        extracted = "\n".join(page.get_text() for page in doc)
        links = sum(len(page.get_links()) for page in doc)
    normalized = norm(extracted)
    missing, total = [], 0
    for key, value in data.items():
        if not key.endswith("_html"):
            continue
        dom = lhtml.fragment_fromstring(value, create_parent="div")
        for element in dom.xpath('.//*[self::p or self::li or self::td or self::th]'):
            if element.xpath('.//*[self::p or self::li or self::td or self::th]'):
                continue
            text = norm(''.join(element.itertext()))
            if text:
                total += 1
                if text not in normalized:
                    missing.append({"key": key, "text": text})
    qa = {"source_text_leaves": total, "missing_source_leaves": missing, "links": links,
          "replacement_characters": extracted.count("\ufffd"),
          "private_use_characters": sum(0xE000 <= ord(c) <= 0xF8FF for c in extracted)}
    if missing or qa["replacement_characters"] or qa["private_use_characters"]:
        raise RuntimeError("PDF content validation failed: " + json.dumps(qa, ensure_ascii=False))
    return qa


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--languages", default=",".join(LANGUAGES))
    args = parser.parse_args()
    selected = args.languages.split(",")
    if any(lang not in LANGUAGES for lang in selected):
        parser.error("Choose en,pt,es,fr,de,it. Japanese is maintained by build_japanese_manuals.py and is not rewritten here.")
    TMP.mkdir(parents=True, exist_ok=True)
    records = []
    loaded = {lang: json.loads((ROOT / f"{lang}.json").read_text(encoding="utf-8")) for lang in selected}
    all_text = json.dumps(loaded, ensure_ascii=False) + json.dumps(CONFIG, ensure_ascii=False)
    all_text += "CONTROLLER LAB ULTIMATE MISTER Ultimate MiSTer 0123456789"
    prepare_fonts(all_text)
    archive = fitz.Archive(str(ROOT))
    archive.add(str(TMP))
    for lang in selected:
        data, local = loaded[lang], CONFIG[lang]
        q = quick_parts(data, local, lang)
        (HERE / f"Controller-Lab-Manual-{lang}.md").write_text(full_markdown(data, local, lang), encoding="utf-8")
        (HERE / f"Controller-Lab-Quick-Start-{lang}.md").write_text(quick_markdown(data, local, lang, q), encoding="utf-8")
        full = build_pdf(f"Controller-Lab-Manual-{lang}.pdf", "Controller Lab — " + local["manual_title"],
                         manual_pages(data, local, lang), data, local, lang, archive)
        quick = build_pdf(f"Controller-Lab-Quick-Start-{lang}.pdf", "Controller Lab — " + local["quick_title"],
                          quick_pages(data, local, lang, q), data, local, lang, archive)
        qa = validate_full_content(data, HERE / f"Controller-Lab-Manual-{lang}.pdf")
        records.append({"language": lang, "source_keys": len(data), "full": full, "quick": quick, "content_qa": qa})
        print(json.dumps(records[-1], ensure_ascii=False), flush=True)
    (TMP / "generation-qa.json").write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
