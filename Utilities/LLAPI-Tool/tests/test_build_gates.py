"""Exercise binary publication independently of an installed Quartus toolchain."""
from pathlib import Path
import json
import re
import shutil
import sys
import tarfile
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import build


class ControllerArtBuildGate(unittest.TestCase):
    def copy_art_inputs(self, destination):
        for relative in ("controller_art.json", "requirements-art.txt", "tools/generate_controller_art.py",
                         "reference/controller-art-LICENSE", "rtl/llapi_legacy_josh.sv",
                         *build.ART_GENERATED_FILES):
            target = destination / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy(build.TOOL_ROOT / relative, target)

    @staticmethod
    def git_stub(template):
        def result(directory, *args):
            if args == ("status", "--porcelain"):
                return ""
            if args == ("rev-parse", "HEAD"):
                return build.TEMPLATE_COMMIT if directory == template else "a" * 40
            if args == ("rev-parse", "HEAD^{tree}"):
                return "b" * 40
            if args == ("rev-parse", "--abbrev-ref", "HEAD"):
                return "controller-lab-test"
            raise AssertionError(f"Unexpected git query: {directory} {args}")
        return result

    def test_missing_or_changed_rom_stops_staging_before_project_creation(self):
        # A successful checkout simulation must not hide an absent/truncated
        # file when the separate Quartus job stages its source tree.
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            inputs = root / "inputs"
            self.copy_art_inputs(inputs)
            pixels = inputs / "rtl/controller_art_pixels.mem"
            template = root / "template"
            for content in (None, b"00000\n"):
                with self.subTest(content=content):
                    if content is None:
                        pixels.unlink()
                    else:
                        pixels.write_bytes(content)
                    project = root / "staged"
                    with mock.patch.object(build, "TOOL_ROOT", inputs), \
                         mock.patch.object(build, "git", side_effect=self.git_stub(template)), \
                         mock.patch.object(build.shutil, "copytree") as copying:
                        with self.assertRaisesRegex(ValueError, "artwork.*missing|artwork.*mismatch"):
                            build.stage(template, project, allow_dirty=False)
                        copying.assert_not_called()
                    self.assertFalse(project.exists())

    def test_self_consistent_hash_cannot_allow_wrong_pixel_width_format_or_count(self):
        # A wider token containing the number zero still produces a Quartus
        # truncation warning: a numerical range check alone is insufficient.
        # Recompute the manifest hash after each mutation to exercise the
        # independent binary-width/count check instead of the hash gate.
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.copy_art_inputs(root)
            relative = "rtl/controller_art_pixels.mem"
            path = root / relative
            original = path.read_bytes()
            catalog_path = root / "controller_art.json"
            catalog = json.loads(catalog_path.read_text())
            mutations = {
                "eight-bit zero": b"00000000\n" + original[6:],
                "six-bit zero": b"000000\n" + original[6:],
                "four-bit zero": b"0000\n" + original[6:],
                "old hexadecimal": b"1f\n" + original[6:],
                "nonbinary digit": b"00002\n" + original[6:],
                "missing word": original[:-6],
                "extra word": original + b"00000\n",
                "missing final LF": original[:-1],
                "CRLF word": original[:5] + b"\r\n" + original[6:],
            }
            for reason, content in mutations.items():
                with self.subTest(reason=reason):
                    path.write_bytes(content)
                    catalog["generated_files"][relative]["sha256"] = build.sha256(path)
                    catalog_path.write_text(json.dumps(catalog))
                    with self.assertRaisesRegex(ValueError, "binary ROM word count or width"):
                        build.validate_controller_art(root)

    def test_self_consistent_mif_hash_cannot_hide_missing_or_different_texels(self):
        # Quartus consumes MIF while simulation consumes MEM. A matching file
        # hash alone must not qualify missing addresses or a different picture.
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.copy_art_inputs(root)
            catalog_path = root / "controller_art.json"
            catalog = json.loads(catalog_path.read_text())
            relative = "rtl/controller_art_pixels.mif"
            path = root / relative
            original = path.read_bytes()
            self.assertIn(relative, build.validate_controller_art(root)["generated_files"])
            mutations = {
                "wrong depth": original.replace(b"DEPTH = 860160;", b"DEPTH = 860159;", 1),
                "wrong width": original.replace(b"WIDTH = 5;", b"WIDTH = 6;", 1),
                "different pixels": original.replace(b" : 00000;", b" : 00001;", 1),
                "first address missing": original.replace(b"[00000..", b"[00001..", 1),
                "six-bit value": re.sub(rb" : [01]{5};", b" : 000000;", original, count=1),
                "truncated record": b"\n".join(original.split(b"\n")[:-3]) + b"\nEND;\n",
                "missing terminator": original[:-5],
            }
            for reason, content in mutations.items():
                with self.subTest(reason=reason):
                    self.assertNotEqual(content, original)
                    path.write_bytes(content)
                    catalog["generated_files"][relative]["sha256"] = build.sha256(path)
                    catalog_path.write_text(json.dumps(catalog))
                    with self.assertRaisesRegex(ValueError, "artwork MIF"):
                        build.validate_controller_art(root)

    def test_idle_palette_schema_requires_flag_valid_indices_and_zero_padding(self):
        # Update the recorded metadata hash too, exercising the ABI gate.
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.copy_art_inputs(root)
            catalog_path = root / "controller_art.json"
            original_catalog = json.loads(catalog_path.read_text())
            relative = "rtl/controller_art_metadata.hex"
            path = root / relative
            original_words = [int(x, 16) for x in path.read_text().split()]
            for reason in ("missing flag", "reserved bit", "wrong idle index", "invalid catalogue index"):
                with self.subTest(reason=reason):
                    catalog = json.loads(json.dumps(original_catalog))
                    words = original_words.copy()
                    if reason == "missing flag":
                        words[29] &= ~(1 << 8)
                    elif reason == "reserved bit":
                        words[29] |= 1 << 9
                    elif reason == "wrong idle index":
                        words[25] ^= 1
                    else:
                        catalog["arts"][0]["zone_idle_palette"][0] = 8
                    path.write_text("".join(f"{word:04x}\n" for word in words))
                    catalog["generated_files"][relative]["sha256"] = build.sha256(path)
                    catalog_path.write_text(json.dumps(catalog))
                    with self.assertRaisesRegex(ValueError, "idle palette extension"):
                        build.validate_controller_art(root)

    def test_staged_archive_contains_exact_regeneration_sources_and_roms(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            template = root / "template"
            (template / "sys").mkdir(parents=True)
            (template / "sys/pll_q17.qip").write_text(
                'set_global_assignment -name QIP_FILE rtl/pll.qip\n')
            (template / "LICENSE").write_text("Fixture template license\n")
            (template / "Template.qsf").write_text(
                'set_global_assignment -name LAST_QUARTUS_VERSION "17.0.2 Standard Edition"\n'
                'set_global_assignment -name TIMEQUEST_MULTICORNER_ANALYSIS OFF\n'
                'set_global_assignment -name SEED 1\n')
            project = root / "staged"
            with mock.patch.object(build, "git", side_effect=self.git_stub(template)):
                identity = build.stage(template, project, allow_dirty=False)
            qsf = (project / "LLAPITest.qsf").read_text()
            self.assertEqual(qsf.count("set_global_assignment -name SEED 2\n"), 1)
            self.assertNotIn("set_global_assignment -name SEED 1\n", qsf)
            self.assertIn("TIMEQUEST_MULTICORNER_ANALYSIS ON", qsf)
            self.assertEqual(identity["version"], build.PROJECT_VERSION)
            self.assertEqual(identity["controller_art"], build.validate_controller_art(project))
            self.assertEqual(identity["snac"], build.validate_snac_sources(project))
            artifacts = root / "artifacts"
            artifacts.mkdir()
            build.archive_sources(project, artifacts)
            with tarfile.open(artifacts / "LLAPITest-sources.tar.gz", "r:gz") as bundle:
                hashes = json.load(bundle.extractfile("LLAPITest/source_hashes.json"))
                self.assertIn("rtl/controller_art_pixels.mem", hashes)
                self.assertNotIn("rtl/controller_art_pixels.hex", hashes)
                self.assertNotIn("LLAPITest/rtl/controller_art_pixels.hex", bundle.getnames())
                for relative in ("controller_art.json", "requirements-art.txt", "tools/generate_controller_art.py",
                                 "reference/controller-art-LICENSE", *build.ART_GENERATED_FILES,
                                 "files.qip", *build.SNAC_SOURCE_FILES, "docs/SNAC.md"):
                    with self.subTest(path=relative):
                        self.assertEqual(bundle.extractfile("LLAPITest/" + relative).read(),
                                         (build.TOOL_ROOT / relative).read_bytes())
                        self.assertEqual(hashes[relative], build.sha256(build.TOOL_ROOT / relative))


class SnacBuildGate(unittest.TestCase):
    @staticmethod
    def fixture(root):
        # A simulation glob sees all five modules even when one has been
        # omitted from the QIP used by the independent Quartus job.
        for relative in build.SNAC_SOURCE_FILES:
            path = root / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("module " + path.stem + "; endmodule\n")
        entries = ["set_global_assignment -name SYSTEMVERILOG_FILE " + relative
                   for relative in build.SNAC_SOURCE_FILES]
        (root / "files.qip").write_text("\n".join(entries) + "\n")
        return entries

    def test_simulation_glob_cannot_hide_reader_omitted_from_quartus_manifest(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            entries = self.fixture(root)
            self.assertEqual(set(build.validate_snac_sources(root)["sources"]),
                             set(build.SNAC_SOURCE_FILES))
            (root / "files.qip").write_text("\n".join(entries[:-1]) + "\n")
            self.assertEqual(len(list((root / "rtl").glob("llapi_snac_*.sv"))), 5)
            with self.assertRaisesRegex(ValueError, "must occur once.*snac_map"):
                build.validate_snac_sources(root)

    def test_manifest_cannot_qualify_missing_or_duplicate_reader(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            entries = self.fixture(root)
            path = root / build.SNAC_READER_FILES[0]
            original = path.read_bytes()
            path.unlink()
            with self.assertRaisesRegex(ValueError, "source is missing"):
                build.validate_snac_sources(root)
            path.write_bytes(original)
            (root / "files.qip").write_text("\n".join(entries + entries[:1]) + "\n")
            with self.assertRaisesRegex(ValueError, "must occur once.*classic"):
                build.validate_snac_sources(root)


class BuildArtifactGate(unittest.TestCase):
    def test_existing_artifacts_are_rejected_before_quartus(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            artifacts = root / "artifacts"
            artifacts.mkdir()
            previous = artifacts / "previous.rbf"
            previous.write_bytes(b"previous build")
            with mock.patch.object(build.subprocess, "check_output") as tool:
                with self.assertRaises(ValueError):
                    build.compile_core(root / "project", artifacts, {})
                tool.assert_not_called()
            self.assertEqual(previous.read_bytes(), b"previous build")

    def test_only_nonempty_binary_after_successful_tools_is_retained(self):
        # Report syntax is tested separately by test_timing.py. Here the
        # analyzer's evidence passes, so binary/tool failures cannot hide
        # behind a conveniently failing timing fixture.
        for binary, tool_results, accepted in (
            (b"", [0, 0], False),
            (None, [0, 0], False),
            (b"compiled FPGA data", [0, 1], False),
            (b"compiled FPGA data", [1], False),
            (b"compiled FPGA data", [0, 0], True),
        ):
            with self.subTest(binary=binary, tool_results=tool_results):
                with tempfile.TemporaryDirectory() as temporary:
                    root = Path(temporary)
                    project = root / "project"
                    output = project / "output_files"
                    output.mkdir(parents=True)
                    (output / "LLAPITest.sta.rpt").write_text("mock timing input")
                    if binary is not None:
                        (output / "LLAPITest.rbf").write_bytes(binary)
                    metadata = {"source_commit": "a" * 40, "timing_accepted": False}
                    artifacts = root / "artifacts"
                    with mock.patch.object(build.subprocess, "check_output",
                                           return_value=build.EXPECTED_QUARTUS), \
                         mock.patch.object(build, "logged", side_effect=tool_results), \
                         mock.patch.object(build, "parse_timing",
                                           return_value={"accepted": True, "errors": []}), \
                         mock.patch("builtins.print"):
                        result = build.compile_core(project, artifacts, metadata)
                    retained = list(artifacts.glob("*.rbf"))
                    self.assertEqual(result == 0, accepted)
                    self.assertEqual(bool(retained), accepted)
                    self.assertTrue((artifacts / "source_identity.json").is_file())
                    self.assertTrue((artifacts / "LLAPITest-sources.tar.gz").is_file())
                    if accepted:
                        self.assertEqual(retained[0].read_bytes(), binary)


if __name__ == "__main__":
    unittest.main()
