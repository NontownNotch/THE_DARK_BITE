"""Bounded protocol/lifecycle regression; no real device writes."""
import io
from pathlib import Path
import queue
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bridge"))
from trigger_bridge import OFF, LEASE_SECONDS, TriggerSession, encode, read_commands
from dualsense_usb import USBTriggers


WEAPON = {"mode": "weapon", "start": 3, "end": 6, "force": 4}
PULSE = {"mode": "vibration", "start": 2, "force": 3, "hz": 12, "seconds": .3}


class Output:
    def __init__(self):
        self.effects = []

    def write(self, effect):
        self.effects.append(effect)


class TriggerTests(unittest.TestCase):
    def test_weapon_packet(self):
        self.assertEqual(encode(WEAPON), bytes.fromhex("25 48 00 03 00 00 00 00 00 00 00"))
        self.assertEqual(encode({"mode": "off"}), OFF)

    def test_vibration_packet(self):
        effect = encode(PULSE)
        self.assertEqual(effect, bytes.fromhex("26 fc 03 80 24 49 12 00 00 0c 00"))
        self.assertEqual(encode(dict(PULSE, force=5))[0], 0x26)
        self.assertNotEqual(encode(PULSE), encode(dict(PULSE, force=5)))

    def test_early_wall_packet(self):
        self.assertEqual(encode({"mode": "feedback", "start": 1, "force": 8}),
                         bytes.fromhex("21 fe 03 f8 ff ff 3f 00 00 00 00"))
        for command in [{"mode": "feedback", "start": -1, "force": 8},
                        {"mode": "feedback", "start": 1, "force": 9}]:
            with self.assertRaises(ValueError):
                encode(command)

    def test_off_before_recoil_prevents_wall_return(self):
        output = Output()
        session = TriggerSession(output)
        session.accept({"mode": "feedback", "start": 1, "force": 8}, 0.0)
        session.accept({"mode": "off"}, .1)
        session.accept(PULSE, .14)
        session.accept({"mode": "heartbeat"}, .4)
        self.assertTrue(session.tick(.45))
        self.assertEqual(output.effects[-1], OFF)
        self.assertEqual(session.base, OFF)

    def test_bad_effects(self):
        for command in [dict(WEAPON, start=1), dict(WEAPON, end=3), dict(WEAPON, force=9),
                        dict(WEAPON, force=True), dict(PULSE, hz=0), dict(PULSE, hz=41),
                        dict(PULSE, start=10), {"mode": "raw"}]:
            with self.subTest(command=command), self.assertRaises((ValueError, KeyError)):
                encode(command)

    def test_pulse_expires_despite_heartbeats(self):
        output = Output()
        session = TriggerSession(output)
        session.accept(WEAPON, 0.0)
        session.accept(PULSE, .1)
        session.accept({"mode": "heartbeat"}, .3)
        self.assertTrue(session.tick(.41))
        self.assertEqual(output.effects, [encode(WEAPON), encode(PULSE), encode(WEAPON)])
        session.tick(.5)
        self.assertEqual(len(output.effects), 3)

    def test_off_quit_and_stall_clear(self):
        for command in [{"mode": "off"}, {"mode": "quit"}, None]:
            with self.subTest(command=command):
                output = Output()
                session = TriggerSession(output)
                session.accept(WEAPON, 0.0)
                session.accept(PULSE, .1)
                if command is None:
                    self.assertFalse(session.tick(.1 + LEASE_SECONDS + .01))
                else:
                    session.accept(command, .2)
                self.assertEqual(output.effects[-1], OFF)
                self.assertEqual(session.pulse_until, 0)
                self.assertEqual(session.base, OFF)

    def test_invalid_pulse_never_changes_output(self):
        for seconds in [0, -.1, .51, float("nan"), float("inf"), "0.3", True]:
            output = Output()
            session = TriggerSession(output)
            session.accept(WEAPON, 0.0)
            with self.subTest(seconds=seconds), self.assertRaises(ValueError):
                session.accept(dict(PULSE, seconds=seconds), .1)
            self.assertEqual(output.effects, [encode(WEAPON)])
        with self.assertRaises(ValueError):
            session.accept([], .1)

    def test_ipc_eof_and_malformed_are_shutdown(self):
        for data in [b"", b"invalid\n", b"x" * 1025, b'{"mode":"weapon"}', b"{}\n"]:
            commands = queue.Queue(maxsize=16)
            with patch("sys.stdin", type("Input", (), {"buffer": io.BytesIO(data)})()):
                read_commands(commands)
            items = list(commands.queue)
            self.assertIsNone(items[-1])

    def test_only_trigger_fields_written(self):
        class Kernel:
            def CreateEventW(self, *_args):
                return 1
            def WriteFile(self, _handle, data, size, _count, _overlapped):
                import ctypes
                self.report = ctypes.string_at(data, size)
                return True
            def GetOverlappedResult(self, _handle, _overlapped, count, _wait):
                count._obj.value = 48
                return True
            def CloseHandle(self, _handle):
                pass
        driver = USBTriggers.__new__(USBTriggers)
        driver.k, driver.handle = Kernel(), 1
        driver.write(encode(PULSE))
        report = driver.k.report
        self.assertEqual(len(report), 48)
        self.assertEqual(report[:2], b"\x02\x0c")
        self.assertEqual(report[11:22], encode(PULSE))
        self.assertEqual(report[22:33], encode(PULSE))
        self.assertEqual(report[2:11] + report[33:], bytes(24))
        with self.assertRaises(ValueError):
            driver.write(bytes([0xFC] + [0] * 10))


if __name__ == "__main__":
    unittest.main()
