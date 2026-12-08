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

    def option(self, pages, page, bits, command="O"):
        token = f"P{page}{command}[{bits}]," if page else f"{command}[{bits}],"
        return next(row for row in pages[page]["rows"] if token in row["source"])

    def test_generic_usb_disables_only_its_llapi_controls(self):
        status = 1 << 73
        pages = preview.menu_pages(self.conf, status, preview.sample_disabled_mask(status))
        self.assertEqual(pages[0]["title"], "Controller Lab")
        p1 = [self.option(pages, 1, bit) for bit in (6, 80, 8, 10, "44:39", 51, "75:74")]
        p2 = [self.option(pages, 2, bit) for bit in (7, 81, 9, 11, "50:45", 52, "77:76")]
        self.assertTrue(all(row["selectable"] and not row["disabled"] for row in p1))
        self.assertTrue(all(not row["selectable"] and row["disabled"] for row in p2))
        self.assertTrue(self.option(pages, 2, 73)["selectable"])

    def test_gpa_disables_p2_tests_but_preserves_the_usb_source_choice(self):
        # A stored Standard ACK choice must disappear under GPA. The info row
        # describes the enforced Extended mode without a selectable override.
        status = (1 << 98) | (1 << 10)
        mask = preview.sample_disabled_mask(status)
        self.assertEqual(mask, 0x196F)
        pages = preview.menu_pages(self.conf, status, mask)
        self.assertTrue(self.option(pages, 0, 98)["selectable"])
        self.assertFalse(any("P1O[10]," in row["source"] for row in pages[1]["rows"]))
        ack = next(row for row in pages[1]["rows"] if "GPA ACK: Extended" in row["text"])
        self.assertFalse(ack["selectable"])
        self.assertTrue(self.option(pages, 1, 3)["selectable"])
        self.assertFalse(self.option(pages, 2, 4)["selectable"])
        self.assertTrue(self.option(pages, 2, 73)["selectable"])
        for page, bits in ((2, (7, 81, 9, 11, "50:45", 52, "77:76")),
                           (3, (13, "29:25", "19:17")),
                           (4, (57, "65:63", 68, 69, 71))):
            for bit in bits:
                self.assertFalse(self.option(pages, page, bit)["selectable"])
        self.assertFalse(self.option(pages, 4, 59, "T")["selectable"])
        self.assertFalse(self.option(pages, 5, 31, "T")["selectable"])
        self.assertTrue(self.option(pages, 5, 32, "T")["selectable"])

        status |= 1 << 73
        usb_pages = preview.menu_pages(self.conf, status, preview.sample_disabled_mask(status))
        self.assertTrue(self.option(usb_pages, 2, 4)["selectable"])
        self.assertTrue(self.option(usb_pages, 3, 13)["selectable"])
        self.assertTrue(self.option(usb_pages, 4, 59, "T")["selectable"])
        self.assertTrue(self.option(usb_pages, 5, 31, "T")["selectable"])
        self.assertFalse(self.option(usb_pages, 2, 7)["selectable"])

        restored = preview.menu_pages(self.conf, 1 << 10, preview.sample_disabled_mask(1 << 10))
        self.assertIn("Standard", self.option(restored, 1, 10)["text"])
        self.assertTrue(self.option(restored, 2, 4)["selectable"])

    def test_live_guide_options_contain_only_llapi_families(self):
        guide = next(entry for entry in self.conf.split(";") if "O[44:39],Guide," in entry)
        choices = guide.split(",")[2:]
        self.assertEqual(len(choices), 57)
        self.assertEqual(choices[0], "Auto")
        self.assertEqual(choices[-1], "Atari Driving")
        self.assertFalse(any(name in choices for name in ("PS4", "PS5", "Xbox One", "Switch")))

    def test_firmware_commands_are_visible_and_obey_gate(self):
        status = 1 << 82
        pages = preview.menu_pages(self.conf, status, preview.sample_disabled_mask(status, True))
        rows = pages[6]["rows"]
        actions = {row["source"].split(",")[0]: row for row in rows if "P6T[" in row["source"]}
        self.assertEqual(set(actions), {"D3P6T[85]", "D0P6T[86]", "D1P6T[87]", "D2P6T[88]"})
        self.assertFalse(actions["D3P6T[85]"]["selectable"])
        self.assertFalse(actions["D0P6T[86]"]["selectable"])
        self.assertTrue(actions["D1P6T[87]"]["selectable"])
        self.assertTrue(actions["D2P6T[88]"]["selectable"])
        self.assertFalse(self.option(pages, 0, 90)["selectable"])
        self.assertFalse(self.option(pages, 0, 98)["selectable"])
        for selection in ((1 << 98), (1 << 90)):
            blocked = status | selection
            pages = preview.menu_pages(self.conf, blocked, preview.sample_disabled_mask(blocked, True))
            for bit in (85, 86, 87):
                self.assertFalse(self.option(pages, 6, bit, "T")["selectable"])
            self.assertTrue(self.option(pages, 6, 88, "T")["selectable"])

    def test_main_prefix_order_and_inverted_conditions(self):
        conf = "Test;;P1,Page;D4P1O[1],Valid,Off,On;P1D4O[2],Wrong,Off,On;h5P1-,Hidden;d4P1-,Inverse;"
        rows = preview.menu_pages(conf, 0, 0x10)[1]["rows"]
        self.assertFalse(any("Wrong" in row["text"] for row in rows))
        self.assertFalse(any("Hidden" in row["text"] for row in rows))
        valid = next(row for row in rows if "Valid" in row["text"])
        inverse = next(row for row in rows if "Inverse" in row["text"])
        self.assertTrue(valid["disabled"])
        self.assertFalse(inverse["disabled"])

    def test_snac_controls_and_motor_actions_match_actual_source_masks(self):
        # Native N64 on P1 and independent USB on P2. The physical protocol
        # and LLAPI guide are different choices; motor availability is per slot.
        status = (1 << 90) | (12 << 91) | (2 << 95) | (1 << 97) | (1 << 73)
        self.assertEqual(preview.sample_disabled_mask(status), 0x2BF)
        pages = preview.menu_pages(self.conf, status, 0x2BF)
        native_options = [row for row in pages[7]["rows"] if row["source"].startswith("D6P7O")]
        self.assertEqual(len(native_options), 3)
        self.assertTrue(all(row["selectable"] and not row["disabled"] for row in native_options))
        self.assertTrue(any("Nintendo 64" in row["text"] for row in native_options))
        self.assertTrue(any("Ports 3-4" in row["text"] for row in native_options))
        for page, bits in ((1, (6, 80, 8, 10, "44:39", 51, "75:74")),
                           (2, (7, 81, 9, 11, "50:45", 52, "77:76"))):
            self.assertTrue(all(self.option(pages, page, bit)["disabled"] for bit in bits))
        actions = {row["source"].split(",")[0]: row for row in pages[5]["rows"]
                   if "P5T[" in row["source"]}
        self.assertFalse(actions["D7P5T[30]"]["selectable"])
        self.assertTrue(actions["D8P5T[31]"]["selectable"])
        self.assertTrue(actions["P5T[32]"]["selectable"])
        self.assertEqual(preview.sample_disabled_mask(0), 0x4F)
        inactive = preview.menu_pages(self.conf, 0, 0x4F)[7]["rows"]
        self.assertTrue(all(row["disabled"] for row in inactive
                            if row["source"].startswith("D6P7O")))

    def test_snac_slots_follow_wiring_capabilities_not_report_presence(self):
        for protocol, adapter, supported in ((0, 0, 3), (1, 0, 3),
                                              (0, 3, 1), (1, 3, 1), (10, 3, 1),
                                              (2, 0, 1), (10, 0, 1),
                                              (11, 1, 3), (11, 0, 0),
                                              (11, 3, 0), (12, 3, 0),
                                              (12, 0, 1), (12, 2, 3), (15, 3, 0)):
            for usb in (0, 2):
                with self.subTest(protocol=protocol, adapter=adapter, usb=usb):
                    # GPA left stored while SNAC is active must not impose its
                    # ACK override or replace the selected native capabilities.
                    status = (1 << 90) | (protocol << 91) | (adapter << 95) | (usb << 72) | (1 << 98)
                    mask = preview.sample_disabled_mask(status)
                    self.assertEqual((mask >> 10) & 3, (~supported & ~usb) & 3)
                    self.assertFalse(mask & (1 << 12))
                    pages = preview.menu_pages(self.conf, status, mask)
                    self.assertFalse(self.option(pages, 0, 98)["selectable"])
                    for port in range(2):
                        available = bool((supported | usb) & (1 << port))
                        self.assertEqual(self.option(pages, port + 1, port + 3)["selectable"], available)
                        self.assertEqual(self.option(pages, 3, port + 12)["selectable"], available)
                        self.assertEqual(self.option(pages, 4, port + 58, "T")["selectable"], available)
                        self.assertEqual(self.option(pages, 5, port + 30, "T")["selectable"], bool(usb & (1 << port)))

    def test_every_visible_page_fits_the_native_osd(self):
        # A new submenu must not push Reset/footer off the main page or cut
        # a protocol/adapter instruction at the 28-column content boundary.
        for status in (0, (1 << 98), (1 << 98) | (1 << 73),
                       (1 << 90) | (1 << 91) | (3 << 95),
                       (1 << 90) | (12 << 91), (1 << 90) | (11 << 91),
                       (1 << 90) | (12 << 91) | (2 << 95) | (1 << 97)):
            pages = preview.menu_pages(self.conf, status, preview.sample_disabled_mask(status))
            self.assertEqual(set(pages), set(range(8)))
            for number, page in pages.items():
                with self.subTest(page=number, status=status):
                    self.assertEqual(len(page["rows"]), 16)
                    for row in page["rows"]:
                        self.assertLessEqual(len(row["text"]), 28, row["source"])


if __name__ == "__main__":
    unittest.main()
