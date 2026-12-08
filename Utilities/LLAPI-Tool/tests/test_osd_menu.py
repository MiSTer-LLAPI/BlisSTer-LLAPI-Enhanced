# Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
"""Check real CONF_STR visibility against Main's D/H-before-P syntax."""
import importlib.util
from pathlib import Path
import unittest

CORE = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("osd_preview", CORE / "tools/render_osd_previews.py")
preview = importlib.util.module_from_spec(spec)
spec.loader.exec_module(preview)


class OsdMenuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.conf = preview.configuration((CORE / "LLAPITest.sv").read_text())

    def test_generic_usb_disables_only_its_llapi_controls(self):
        pages = preview.menu_pages(self.conf, 1 << 73, 0x2F)
        self.assertEqual(pages[0]["title"], "Controller Lab")
        p1 = [row for row in pages[1]["rows"] if row["source"].startswith("D4P1")]
        p2 = [row for row in pages[2]["rows"] if row["source"].startswith("D5P2")]
        self.assertEqual(len(p1), 7)
        self.assertEqual(len(p2), 7)
        self.assertTrue(all(row["selectable"] and not row["disabled"] for row in p1))
        self.assertTrue(all(not row["selectable"] and row["disabled"] for row in p2))
        self.assertTrue(any(row["source"].startswith("P2O[73]") and row["selectable"]
                            for row in pages[2]["rows"]))

    def test_live_guide_options_contain_only_llapi_families(self):
        guide = next(entry for entry in self.conf.split(";") if "O[44:39],Guide," in entry)
        choices = guide.split(",")[2:]
        self.assertEqual(len(choices), 57)
        self.assertEqual(choices[0], "Auto")
        self.assertEqual(choices[-1], "Atari Driving")
        self.assertFalse(any(name in choices for name in ("PS4", "PS5", "Xbox One", "Switch")))

    def test_firmware_commands_are_visible_and_obey_gate(self):
        rows = preview.menu_pages(self.conf, 1 << 82, 0x9)[6]["rows"]
        actions = {row["source"].split(",")[0]: row for row in rows if "P6T[" in row["source"]}
        self.assertEqual(set(actions), {"D3P6T[85]", "D0P6T[86]", "D1P6T[87]", "D2P6T[88]"})
        self.assertFalse(actions["D3P6T[85]"]["selectable"])
        self.assertFalse(actions["D0P6T[86]"]["selectable"])
        self.assertTrue(actions["D1P6T[87]"]["selectable"])
        self.assertTrue(actions["D2P6T[88]"]["selectable"])

    def test_main_prefix_order_and_inverted_conditions(self):
        conf = "Test;;P1,Page;D4P1O[1],Valid,Off,On;P1D4O[2],Wrong,Off,On;h5P1-,Hidden;d4P1-,Inverse;"
        rows = preview.menu_pages(conf, 0, 0x10)[1]["rows"]
        self.assertFalse(any("Wrong" in row["text"] for row in rows))
        self.assertFalse(any("Hidden" in row["text"] for row in rows))
        valid = next(row for row in rows if "Valid" in row["text"])
        inverse = next(row for row in rows if "Inverse" in row["text"])
        self.assertTrue(valid["disabled"])
        self.assertFalse(inverse["disabled"])


if __name__ == "__main__":
    unittest.main()
