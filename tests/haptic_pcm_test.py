"""H01 targeted DSP/resource/lifecycle tests; no hardware output."""
import math
from pathlib import Path
import struct
import sys
import tempfile
import unittest
from unittest.mock import patch
import wave

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bridge"))
import haptic_bridge
from haptic_pcm import KINDS, LIMIT, RATE, TextureMixer, convert, read_wav
from haptic_materials import Material


def command(kind="Water Flow", **overrides):
    return dict(mode="play", textures=[dict(kind=kind), dict(kind="Root Friction")],
                **overrides)


def write_wav(path, rate, hz, channels=2, seconds=.1):
    with wave.open(str(path), "wb") as wav:
        wav.setparams((channels, 2, rate, 0, "NONE", "not compressed"))
        data = []
        for i in range(round(seconds * rate)):
            value = round(math.sin(2 * math.pi * hz * i / rate) * 16000)
            frame = (value, 0) if channels == 2 else (0, 0, value, 0)
            data.append(struct.pack("<" + "h" * channels, *frame))
        wav.writeframes(b"".join(data))


class PCMTests(unittest.TestCase):
    def test_materials_are_broadband_and_not_repeating_carriers(self):
        for kind, hz in zip(KINDS[:-1], (90, 170, 130, 55)):
            model = Material(kind, hz, .65, .65, seed=41)
            values = [model._tick() for _ in range(6000)][1000:]
            left, right = zip(*values)
            energy = sum(v * v for v in left)
            self.assertGreater(energy, .01)
            # A fixed carrier repeats at its period; stochastic material should not.
            lag = round(3000 / hz)
            correlation = sum(a * b for a, b in zip(left, left[lag:])) / energy
            self.assertLess(abs(correlation), .85, kind)
            self.assertGreater(sum((a - b) ** 2 for a, b in values), .01, kind)

    def test_root_requires_motion_and_speed_changes_contact_energy(self):
        energies = []
        for speed in (0, .2, .8):
            model = Material("Root Friction", 170, speed, .7, seed=42)
            energies.append(sum(model._tick()[0] ** 2 for _ in range(6000)))
        self.assertEqual(energies[0], 0)
        self.assertGreater(energies[2], energies[1] * 1.2)

    def test_material_interpolation_preserves_state_across_blocks(self):
        whole = Material("Water Flow", 90, .5, .3, seed=43)
        chunked = Material("Water Flow", 90, .5, .3, seed=43)
        expected = [whole.sample() for _ in range(960)]
        actual = [chunked.sample() for _ in range(480)]
        actual += [chunked.sample() for _ in range(480)]
        self.assertEqual(actual, expected)

    def test_closed_parent_output_cannot_interrupt_cleanup(self):
        with patch("builtins.print", side_effect=BrokenPipeError):
            haptic_bridge.report("stopped")

    def test_stereo_is_quad_actuator_only_and_bounded(self):
        for kind in KINDS[:-1]:
            mixer = TextureMixer()
            mixer.start(command(kind, seconds=.2, strength=1, left=1, right=0, mix=0))
            frames = list(struct.iter_unpack("<hhhh", mixer.render(RATE // 5 + 2)))
            self.assertTrue(all(a == b == r == 0 for a, b, _l, r in frames))
            self.assertGreater(max(abs(f[2]) for f in frames), 100)
            self.assertLessEqual(max(abs(f[2]) for f in frames), round(LIMIT * 32767))
            self.assertEqual(frames[0], (0, 0, 0, 0))
            self.assertEqual(frames[-1], (0, 0, 0, 0))
            self.assertIsNone(mixer.current)

    def test_blend_crossfade_and_rapid_switch(self):
        mixer = TextureMixer()
        mixer.start(command(strength=.6))
        before = list(struct.iter_unpack("<hhhh", mixer.render(4800)))[-1]
        self.assertTrue(mixer.start(command("Predator Disturbance", mix=.5)))
        self.assertFalse(mixer.start(command()))
        after = list(struct.iter_unpack("<hhhh", mixer.render(1)))[0]
        self.assertLess(abs(before[2] - after[2]), 1000)
        mixer.render(10000)
        self.assertIsNone(mixer.previous)
        self.assertTrue(mixer.start(command()))
        mixer.stop()
        self.assertEqual(mixer.render(480), bytes(480 * 8))

    def test_controls_reject_nan_and_out_of_range(self):
        for change in [dict(strength=float("nan")), dict(seconds=7), dict(speed=-1),
                       dict(left=2), dict(fade_in=0), dict(roughness=True)]:
            with self.subTest(change=change), self.assertRaises(ValueError):
                TextureMixer().start(command(**change))

    def test_conversion_antialias_and_channel_mapping(self):
        with tempfile.TemporaryDirectory() as directory:
            source = Path(directory) / "source.wav"
            target = Path(directory) / "converted.wav"
            peaks = []
            for hz in (120, 2000):
                write_wav(source, RATE, hz, channels=4)
                convert(source, target, 3000)
                rate, samples = read_wav(target)
                self.assertEqual((rate, len(samples)), (3000, 300))
                self.assertTrue(all(right == 0 for _left, right in samples))
                peaks.append(max(abs(left) for left, _right in samples[30:-30]))
            self.assertLess(peaks[1], peaks[0] * .03)
            with self.assertRaises(ValueError):
                read_wav(target, converted=True)  # 3kHz cannot accidentally reach USB48k backend.
            convert(source, target, RATE)
            self.assertEqual(read_wav(target, converted=True)[0], RATE)

    def test_reject_speaker_quad_and_truncation(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "bad.wav"
            with wave.open(str(path), "wb") as wav:
                wav.setparams((4, 2, RATE, 0, "NONE", "not compressed"))
                wav.writeframes(struct.pack("<hhhh", 500, 0, 0, 0))
            with self.assertRaises(ValueError):
                read_wav(path, True)
            write_wav(path, RATE, 100)
            path.write_bytes(path.read_bytes()[:-20])
            with self.assertRaises(ValueError):
                read_wav(path)

    def test_eof_unplug_and_watchdog_cleanup(self):
        for case in ("eof", "unplug", "watchdog", "stop"):
            calls = []

            class USB:
                def write(self, _effect):
                    calls.append("off")
                    if case == "unplug" and len(calls) > 1:
                        raise OSError("unplugged")

                def close(self):
                    calls.append("usb-close")

            class Audio:
                name = "mock quad"
                pending = []

                def reap(self):
                    pass

                def stop(self):
                    calls.append("audio-stop")

                def close(self):
                    calls.append("audio-close")

            def reader(commands, _maximum):
                if case == "eof":
                    commands.put(None)
                elif case == "stop":
                    commands.put(dict(mode="stop"))
                    commands.put(dict(mode="quit"))

            with self.subTest(case=case), patch.object(haptic_bridge, "USBTriggers", USB), \
                    patch.object(haptic_bridge, "QuadAudio", Audio), \
                    patch.object(haptic_bridge, "read_commands", reader), \
                    patch.object(haptic_bridge, "LEASE_SECONDS", .015), \
                    patch.object(haptic_bridge, "report"):
                self.assertEqual(haptic_bridge.run(), 1 if case == "unplug" else 0)
                self.assertIn("audio-close", calls)
                self.assertEqual(calls[-1], "usb-close")
                self.assertGreaterEqual(calls.count("off"), 2)
                if case == "stop":
                    self.assertIn("audio-stop", calls)


if __name__ == "__main__":
    unittest.main()
