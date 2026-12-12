#!/usr/bin/env python3
"""Stage the pinned MiSTer system, compile and retain exact build evidence."""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tarfile

from timing import parse_timing

TOOL_ROOT = Path(__file__).resolve().parent
ROOT = Path(subprocess.check_output(
    ["git", "-C", str(TOOL_ROOT), "rev-parse", "--show-toplevel"], text=True
).strip())
TEMPLATE_COMMIT = "d6324f239f43d3b357ddcd82326e10533e32af6e"
DRIVER_SHA256 = "b03acafd0f92f50ce86f5c838a8c5bf5f6a4474bab43e2cb3181b28a9aadaf02"
LEGACY_SHA256 = "2406eaefbb70e9b03e830ceafca8411b0c466545cce79f5979837eb50865ab10"
EXPECTED_QUARTUS = "Version 20.1.1 Build 720"
PROJECT_VERSION = "1.3.0-dev"
REPORT_SUFFIXES = {".rpt", ".summary", ".smsg", ".pin", ".done"}
ART_GENERATED_FILES = (
    "rtl/controller_art_pixels.mem",
    "rtl/controller_art_pixels.mif",
    "rtl/controller_art_metadata.hex",
    "rtl/llapi_controller_art_catalog.svh",
)
SNAC_READER_FILES = (
    "rtl/llapi_snac_classic.sv",
    "rtl/llapi_snac_psx.sv",
    "rtl/llapi_snac_n64.sv",
)
SNAC_SOURCE_FILES = (*SNAC_READER_FILES, "rtl/llapi_snac_bus.sv", "rtl/llapi_snac_map.sv")


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def git(directory: Path, *args: str) -> str:
    return subprocess.check_output(["git", "-C", str(directory), *args], text=True).strip()


def write_json(path: Path, value: dict) -> None:
    path.write_text(json.dumps(value, indent=2, allow_nan=False) + "\n")


def validate_pixel_mif(data: bytes, pixels: bytes) -> None:
    """Independently decode every MIF address and compare with simulation MEM."""
    lines = data.decode("ascii").splitlines()
    if (lines[:5] != ["WIDTH = 5;", "DEPTH = 901120;", "ADDRESS_RADIX = HEX;",
                     "DATA_RADIX = BIN;", "CONTENT BEGIN"] or
            len(lines) < 7 or lines[-1] != "END;" or not data.endswith(b"\n")):
        raise ValueError("Controller artwork MIF header or termination is invalid")
    values = bytearray()
    for line in lines[5:-1]:
        record = re.fullmatch(
            r"    (?:([0-9A-F]{5})|\[([0-9A-F]{5})\.\.([0-9A-F]{5})\]) : ([01]{5});", line)
        if record is None:
            raise ValueError("Controller artwork MIF record is invalid")
        first = int(record[1] or record[2], 16)
        last = int(record[1] or record[3], 16)
        if first != len(values) or last < first or last >= 901120:
            raise ValueError("Controller artwork MIF has a gap, overlap or invalid address")
        values.extend([int(record[4], 2)] * (last - first + 1))
    if len(values) != 901120 or values != bytes(int(word, 2) for word in pixels.splitlines()):
        raise ValueError("Controller artwork MIF differs from simulation MEM")


def validate_controller_art(tool_root: Path) -> dict:
    """Check the exact ROM inputs without adding Pillow to the Quartus image.

    The simulation job regenerates the artwork with Pillow. This independent
    staging gate checks the recorded hashes, supported hardware layout and ROM
    word counts before Quartus can consume a partial or stale atlas.
    """
    catalog_path = tool_root / "controller_art.json"
    catalog = json.loads(catalog_path.read_text())
    schema = catalog.get("schema_version")
    if (type(schema) is not int or schema not in (1, 2) or
            (catalog.get("sprite_width"), catalog.get("sprite_height"),
             catalog.get("pixel_bits")) != (160, 64, 5)):
        raise ValueError("Unsupported controller artwork ROM layout")
    count = catalog.get("art_count")
    if type(count) is not int or count != 88:
        raise ValueError("Controller artwork count differs from the reviewed 88-entry atlas")
    if len(catalog.get("arts", [])) != count:
        raise ValueError("Controller artwork catalogue count is inconsistent")
    contract = catalog.get("metadata_contract", {})
    if (contract.get("words_per_art"), contract.get("word_bits")) != (32, 16):
        raise ValueError("Unsupported controller artwork metadata layout")
    if catalog.get("rasterizer") != {"library": "Pillow", "version": "13.0.0"}:
        raise ValueError("Controller artwork rasterizer differs from the reviewed version")
    declared = catalog.get("generated_files", {})
    if set(declared) != set(ART_GENERATED_FILES):
        raise ValueError("Controller artwork generated-file manifest is incomplete")
    for relative in ("tools/generate_controller_art.py", "reference/controller-art-LICENSE",
                     "requirements-art.txt"):
        if not (tool_root / relative).is_file() or not (tool_root / relative).stat().st_size:
            raise ValueError(f"Controller artwork source or license is missing: {relative}")
    checked = {}
    for relative in ART_GENERATED_FILES:
        path = tool_root / relative
        entry = declared[relative]
        if not path.is_file() or sha256(path) != entry.get("sha256"):
            raise ValueError(f"Controller artwork hash mismatch or missing file: {relative}")
        checked[relative] = {"sha256": sha256(path), "bytes": path.stat().st_size}
        if path.suffix in (".mem", ".hex"):
            binary_pixels = relative == "rtl/controller_art_pixels.mem"
            bits = 5 if binary_pixels else 16
            expected_words = 901120 if binary_pixels else count * 32
            if entry.get("words") != expected_words or entry.get("word_bits") != bits:
                raise ValueError(f"Controller artwork ROM declaration mismatch: {relative}")
            if binary_pixels:
                # Quartus 20.1.1 warns for every two-digit HEX token loaded
                # into a five-bit ROM, even when its numerical value fits.
                # Require the exact readmemb width and one LF-ended word per
                # line, independently of a self-consistent catalogue hash.
                data = path.read_bytes()
                words = data.split(b"\n")
                if (len(data) != expected_words * 6 or len(words) != expected_words + 1
                        or words[-1] != b"" or any(
                            len(word) != 5 or word.strip(b"01") for word in words[:-1])):
                    raise ValueError(f"Controller artwork binary ROM word count or width is invalid: {relative}")
            else:
                words = path.read_text().split()
                if len(words) != expected_words or any(
                        not word or any(c not in "0123456789abcdefABCDEF" for c in word)
                        or int(word, 16) >= (1 << bits) for word in words):
                    raise ValueError(f"Controller artwork ROM word count or value is invalid: {relative}")
            checked[relative].update(words=expected_words, word_bits=bits)
        elif path.suffix == ".mif":
            if entry.get("words") != 901120 or entry.get("word_bits") != 5:
                raise ValueError("Controller artwork MIF dimensions differ from the atlas")
            validate_pixel_mif(path.read_bytes(), (tool_root / "rtl/controller_art_pixels.mem").read_bytes())
            checked[relative].update(words=901120, word_bits=5)
        else:
            definition = re.search(r"^\s*`define\s+LLAPI_CONTROLLER_ART_COUNT\s+(\d+)\s*$",
                                   path.read_text(), re.MULTILINE)
            if definition is None or int(definition.group(1)) != count:
                raise ValueError("Controller artwork RTL count differs from the catalogue")
    # Schema 2 extends only formerly reserved words. Check it independently of
    # the generator; schema-1 zero padding keeps its original palette[7] ABI.
    metadata_words = [int(word, 16) for word in
                      (tool_root / "rtl/controller_art_metadata.hex").read_text().split()]
    for number, art in enumerate(catalog["arts"]):
        value = sum(word << (16 * i) for i, word in enumerate(
            metadata_words[number * 32:(number + 1) * 32]))
        if schema == 1:
            if value >> 400:
                raise ValueError("Legacy controller artwork metadata padding is nonzero")
        else:
            indices = art.get("zone_idle_palette")
            if (not isinstance(indices, list) or len(indices) != 24 or
                    any(type(index) is not int or not 0 <= index < 8 for index in indices) or
                    value >> 473 or ((value >> 472) & 1) != 1 or
                    [(value >> (400 + 3 * i)) & 7 for i in range(24)] != indices):
                raise ValueError(f"Controller artwork idle palette extension is invalid: {number}")
    return {
        "catalogue_sha256": sha256(catalog_path),
        "generator_sha256": sha256(tool_root / "tools/generate_controller_art.py"),
        "license_sha256": sha256(tool_root / "reference/controller-art-LICENSE"),
        "requirements_sha256": sha256(tool_root / "requirements-art.txt"),
        "rasterizer": catalog["rasterizer"],
        "art_count": count, "sprite_width": 160, "sprite_height": 64, "pixel_bits": 5,
        "generated_files": checked,
    }


def validate_snac_sources(tool_root: Path) -> dict:
    """Prevent a glob-based simulation from hiding a missing Quartus reader.

    Simulation compiles rtl/*.sv, while Quartus takes its source list from
    files.qip. Each native reader and any accompanying SNAC RTL must therefore
    exist and occur exactly once in the staged project manifest.
    """
    manifest = tool_root / "files.qip"
    if not manifest.is_file():
        raise ValueError("SNAC Quartus source manifest is missing")
    entries = re.findall(
        r'^\s*set_global_assignment\s+-name\s+SYSTEMVERILOG_FILE\s+(\S+)\s*$',
        manifest.read_text(), re.MULTILINE)
    declared = [entry.strip('"') for entry in entries]
    sources = set(SNAC_SOURCE_FILES)
    sources.update(path.relative_to(tool_root).as_posix()
                   for path in (tool_root / "rtl").glob("llapi_snac_*.sv"))
    checked = {}
    for relative in sorted(sources):
        path = tool_root / relative
        if not path.is_file() or not path.stat().st_size:
            raise ValueError(f"SNAC reader source is missing or empty: {relative}")
        if declared.count(relative) != 1:
            raise ValueError(f"SNAC source must occur once in files.qip: {relative}")
        checked[relative] = {"sha256": sha256(path), "bytes": path.stat().st_size}
    return {"files_qip_sha256": sha256(manifest), "sources": checked,
            "experimental": True, "physical_hardware_validated": False}


def logged(command: list[str], cwd: Path, destination: Path) -> int:
    print("Running: " + " ".join(command), flush=True)
    with destination.open("wb") as stream, subprocess.Popen(
        command, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT
    ) as process:
        for line in iter(process.stdout.readline, b""):
            stream.write(line)
            stream.flush()
            sys.stdout.buffer.write(line)
            sys.stdout.buffer.flush()
        return process.wait()


def stage(template: Path, destination: Path, allow_dirty: bool) -> dict:
    if git(template, "rev-parse", "HEAD") != TEMPLATE_COMMIT:
        raise ValueError("Template checkout does not match the reviewed pin")
    if git(template, "status", "--porcelain"):
        raise ValueError("Template checkout must be clean")
    dirty = git(ROOT, "status", "--porcelain")
    if dirty and not allow_dirty:
        raise ValueError("Commit the diagnostic source before creating a build")
    if sha256(ROOT / "rtl/llapi_enhanced.sv") != DRIVER_SHA256:
        raise ValueError("Enhanced 1.2 source differs from the reviewed driver")
    if sha256(TOOL_ROOT / "rtl/llapi_legacy_josh.sv") != LEGACY_SHA256:
        raise ValueError("Legacy + Josh source differs from the preserved driver")
    controller_art = validate_controller_art(TOOL_ROOT)
    snac = validate_snac_sources(TOOL_ROOT)
    v13_hash = sha256(ROOT / "rtl/llapi_enhanced_v13.sv")
    if destination.exists():
        raise ValueError(f"Build directory already exists: {destination}")
    destination.mkdir(parents=True)
    shutil.copytree(template / "sys", destination / "sys")
    shutil.copy(template / "LICENSE", destination / "MISTER_LICENSE")
    shutil.copytree(TOOL_ROOT / "rtl", destination / "rtl")
    shutil.copy(ROOT / "rtl/llapi_enhanced.sv", destination / "rtl/llapi_enhanced.sv")
    shutil.copy(ROOT / "rtl/llapi_enhanced_v13.sv", destination / "rtl/llapi_enhanced_v13.sv")
    for name in ("LLAPITest.sv", "LLAPITest.sdc", "files.qip"):
        shutil.copy(TOOL_ROOT / name, destination / name)
    for name in ("README.md", "README.pt.md", "NOTICE.md", "LICENSE", "profiles.json", "controller_maps.json",
                 "controller_art.json", "requirements-art.txt"):
        source = TOOL_ROOT / name
        if source.exists():
            shutil.copy(source, destination / name)
    shutil.copy(ROOT / "LICENSE", destination / "DRIVER_LICENSE")
    shutil.copytree(TOOL_ROOT / "reference", destination / "reference")
    shutil.copytree(TOOL_ROOT / "tools", destination / "tools",
                    ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
    shutil.copytree(TOOL_ROOT / "docs", destination / "docs")
    shutil.copytree(TOOL_ROOT / "firmware", destination / "firmware",
                    ignore=shutil.ignore_patterns("__pycache__", "*.pyc"))
    provenance = destination / "provenance"
    provenance.mkdir()
    for name in ("build.py", "timing.py"):
        shutil.copy(TOOL_ROOT / name, provenance / name)
    shutil.copy(ROOT / ".github/workflows/llapi-test.yml", provenance / "llapi-test.yml")
    (destination / "BUILD.txt").write_text(
        "Self-contained staged Controller Lab source project.\n"
        "Use Quartus Lite 20.1.1 Build 720 for Cyclone V.\n"
        "From this directory:\n"
        "  quartus_sh --flow compile LLAPITest\n"
        "  quartus_sta LLAPITest --multicorner=on --do_report_timing\n"
        "The repository staging/build scripts are retained in provenance/.\n"
        "They are provenance copies; this staged tree needs no template download.\n"
        "Artwork regeneration sources, dependency pin and licenses are included.\n"
        "To verify the atlas without changing the Quartus Python environment:\n"
        "  art_env=$(mktemp -d)\n"
        "  python3 -m venv \"$art_env\"\n"
        "  \"$art_env/bin/python\" -m pip install -r requirements-art.txt\n"
        "  \"$art_env/bin/python\" tools/generate_controller_art.py --check --no-gallery\n"
        "source_identity.json and source_hashes.json identify this build.\n"
        "Physical hardware validation remains separate from build timing.\n")
    qsf = (template / "Template.qsf").read_text()
    qsf = qsf.replace('"17.0.2 Standard Edition"', '"20.1.1 Lite Edition"')
    qsf = qsf.replace("TIMEQUEST_MULTICORNER_ANALYSIS OFF", "TIMEQUEST_MULTICORNER_ANALYSIS ON")
    if "TIMEQUEST_MULTICORNER_ANALYSIS ON" not in qsf:
        raise ValueError("Missing multicorner setting in pinned project")
    # Seed 1 missed the HDMI scaler setup constraint by 0.023 ns.
    # Try a different placement without changing RTL or timing constraints.
    seed_assignment = "set_global_assignment -name SEED 1\n"
    if qsf.count(seed_assignment) != 1:
        raise ValueError("Unexpected fitter seed in pinned project")
    qsf = qsf.replace(seed_assignment, "set_global_assignment -name SEED 2\n")
    # Let the fitter evaluate actual memory use instead of rejecting valid
    # RAM inference early; keep the normal minimum-size rules unchanged.
    qsf += "\nset_global_assignment -name SYNTH_RESOURCE_AWARE_INFERENCE_FOR_BLOCK_RAM OFF\n"
    (destination / "LLAPITest.qsf").write_text(qsf)
    (destination / "LLAPITest.qpf").write_text('QUARTUS_VERSION = "20.1"\nPROJECT_REVISION = "LLAPITest"\n')
    # Omit the template's unused 20 MHz game PLL. The diagnostic RTL supplies
    # its own 50 MHz PLL for MiSTer's video clock-select hardware.
    # Keep all official system PLLs for Quartus 20.
    pll = (destination / "sys/pll_q17.qip").read_text().splitlines()
    core_pll = [line for line in pll if "rtl/pll.qip" in line]
    if len(core_pll) != 1:
        raise ValueError("Unexpected template PLL manifest")
    (destination / "sys/pll_q20.qip").write_text("\n".join(
        line for line in pll if "rtl/pll.qip" not in line) + "\n")
    metadata = {
        "project": "Controller Lab", "version": PROJECT_VERSION, "source_commit": git(ROOT, "rev-parse", "HEAD"),
        "source_tree": git(ROOT, "rev-parse", "HEAD^{tree}"),
        "source_branch": git(ROOT, "rev-parse", "--abbrev-ref", "HEAD"),
        "source_dirty": bool(dirty), "template_commit": TEMPLATE_COMMIT,
        "enhanced_driver_sha256": DRIVER_SHA256, "quartus_expected": EXPECTED_QUARTUS,
        "enhanced_v13_driver_sha256": v13_hash,
        "legacy_driver_sha256": LEGACY_SHA256,
        "driver_versions": ["legacy-josh", "1.2", "1.3-experimental"],
        "controller_art": controller_art,
        "snac": snac,
        "firmware_updater": {"target": "3.0.034.1", "installed_version": None,
                             "default_mode": "check-only", "physical_flash_validated": False},
        "experimental": True, "physical_hardware_validated": False,
        "created_utc": datetime.now(timezone.utc).isoformat(),
        "timing_accepted": False,
    }
    write_json(destination / "source_identity.json", metadata)
    return metadata


def archive_sources(destination: Path, artifacts: Path) -> None:
    excluded = {"db", "incremental_db", "output_files", "greybox_tmp", "simulation"}
    files = [p for p in destination.rglob("*") if p.is_file()
             and not any(part in excluded for part in p.relative_to(destination).parts)
             and p.suffix not in REPORT_SUFFIXES and p.name != "source_hashes.json"]
    write_json(destination / "source_hashes.json", {
        p.relative_to(destination).as_posix(): sha256(p) for p in sorted(files)})
    files.append(destination / "source_hashes.json")
    with tarfile.open(artifacts / "LLAPITest-sources.tar.gz", "w:gz") as bundle:
        for path in sorted(files):
            bundle.add(path, arcname="LLAPITest/" + path.relative_to(destination).as_posix())


def compile_core(destination: Path, artifacts: Path, metadata: dict) -> int:
    # A failed retry must not leave a previous run's RBF beside fresh failure
    # reports. Require an empty artifact location, as for the staged project.
    if artifacts.exists() and any(artifacts.iterdir()):
        raise ValueError(f"Artifact directory is not empty: {artifacts}")
    artifacts.mkdir(parents=True, exist_ok=True)
    version = subprocess.check_output(["quartus_sh", "--version"], text=True)
    (artifacts / "quartus-version.txt").write_text(version)
    if EXPECTED_QUARTUS not in version:
        raise ValueError("Quartus tool version does not match the pinned build")
    metadata["quartus_actual"] = version.strip()
    result = logged(["quartus_sh", "--flow", "compile", "LLAPITest"], destination,
                    artifacts / "compile.log")
    metadata["compile_exit"] = result
    if result == 0:
        result = logged(["quartus_sta", "LLAPITest", "--multicorner=on", "--do_report_timing"],
                        destination, artifacts / "timing.log")
        metadata["timing_exit"] = result
    report = destination / "output_files/LLAPITest.sta.rpt"
    if report.exists():
        timing = parse_timing(report.read_text(errors="replace"))
        timing.update(report=report.name, report_sha256=sha256(report))
    else:
        timing = {"accepted": False, "errors": ["Timing report absent"]}
    metadata["timing_accepted"] = bool(result == 0 and timing["accepted"])
    write_json(artifacts / "timing-summary.json", timing)
    reports = artifacts / "reports"
    reports.mkdir(exist_ok=True)
    for path in (destination / "output_files").glob("*"):
        if path.is_file() and path.suffix in REPORT_SUFFIXES:
            shutil.copy(path, reports / path.name)
    rbf = destination / "output_files/LLAPITest.rbf"
    binary_present = rbf.is_file() and rbf.stat().st_size > 0
    if metadata["timing_accepted"] and binary_present:
        name = f"Controller_Lab_{metadata['source_commit'][:12]}.rbf"
        shutil.copy(rbf, artifacts / name)
        metadata.update(rbf=name, rbf_sha256=sha256(rbf))
    else:
        if not binary_present:
            metadata["binary_error"] = "Quartus did not produce a nonempty RBF"
        result = result or 1
    write_json(destination / "source_identity.json", metadata)
    write_json(artifacts / "source_identity.json", metadata)
    archive_sources(destination, artifacts)
    print(json.dumps(metadata, indent=2), flush=True)
    return result


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--template", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=ROOT / "build/LLAPITest")
    parser.add_argument("--artifacts", type=Path, default=ROOT / "artifacts/LLAPITest")
    parser.add_argument("--compile", action="store_true")
    parser.add_argument("--allow-dirty", action="store_true", help="local staging only; never publish")
    args = parser.parse_args()
    if args.allow_dirty and args.compile:
        parser.error("--allow-dirty is restricted to local source staging")
    metadata = stage(args.template.resolve(), args.output.resolve(), args.allow_dirty)
    if args.compile:
        return compile_core(args.output.resolve(), args.artifacts.resolve(), metadata)
    print(json.dumps(metadata, indent=2))
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"Build stopped: {error}", file=sys.stderr)
        raise SystemExit(1)
