"""WASAPI buffer mapping and lifetime checks with fake COM, no hardware calls."""
import ctypes as c
from pathlib import Path
import struct
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bridge"))
import haptic_audio as audio
from haptic_wasapi import U, describe_format, pcm_format


class AudioTests(unittest.TestCase):
    def make_audio(self, floating):
        device = audio.QuadAudio.__new__(audio.QuadAudio)
        device.format = dict(floating=floating)
        device.client, device.render = "client", "render"
        device.buffer_frames = U(1920)
        device.started = False
        device.initialized = True
        device.pending = []
        return device

    def test_quad_format_has_correct_layout(self):
        info = describe_format(pcm_format())
        self.assertEqual((info["channels"], info["rate"], info["bits"], info["align"]), (4, 48000, 16, 8))
        self.assertTrue(info["pcm"])

    def test_pcm16_and_float32_mapping_and_stop_restart(self):
        for floating in (False, True):
            device = self.make_audio(floating)
            target = c.create_string_buffer(audio.BLOCK * 16)
            events = []

            def fake_call(pointer, slot, arguments=(), values=()):
                events.append((pointer, slot))
                if (pointer, slot) == ("client", 6):
                    c.cast(values[0], c.POINTER(U))[0] = 0
                if (pointer, slot) == ("render", 3):
                    c.cast(values[1], c.POINTER(c.c_void_p))[0] = c.addressof(target)
                return 0

            with self.subTest(floating=floating), patch.object(audio, "call", fake_call):
                pcm = struct.pack("<hhhh", 0, 0, 1200, -2400) * audio.BLOCK
                self.assertTrue(device.submit(pcm))
                self.assertTrue(device.started)
                if floating:
                    frame = struct.unpack("<ffff", target.raw[:16])
                    self.assertEqual(frame, (0, 0, 1200 / 32768, -2400 / 32768))
                else:
                    self.assertEqual(target.raw[:8], pcm[:8])
                self.assertLess(events.index(("render", 4)), events.index(("client", 10)))
                device.stop()
                self.assertFalse(device.started)
                self.assertEqual(events[-2:], [("client", 11), ("client", 12)])
                self.assertTrue(device.submit(pcm))
                self.assertEqual(events.count(("client", 10)), 2)

    def test_stop_failure_still_releases_all_interfaces(self):
        device = self.make_audio(False)
        device.device = "endpoint"
        device.com = type("FakeCOM", (), {"close": lambda self: None})()
        with patch.object(device, "stop", side_effect=OSError("unplugged")), \
                patch.object(audio, "release") as released:
            with self.assertRaises(OSError):
                device.close()
            self.assertEqual([call.args[0] for call in released.call_args_list], ["render", "client", "endpoint"])
            self.assertIsNone(device.com)


if __name__ == "__main__":
    unittest.main()
