# Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
"""Check real CONF_STR visibility against Main's D/H-before-P syntax."""
import importlib.util
import itertools
from collections import Counter
from pathlib import Path
import re
import unittest

CORE = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("osd_preview", CORE / "tools/render_osd_previews.py")
preview = importlib.util.module_from_spec(spec)
spec.loader.exec_module(preview)

PORT_BITS = ((3, "44:39", 6, 80, 8, 10, 51, "75:74"),
             (4, "50:45", 7, 81, 9, 11, 52, "77:76"))
LLAPI_BITS = ((6, 80, 8, 10, "44:39", 51, "75:74"),
              (7, 81, 9, 11, "50:45", 52, "77:76"))


class OsdMenuTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.conf = preview.configuration((CORE / "LLAPITest.sv").read_text())

    def pages(self, status=0, edit_port=0, firmware_wait_reset=False):
        status = (status & ~(1 << 99)) | (edit_port << 99)
        return preview.menu_pages(self.conf, status,
                                  preview.sample_disabled_mask(status, firmware_wait_reset))

    def option(self, pages, page, bits, command="O"):
        token = f"P{page}{command}[{bits}]," if page else f"{command}[{bits}],"
        return next(row for row in pages[page]["rows"] if token in row["source"])

    def has_option(self, pages, page, bits, command="O"):
        token = f"P{page}{command}[{bits}]," if page else f"{command}[{bits}],"
        return any(token in row["source"] for row in pages[page]["rows"])

    def test_root_exposes_inputs_and_retains_all_eight_detailed_pages(self):
        pages = self.pages()
        root = [row for row in pages[0]["rows"] if row["source"] not in ("padding", "Main footer")]
        self.assertEqual(root[0]["text"].strip(), "Connections: USER / USB")
        self.assertFalse(root[0]["selectable"])
        self.assertEqual([row["source"] for row in root[1:5]],
                         ["DEO[90],User port mode,LLAPI,SNAC",
                          "H9P7,LLAPI setup",
                          "H9HAO[72],P1 input,LLAPI,USB (MiSTer)",
                          "H9HBO[73],P2 input,LLAPI,USB (MiSTer)"])
        self.assertTrue(all(row["selectable"] for row in root[1:5]))
        links = [row for row in root if re.fullmatch(r"(?:[Hh]9)?P\d,.*", row["source"])]
        self.assertEqual([row["source"] for row in links],
                         ["H9P7,LLAPI setup", "P1,Controller settings", "P3,Autofire tests",
                          "P4,Analog calibration", "P5,Rumble tests", "P8,Performance tests", "P2,General options",
                          "P6,BlisSTer firmware"])
        self.assertTrue(all(row["selectable"] for row in links))
        for bits, command in ((1, "O"), (55, "O"), ("54:53", "O"), (2, "T"), (0, "R")):
            self.assertTrue(self.option(pages, 2, bits, command)["selectable"])
        self.assertTrue(self.option(pages, 0, 90)["selectable"])
        self.assertTrue(self.option(pages, 7, 98)["selectable"])
        self.assertFalse(self.has_option(pages, 7, 90))
        for port in range(2):
            self.assertFalse(self.has_option(self.pages(edit_port=port), 1, 72 + port))
        # Every existing functional bit still has a home. Only the source
        # labels have aliases: one alias per mode, plus the unavailable state.
        # Their visible uniqueness is checked over all visibility/source states.
        bindings = re.findall(r"([OTR])\[(\d+(?::\d+)?)\],", self.conf)
        duplicates = {binding: count for binding, count in Counter(bindings).items() if count > 1}
        self.assertEqual(duplicates, {("O", "72"): 3, ("O", "73"): 3})
        used = set()
        for _, bits in bindings:
            ends = [int(value) for value in bits.split(":")]
            used.update(range(ends[-1], ends[0] + 1))
        self.assertEqual(used, set(range(115)) - {5})

    def test_analog_performance_page_and_guard(self):
        for port in range(2):
            pages=self.pages(1 << 110,port)
            self.assertTrue(self.option(pages,8,110)["text"].endswith("Analog"))
            self.assertTrue(self.option(pages,8,113+port,"T")["selectable"])
        gpa=self.pages(1 << 98)
        self.assertFalse(self.option(gpa,8,114,"T")["selectable"])
        self.assertTrue(self.option(self.pages((1 << 98)|(1 << 73)),8,114,"T")["selectable"])

    def test_usb_visual_profiles_are_manual_and_independent(self):
        for port,bits in enumerate(("106:104","109:107")):
            for style,name in enumerate(("Generic","PS4","PS5","Xbox","Switch","Generic","Generic","Generic")):
                status=(1 << (72+port)) | (style << (104+3*port))
                pages=self.pages(status,port)
                self.assertTrue(self.option(pages,1,bits)["selectable"])
                self.assertTrue(self.option(pages,1,bits)["text"].endswith(name))
                self.assertFalse(self.has_option(self.pages(1 << 90,port),1,bits))
                self.assertFalse(self.has_option(self.pages(status,1-port),1,bits))

    def test_smart_map_actions_follow_selected_port(self):
        for port in range(2):
            for usb in (0,1):
                pages=self.pages(usb << (72+port),port)
                self.assertEqual(self.option(pages,1,102+port,"T")["selectable"],not usb)
                self.assertFalse(self.has_option(pages,1,103-port,"T"))

    def test_display_modes(self):
        for mode, name in enumerate(("Diagnostic","Classic","Performance","Diagnostic")):
            for source in (0, 1 << 72, 1 << 90, (1 << 90) | (1 << 73)):
                row = self.option(self.pages(source | (mode << 100)), 0, "101:100")
                self.assertTrue(row["selectable"])
                self.assertTrue(row["text"].endswith(name))

    def test_editor_shows_only_selected_port_and_keeps_saved_values_independent(self):
        status = ((1 << 3) | (1 << 6) | (1 << 81) | (1 << 11)
                  | (2 << 39) | (3 << 45) | (1 << 74) | (2 << 76))
        p1, p2 = self.pages(status, 0), self.pages(status, 1)
        for port, pages in enumerate((p1, p2)):
            with self.subTest(port=port):
                rows = pages[1]["rows"]
                visible = {match[1] for row in rows
                           if (match := re.search(r"P1O\[([^]]+)\]", row["source"]))}
                self.assertEqual(visible, {"99", *map(str, PORT_BITS[port])})
                self.assertIn(f"Port {port + 1}", self.option(pages, 1, 99)["text"])
                self.assertTrue(self.option(pages, 0, 72 + port)["selectable"])
        for pages, bits, value in ((p1, 3, "Off"), (p2, 4, "On"),
                                  (p1, 6, "Legacy + Josh"), (p2, 7, "Enhanced"),
                                  (p1, "44:39", "NES"), (p2, "50:45", "SNES"),
                                  (p1, "75:74", "3.x"), (p2, "77:76", "4.x")):
            self.assertTrue(self.option(pages, 1, bits)["text"].endswith(value))
        self.assertEqual(preview.sample_disabled_mask(status) ^
                         preview.sample_disabled_mask(status | (1 << 99)), 0x8000)
        for page in (0, 2, 3, 4, 5, 6, 7, 8):
            self.assertEqual(p1[page], p2[page], f"Editor selection changed P{page}")

    def test_button_map_uses_the_existing_saved_values(self):
        for port, bits in enumerate(("75:74","77:76")):
            for value, label in enumerate(("Auto","3.x","4.x","Raw")):
                pages = self.pages(value << (74 + 2*port), port)
                self.assertTrue(self.option(pages, 1, bits)["text"].endswith(label))

    def test_generic_usb_disables_only_its_llapi_controls(self):
        for usb_port in range(2):
            status = 1 << (72 + usb_port)
            for port in range(2):
                with self.subTest(usb_port=usb_port, edit_port=port):
                    pages = self.pages(status, port)
                    options = [self.option(pages, 1, bit) for bit in LLAPI_BITS[port]]
                    self.assertTrue(all(row["disabled"] == (port == usb_port) for row in options))
                    self.assertTrue(all(row["selectable"] == (port != usb_port) for row in options))
                    self.assertTrue(self.option(pages, 0, 72 + port)["selectable"])
                    notes = [row["text"] for row in pages[1]["rows"] if "P1-," in row["source"]]
                    self.assertEqual(any("USB manual / OSD pauses" in line for line in notes), port == usb_port)
                    self.assertEqual(any("Diagram resets Auto" in line for line in notes), port != usb_port)

    def test_gpa_disables_p2_tests_but_preserves_the_usb_source_choice(self):
        # A stored Standard ACK choice disappears under GPA but is restored
        # when returning to BlisSTer. Changing the editor never changes ACK.
        status = (1 << 98) | (1 << 10)
        self.assertEqual(preview.sample_disabled_mask(status), 0x196F)
        p1, p2 = self.pages(status, 0), self.pages(status, 1)
        self.assertTrue(self.option(p1, 7, 98)["selectable"])
        self.assertFalse(self.has_option(p1, 1, 10))
        ack = next(row for row in p1[1]["rows"] if "GPA ACK: Extended" in row["text"])
        self.assertFalse(ack["selectable"])
        self.assertFalse(any("GPA ACK" in row["text"] for row in p2[1]["rows"]))
        self.assertTrue(self.option(p1, 1, 3)["selectable"])
        self.assertFalse(self.option(p2, 1, 4)["selectable"])
        self.assertTrue(self.option(p2, 0, 73)["selectable"])
        self.assertTrue(any("Native port unavailable" in row["text"] for row in p2[1]["rows"]))
        for page, bits in ((1, LLAPI_BITS[1]), (3, (13, "29:25", "19:17")),
                           (4, (57, "65:63", 68, 69, 71))):
            for bit in bits:
                self.assertFalse(self.option(p2, page, bit)["selectable"])
        self.assertFalse(self.option(p2, 4, 59, "T")["selectable"])
        self.assertFalse(self.option(p2, 5, 31, "T")["selectable"])
        self.assertTrue(self.option(p2, 5, 32, "T")["selectable"])

        usb_pages = self.pages(status | (1 << 73), 1)
        self.assertTrue(self.option(usb_pages, 1, 4)["selectable"])
        self.assertTrue(self.option(usb_pages, 3, 13)["selectable"])
        self.assertTrue(self.option(usb_pages, 4, 59, "T")["selectable"])
        self.assertTrue(self.option(usb_pages, 5, 31, "T")["selectable"])
        self.assertFalse(self.option(usb_pages, 1, 7)["selectable"])
        self.assertFalse(any("Native port unavailable" in row["text"] for row in usb_pages[1]["rows"]))
        self.assertIn("Standard", self.option(self.pages(1 << 10), 1, 10)["text"])
        self.assertTrue(self.option(self.pages(1 << 10, 1), 1, 4)["selectable"])

    def test_live_diagram_options_contain_only_llapi_families(self):
        choices = []
        for bits in ("44:39", "50:45"):
            guide = next(entry for entry in self.conf.split(";") if f"O[{bits}],Diagram," in entry)
            choices.append(guide.split(",")[2:])
        self.assertEqual(choices[0], choices[1])
        self.assertEqual(len(choices[0]), 57)
        self.assertEqual(choices[0][0], "Auto")
        self.assertEqual(choices[0][-1], "Atari Driving")
        self.assertFalse(any(name in choices[0] for name in ("PS4", "PS5", "Xbox One", "Switch")))

    def test_firmware_commands_remain_visible_and_obey_all_gates(self):
        for edit_port in range(2):
            status = 1 << 82
            pages = self.pages(status, edit_port, True)
            actions = {row["source"].split(",")[0]: row for row in pages[6]["rows"] if "P6T[" in row["source"]}
            self.assertEqual(set(actions), {"D3P6T[85]", "D0P6T[86]", "D1P6T[87]", "D2P6T[88]"})
            self.assertFalse(actions["D3P6T[85]"]["selectable"])
            self.assertFalse(actions["D0P6T[86]"]["selectable"])
            self.assertTrue(actions["D1P6T[87]"]["selectable"])
            self.assertTrue(actions["D2P6T[88]"]["selectable"])
            self.assertFalse(self.option(pages, 0, 90)["selectable"])
            self.assertFalse(self.option(pages, 7, 98)["selectable"])
            for selection in ((1 << 98), (1 << 90)):
                blocked = self.pages(status | selection, edit_port, True)
                for bit in (85, 86, 87):
                    self.assertFalse(self.option(blocked, 6, bit, "T")["selectable"])
                self.assertTrue(self.option(blocked, 6, 88, "T")["selectable"])
                self.assertIn("P6,BlisSTer firmware", [row["source"] for row in blocked[0]["rows"]])

    def test_main_prefix_order_and_inverted_conditions(self):
        conf = ("Test;;P1,Page;D4P1O[1],Valid,Off,On;P1D4O[2],Wrong,Off,On;"
                "h5P1-,Hidden;d4P1-,Inverse;HFD4P1O[3],First,Off,On;hFD4P1O[4],Second,Off,On;")
        first = preview.menu_pages(conf, 0, 0x10)[1]["rows"]
        second = preview.menu_pages(conf, 1 << 99, 0x8010)[1]["rows"]
        for rows, present, absent in ((first, "First", "Second"), (second, "Second", "First")):
            self.assertFalse(any("Wrong" in row["text"] or "Hidden" in row["text"] for row in rows))
            self.assertTrue(next(row for row in rows if present in row["text"])["disabled"])
            self.assertFalse(any(absent in row["text"] for row in rows))
            self.assertTrue(next(row for row in rows if "Valid" in row["text"])["disabled"])
            self.assertFalse(next(row for row in rows if "Inverse" in row["text"])["disabled"])

    def test_connections_switches_transport_fields_without_hiding_usb_sources(self):
        llapi = self.pages()
        self.assertEqual(preview.sample_disabled_mask(0), 0x4F)
        self.assertTrue(self.has_option(llapi, 7, 98))
        for bits in ("94:91", "96:95", 97):
            self.assertFalse(self.has_option(llapi, 7, bits))
        # Native N64 on P1 and independent USB on P2. The physical protocol
        # and LLAPI guide are distinct settings, even when sharing one editor.
        status = (1 << 90) | (12 << 91) | (2 << 95) | (1 << 97) | (1 << 73)
        self.assertEqual(preview.sample_disabled_mask(status), 0x22FF)
        for port in range(2):
            pages = self.pages(status, port)
            self.assertFalse(self.has_option(pages, 7, 98))
            for bits in ("94:91", "96:95", 97):
                self.assertTrue(self.option(pages, 7, bits)["selectable"])
            self.assertTrue(self.option(pages, 7, "94:91")["text"].endswith("Nintendo 64"))
            self.assertTrue(self.option(pages, 7, 97)["text"].endswith("Ports 3-4"))
            self.assertTrue(all(self.option(pages, 1, bit)["disabled"] for bit in LLAPI_BITS[port]))
            self.assertTrue(self.option(pages, 0, 72 + port)["selectable"])
            self.assertFalse(self.option(pages, 5, 30, "T")["selectable"])
            self.assertTrue(self.option(pages, 5, 31, "T")["selectable"])
            self.assertTrue(self.option(pages, 5, 32, "T")["selectable"])

    def test_snac_slots_follow_wiring_capabilities_not_report_presence(self):
        for protocol, adapter, supported in ((0, 0, 3), (1, 0, 3),
                                              (0, 3, 1), (1, 3, 1), (10, 3, 1),
                                              (2, 0, 1), (10, 0, 1),
                                              (11, 1, 3), (11, 0, 0),
                                              (11, 3, 0), (12, 3, 0),
                                              (12, 0, 1), (12, 2, 3), (15, 3, 0)):
            for usb, port in itertools.product(range(4), range(2)):
                with self.subTest(protocol=protocol, adapter=adapter, usb=usb, edit_port=port):
                    # A stored GPA choice does not impose its ACK or capacity
                    # while the native connector is operating in SNAC mode.
                    status = (1 << 90) | (protocol << 91) | (adapter << 95) | (usb << 72) | (1 << 98)
                    mask = preview.sample_disabled_mask(status)
                    self.assertEqual((mask >> 10) & 3, (~supported & ~usb) & 3)
                    self.assertFalse(mask & (1 << 12))
                    pages = self.pages(status, port)
                    self.assertFalse(self.has_option(pages, 7, 98))
                    available = bool((supported | usb) & (1 << port))
                    self.assertEqual(self.option(pages, 1, port + 3)["selectable"], available)
                    self.assertTrue(self.option(pages, 0, port + 72)["selectable"])
                    self.assertEqual(self.option(pages, 3, port + 12)["selectable"], available)
                    self.assertEqual(self.option(pages, 4, port + 58, "T")["selectable"], available)
                    self.assertEqual(self.option(pages, 5, port + 30, "T")["selectable"], bool(usb & (1 << port)))
                    expected_note = ("USB manual / OSD pauses" if usb & (1 << port) else
                                     "SNAC picture uses protocol" if available else "Native port unavailable")
                    self.assertTrue(any(expected_note in row["text"] for row in pages[1]["rows"]))

    def test_every_visibility_state_fits_without_scrolling_or_label_clipping(self):
        # Cover every settled mask generated by both transports, every SNAC
        # protocol/adapter (including reserved protocol values), both USB
        # choices, both editor selections and the firmware hold state: 8192
        # combinations. Keep the USB selections when grouping equal masks,
        # since SNAC can disable LLAPI controls identically to a USB source.
        # Value width is checked for EVERY choice, not only defaults.
        variants = {}
        for native, gpa, usb, protocol, adapter, port, firmware in itertools.product(
                range(2), range(2), range(4), range(16), range(4), range(2), range(2)):
            status = ((native << 90) | (gpa << 98) | (usb << 72) | (protocol << 91)
                      | (adapter << 95) | (port << 99) | (firmware << 82))
            mask = preview.sample_disabled_mask(status, bool(firmware))
            variants.setdefault((mask, usb), status)
        for (mask, usb), status in variants.items():
            pages = preview.menu_pages(self.conf, status, mask)
            self.assertEqual(set(pages), set(range(9)))
            preview.validate_layout(pages)
            # Source choices are always accessible from the root, including
            # one-port GPA/SNAC and unsupported native adapter combinations.
            # Exactly one alias is visible and its native value names the
            # actual shared-bus mode; a USB selection survives a mode change.
            native = "SNAC" if (status >> 90) & 1 else "LLAPI"
            self.assertEqual(pages[7]["title"], native + " setup")
            protocol, adapter = (status >> 91) & 15, (status >> 95) & 3
            self.assertEqual(self.has_option(pages, 7, 97),
                             native == "SNAC" and protocol == 12 and adapter == 2)
            self.assertEqual(any("Single port" in r["text"] for r in pages[7]["rows"]),
                             native == "SNAC" and protocol <= 1)
            self.assertEqual(sum("P7," in row["source"] for row in pages[0]["rows"]), 1)
            unavailable = (mask >> 10) & 3
            for port in range(2):
                token = f"O[{72 + port}],"
                sources = [(number, row) for number, page in pages.items()
                           for row in page["rows"] if token in row["source"]]
                with self.subTest(source_port=port, mask=hex(mask), usb=usb):
                    self.assertEqual(len(sources), 1)
                    number, row = sources[0]
                    self.assertEqual(number, 0)
                    self.assertTrue(row["selectable"])
                    base = "Unavailable" if unavailable & (1 << port) else native
                    self.assertEqual(row["source"].split(",")[2:], [base, "USB (MiSTer)"])
                    expected = "USB (MiSTer)" if usb & (1 << port) else base
                    self.assertTrue(row["text"].endswith(expected))
            warnings = [row for row in pages[0]["rows"]
                        if "can use USB" in row["text"] or "Check system" in row["text"]]
            self.assertEqual(len(warnings), int(bool(unavailable)))
            if unavailable:
                self.assertFalse(warnings[0]["selectable"])
                self.assertIn({1: "P1", 2: "P2", 3: "Check system"}[unavailable], warnings[0]["text"])
            for number, page in pages.items():
                with self.subTest(page=number, mask=hex(mask)):
                    self.assertEqual(len(page["rows"]), 16)
                    for row in page["rows"]:
                        self.assertLessEqual(len(row["text"]), 28, row["source"])
                        self.assertFalse(row.get("label_truncated"), row["source"])
        for entry in self.conf.split(";"):
            match = re.search(r"O\[\d+(?::\d+)?\],([^,]+),(.*)", entry)
            if match:
                label, values = match.groups()
                for value in values.split(","):
                    with self.subTest(entry=entry, value=value):
                        self.assertLessEqual(len(label) + len(value) + 2, 28)


if __name__ == "__main__":
    unittest.main()
