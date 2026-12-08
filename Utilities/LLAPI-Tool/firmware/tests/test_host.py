# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright 2026 UltimateMiSTer.com (RickDangerous)
"""Host protocol/state/integration tests. Never execute a hardware programmer."""

import concurrent.futures
import hashlib
import importlib.util
import os
from pathlib import Path
import pty
import select
import struct
import sys
import tempfile
import termios
import threading
import time
import unittest
from unittest import mock


HOST = Path(__file__).resolve().parents[1] / "host" / "blisster_updater.py"
spec = importlib.util.spec_from_file_location("blisster_updater", HOST)
h = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = h
spec.loader.exec_module(h)


class Clock:
    def __init__(self):
        self.value = 10.0

    def __call__(self):
        return self.value


class FakePackage:
    def __init__(self):
        self.closed = False

    def close(self):
        self.closed = True


class ControlledExecutor:
    def __init__(self):
        self.pending = []
        self.fail_submit = False

    def submit(self, function, *args):
        if self.fail_submit:
            raise RuntimeError("executor unavailable")
        future = concurrent.futures.Future()
        self.pending.append((future, function, args))
        return future

    def begin_next(self):
        while self.pending:
            task = self.pending.pop(0)
            if task[0].set_running_or_notify_cancel():
                return task
        raise AssertionError("no runnable job")

    @staticmethod
    def finish(task):
        future, function, args = task
        try:
            future.set_result(function(*args))
        except Exception as exc:
            future.set_exception(exc)

    def run_next(self):
        self.finish(self.begin_next())


class Harness:
    def __init__(self, enabled=True):
        self.clock = Clock()
        self.executor = ControlledExecutor()
        self.devices = []
        self.packages = []
        self.flashes = []
        self.package_error = None
        self.flash_error = None
        self.engine = h.Engine(self.check, lambda: self.devices, self.flash, enabled,
                               self.clock, self.executor)
        self.seq = 0
        self.hello()

    def check(self):
        if self.package_error:
            raise self.package_error
        package = FakePackage()
        self.packages.append(package)
        return package

    def flash(self, package, device, progress):
        self.flashes.append((package, device))
        progress(50)
        if self.flash_error:
            raise self.flash_error
        return True

    def hello(self):
        response = self.engine.handle(h.Frame(h.Kind.HELLO))
        if response is not None:
            self.token = response.token
            self.seq = 0
        return response

    def send(self, command, port=0, seq=None, token=None):
        if seq is None:
            if command != h.Command.POLL:
                self.seq = (self.seq + 1) & 0xFFFF
            seq = self.seq
        request = h.Frame(h.Kind.COMMAND, seq, command, port,
                          token=self.token if token is None else token)
        return self.engine.handle(request)

    def finish(self):
        self.executor.run_next()
        self.engine.tick()

    def prepare(self, port=1):
        self.send(h.Command.PREPARE, port)
        self.finish()
        assert self.engine.state == h.State.WAIT_RESET

    def boot(self, count=1):
        self.devices = [h.Bootloader("usb-" + str(i)) for i in range(count)]


class ProtocolTests(unittest.TestCase):
    def test_crc_known_vector_and_roundtrip(self):
        self.assertEqual(h.crc16(b"123456789"), 0x29B1)
        frame = h.Frame(h.Kind.COMMAND, 42, h.Command.PREPARE, 3, token=0x9ABC)
        self.assertEqual(h.Frame.decode(frame.encode()), frame)
        self.assertEqual(len(frame.encode()), 16)

    def test_corruption_and_illegal_fields_are_discarded(self):
        source = h.Frame(h.Kind.COMMAND, 1, h.Command.CHECK, token=22).encode()
        for offset in range(16):
            corrupt = bytearray(source)
            corrupt[offset] ^= 0x80
            with self.assertRaises(ValueError):
                h.Frame.decode(corrupt)
        for offset, value in ((2, 2), (3, 5), (8, 1), (9, 1), (10, 1), (11, 1)):
            illegal = bytearray(source)
            illegal[offset] = value
            illegal[14:] = struct.pack("<H", h.crc16(illegal[:14]))
            with self.assertRaises(ValueError):
                h.Frame.decode(illegal)
        with self.assertRaises(ValueError):
            h.Frame.decode(h.Frame(h.Kind.HELLO, token=2).encode())

    def test_partial_frames_noise_crc_and_gap_recover(self):
        decoder = h.FrameDecoder()
        hello = h.Frame(h.Kind.HELLO).encode()
        self.assertEqual(decoder.feed(b"junkB" + hello[:5], 0), [])
        self.assertEqual(decoder.feed(hello[5:], 0.05), [h.Frame(h.Kind.HELLO)])
        corrupt = bytearray(hello)
        corrupt[7] = 100
        self.assertEqual(decoder.feed(bytes(corrupt) + hello, 0.06), [h.Frame(h.Kind.HELLO)])
        self.assertEqual(decoder.feed(hello[:8], 0.07), [])
        self.assertEqual(decoder.feed(hello[8:], 0.20), [])
        self.assertEqual(decoder.feed(hello, 0.21), [h.Frame(h.Kind.HELLO)])
        self.assertLessEqual(len(decoder.buffer), 15)


class StateTests(unittest.TestCase):
    def test_default_gate_permits_check_but_never_prepare_flash(self):
        x = Harness(enabled=False)
        self.assertEqual(x.engine.state, h.State.DISABLED)
        x.send(h.Command.CHECK)
        x.finish()
        self.assertEqual(x.engine.state, h.State.READY)
        self.assertTrue(x.engine.status().flags & h.Flag.VERIFIED)
        self.assertFalse(x.engine.status().flags & h.Flag.ENABLED)
        response = x.send(h.Command.PREPARE, 1)
        self.assertEqual(response.error, h.Error.FLASH_DISABLED)
        self.assertEqual(response.seq, 2)
        x.boot()
        x.send(h.Command.CONFIRM, 1)
        self.assertEqual(x.flashes, [])

    def test_hello_changes_session_and_disarms_preparation(self):
        x = Harness()
        old_token = x.token
        x.prepare()
        x.hello()
        self.assertNotEqual(x.token, old_token)
        self.assertNotEqual(x.token, 0)
        self.assertEqual(x.engine.seq, 0)
        self.assertEqual(x.engine.state, h.State.IDLE)
        self.assertTrue(x.packages[0].closed)
        response = x.send(h.Command.CONFIRM, 1, token=old_token)
        self.assertEqual(response.error, h.Error.BAD_SESSION)
        self.assertEqual(response.seq, 0)
        self.assertFalse(x.flashes)

    def test_no_bootloader_multiple_or_wrong_port_never_flash(self):
        x = Harness()
        x.prepare()
        response = x.send(h.Command.CONFIRM, 2)
        self.assertEqual(response.error, h.Error.BAD_STATE)
        response = x.send(h.Command.CONFIRM, 1)
        self.assertEqual(response.error, h.Error.NO_BOOTLOADER)
        x.boot(2)
        response = x.send(h.Command.CONFIRM, 1)
        self.assertEqual(response.error, h.Error.MULTIPLE_BOOTLOADERS)
        self.assertEqual(response.seq, x.seq)
        self.assertFalse(x.flashes)
        self.assertEqual(x.engine.state, h.State.WAIT_RESET)

    def test_two_ports_require_release_and_two_fresh_confirmations(self):
        x = Harness()
        x.prepare(3)
        self.assertEqual(x.engine.port, 1)
        x.boot()
        first_confirm = x.send(h.Command.CONFIRM, 1)
        self.assertEqual(first_confirm.code, h.State.FLASHING)
        x.send(h.Command.CONFIRM, 1, seq=x.seq)
        self.assertEqual(len(x.executor.pending), 1)
        x.finish()
        self.assertEqual(x.engine.state, h.State.RELEASE_RESET)
        self.assertEqual(len(x.flashes), 1)
        x.send(h.Command.CONFIRM, 1)
        self.assertEqual(x.engine.state, h.State.RELEASE_RESET)
        self.assertEqual(x.engine.error, h.Error.BAD_STATE)
        x.boot(0)
        release_seq = x.send(h.Command.CONFIRM, 1).seq
        self.assertEqual((x.engine.state, x.engine.port), (h.State.WAIT_RESET, 2))
        x.boot()
        x.send(h.Command.CONFIRM, 2, seq=release_seq)
        self.assertEqual(len(x.flashes), 1)
        self.assertFalse(x.executor.pending)
        x.send(h.Command.CONFIRM, 2)
        x.finish()
        self.assertEqual(x.engine.state, h.State.RELEASE_RESET)
        x.boot(0)
        done = x.send(h.Command.CONFIRM, 2)
        self.assertEqual(done.code, h.State.DONE)
        self.assertEqual(len(x.flashes), 2)
        self.assertEqual(done.flags & (h.Flag.P1_DONE | h.Flag.P2_DONE), h.Flag.P1_DONE | h.Flag.P2_DONE)
        x.send(h.Command.CONFIRM, 2, seq=done.seq)
        x.send(h.Command.PREPARE, 3, seq=1)
        self.assertEqual(len(x.flashes), 2)
        self.assertFalse(x.executor.pending)

    def test_single_p2_marks_only_p2_and_completion_survives_hello(self):
        x = Harness()
        x.prepare(2)
        x.boot()
        x.send(h.Command.CONFIRM, 2)
        x.finish()
        x.boot(0)
        x.send(h.Command.CONFIRM, 2)
        x.hello()
        self.assertEqual(x.engine.state, h.State.DONE)
        self.assertEqual(x.engine.completed, h.Flag.P2_DONE)
        self.assertEqual(len(x.flashes), 1)

    def test_old_duplicate_invalid_and_wrap_sequences(self):
        x = Harness()
        x.engine.seq = 65534
        x.seq = 65534
        x.send(h.Command.PREPARE, 1)
        x.finish()
        x.boot()
        response = x.send(h.Command.CONFIRM, 1)
        self.assertEqual(response.seq, 0)
        self.assertEqual(response.code, h.State.FLASHING)
        x.send(h.Command.CONFIRM, 1, seq=65535)
        self.assertEqual(len(x.executor.pending), 1)
        x.finish()
        x.send(99, seq=1)
        self.assertEqual(x.engine.seq, 1)
        self.assertEqual(x.engine.error, h.Error.BAD_REQUEST)
        x.send(h.Command.CONFIRM, 1, seq=1)
        self.assertEqual(len(x.flashes), 1)

    def test_poll_does_not_advance_action_sequence(self):
        x = Harness()
        response = x.send(h.Command.POLL, seq=123)
        self.assertEqual(response.seq, 0)
        x.send(h.Command.CHECK, seq=1)
        x.finish()
        response = x.send(h.Command.POLL, seq=65535)
        self.assertEqual(response.seq, 1)

    def test_failed_programmer_stops_both_port_operation(self):
        x = Harness()
        x.prepare(3)
        x.boot()
        x.flash_error = h.UpdaterError(h.Error.FLASH_FAILED, "injected failure")
        x.send(h.Command.CONFIRM, 1)
        x.finish()
        self.assertEqual(x.engine.state, h.State.ERROR)
        self.assertEqual(x.engine.error, h.Error.FLASH_FAILED)
        self.assertEqual(x.engine.completed, 0)
        x.send(h.Command.CONFIRM, 2)
        self.assertEqual(len(x.flashes), 1)

    def test_package_failure_and_executor_failure_do_not_arm(self):
        x = Harness()
        x.package_error = h.UpdaterError(h.Error.PACKAGE, "bad hash")
        x.send(h.Command.PREPARE, 1)
        x.finish()
        self.assertEqual((x.engine.state, x.engine.error), (h.State.ERROR, h.Error.PACKAGE))
        x.executor.fail_submit = True
        x.send(h.Command.CHECK)
        self.assertEqual((x.engine.state, x.engine.error), (h.State.ERROR, h.Error.IO))
        y = Harness()
        y.prepare()
        y.boot()
        y.executor.fail_submit = True
        y.send(h.Command.CONFIRM, 1)
        self.assertEqual(y.engine.state, h.State.WAIT_RESET)
        self.assertEqual(y.engine.error, h.Error.IO)
        self.assertFalse(y.engine.jobs)
        self.assertFalse(y.engine.flashing)

    def test_cancel_disarms_waiting_but_cannot_kill_active_flash(self):
        x = Harness()
        x.prepare()
        x.send(h.Command.CANCEL)
        self.assertEqual((x.engine.state, x.engine.error), (h.State.ERROR, h.Error.CANCELLED))
        x.boot()
        x.send(h.Command.CONFIRM, 1)
        self.assertFalse(x.flashes)
        x.prepare()
        x.send(h.Command.CONFIRM, 1)
        x.send(h.Command.CANCEL)
        self.assertEqual(x.engine.state, h.State.FLASHING)
        self.assertEqual(x.engine.error, h.Error.BAD_STATE)
        x.finish()
        self.assertEqual(x.engine.state, h.State.RELEASE_RESET)

    def test_pending_check_cannot_rearm_after_hello(self):
        x = Harness()
        x.send(h.Command.PREPARE, 1)
        pending = x.executor.begin_next()
        x.hello()
        x.executor.finish(pending)
        x.engine.tick()
        self.assertEqual(x.engine.state, h.State.IDLE)
        self.assertTrue(x.packages[0].closed)
        self.assertFalse(x.engine.verified)

    def test_lost_link_invalidates_preparation_and_session(self):
        x = Harness()
        x.prepare()
        old = x.token
        x.clock.value += 3.01
        x.engine.tick()
        self.assertEqual((x.engine.state, x.engine.error), (h.State.ERROR, h.Error.LINK_TIMEOUT))
        self.assertEqual(x.engine.token, 0)
        x.send(h.Command.PREPARE, 1, token=old)
        self.assertFalse(x.executor.pending)
        self.assertEqual(x.engine.state, h.State.ERROR)

    def test_polls_do_not_extend_sixty_second_confirmation_deadline(self):
        x = Harness()
        x.prepare()
        for _ in range(31):
            x.clock.value += 2.0
            x.send(h.Command.POLL)
        self.assertEqual((x.engine.state, x.engine.error), (h.State.ERROR, h.Error.LINK_TIMEOUT))
        self.assertFalse(x.flashes)

    def test_link_loss_during_flash_finishes_and_never_starts_p2(self):
        x = Harness()
        x.prepare(3)
        x.boot()
        x.send(h.Command.CONFIRM, 1)
        old = x.token
        self.assertIsNone(x.hello())
        self.assertEqual(x.engine.token, old)
        x.clock.value += 3.01
        x.engine.tick()
        self.assertEqual(x.engine.state, h.State.FLASHING)
        x.finish()
        self.assertEqual((x.engine.state, x.engine.error), (h.State.RELEASE_RESET, h.Error.LINK_TIMEOUT))
        self.assertEqual(x.engine.completed, h.Flag.P1_DONE)
        x.hello()
        x.boot(0)
        x.send(h.Command.CONFIRM, 1)
        self.assertEqual((x.engine.state, x.engine.error), (h.State.ERROR, h.Error.LINK_TIMEOUT))
        x.send(h.Command.CONFIRM, 2)
        self.assertEqual(len(x.flashes), 1)

    def test_core_change_during_flash_preserves_outcome(self):
        x = Harness()
        x.prepare(3)
        x.boot()
        x.send(h.Command.CONFIRM, 1)
        x.engine.disconnect(h.Error.CORE_CHANGED)
        x.finish()
        x.hello()
        self.assertEqual(x.engine.state, h.State.RELEASE_RESET)
        self.assertEqual(x.engine.error, h.Error.CORE_CHANGED)
        self.assertEqual(x.engine.completed, h.Flag.P1_DONE)
        self.assertEqual(len(x.flashes), 1)


def hex_record(address, kind, payload=b""):
    record = bytes([len(payload)]) + address.to_bytes(2, "big") + bytes([kind]) + payload
    return ":" + (record + bytes([-sum(record) & 255])).hex().upper()


def fake_elf(machine=40):
    data = bytearray(52)
    data[:7] = b"\x7fELF\x01\x01\x01"
    struct.pack_into("<HHI", data, 16, 2, machine, 1)
    struct.pack_into("<H", data, 40, 52)
    return bytes(data)


class PackageTests(unittest.TestCase):
    def test_strict_hex_validation(self):
        data = (hex_record(0, 0, bytes(range(16))) + "\n" + hex_record(0, 1) + "\n").encode()
        self.assertEqual(h.validate_intel_hex(data), (0, 16))
        invalid = [data[:-3], b"garbage", data + hex_record(0, 1).encode(),
                   (hex_record(0, 0, b"1234") + "\n" + hex_record(0, 0, b"12") + "\n" + hex_record(0, 1)).encode(),
                   (hex_record(0, 4, b"\x00\x01") + "\n" + hex_record(0, 1)).encode(),
                   (hex_record(h.MAX_APP_ADDRESS, 0, b"12") + "\n" + hex_record(0, 1)).encode(),
                   (hex_record(4, 0, b"1234") + "\n" + hex_record(0, 1)).encode()]
        for item in invalid:
            with self.subTest(data=item):
                with self.assertRaises(ValueError):
                    h.validate_intel_hex(item)

    def test_arm_elf_validation(self):
        h.validate_arm_elf(fake_elf())
        for data in (b"", fake_elf(62), b"#! /bin/sh\nexit 0", fake_elf()[:40]):
            with self.assertRaises(ValueError):
                h.validate_arm_elf(data)

    def test_package_snapshot_integrity_and_source_mutation(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            firmware = (hex_record(0, 0, b"1234") + "\n" + hex_record(0, 1) + "\n").encode()
            programmer = fake_elf()
            (root / "test.hex").write_bytes(firmware)
            (root / "programmer").write_bytes(programmer)
            custom = h.PackageSpec("test.hex", hashlib.sha256(firmware).hexdigest(),
                                   "programmer", hashlib.sha256(programmer).hexdigest())
            package = h.PackageStore(root, spec=custom).check()
            try:
                (root / "test.hex").write_text("changed after verification")
                package.revalidate()
                self.assertEqual(package.firmware.read_bytes(), firmware)
                self.assertEqual(package.programmer.stat().st_mode & 0o777, 0o500)
                package.programmer.chmod(0o700)
                package.programmer.write_bytes(b"corrupt")
                with self.assertRaises(ValueError):
                    package.revalidate()
            finally:
                package.close()
            with self.assertRaises(h.UpdaterError) as error:
                h.PackageStore(root, spec=custom).check()
            self.assertEqual(error.exception.code, h.Error.PACKAGE)

    def test_pinned_release_checks_without_executing_programmer(self):
        release = HOST.parents[1] / "package"
        if not (release / h.FW_NAME).exists():
            self.skipTest("release package is not present in this checkout")
        with mock.patch.object(h.subprocess, "Popen", side_effect=AssertionError("must not execute")):
            package = h.PackageStore(release).check()
            try:
                package.revalidate()
            finally:
                package.close()

    def test_sysfs_counts_second_bootloader_with_missing_strings(self):
        with tempfile.TemporaryDirectory() as directory:
            for name in ("1-1", "1-2"):
                device = Path(directory) / name
                device.mkdir()
                (device / "idVendor").write_text("16d0\n")
                (device / "idProduct").write_text("0a5f\n")
            (Path(directory) / "1-1" / "manufacturer").write_text("BLISS-BOX")
            (Path(directory) / "1-1" / "product").write_text("BLISS-BOX UPDATOR")
            devices = h.enumerate_bootloaders(directory)
            self.assertEqual(len(devices), 2)
            with self.assertRaises(h.UpdaterError) as error:
                h.require_one(devices)
            self.assertEqual(error.exception.code, h.Error.MULTIPLE_BOOTLOADERS)


class TTYTests(unittest.TestCase):
    def test_only_exact_supported_core_names_are_eligible(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'CORENAME'
            service = h.Service(None, core_file=path)
            self.assertIsNone(service.core_identity())
            for name in ('Controller Lab', 'LLAPI Laboratory', 'LLAPI Tool', 'BlisSTerUpdater'):
                path.write_text(name + '\n')
                self.assertEqual(service.core_identity(), name)
            for name in ('Controller Lab Extra', ' Controller Lab', 'Controller Lab ',
                         'LLAPI', 'LLAPI Tool Extra', ' LLAPI Tool', 'LLAPI Tool ',
                         'BlisSTerUpdater_test', 'OtherCore'):
                path.write_text(name)
                self.assertIsNone(service.core_identity())
            self.assertEqual(h.PROCESS_LOCK, '/tmp/blisster-updater.lock')
            self.assertEqual(h.UART_LOCK, '/tmp/blisster-updater-uart.lock')

    def test_switch_between_supported_cores_disarms_and_never_chains_flash(self):
        master, slave = pty.openpty()
        stop = threading.Event()
        finish_flash = threading.Event()
        flashes = []
        devices = [h.Bootloader('simulated USB; not hardware')]
        def fake_flash(package, device, report):
            flashes.append(device)
            report(20)
            if not finish_flash.wait(4):
                raise AssertionError('test did not release simulated programmer')
            return True
        engine = h.Engine(lambda: FakePackage(), lambda: list(devices), fake_flash, enable_flash=True)
        decoder = h.FrameDecoder()
        frames = []
        def wait_for(predicate, timeout=3.0):
            until = time.monotonic() + timeout
            while time.monotonic() < until:
                for frame in list(frames):
                    if predicate(frame):
                        frames.remove(frame)
                        return frame
                if select.select([master], [], [], 0.02)[0]:
                    frames.extend(decoder.feed(os.read(master, 4096), time.monotonic()))
            self.fail('timed out waiting for shared-helper UART status')
        def send(command, seq, token, port=0):
            os.write(master, h.Frame(h.Kind.COMMAND, seq, command, port, token=token).encode())
        failures = []
        worker = None
        try:
            with tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                core = root / 'CORENAME'
                core.write_text('LLAPI Tool')
                service = h.Service(engine, os.ttyname(slave), core, root, root / 'uart.lock')
                def serve():
                    try:
                        service.run(stop)
                    except Exception as exc:
                        failures.append(exc)
                worker = threading.Thread(target=serve)
                worker.start()
                time.sleep(0.65)
                os.write(master, h.Frame(h.Kind.HELLO).encode())
                first = wait_for(lambda f: f.token != 0)
                send(h.Command.PREPARE, 1, first.token, 3)
                wait_for(lambda f: f.code == h.State.WAIT_RESET)
                core.write_text('BlisSTerUpdater')
                time.sleep(0.70)
                self.assertFalse(engine.session_valid)
                self.assertEqual(engine.error, h.Error.CORE_CHANGED)
                self.assertEqual(engine.state, h.State.ERROR)
                self.assertFalse(flashes)
                send(h.Command.CONFIRM, 2, first.token, 1)
                # The engine preserves the more useful disconnect reason
                # when rejecting a command from the invalidated old session.
                wait_for(lambda f: f.error == h.Error.CORE_CHANGED and not f.token)
                self.assertFalse(flashes)
                os.write(master, h.Frame(h.Kind.HELLO).encode())
                second = wait_for(lambda f: f.token not in (0, first.token) and f.code == h.State.IDLE)
                send(h.Command.PREPARE, 1, second.token, 3)
                wait_for(lambda f: f.token == second.token and f.code == h.State.WAIT_RESET)
                send(h.Command.CONFIRM, 2, second.token, 1)
                wait_for(lambda f: f.code == h.State.FLASHING)
                core.write_text('LLAPI Tool')
                time.sleep(0.70)
                self.assertTrue(engine.flashing)
                self.assertEqual(engine.abandoned, h.Error.CORE_CHANGED)
                self.assertEqual(len(flashes), 1)
                finish_flash.set()
                until = time.monotonic() + 2.0
                while engine.flashing and time.monotonic() < until:
                    time.sleep(0.01)
                self.assertEqual(engine.state, h.State.RELEASE_RESET)
                self.assertEqual(engine.ports, [1])
                os.write(master, h.Frame(h.Kind.HELLO).encode())
                third = wait_for(lambda f: f.token not in (0, first.token, second.token)
                                 and f.code == h.State.RELEASE_RESET)
                devices.clear()
                send(h.Command.CONFIRM, 1, third.token, 1)
                wait_for(lambda f: f.token == third.token and f.code == h.State.ERROR
                         and f.error == h.Error.CORE_CHANGED)
                self.assertEqual(len(flashes), 1)
                self.assertEqual(engine.ports, [])
        finally:
            finish_flash.set()
            stop.set()
            if worker:
                worker.join(3.0)
                self.assertFalse(worker.is_alive())
            engine.close()
            os.close(slave)
            os.close(master)
        self.assertFalse(failures)

    def test_locks_and_uart_mode_refusal_preserve_settings(self):
        master, slave = pty.openpty()
        try:
            name = os.ttyname(slave)
            original = termios.tcgetattr(slave)
            with tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                lock1 = h.FileLock(root / "process.lock")
                lock2 = h.FileLock(root / "process.lock")
                lock1.acquire()
                try:
                    with self.assertRaises(BlockingIOError):
                        lock2.acquire()
                finally:
                    lock1.close()
                    lock2.close()
                lease = h.TTYLease(name, root / "uart.lock", root)
                (root / "uartmode3").write_text("1")
                with self.assertRaises(OSError):
                    lease.acquire()
                self.assertEqual(termios.tcgetattr(slave), original)
                (root / "uartmode3").unlink()
                lease.acquire()
                self.assertEqual(termios.tcgetattr(slave)[4:6], [termios.B115200, termios.B115200])
                other = h.TTYLease(name, root / "uart.lock", root)
                with self.assertRaises(BlockingIOError):
                    other.acquire()
                lease.close(restore=True)
                self.assertEqual(termios.tcgetattr(slave), original)
        finally:
            os.close(slave)
            os.close(master)

    def test_unsafe_symlink_lock_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            target = root / "target"
            target.write_text("unchanged")
            (root / "lock").symlink_to(target)
            with self.assertRaises(OSError):
                h.FileLock(root / "lock").acquire()
            self.assertEqual(target.read_text(), "unchanged")

    def test_pseudo_tty_service_checks_package_and_never_flashes_by_default(self):
        master, slave = pty.openpty()
        stop = threading.Event()
        calls = []
        engine = h.Engine(lambda: FakePackage(), lambda: [h.Bootloader("fake")],
                          lambda *args: calls.append(args), enable_flash=False)
        decoder = h.FrameDecoder()
        frames = []
        def wait_for(predicate, timeout=3.0):
            until = time.monotonic() + timeout
            while time.monotonic() < until:
                for frame in list(frames):
                    if predicate(frame):
                        frames.remove(frame)
                        return frame
                if select.select([master], [], [], 0.03)[0]:
                    frames.extend(decoder.feed(os.read(master, 4096), time.monotonic()))
            self.fail("timed out waiting for UART status")
        try:
            with tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                core = root / "CORENAME"
                core.write_text("OtherCore")
                service = h.Service(engine, os.ttyname(slave), core, root, root / "uart.lock")
                failures = []
                def serve():
                    try:
                        service.run(stop)
                    except Exception as exc:
                        failures.append(exc)
                worker = threading.Thread(target=serve)
                worker.start()
                try:
                    original = termios.tcgetattr(slave)
                    time.sleep(0.10)
                    self.assertEqual(termios.tcgetattr(slave), original)
                    core.write_text(h.CORE_NAME)
                    # The helper deliberately waits for core/uartmode stability.
                    time.sleep(0.70)
                    hello = h.Frame(h.Kind.HELLO).encode()
                    os.write(master, hello[:6])
                    time.sleep(0.01)
                    os.write(master, hello[6:])
                    response = wait_for(lambda f: f.token != 0)
                    self.assertEqual(response.code, h.State.DISABLED)
                    token = response.token
                    os.write(master, h.Frame(h.Kind.COMMAND, 1, h.Command.CHECK, token=token).encode())
                    ready = wait_for(lambda f: f.seq == 1 and f.code == h.State.READY)
                    self.assertTrue(ready.flags & h.Flag.VERIFIED)
                    self.assertFalse(ready.flags & h.Flag.ENABLED)
                    os.write(master, h.Frame(h.Kind.COMMAND, 2, h.Command.PREPARE, 1, token=token).encode())
                    rejected = wait_for(lambda f: f.seq == 2)
                    self.assertEqual(rejected.error, h.Error.FLASH_DISABLED)
                    core.write_text("OtherCore")
                    time.sleep(0.15)
                    temporary_lock = h.FileLock(root / "uart.lock")
                    temporary_lock.acquire()
                    temporary_lock.close()
                    self.assertFalse(calls)
                finally:
                    stop.set()
                    worker.join(3.0)
                    self.assertFalse(worker.is_alive())
                    self.assertFalse(failures)
        finally:
            stop.set()
            engine.close()
            os.close(slave)
            os.close(master)


if __name__ == "__main__":
    unittest.main()
