"""Exercise binary publication independently of an installed Quartus toolchain."""
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import build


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
