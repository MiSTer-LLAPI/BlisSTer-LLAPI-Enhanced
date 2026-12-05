# SPDX-License-Identifier: GPL-3.0-or-later
# Adapted from BlisSTerUpdater dc186e4a736ef28dc7af6c59814260fc1d6555ed.
"""Compile and exercise the real UART, controls and video RTL without hardware."""
from __future__ import annotations

import binascii
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

CORE = Path(__file__).resolve().parents[1]
RTL = CORE / "rtl"


def status(seq=0, state=0, port=0, progress=0, flags=4, error=0,
           token=0x1234, version=1, reserved=0):
    body = bytes([0x42, 0x55, version, 3]) + seq.to_bytes(2, "little")
    body += bytes([state, port, progress, flags, error, reserved])
    body += token.to_bytes(2, "little")
    return body + binascii.crc_hqx(body, 0xFFFF).to_bytes(2, "little")


class RTLTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.iverilog = os.environ.get("IVERILOG") or shutil.which("iverilog")
        cls.vvp = os.environ.get("VVP") or shutil.which("vvp")
        if not cls.iverilog or not cls.vvp:
            raise RuntimeError("Icarus Verilog and vvp are required; RTL tests must not be skipped")

    def simulate(self, name, sources, prepare=None):
        with tempfile.TemporaryDirectory(prefix="blisster-rtl-") as temp:
            cwd = Path(temp)
            if prepare:
                prepare(cwd)
            result = subprocess.run(
                [self.iverilog, "-g2012", "-Wall", "-s", name, "-o", str(cwd / "sim"),
                 str(CORE / "tests" / (name + ".sv"))] + [str(RTL / f) for f in sources],
                cwd=cwd, capture_output=True, text=True, timeout=60)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            result = subprocess.run([self.vvp, "sim"], cwd=cwd, capture_output=True,
                                    text=True, timeout=90)
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertIn("PASS", result.stdout)
            return {p.name: p.read_bytes() for p in cwd.iterdir() if p.name != "sim"}

    def test_wire_protocol_and_timeout(self):
        bad_crc = bytearray(status(state=4, port=1, progress=99))
        bad_crc[-1] ^= 0x80
        vectors = [status(), bytes(bad_crc),
                   status(state=4, port=1, progress=99, token=0x9999),
                   status(flags=6, token=0x4321),
                   status(seq=1, state=3, port=1, flags=15, token=0x4321),
                   status(seq=1, state=4, port=1, flags=15, token=0x4321, version=2),
                   status(seq=1, state=4, port=1, progress=42, flags=15, token=0x4321),
                   status(seq=1, state=6, progress=100, flags=15, token=0x4321, reserved=1),
                   status(seq=1, state=6, progress=101, flags=15, token=0x4321),
                   status(seq=1, state=6, progress=100, flags=0x8F, token=0x4321)]

        def prepare(cwd):
            (cwd / "rx_vectors.mem").write_text("\n".join(f"{b:02x}" for v in vectors for b in v) + "\n")
        files = self.simulate("firmware_link_tb", ["bu_uart.sv", "bu_link.sv"], prepare)
        stream = bytes.fromhex(files["tx_bytes.hex"].decode())
        # Simulation may end partway through a final harmless HELLO/POLL.
        frames = [stream[n:n+16] for n in range(0, len(stream)-15, 16)]
        self.assertGreater(len(frames), 3)
        actions = []
        for frame in frames:
            self.assertEqual(frame[:3], b"BU\x01")
            self.assertEqual(int.from_bytes(frame[14:16], "little"), binascii.crc_hqx(frame[:14], 0xFFFF))
            if frame[3] == 2 and frame[6] != 0:
                actions.append((int.from_bytes(frame[4:6], "little"), frame[6], frame[7],
                                int.from_bytes(frame[12:14], "little")))
        self.assertEqual(actions, [(1, 1, 0, 0x1234), (1, 2, 3, 0x4321)],
                         "Only the two explicit actions may transmit; no automatic retry/flash")



if __name__ == "__main__":
    unittest.main()
