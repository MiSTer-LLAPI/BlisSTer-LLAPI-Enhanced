"""Ensure a failed or incomplete FPGA report cannot publish a qualified RBF."""
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from timing import REQUIRED_TIMING, parse_timing


def fixture() -> str:
    rows = [f"Worst-case {kind} slack is 0.125" for kind in REQUIRED_TIMING]
    rows.append("; Multicorner Timing Analysis Summary ;")
    for corner in ("Slow 1100mV 100C Model", "Slow 1100mV -40C Model", "Fast 1100mV -40C Model"):
        for kind in REQUIRED_TIMING:
            rows.extend([f"; {corner} {kind.title()} Summary ;",
                         "; Clock ; Slack ; End Point TNS ;",
                         "; clk50 ; 0.125 ; 0.000 ;"])
    return "\n".join(rows)


class TimingGate(unittest.TestCase):
    def test_complete_report(self):
        self.assertTrue(parse_timing(fixture())["accepted"])

    def test_negative_clock_slack_even_with_zero_tns(self):
        raw = fixture().replace("; clk50 ; 0.125 ; 0.000 ;", "; clk50 ; -0.001 ; 0.000 ;", 1)
        self.assertFalse(parse_timing(raw)["accepted"])

    def test_negative_global_summary(self):
        self.assertFalse(parse_timing(fixture().replace("slack is 0.125", "slack is -0.001", 1))["accepted"])

    def test_missing_or_unmeasured_categories(self):
        for value in ("N/A", "NaN", "inf"):
            with self.subTest(value=value):
                raw = fixture().replace("; clk50 ; 0.125 ;", f"; clk50 ; {value} ;", 1)
                self.assertFalse(parse_timing(raw)["accepted"])
        self.assertFalse(parse_timing(fixture().replace("Removal Summary", "Other Summary"))["accepted"])

    def test_multicorner_is_required(self):
        self.assertFalse(parse_timing(fixture().replace("Multicorner Timing Analysis Summary", "Timing Summary"))["accepted"])
        self.assertFalse(parse_timing(fixture().split("; Fast 1100mV")[0])["accepted"])

    def test_blank_or_truncated_report(self):
        for raw in ("", "Compilation was successful", fixture()[:300]):
            with self.subTest(raw=raw[:30]):
                self.assertFalse(parse_timing(raw)["accepted"])


if __name__ == "__main__":
    unittest.main()
