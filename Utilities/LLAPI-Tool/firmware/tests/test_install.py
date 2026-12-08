#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Exercise startup preservation and fail-closed package installation."""
import hashlib
import fcntl
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest import mock

SPEC = importlib.util.spec_from_file_location(
    "updater_install", Path(__file__).resolve().parents[1] / "install/install.py")
INSTALL = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(INSTALL)


class InstallerTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        (self.root / "linux").mkdir()
        self.startup = self.root / "linux/user-startup.sh"
        paths = [
            "LLAPITool/Firmware/host/blisster_updater.py",
            "LLAPITool/Firmware/start.sh", "LLAPITool/Firmware/install.py",
            "LLAPITool/Firmware/package/3.0.034.1.hex",
            "LLAPITool/Firmware/package/blisSTer_flash",
            "Scripts/llapi_tool_firmware_install.sh",
            "_SNAC+LLAPI Enhanced/_Utilities/Controller_Lab_20261208.rbf",
        ]
        self.manifest = {"schema_version": 1, "project": "Controller Lab Firmware",
                         "hardware_validated": False, "firmware_hardware_validated": False,
                         "timing_accepted": True, "default_mode": "check-only",
                         "target_firmware": "3.0.034.1",
                         "supported_core_names": ["Controller Lab", "LLAPI Laboratory", "LLAPI Tool", "BlisSTerUpdater"], "files": {}}
        for name in paths:
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(b"TEST FIXTURE ONLY\n")
            self.manifest["files"][name] = hashlib.sha256(path.read_bytes()).hexdigest()
        for constant in ('FW_SHA256', 'FLASH_SHA256'):
            patcher = mock.patch.object(INSTALL, constant, hashlib.sha256(b"TEST FIXTURE ONLY\n").hexdigest())
            patcher.start()
            self.addCleanup(patcher.stop)
        self.save_manifest()

    def save_manifest(self):
        (self.root / "LLAPITool/Firmware/manifest.json").write_text(json.dumps(self.manifest))

    def install(self, *args):
        return INSTALL.main(["--root", str(self.root), "--no-start", *args])

    def test_existing_startup_preserved_idempotent_and_reversible(self):
        original = b"#!/bin/sh\r\n# User task\r\nsh /media/fat/other.sh &\r\nexit 0\r\n"
        self.startup.write_bytes(original)
        self.assertEqual(self.install(), 0)
        first = self.startup.read_bytes()
        self.assertEqual(INSTALL.remove_block(first.decode()).encode(), original)
        self.assertLess(first.index(INSTALL.BEGIN.encode()), first.index(b"exit 0"))
        self.assertEqual(self.install(), 0)
        self.assertEqual(self.startup.read_bytes(), first)
        backups = list(self.startup.parent.glob("user-startup.sh.blisster-backup-*"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_bytes(), original)
        self.assertEqual(self.install("--disable-autostart"), 0)
        self.assertEqual(self.startup.read_bytes(), original)

    def test_corrupt_file_does_not_change_startup(self):
        original = b"#!/bin/sh\necho custom\n"
        self.startup.write_bytes(original)
        (self.root / "LLAPITool/Firmware/host/blisster_updater.py").write_bytes(b"changed")
        with self.assertRaises(ValueError):
            self.install()
        self.assertEqual(self.startup.read_bytes(), original)
        self.assertEqual(len(list(self.startup.parent.glob("*backup*"))), 0)

    def test_ambiguous_marker_does_not_modify(self):
        original = "#!/bin/sh\n" + INSTALL.BEGIN + "\necho existing\n"
        self.startup.write_text(original)
        with self.assertRaises(ValueError):
            self.install()
        self.assertEqual(self.startup.read_text(), original)

    def test_symlink_startup_is_refused(self):
        target = self.root / "custom.sh"
        target.write_text("echo preserved\n")
        self.startup.symlink_to(target)
        with self.assertRaises(ValueError):
            self.install()
        self.assertEqual(target.read_text(), "echo preserved\n")

    def test_manifest_escape_and_timing_failure_are_refused(self):
        self.manifest["files"]["../escape"] = "0" * 64
        self.save_manifest()
        with self.assertRaises(ValueError):
            self.install()
        self.assertFalse(self.startup.exists())
        del self.manifest["files"]["../escape"]
        self.manifest["timing_accepted"] = False
        self.save_manifest()
        with self.assertRaises(ValueError):
            self.install()
        self.assertFalse(self.startup.exists())

    def test_staging_start_is_rejected_before_writing(self):
        with self.assertRaises(ValueError):
            INSTALL.main(["--root", str(self.root)])
        self.assertFalse(self.startup.exists())

    def test_existing_updater_block_becomes_one_shared_service_with_backup(self):
        original = ("#!/bin/sh\n# keep this user command\necho boot\n" + INSTALL.BEGIN
                    + "\nsh /media/fat/BlisSTerUpdater/start.sh >/dev/null 2>&1 &\n"
                    + INSTALL.END + "\nexit 0\n")
        self.startup.write_text(original)
        self.assertEqual(self.install(), 0)
        changed = self.startup.read_text()
        self.assertEqual(changed.count(INSTALL.BEGIN), 1)
        self.assertEqual(changed.count(INSTALL.END), 1)
        self.assertIn("LLAPITool/Firmware/start.sh", changed)
        self.assertNotIn("/media/fat/BlisSTerUpdater/start.sh", changed)
        self.assertEqual(INSTALL.remove_block(changed), INSTALL.remove_block(original))
        backups = list(self.startup.parent.glob("user-startup.sh.blisster-backup-*"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_text(), original)

    def test_global_process_lock_is_shared_without_overwriting_owner(self):
        lock = self.root / "blisster-updater.lock"
        lock.write_text("existing helper PID\n")
        with lock.open("r+") as held:
            fcntl.flock(held, fcntl.LOCK_EX | fcntl.LOCK_NB)
            self.assertTrue(INSTALL.service_is_running(lock))
            self.assertEqual(lock.read_text(), "existing helper PID\n")
        self.assertFalse(INSTALL.service_is_running(lock))
        self.assertEqual(lock.read_text(), "existing helper PID\n")

    def test_running_helper_is_never_replaced_or_signalled(self):
        with mock.patch.object(INSTALL, 'service_is_running', return_value=True), \
             mock.patch.object(INSTALL.subprocess, 'Popen') as launch, \
             mock.patch.object(INSTALL.os, 'kill', side_effect=AssertionError('must not signal')):
            self.assertFalse(INSTALL.start_shared_service(self.root))
            launch.assert_not_called()
        with mock.patch.object(INSTALL, 'service_is_running', return_value=False), \
             mock.patch.object(INSTALL.subprocess, 'Popen') as launch:
            self.assertTrue(INSTALL.start_shared_service(self.root))
            self.assertEqual(launch.call_args.args[0], ['sh', str(self.root / INSTALL.BASE / 'start.sh')])
            self.assertNotIn('--enable-flash', launch.call_args.args[0])


if __name__ == "__main__":
    unittest.main()
