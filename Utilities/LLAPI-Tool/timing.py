# SPDX-License-Identifier: GPL-3.0-or-later
# Adapted from MiSTer-LLAPI/N64_MiSTer LLAPI build tooling.
# Parse the original Quartus report; never infer a pass from compile success.
import math
import re

REQUIRED_TIMING = ("setup", "hold", "recovery", "removal", "minimum pulse width")


def finite_number(value: str) -> float:
    number = float(value)
    if not math.isfinite(number):
        raise ValueError(f"Non-finite timing value: {value}")
    return number


def parse_timing(raw: str) -> dict:
    """Reject absent, incomplete, non-finite, or negative multicorner evidence.

    Read all clock rows in every operating-corner summary. Quartus 20.1 uses
    Clock / Slack / End Point TNS column order, so locate Slack by its header.
    Independently require the five global worst-case summaries.
    """
    result = {"accepted": False, "required_categories": list(REQUIRED_TIMING),
              "corners": {}, "all_global_summary_rows": [], "errors": []}
    try:
        globals_ = [(kind.lower().strip(), finite_number(number))
                    for kind, number in re.findall(
                        r"Worst-case ([A-Za-z ]+?) slack is\s+(\S+)", raw,
                        re.IGNORECASE)]
        result["all_global_summary_rows"] = globals_
        result["global_worst_slack_ns"] = {
            kind: min(value for name, value in globals_ if name == kind)
            for kind in REQUIRED_TIMING if any(name == kind for name, _ in globals_)}
        for kind, number in globals_:
            if number < 0:
                result["errors"].append(f"Global {kind} slack {number:.3f} ns")
        missing = set(REQUIRED_TIMING) - {kind for kind, _ in globals_}
        if missing:
            raise ValueError(f"Missing global timing categories: {sorted(missing)}")
        if not re.search(r"^\s*;\s*Multicorner Timing Analysis Summary\s*;\s*$",
                         raw, re.MULTILINE | re.IGNORECASE):
            raise ValueError("Missing multicorner timing analysis summary")
        current = None
        slack_column = None
        for line in raw.splitlines():
            if not line.lstrip().startswith(";"):
                continue
            cells = [part.strip() for part in line.strip().strip(";").split(";")]
            if len(cells) == 1:
                current = None
                slack_column = None
                match = re.fullmatch(
                    r"((?:Slow|Fast)\s+.+?\s+Model)\s+(.+)", cells[0], re.IGNORECASE)
                if match:
                    corner, panel = match.groups()
                    categories = result["corners"].setdefault(corner, {})
                    for kind in REQUIRED_TIMING:
                        if panel.lower() == kind + " summary":
                            if kind in categories:
                                raise ValueError(f"Duplicate {kind} table for {corner}")
                            categories[kind] = []
                            current = categories[kind]
                continue
            if current is None or not cells:
                continue
            headers = [cell.lower() for cell in cells]
            if "slack" in headers:
                if headers.count("slack") != 1:
                    raise ValueError("Ambiguous slack column in timing table")
                slack_column = headers.index("slack")
                continue
            if slack_column is None or slack_column >= len(cells):
                raise ValueError("Missing slack header or truncated timing table row")
            # A clock may have no paths, but a category still requires a
            # measured path to qualify for acceptance.
            if cells[slack_column].upper() == "N/A":
                continue
            current.append(finite_number(cells[slack_column]))
        corners = result["corners"]
        if len(corners) < 3 or not any(name.lower().startswith("fast ") for name in corners) \
                or not any(name.lower().startswith("slow ") for name in corners):
            raise ValueError("Expected at least three Cyclone V slow/fast operating corners")
        for corner, categories in corners.items():
            missing = set(REQUIRED_TIMING) - categories.keys()
            if missing:
                raise ValueError(f"Missing {sorted(missing)} tables for {corner}")
            for kind, values in categories.items():
                if not values:
                    raise ValueError(f"No finite path slacks for {corner}: {kind}")
                if min(values) < 0:
                    result["errors"].append(f"{corner}: {kind} slack {min(values):.3f} ns")
        result["worst_slack_ns"] = {
            kind: min([value for name, value in globals_ if name == kind]
                      + [value for categories in corners.values() for value in categories[kind]])
            for kind in REQUIRED_TIMING}
        result["accepted"] = not result["errors"]
    except (ValueError, TypeError) as exc:
        result["errors"].append(str(exc))
    return result
