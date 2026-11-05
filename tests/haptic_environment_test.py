"""Continuous PCM tests: independent control lease, cache, loop seams and additive mixing."""
from pathlib import Path
import struct
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bridge"))
from haptic_environment import CONTROL_LEASE, EnvironmentMixer
from haptic_pcm import LIMIT, Voice
import haptic_bridge

ASSETS = Path(__file__).resolve().parents[1] / "assets/haptics"


def command(water=.5, friction=.3):
    return dict(textures=[dict(kind="Water Flow", path=str(ASSETS / "water_flow.wav")),
                          dict(kind="Root Friction", path=str(ASSETS / "root_friction.wav"))],
                water=water, friction=friction, output_gain=3)


class EnvironmentTests(unittest.TestCase):
    def test_invalid_control_is_rejected_before_start(self):
        for key, value in (("water", 2), ("friction", -1), ("output_gain", float("nan"))):
            with self.assertRaises(ValueError):
                EnvironmentMixer().update(dict(command(), **{key: value}), 1)

    def test_control_updates_keep_voices_and_playheads(self):
        mixer = EnvironmentMixer()
        mixer.update(command(), 1)
        mixer.render(4800)
        ids = [id(v) for v in mixer.voices]
        positions = [v.position for v in mixer.voices]
        mixer.update(command(.8, 0), 1.1)
        self.assertEqual(ids, [id(v) for v in mixer.voices])
        self.assertEqual(positions, [v.position for v in mixer.voices])
        self.assertEqual(mixer.target[:2], [.8, 0])

    def test_lease_expires_without_new_context_and_stop_is_immediate(self):
        mixer = EnvironmentMixer()
        mixer.update(command(), 1)
        mixer.render(4800)
        mixer.tick(1 + CONTROL_LEASE + .01)
        tail = mixer.render(10000)
        self.assertIsNone(mixer.current)
        self.assertEqual(tail[-480 * 8:], bytes(480 * 8))
        mixer.update(command(), 2)
        mixer.render(480)
        mixer.stop()
        self.assertEqual(mixer.render(480), bytes(480 * 8))

    def test_loop_uses_overlap_and_continues_past_recording(self):
        voice = Voice(command()["textures"][1], 1, .5, looping=True)
        voice.position = len(voice.wav) - 2
        values = [voice.sample() for _ in range(2000)]
        self.assertLess(voice.position, len(voice.wav))
        self.assertGreater(sum(abs(v) for pair in values for v in pair), .01)
        self.assertLess(max(abs(values[i][0] - values[i-1][0]) for i in range(1, len(values))), .1)

    def test_output_bounded_and_speaker_channels_silent(self):
        mixer = EnvironmentMixer()
        mixer.update(command(1, 1), 1)
        frames = list(struct.iter_unpack("<hhhh", mixer.render(12000)))
        self.assertTrue(all(a == b == 0 for a, b, _l, _r in frames))
        self.assertLessEqual(max(abs(v) for frame in frames for v in frame), round(LIMIT * 32767))

    def test_shared_trigger_mode_never_writes_off(self):
        calls = []
        class USB:
            def write(self, _effect):
                raise AssertionError("shared PCM must never write trigger effects")
            def connected(self):
                calls.append("probe")
                return True
            def close(self):
                calls.append("usb-close")
        class Audio:
            name = "fake"
            pending = []
            def reap(self):
                pass
            def stop(self):
                calls.append("audio-stop")
            def close(self):
                calls.append("audio-close")
        def reader(commands, _maximum):
            commands.put(dict(mode="stop"))
            commands.put(None)
        with patch.object(haptic_bridge, "USBTriggers", USB), patch.object(haptic_bridge, "QuadAudio", Audio), \
                patch.object(haptic_bridge, "read_commands", reader), patch.object(haptic_bridge, "report"):
            self.assertEqual(haptic_bridge.run(keep_triggers=True), 0)
        self.assertIn("audio-stop", calls)
        self.assertEqual(calls[-2:], ["audio-close", "usb-close"])


if __name__ == "__main__":
    unittest.main()
