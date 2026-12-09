#!/usr/bin/env python3
"""Build Japanese Controller Lab manuals from ja.json and the shared assets.

Fonts are independently subset from the original Japanese Noto CJK faces,
retaining glyph IDs. PyMuPDF renders the same styled HTML used as a print
intermediate. No network access or writes outside this tutorial directory.
"""
from __future__ import annotations

import html
import json
import re
from pathlib import Path

import fitz
from fontTools import subset
from fontTools.ttLib import TTCollection
from lxml import html as lhtml

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
TMP = ROOT / "tmp" / "pdfs" / "japanese"
FONTS = TMP / "fonts"
DATA = json.loads((ROOT / "ja.json").read_text(encoding="utf-8"))
REGULAR = Path("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc")
BOLD = Path("/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc")

CSS = """
@font-face {font-family: NotoJP; src: url(fonts/NotoSansCJKJP-Regular.otf);}
@font-face {font-family: NotoJP; src: url(fonts/NotoSansCJKJP-Bold.otf); font-weight: bold;}
* {box-sizing:border-box;}
body {font-family:NotoJP; font-size:10pt; line-height:1.55; color:#202635; margin:0;}
h1 {font-size:27pt; line-height:1.23; color:#182337; margin:0 0 11pt; font-weight:bold;}
h2 {font-size:17pt; line-height:1.35; color:#243049; margin:0 0 12pt; font-weight:bold;}
h3 {font-size:12.3pt; line-height:1.4; color:#a51d60; margin:13pt 0 5pt; font-weight:bold;}
p {margin:0 0 8pt;}
ol,ul {margin:4pt 0 9pt; padding-left:19pt;}
li {margin:0 0 5pt;}
strong,b {font-weight:bold;}
a {color:#963064; text-decoration:underline;}
code,kbd {font-family:NotoJP; font-size:9.1pt; color:#15556c;}
.kicker {font-size:9pt; color:#a51d60; letter-spacing:1.2pt; font-weight:bold; margin:0 0 7pt;}
.subtitle {font-size:13pt; color:#45546b; margin:0 0 10pt;}
.notice {background:#fff1f7; border-left:3pt solid #b92770; padding:10pt 12pt; margin:0 0 12pt; font-size:9.3pt; line-height:1.55;}
.note {background:#edf5f8; border-left:3pt solid #27728b; padding:9pt 11pt; margin:9pt 0; font-size:9.3pt;}
.small {font-size:8.6pt; color:#5c6678; line-height:1.5;}
.figure {text-align:center; margin:10pt 0 10pt;}
.figure img {margin:0;}
.caption {font-size:8.2pt; color:#616b7b; margin:5pt 0 0; text-align:left; line-height:1.5;}
table {border-collapse:collapse; width:100%; table-layout:fixed; margin:5pt 0 10pt; font-size:9.1pt; line-height:1.45;}
th {text-align:left; font-weight:bold; color:#243049; background-color:#edf1f7; padding:7pt 8pt; border:0.5pt solid #28354b;}
td {padding:6pt 8pt; vertical-align:top; border:0.5pt solid #dce2e9;}
td code {font-size:8.5pt;}
.compact table {font-size:8.7pt; line-height:1.35;}
.compact td {padding:4.7pt 7pt;}
.compact td code {font-size:8.3pt;}
.compact ol,.compact ul {margin-top:3pt; margin-bottom:7pt;}
.compact li {margin-bottom:3pt;}
.dense {font-size:9.6pt; line-height:1.5;}
.resources ul {padding-left:16pt; font-size:9pt; margin-top:3pt;}
.resources li {margin-bottom:4pt;}
.section {margin-bottom:8pt;}
"""


def e(value: str) -> str:
    return html.escape(value, quote=True)


def section(title_key: str, body_key: str, level: int = 2) -> str:
    return f"<h{level}>{e(DATA[title_key])}</h{level}>" + DATA[body_key]


def figure(name: str, caption_key: str, width: int = 475) -> str:
    if not (ROOT / "assets" / name).is_file():
        raise FileNotFoundError(ROOT / "assets" / name)
    return (f'<div class="figure"><img src="assets/{name}" width="{width}">'
            f'<p class="caption">{e(DATA[caption_key])}</p></div>')


def connection_figure(width: int = 500) -> str:
    if not (ROOT / "assets" / "connections-ja.png").is_file():
        raise FileNotFoundError("Waiting for validated assets/connections-ja.png")
    return (f'<div class="figure"><img src="assets/connections-ja.png" width="{width}">'
            '<p class="caption">接続方式の概要。通常のUSBポートと専用USER I/O端子を区別し、'
            '使用するアダプターの配線ガイドに従ってください。</p></div>')


def inline_md(node) -> str:
    text = node.text or ""
    for child in node:
        inner = inline_md(child)
        if child.tag in ("strong", "b"):
            inner = "**" + inner + "**"
        elif child.tag in ("code", "kbd"):
            inner = "`" + inner + "`"
        elif child.tag == "a":
            inner = "[" + inner + "](" + child.get("href", "") + ")"
        elif child.tag == "br":
            inner = "\n"
        text += inner + (child.tail or "")
    return text


def to_md(fragment: str) -> str:
    root = lhtml.fragment_fromstring(fragment, create_parent="div")
    if not any(n.tag in {"p", "h1", "h2", "h3", "ol", "ul", "table"} for n in root.iterdescendants()):
        return inline_md(root).strip()
    chunks = []

    def walk(node):
        tag = node.tag
        if tag in ("p", "h1", "h2", "h3"):
            text = inline_md(node).strip()
            if text:
                chunks.append(("#" * int(tag[1]) + " " if tag.startswith("h") else "") + text)
        elif tag in ("ol", "ul"):
            lines = []
            for idx, li in enumerate(node.findall("li"), 1):
                prefix = f"{idx}. " if tag == "ol" else "- "
                lines.append(prefix + inline_md(li).strip())
            chunks.append("\n".join(lines))
        elif tag == "table":
            rows = node.findall(".//tr")
            table = []
            for idx, row in enumerate(rows):
                cells = [inline_md(c).strip().replace("|", "\\|").replace("\n", " ") for c in row]
                table.append("| " + " | ".join(cells) + " |")
                if idx == 0:
                    table.append("| " + " | ".join(["---"] * len(cells)) + " |")
            chunks.append("\n".join(table))
        else:
            for child in node:
                walk(child)

    walk(root)
    return "\n\n".join(chunks).strip()


def full_markdown() -> str:
    parts = ["# Controller Lab 操作マニュアル", "日本語 | 2026年12月9日", DATA["intro"],
             to_md(DATA["version_note"]), "## " + DATA["changes_title"], to_md(DATA["changes_html"])]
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
        ("support_title", "support_html"),
    ]
    assets = {"menu_title": ("menu.png", "menu_alt", "menu_caption"),
              "dashboard_title": ("dashboard.png", "dashboard_alt", "dashboard_caption"),
              "unplug_title": ("unplug.png", "unplug_alt", "unplug_caption"),
              "n64_title": ("n64.png", "n64_alt", "n64_caption")}
    for title, body in groups:
        parts.append("## " + DATA[title])
        if title == "connections_title":
            parts += [DATA["connections_intro"], to_md(DATA["shared_port_note"]),
                      "![コントローラーの接続方式](../assets/connections-ja.png)"]
        if body:
            parts.append(to_md(DATA[body]))
        if title in assets:
            name, alt, cap = assets[title]
            parts += [f"![{DATA[alt]}](../assets/{name})", DATA[cap]]
    parts += ["---", DATA["footer"]]
    return "\n\n".join(parts) + "\n"


QUICK_VERSION = (
    '<strong>公開版は1.1.2、開発版は1.1.3です。</strong> '
    '2026年12月9日に確認した公開パッケージは1.1.2です。新しいメインメニューと'
    '<code>INSERT CONTROLLER</code>画面は、まだ公開パッケージとして提供されていない'
    '1.1.3の機能です。以下では両方のメニュー位置を示します。'
)
QUICK_INSTALL = (
    '<ol><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">公式配布先</a>'
    'の公開パッケージを、対応するUpdate AllチャンネルまたはSDカードのルートへの完全展開で'
    'インストールします。ゲームROMとSDRAMは不要です。</li>'
    '<li><strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>を開きます。</li>'
    '<li>USBキーボードの<kbd>F12</kbd>でメニューを開き、接続方式を選びます。'
    '入力の反応を確認するときはメニューを閉じます。</li></ol>'
)
QUICK_CONNECTIONS = (
    '<table><thead><tr><th>接続方式</th><th>設定と使用できる入力</th></tr></thead><tbody>'
    '<tr><td><strong>USB</strong></td><td>通常のUSBポートへ接続。プレイヤーの入力を'
    '<code>USB (MiSTer)</code>に設定し、必要なら<code>Define joystick buttons</code>で割り当てます。</td></tr>'
    '<tr><td><strong>BlisSTer</strong></td><td>専用USER I/Oへ接続。ネイティブ方式を'
    '<code>LLAPI</code>、アダプターを<code>BlisSTer 2P</code>に設定。ネイティブP1/P2を使えます。</td></tr>'
    '<tr><td><strong>GamerPro Advanced</strong></td><td>指定のレベルシフターと配線でUSER I/Oへ接続。'
    '<code>LLAPI</code>と<code>GPA Adv. 1P</code>を選び、ネイティブ入力にはP1を使用。P2はUSBにできます。</td></tr>'
    '<tr><td><strong>SNAC</strong></td><td>対応するインターフェースをUSER I/Oへ接続。'
    '<code>SNAC</code>を選び、システムとアダプターを一致させます。クラシック方式の1ポートアダプターでは'
    '<code>Classic 1P</code>。専用4ポートN64は<code>Ports 1-2</code>／<code>Ports 3-4</code>を選択。</td></tr>'
    '</tbody></table>'
)
QUICK_MENUS = (
    '<table><thead><tr><th>設定する項目</th><th>公開版1.1.2</th><th>開発版1.1.3</th></tr></thead><tbody>'
    '<tr><td>ネイティブ方式</td><td><code>Connections → User port</code></td><td>メインメニューの'
    '<code>User port mode</code></td></tr>'
    '<tr><td>プレイヤーの入力元</td><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td>'
    '<td>メインメニューの<code>P1 input</code>／<code>P2 input</code></td></tr>'
    '<tr><td>アダプターとSNAC方式</td><td><code>Connections</code>内。SNAC方式は<code>Protocol</code></td>'
    '<td><code>LLAPI / SNAC setup</code>内。SNAC方式は<code>SNAC system</code></td></tr>'
    '<tr><td>各テスト</td><td><code>Analog</code>／<code>Autofire</code>／<code>Rumble</code></td>'
    '<td><code>Analog calibration</code>／<code>Autofire tests</code>／<code>Rumble tests</code></td></tr>'
    '</tbody></table>'
)
QUICK_TESTS = (
    '<ol><li><strong>ボタン：</strong>各方向とボタンを1つずつ押し、離すと表示が消えるかを確認します。'
    '名前が合わなくてもRAWが反応する場合は、まずボタンマッピングを確認します。</li>'
    '<li><strong>スティック：</strong>全範囲を動かし、中心に戻してからメニューを開きます。'
    '<code>Capture center</code>を実行し、<code>Display: Calibrated</code>で比較します。'
    '調整されるのはController Lab内の表示です。</li>'
    '<li><strong>連射：</strong>対象の<code>Raw bit</code>、<code>Generator: Hold</code>、'
    '5～30 Hzの対応する<code>Rate</code>を選びます。ボタンを一度離し、押し直して保持します。'
    '終了時は<code>Off</code>に戻します。</li>'
    '<li><strong>振動：</strong><code>Test port 1</code>／<code>Test port 2</code>を使い、'
    '<code>Stop both tests</code>で要求を停止します。N64にはRumble Pakが必要です。'
    'USBではMiSTer Mainと機器の振動対応が必要で、ネイティブSNACの振動は未実装です。</li></ol>'
)
QUICK_READINGS = (
    '<p><strong>P2がグレー：</strong>ネイティブ構成のポート数を確認します。必要ならP2をUSBにします。'
    '<strong>USBが反応しない：</strong>メニューを閉じ、ボタン割り当てを確認します。</p>'
    '<p><strong>1.1.3でINSERT CONTROLLERが表示：</strong>正常なLLAPIレポートを待っています。'
    'ケーブルと接続を確認してください。USBは汎用の図、受動型SNACは選択したプロトコルの図を表示し、'
    '図だけでは物理的な接続有無を判定できません。</p>'
    '<p><strong>測定値の意味：</strong>レポート間隔は入力から画面表示までの遅延ではなく、'
    '振動の送信表示はモーターの動作確認ではありません。通常のテストにファームウェア更新は不要です。</p>'
)
QUICK_LINKS = (
    '<p><a href="Controller-Lab-Manual-ja.pdf">日本語の完全版マニュアル</a>には、'
    '全メニュー、SNACの対応範囲、ボタンマッピング、実験段階のファームウェア機能を掲載しています。'
    '<a href="https://ultimatemister.com/contact-us/">サポートへの連絡</a>には、'
    'バージョン、接続方式、コントローラーとアダプター、設定、画面全体の写真を添えてください。</p>'
)


def quick_markdown() -> str:
    parts = ["# Controller Lab クイックスタート", "日本語 | 2026年12月9日", to_md(QUICK_VERSION),
             "## 1. インストールして起動", to_md(QUICK_INSTALL),
             "## 2. 接続方式を選ぶ", "![コントローラーの接続方式](../assets/connections-ja.png)",
             to_md(QUICK_CONNECTIONS), to_md(DATA["shared_port_note"]),
             "## 3. お使いのバージョンで設定する", to_md(QUICK_MENUS),
             "## 4. テストする", to_md(QUICK_TESTS), "## 表示を確認する", to_md(QUICK_READINGS),
             "## 詳しい説明とサポート", to_md(QUICK_LINKS), DATA["footer"]]
    return "\n\n".join(parts) + "\n"


def font_subset(all_text: str):
    FONTS.mkdir(parents=True, exist_ok=True)
    for weight, source in [("Regular", REGULAR), ("Bold", BOLD)]:
        collection = TTCollection(str(source))
        face = collection.fonts[0]
        assert "JP" in face["name"].getDebugName(1)
        options = subset.Options(retain_gids=True)
        # Noto CJK assigns Latin ligature glyphs to private-use code points.
        # Keep menu labels searchable/copyable as their exact English spelling.
        options.layout_features = [feature for feature in options.layout_features
                                   if feature not in {"liga", "clig", "dlig", "hlig"}]
        options.notdef_glyph = True
        options.notdef_outline = True
        sub = subset.Subsetter(options=options)
        sub.populate(text=all_text)
        sub.subset(face)
        face.save(str(FONTS / f"NotoSansCJKJP-{weight}.otf"))
        collection.close()


def manual_pages():
    return [
        ("概要とバージョン", '<p class="kicker">ULTIMATE MISTER · CONTROLLER LAB</p>'
         '<h1>Controller Lab</h1><p class="subtitle">操作マニュアル · 日本語 / 入力の確認と診断</p>'
         f'<p>{e(DATA["intro"])}</p><div class="notice">{DATA["version_note"]}</div>'
         + figure("dashboard.png", "dashboard_caption", 350)
         + '<div class="compact">' + section("changes_title", "changes_html", 3) + '</div>'),
        ("インストールと1.1.2のメニュー", section("start_title", "start_html")
         + '<div class="compact">' + section("legacy_title", "legacy_html", 3) + '</div>'),
        ("USBとLLAPIの接続", f'<h2>{e(DATA["connections_title"])}</h2>'
         f'<p>{e(DATA["connections_intro"])}</p><div class="note">{DATA["shared_port_note"]}</div>'
         + section("usb_title", "usb_html", 3)
         + section("blisster_title", "blisster_html", 3)
         + section("gpa_title", "gpa_html", 3)),
        ("SNACと接続方式の概要", section("snac_title", "snac_html")
         + connection_figure(500)
         + '<div class="note">ネイティブSNACの図は選択したプロトコルを表します。'
         '使用するシステム、アダプター、配線、ポート数を対応表で確認してください。</div>'),
        ("メニューの使い方", section("menu_title", "menu_html")
         + figure("menu.png", "menu_caption", 425)),
        ("画面の見方とLLAPIの入力待ち", section("dashboard_title", "dashboard_html")
         + section("unplug_title", "unplug_html", 3)
         + figure("unplug.png", "unplug_caption", 350)),
        ("ボタン・スティック・連射・振動", '<div class="compact dense">' + f'<h2>{e(DATA["tests_title"])}</h2>'
         + section("buttons_title", "buttons_html", 3)
         + section("analog_title", "analog_html", 3)
         + section("autofire_title", "autofire_html", 3)
         + section("rumble_title", "rumble_html", 3) + '</div>'),
        ("詳細設定とファームウェア", '<div class="compact dense">' + section("advanced_title", "advanced_html")
         + section("firmware_title", "firmware_html", 3)
         + section("n64_title", "n64_html", 3)
         + figure("n64.png", "n64_caption", 420) + '</div>'),
        ("トラブルシューティングと参照先", '<div class="compact">' + section("help_title", "help_html") + '</div>'
         + section("support_title", "support_html", 3)
         + '<div class="resources">' + section("resources_title", "resources_html", 3) + '</div>'
         + f'<p class="small">{e(DATA["footer"])}</p>'),
    ]


def quick_pages():
    return [
        ("接続と起動", '<div class="dense"><p class="kicker">ULTIMATE MISTER · CONTROLLER LAB</p>'
         '<h1>クイックスタート</h1><p class="subtitle">日本語 / 接続して入力を確認する</p>'
         f'<div class="notice">{QUICK_VERSION}</div><h3>1. インストールして起動</h3>'
         + QUICK_INSTALL + connection_figure(400)
         + f'<div class="note">{DATA["shared_port_note"]}</div>'
         + '<h3>表示の見方</h3>' + QUICK_READINGS + '</div>'),
        ("メニューと基本テスト", '<h2>設定して、テストする</h2>'
         '<h3>2. 接続方式を選ぶ</h3><div class="compact">' + QUICK_CONNECTIONS + '</div>'
         '<h3>3. お使いのバージョンで設定する</h3><div class="compact">' + QUICK_MENUS + '</div>'
         '<h3>4. テストする</h3>' + QUICK_TESTS
         + '<div class="note">' + QUICK_LINKS + '</div>'
         + '<p class="small">公開版1.1.2 / 開発版1.1.3 · 2026年12月9日</p>'),
    ]


def build_pdf(filename: str, title: str, pages: list[tuple[str, str]], archive):
    pdf = fitz.open()
    fits = []
    width, height = fitz.paper_size("a4")
    for idx, (page_title, body) in enumerate(pages, 1):
        body = body.replace('href="Controller-Lab-Manual-ja.pdf"',
                            'href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/main/docs/controller-lab/manuals/Controller-Lab-Manual-ja.pdf"')
        page = pdf.new_page(width=width, height=height)
        page.draw_rect(fitz.Rect(0, 0, width, 7), color=None, fill=(0.69, 0.12, 0.37))
        page.draw_line(fitz.Point(42, 48), fitz.Point(width - 42, 48), color=(0.84, 0.87, 0.91), width=0.6)
        header = f'<p style="font-size:8pt; color:#5d687a;">CONTROLLER LAB / 日本語 &nbsp; · &nbsp; {e(page_title)}</p>'
        page.insert_htmlbox(fitz.Rect(42, 22, width - 42, 46), header, css=CSS, archive=archive)
        result = page.insert_htmlbox(fitz.Rect(42, 64, width - 42, height - 46),
                                     '<html lang="ja"><body>' + body + '</body></html>',
                                     css=CSS, archive=archive, scale_low=0.99)
        fits.append({"page": idx, "title": page_title, "spare_pt": round(result[0], 2), "scale": result[1]})
        if result[0] < 0:
            raise RuntimeError(f"Content does not fit {filename} page {idx}: {page_title}, {result}")
        page.draw_line(fitz.Point(42, height - 34), fitz.Point(width - 42, height - 34),
                       color=(0.84, 0.87, 0.91), width=0.6)
        footer = f'<p style="font-size:7.7pt;color:#667185;">Ultimate MiSTer · 公開版1.1.2 / 開発版1.1.3 &nbsp; | &nbsp; {idx} / {len(pages)}</p>'
        page.insert_htmlbox(fitz.Rect(42, height - 28, width - 42, height - 8), footer, css=CSS, archive=archive)
    pdf.set_metadata({"title": title, "author": "Ultimate MiSTer", "subject": "Controller Lab 日本語マニュアル - 公開版1.1.2 / 開発版1.1.3", "keywords": "MiSTer, Controller Lab, Japanese, LLAPI, SNAC, USB"})
    pdf.set_toc([[1, page_title, idx] for idx, (page_title, _) in enumerate(pages, 1)])
    dest = HERE / filename
    pdf.save(str(dest), garbage=4, deflate=True)
    pdf.close()
    html_pages = ''.join(f'<section><h2 class="print-section">{e(t)}</h2>{b}</section>' for t, b in pages)
    (TMP / (Path(filename).stem + ".html")).write_text(
        '<!doctype html><html lang="ja"><meta charset="utf-8"><title>' + e(title) + '</title><style>' + CSS
        + 'section{page-break-after:always}.print-section{display:none}</style><body>' + html_pages + '</body></html>', encoding="utf-8")
    return {"file": str(dest), "pages": len(pages), "bytes": dest.stat().st_size, "layout": fits}


def main():
    HERE.mkdir(parents=True, exist_ok=True)
    TMP.mkdir(parents=True, exist_ok=True)
    manual = full_markdown()
    quick = quick_markdown()
    (HERE / "Controller-Lab-Manual-ja.md").write_text(manual, encoding="utf-8")
    (HERE / "Controller-Lab-Quick-Start-ja.md").write_text(quick, encoding="utf-8")
    pages_full, pages_quick = manual_pages(), quick_pages()
    all_text = "\n".join(DATA.values()) + manual + quick + str(pages_full) + str(pages_quick)
    all_text += "CONTROLLER LAB / 日本語 Ultimate MiSTer · 公開版1.1.2 / 開発版1.1.3 0123456789"
    font_subset(all_text)
    archive = fitz.Archive(str(ROOT))
    archive.add(str(TMP))
    reports = [build_pdf("Controller-Lab-Manual-ja.pdf", "Controller Lab 操作マニュアル（日本語）", pages_full, archive),
               build_pdf("Controller-Lab-Quick-Start-ja.pdf", "Controller Lab クイックスタート（日本語）", pages_quick, archive)]
    qa = {"source": str(ROOT / "ja.json"), "source_keys": len(DATA), "fonts": ["Noto Sans CJK JP Regular", "Noto Sans CJK JP Bold"],
          "font_subset_retain_gids": True, "renderer": fitz.__doc__, "outputs": reports}
    (TMP / "generation-qa.json").write_text(json.dumps(qa, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(qa, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
