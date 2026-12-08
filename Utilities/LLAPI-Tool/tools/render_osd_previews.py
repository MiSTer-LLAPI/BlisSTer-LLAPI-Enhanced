#!/usr/bin/env python3
# Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
# SPDX-License-Identifier: GPL-3.0-or-later
"""Render configuration-derived OSD previews, not hardware captures.

Uses the core's actual CONF_STR, unmodified Main 8x8 character bytes and
the formatting/title rules in Main_MiSTer menu.cpp and osd.cpp. The
compositor follows sys/osd.v with its default OSD_COLOR=4. Requires Pillow.
See ../docs/OSD_PREVIEWS.md for provenance and the deliberate limitations.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path

from PIL import Image, PngImagePlugin

CORE = Path(__file__).resolve().parents[1]


def read_constant(source, name, constants):
    start = re.search(r"\blocalparam\s+" + name + r"\s*=", source).end()
    quoted = escaped = False
    end = start
    for end in range(start, len(source)):
        char = source[end]
        if escaped:
            escaped = False
        elif quoted and char == "\\":
            escaped = True
        elif char == '"':
            quoted = not quoted
        elif char == ";" and not quoted:
            break
    tokens = re.findall(r'"(?:\\.|[^"\\])*"|`?\b[A-Za-z_]\w*\b', source[start:end])
    return "".join(json.loads(t) if t.startswith('"') else constants[t]
                   for t in tokens)


def configuration(source):
    constants = {"`BUILD_DATE": "PREVIEW"}
    for name in ("PROFILE_OPTIONS", "BIT_OPTIONS", "CONF_STR"):
        constants[name] = read_constant(source, name, constants)
    return constants["CONF_STR"]


def menu_pages(conf, status, disabled_mask=0):
    pages = {0: {"title": conf.split(";", 1)[0], "rows": []}}
    for entry in conf.split(";")[2:]:
        if not entry:
            continue
        original_entry = entry
        # Main menu.cpp consumes H/D/h/d prefixes before its optional Pn
        # page prefix. PnDn is not equivalent: Main cannot render that row.
        # Lowercase conditions invert the selected status_menumask bit.
        hidden = disabled = False
        while flag := re.match(r"([HDhd])([0-9A-Fa-f])(.*)", entry):
            condition = bool(disabled_mask & (1 << int(flag[2], 16)))
            if flag[1].islower():
                condition = not condition
            if flag[1] in ("H", "h"):
                hidden |= condition
            else:
                disabled |= condition
            entry = flag[3]
        if hidden:
            continue
        page = 0
        match = re.match(r"P(\d)(.*)", entry)
        if match:
            number, rest = int(match[1]), match[2]
            if rest.startswith(","):
                title = rest[1:]
                pages[number] = {"title": title, "rows": []}
                pages[0]["rows"].append({"text": (" " + title)[:27].ljust(27) + "\x16",
                                          "selectable": not disabled, "disabled": disabled,
                                          "source": original_entry})
                continue
            page, entry = number, rest
        columns = entry.split(",")
        opcode = columns[0]
        kind = opcode[:1]
        if kind == "O":
            bits = re.fullmatch(r"O\[(\d+)(?::(\d+))?\]", opcode)
            if not bits:
                raise ValueError(f"Unsupported option syntax: {opcode}")
            high, low = int(bits[1]), int(bits[2] or bits[1])
            index = (status >> low) & ((1 << (high - low + 1)) - 1)
            choices = columns[2:]
            selected = choices[index] if index < len(choices) else choices[0]
            label = (" " + columns[1].rstrip())[:27 - len(selected)] + ":"
            text = label.ljust(28 - len(selected)) + selected
        elif kind in ("T", "R", "-"):
            text = " " + (columns[1] if len(columns) > 1 else "")
        else:
            continue  # v and V are metadata, not visible core menu rows.
        pages[page]["rows"].append({"text": text, "selectable": kind != "-" and not disabled,
                                    "disabled": disabled,
                                    "source": original_entry})
    for number, page in pages.items():
        while len(page["rows"]) < 15:
            page["rows"].append({"text": "", "selectable": False, "source": "padding"})
        page["rows"].append({"text": "            back" if number else "            exit",
                              "selectable": True, "source": "Main footer"})
    return pages


def sample_disabled_mask(status, firmware_wait_reset=False):
    """Match a settled adapter/source selection and the sample helper state.

    SNAC capabilities come from llapi_snac_bus/classic, independently of
    presence or whether a pad has produced a report. A preview is not a
    representation of the short hardware ownership handoff.
    """
    usb = (status >> 72) & 3
    native_mode = bool((status >> 90) & 1)
    gpa = bool((status >> 98) & 1)
    snac = (~usb & 3) if native_mode else 0
    protocol = (status >> 91) & 15
    adapter = (status >> 95) & 3
    supported = 0
    if adapter == 0:
        if protocol <= 1:
            supported = 3  # NES/SNES two-port classic wiring.
        elif protocol <= 10 or protocol == 12:
            supported = 1  # Other classic readers and N64 mini.
    elif (protocol, adapter) in ((11, 1), (12, 2)):
        supported = 3  # PSX dual or selected N64 physical pair.
    elif adapter == 3 and protocol <= 10:
        supported = 1  # Explicit single-port classic wiring, including NES/SNES.
    unavailable = (~usb & 3) & ((~supported & 3) if native_mode else (2 if gpa else 0))
    package_allowed = not native_mode and not gpa
    # WAIT_RESET allows confirmation only for the BlisSTer package. Cancel
    # remains reachable so a previous session can always be closed safely.
    firmware = (0b1001 if package_allowed else 0b1011) if firmware_wait_reset else 0b1111
    hold = bool((status >> 82) & 1) or firmware_wait_reset
    gpa_ack = gpa and not native_mode and not (usb & 1)
    return (firmware | ((usb | snac | unavailable) << 4)
            | (int(not native_mode) << 6) | ((snac | unavailable) << 7)
            | (int(native_mode) << 9) | (unavailable << 10)
            | (int(gpa_ack) << 12) | (int(hold) << 14))


def rotated_title(title, font):
    columns, zeros = [], 0
    for char in title:
        if len(columns) >= 120:
            break
        for value in font[ord(char) & 255]:
            if value:
                columns.append(value)
                zeros = 0
            elif zeros == 0 or (char == " " and zeros < 5):
                columns.append(0)
                zeros += 1
    offset = max(0, (127 - len(columns)) // 2)
    columns = ([0] * offset + columns + [0] * 128)[:128]
    result = []
    for base in range(0, 128, 8):
        result.extend(sum(((columns[base+c] >> bit) & 1) << (7-c)
                          for c in range(8)) for bit in range(8))
    return result


def osd_bitmap(page, selected, font, main=False, first=0):
    image = Image.new("1", (256, 128))
    pixels = image.load()
    title = rotated_title(page["title"], font)
    rows = page["rows"][first:first+16]
    for row, item in enumerate(rows):
        invert = row + first == selected and item["selectable"]
        stripe = [255] * 3
        for value in title[(15-row)*8:(16-row)*8]:
            stripe.extend([value ^ 255] * 2)
        stripe += [255, 0, 0]
        for x, column in enumerate(stripe):
            for bit in range(8):
                pixels[x, row*8+bit] = (column >> bit) & 1
        columns = []
        for char in item["text"][:29]:
            # Main OsdWriteOffset alternates 0x55/0xAA for disabled text.
            columns.extend((value & ((0x55 if column % 2 == 0 else 0xAA)
                                      if item.get("disabled") else 0xFF))
                           ^ (255 if invert else 0)
                           for column, value in enumerate(font[ord(char) & 255]))
        columns = (columns + [255 if invert else 0] * 234)[:234]
        # Main's root footer offers navigation to system menus on both sides.
        if main and item["source"] == "Main footer":
            left = [0] * 3 + font[0x10] + font[0x14] + [0] * 5
            right = [0] * 3 + font[0x15] + font[0x11] + [0] * 3
            mask = 255 if invert else 0
            columns[:24] = [c ^ mask for c in left]
            columns[-22:] = [c ^ mask for c in right]
        for x, column in enumerate(columns, 22):
            for bit in range(8):
                pixels[x, row*8+bit] = (column >> bit) & 1
    return image


def composite(background, bitmap, color=4):
    result = background.copy().convert("RGB")
    bitmap = bitmap.resize((256, 256), Image.Resampling.NEAREST)
    out, mask = result.load(), bitmap.load()
    # Representative native 640x480 placement from sys/osd.v. Final HDMI/VGA
    # position and font scaling can vary with the installed Main/video setup.
    left, top = 190, 112
    for y in range(256):
        for x in range(256):
            base = out[left+x, top+y]
            value = 192 if mask[x, y] else 0
            out[left+x, top+y] = tuple(value + (((color >> (2-c)) & 1) << 5)
                                        + (base[c] >> 3) for c in range(3))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--background", type=Path,
                        default=CORE / "docs/controller-lab-1.1.1-simulation.png")
    parser.add_argument("--output", type=Path, default=CORE / "docs")
    parser.add_argument("--defaults", action="store_true", help="Use power-on status instead of video_tb sample")
    parser.add_argument("--llapi-second", action="store_true", help="Use the two-LLAPI example instead of mixed USB")
    parser.add_argument("--v13", action="store_true", help="Show experimental 1.3 selected on Port 1")
    parser.add_argument("--firmware", action="store_true", help="Show firmware mode with a WAIT_RESET helper sample")
    parser.add_argument("--snac", action="store_true", help="Show a SNES/classic native selection on Port 1 and generic USB on Port 2")
    parser.add_argument("--snac-single", action="store_true", help="Show SNES with the explicit Classic 1P adapter and unavailable physical P2")
    parser.add_argument("--gpa", action="store_true", help="Select GPA Advanced 1P; combine with --llapi-second to show unavailable P2")
    args = parser.parse_args()
    source_path = CORE / "LLAPITest.sv"
    source = source_path.read_text()
    conf = configuration(source)
    reference = json.loads((CORE / "reference/main-charfont.json").read_text())
    font = reference["glyphs"] + [[0] * 8] * (256 - len(reference["glyphs"]))
    # Match video_tb +USB_SECOND +DIAGRAM_PREVIEW: P1 MD6/LLAPI,
    # P2 generic Main USB input,
    # with no USB-specific family preset, both generators Off,
    # rates10/15, duration20/level80, both USB motors, explicit FW4 maps.
    status = ((1 << 14) | (2 << 17) | (2 << 33) | (4 << 36)
              | (2 << 74) | (2 << 76))
    if args.llapi_second:
        status |= 1 << 7
    else:
        status |= 1 << 73
    if args.defaults:
        status = 0
    if args.v13:
        status |= 1 << 80
    if args.firmware:
        status |= 1 << 82
    if args.gpa:
        status |= 1 << 98
    if args.snac or args.snac_single:
        status |= (1 << 90) | (1 << 91) | (1 << 73)
        status &= ~((1 << 72) | (3 << 95) | (1 << 97))
    if args.snac_single:
        status |= 3 << 95
        status &= ~(1 << 73)
    disabled_mask = sample_disabled_mask(status, args.firmware)
    pages = menu_pages(conf, status, disabled_mask)
    background = Image.open(args.background).convert("RGB")
    if background.size != (640, 480):
        raise ValueError("Background must be a native 640x480 RTL simulation frame")
    args.output.mkdir(parents=True, exist_ok=True)
    manifest = {"description": "Configuration-derived OSD preview over RTL simulation; not hardware capture",
                "source": "LLAPITest.sv (relative to this core directory)",
                "source_sha256": hashlib.sha256(source.encode()).hexdigest(),
                "status_hex": hex(status), "disabled_mask": disabled_mask,
                "font_source": reference["source"],
                "osd_color": 4, "pages": pages}
    # Prioritize the two requested review images, then the remaining controls.
    for name, page, selected in (("main", 0, 10), ("rumble", 5, 0),
                                ("port1", 1, 1), ("port2", 2, 1),
                                ("autofire", 3, 0), ("analog", 4, 1),
                                ("firmware", 6, 4), ("snac", 7, 0)):
        bitmap = osd_bitmap(pages[page], selected, font, main=page == 0)
        rendered = composite(background, bitmap)
        metadata = PngImagePlugin.PngInfo()
        metadata.add_text("Description", manifest["description"])
        metadata.add_text("Source-SHA256", manifest["source_sha256"])
        rendered.save(args.output / f"osd-{name}-native.png", pnginfo=metadata)
        rendered.resize((1280, 960), Image.Resampling.NEAREST).save(
            args.output / f"osd-{name}.png", pnginfo=metadata)
        print(args.output / f"osd-{name}.png")
    (args.output / "osd-preview-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    main()
