#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Render the exact synthetic SPM2 fixture intended for stock-Main acceptance."""
import hashlib
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
HEADER = b"P6\n320 240\n255\n"
NAMES = (b"AMIGA", b"ARCADE", b"CONSOLES", b"DOS", b"MSX", b"SPECTRUM")


def main():
    if len(sys.argv) != 3:
        raise ValueError("usage: render-visual-reference.py REPORT.spm NEW_DIRECTORY")
    source, dest = map(pathlib.Path, sys.argv[1:])
    if dest.exists() or dest.is_symlink():
        raise ValueError("destination already exists")
    data = source.read_bytes()
    if (len(data) != 2887 or data[:5] != b"SPM2\x01"
            or sum(data[4:-2]) % 65536 != int.from_bytes(data[-2:], "little")):
        raise ValueError("invalid single-scope SPM2 length, header or checksum")
    for i in range(3):
        page = data[5 + i * 960:5 + (i + 1) * 960]
        if (page[:40] != b"!" + b" " * 39
                or b"GAMES" not in page[80:120]
                or not all(32 <= c <= 126 for c in page)
                or not all(name in page[600:840] for name in NAMES)):
            raise ValueError(f"not the expected modern synthetic fixture: view {i}")
    with tempfile.TemporaryDirectory(prefix="spacemap-reference-") as tmp:
        work = pathlib.Path(tmp)
        hexfile = work / "report.hex"
        hexfile.write_text("".join(f"{b:02x}\n" for b in data), encoding="ascii")
        sim = work / "visual.vvp"
        subprocess.run(["iverilog", "-g2012", "-s", "visual_tb", "-o", str(sim),
                        "rtl/spacemap_visual.sv", "rtl/llapi_test_font.sv",
                        "tests/visual_tb.sv"], cwd=ROOT, check=True)
        subprocess.run(["vvp", str(sim), f"+HEX={hexfile}", f"+DEST={work}"],
                       cwd=ROOT, check=True)
        files = {"report.spm": data}
        for i in range(3):
            frame = (work / f"view-{i}.ppm").read_bytes()
            if not frame.startswith(HEADER) or len(frame) != len(HEADER) + 320 * 240 * 3:
                raise ValueError(f"invalid raster output: view {i}")
            files[f"view-{i}.ppm"] = frame
        sums = "".join(f"{hashlib.sha256(blob).hexdigest()}  {name}\n"
                       for name, blob in files.items())
        # No writes to the destination until simulation and all checks pass.
        # mkdir also rejects a destination created concurrently.
        dest.mkdir()
        for name, blob in files.items():
            (dest / name).write_bytes(blob)
        (dest / "SHA256SUMS").write_text(sums, encoding="ascii")
        print(sums, end="")
        print("PASS exact-fixture simulation reference (not a physical capture)")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as exc:
        sys.exit(f"FAIL: {exc}")
