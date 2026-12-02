"""Check the real recording and quad mix without sending anything to USB."""
from pathlib import Path
import struct
import sys
import unittest
from unittest.mock import patch
import wave

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bridge"))

from haptic_audio import BLOCK, RATE
from haptic_bridge import attack_block
from haptic_environment import CONTROL_LEASE, EnvironmentMixer
from haptic_juvenile_heartbeat import JuvenileHeartbeat, RECORDINGS, TWIG_RECORDINGS


def frame(block, index=0):
    return struct.unpack_from("<hhhh", block, index * 8)


class JuvenileHeartbeatTests(unittest.TestCase):
    def setUp(self):
        self.cue = JuvenileHeartbeat()
        self.cue.update({"left": 1, "right": 0}, 1)

    def test_real_recording_wraps_and_does_not_restart_on_updates(self):
        self.assertEqual(len(self.cue.pcm), RATE * 60 * 4)
        self.cue.offset = len(self.cue.pcm) - BLOCK * 4
        self.cue.mix()
        self.assertEqual(self.cue.offset, 0)
        self.cue.mix()
        self.cue.update({"left": 0, "right": 1}, 1.1)
        self.assertEqual(self.cue.offset, BLOCK * 4)

    def test_strong_recording_is_distinct_and_refresh_preserves_loop_position(self):
        weak = self.cue.pcm
        self.cue.mix()
        control = {"quality": "strong", "left": 1.4, "right": 0}
        self.cue.update(control, 1.1)
        self.assertEqual(self.cue.offset, 0)
        self.assertEqual(self.cue.target_left, 1.4)
        self.assertEqual(len(self.cue.pcm), RATE * 60 * 4)
        self.assertNotEqual(self.cue.pcm, weak)
        self.cue.offset = len(self.cue.pcm) - BLOCK * 4
        self.cue.mix()
        self.assertEqual(self.cue.offset, 0)
        self.cue.mix()
        self.cue.update(control, 1.2)
        self.assertEqual(self.cue.offset, BLOCK * 4)
        self.cue.update({"active": False}, 1.3)
        self.assertEqual(self.cue.offset, 0)
        self.assertIsNone(self.cue.quality)

    def test_missing_strong_recording_does_not_disable_weak_recording(self):
        with patch.dict(RECORDINGS, {"strong": RECORDINGS["strong"].with_suffix(".missing")}):
            with self.assertRaises(FileNotFoundError):
                self.cue.update({"quality": "strong", "left": 1.4}, 1.1)
            self.assertIsNone(self.cue.quality)
            self.cue.update({"quality": "weak", "left": 0.8}, 1.2)
            self.assertEqual(self.cue.quality, "weak")

    def test_gentle_recording_loops_on_actuators(self):
        control = {"quality": "gentle", "left": 0, "right": 1}
        self.cue.update(control, 1.1)
        self.assertEqual(self.cue.pcm, self.cue._read_recording(RECORDINGS["gentle"]))
        self.cue.offset = len(self.cue.pcm) - BLOCK * 4
        self.cue.mix()
        self.assertEqual(self.cue.offset, 0)
        self.cue.right = 1.0
        self.cue.offset = next(i * 4 for i, (_, right) in enumerate(
            struct.iter_unpack("<hh", self.cue.pcm[:RATE * 4])) if abs(right) > 64)
        sample_offset = self.cue.offset
        source_left, source_right = struct.unpack_from("<hh", self.cue.pcm, sample_offset)
        output = frame(self.cue.mix())
        self.assertEqual(output[:3], (0, 0, 0))
        self.assertEqual(output[3], source_right * 8)
        self.cue.update({**control, "left": 0.5}, 1.2)
        self.cue.left = 0.5
        self.cue.offset = sample_offset
        self.assertEqual(frame(self.cue.mix()), (0, 0, source_left * 4, source_right * 8))
        self.cue.update({"active": False}, 1.2)
        self.assertEqual(frame(self.cue.mix()), (0, 0, 0, 0))

    def test_speaker_and_unweighted_actuator_preserved_during_attack(self):
        base = attack_block(struct.pack("<hh", 500, -900) * BLOCK, b"\x00\x20\x01" * BLOCK, 0.5)
        self.cue.left = 1.0
        samples = list(struct.iter_unpack("<hh", self.cue.pcm[:RATE * 4]))
        index = next(i for i, (left, _) in enumerate(samples) if abs(left) > 1024)
        self.cue.offset = index * 4
        self.assertEqual(frame(self.cue.mix(base)), (0, frame(base)[1], 500 + samples[index][0], -900))

    def test_twig_uses_audio_delay_less_queue_and_plays_once(self):
        command = {"quality": "twig", "left": 0.5, "right": 1, "audio_delay": 50 / RATE}
        self.cue.update(command, 1.1, queued_frames=37)
        pcm = self.cue.pcm
        self.assertEqual(len(pcm), 25178 * 4)
        self.assertEqual(self.cue.delay_frames, 13)
        base = struct.pack("<hhhh", 123, -456, 0, 0) * BLOCK
        output = bytearray(self.cue.mix(base))
        self.assertEqual(output[:13 * 8], base[:13 * 8])
        self.cue.tick(1.1 + CONTROL_LEASE)
        self.assertEqual(self.cue.quality, "twig")
        consumed = BLOCK - 13
        for _ in range((25178 - consumed + BLOCK - 1) // BLOCK):
            output.extend(self.cue.mix(base))
        self.assertIsNone(self.cue.quality)
        for index, (left, right) in enumerate(struct.iter_unpack("<hh", pcm), start=13):
            limited_right = max(-32768, min(32767, right * 2))
            self.assertEqual(frame(output, index), (123, -456, left, limited_right))
        tail = output[(13 + 25178) * 8:]
        self.assertEqual(tail, base[:len(tail)])
        self.assertIs(self.cue.mix(base), base)

    def test_twig_stop_does_not_clear_an_alarm_recording(self):
        self.cue.update({"active": False, "quality": "twig"}, 1.1)
        self.assertEqual(self.cue.quality, "weak")
        self.cue.update({"quality": "twig", "left": 1}, 1.2)
        self.cue.update({"active": False, "quality": "twig"}, 1.3)
        self.assertIsNone(self.cue.quality)

    def test_water_variants_pair_audio_and_haptics_and_keep_shared_timing(self):
        assets = Path(__file__).resolve().parents[1] / "assets"
        for variant, recording in enumerate(TWIG_RECORDINGS[1:], start=1):
            with self.subTest(variant=variant):
                command = dict(quality="twig", variant=variant, right=0.5, audio_delay=60 / RATE)
                self.cue.update(command, 1.1, queued_frames=40)
                with wave.open(str(assets / "audio" / "guard" / f"jaguar_water_step_{variant:02d}.wav"), "rb") as audio:
                    self.assertEqual(audio.getframerate(), RATE)
                    self.assertEqual(audio.getnframes() * 4, len(self.cue.pcm))
                self.assertEqual(self.cue.pcm, self.cue._read_recording(recording))
                self.assertEqual(self.cue.delay_frames, 20)
                self.cue.update(dict(quality="twig", active=False), 1.2)
                self.assertIsNone(self.cue.quality)

    def test_saturates_and_preserves_other_layer_after_stop_and_timeout(self):
        self.cue.left = 1.0
        samples = list(struct.iter_unpack("<hh", self.cue.pcm[:RATE * 4]))
        index = next(i for i, (left, _) in enumerate(samples) if left < -1024)
        self.cue.offset = index * 4
        base = struct.pack("<hhhh", 123, 456, -32000, -789) * BLOCK
        self.assertEqual(frame(self.cue.mix(base)), (123, 456, -32768, -789))
        self.cue.update({"active": False}, 1.1)
        self.assertIs(self.cue.mix(base), base)
        self.assertEqual(self.cue.offset, 0)
        self.cue.update({"left": 0, "right": 1}, 2)
        self.cue.tick(2 + CONTROL_LEASE)
        self.assertIs(self.cue.mix(base), base)

    def test_adds_to_real_swim_pcm_and_leaves_playhead_intact(self):
        movement = EnvironmentMixer()
        try:
            movement.update({"movement": 1.0}, 1)
            base = movement.render(BLOCK)
            self.cue.left = 1.0
            samples = struct.iter_unpack("<hh", self.cue.pcm[:RATE * 4])
            self.cue.offset = next(i * 4 for i, (left, _) in enumerate(samples) if abs(left) > 1024)
            cursor = movement.movement_wav.tell()
            output = self.cue.mix(base)
            self.assertEqual(movement.movement_wav.tell(), cursor)
            self.assertNotEqual(frame(output)[2], frame(base)[2])
            self.assertEqual(frame(output)[3], frame(base)[3])
        finally:
            movement.close()


if __name__ == "__main__":
    unittest.main()
