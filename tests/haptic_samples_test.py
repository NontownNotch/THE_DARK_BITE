"""Licensed recording provenance, offline DSP and named-texture integration checks."""
import hashlib
import json
from pathlib import Path
import struct
import sys
import unittest
from unittest.mock import patch
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "bridge"))
sys.path.insert(0, str(ROOT / "tools"))
from haptic_pcm import KINDS, LIMIT, TextureMixer, Voice, read_wav
from bake_haptic_samples import RECIPES, band, tactile

ASSETS = ROOT / "assets/haptics"


class SampleTests(unittest.TestCase):
    def test_original_sources_have_licenses_and_match_hashes(self):
        sources = json.loads((ASSETS / "SOURCES.json").read_text(encoding="utf8"))["sources"]
        self.assertEqual(len(sources), 4)
        for source in sources:
            self.assertIn(source["license"], ("CC0-1.0", "CC-BY-3.0"))
            self.assertTrue(source["author"] and source["page"] and source["license_url"])
            self.assertEqual(hashlib.sha256((ROOT / source["file"]).read_bytes()).hexdigest(), source["sha256"])

    def test_five_wavs_are_valid_bounded_and_reproducibly_identified(self):
        report = json.loads((ASSETS / "BAKE.json").read_text())
        self.assertEqual(set(report), set(RECIPES))
        for name, info in report.items():
            path = ASSETS / (name + ".wav")
            rate, frames = read_wav(path, converted=True)
            values = np.asarray(frames)
            with self.subTest(name=name):
                self.assertEqual(rate, 48000)
                self.assertTrue(.02 < len(frames) / rate <= 6)
                self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), info["sha256"])
                self.assertLessEqual(np.max(np.abs(values)), .721)
                self.assertGreater(np.sqrt(np.mean(values ** 2)), .015)
                self.assertLess(np.max(np.abs(values.mean(axis=0))), .002)
                self.assertEqual(frames[0], (0, 0))
                self.assertEqual(frames[-1], (0, 0))
                spectrum = np.abs(np.fft.rfft(values, axis=0)) ** 2
                frequencies = np.fft.rfftfreq(len(values), 1 / rate)
                self.assertLess(spectrum[frequencies > 1000].sum() / spectrum.sum(), .01)

    def test_named_recordings_and_procedural_comparison_are_independent(self):
        for kind, name in zip(KINDS[:-1], list(RECIPES)[:4]):
            with self.subTest(kind=kind):
                voice = Voice(dict(kind=kind, path=str(ASSETS / (name + ".wav"))), .5, .5)
                self.assertIsNotNone(voice.wav)
                self.assertIsNone(voice.material)
                fallback = Voice(dict(kind=kind, path=""), .5, .5)
                self.assertIsNone(fallback.wav)
                self.assertIsNotNone(fallback.material)
        root = Voice(dict(kind="Root Friction", path=str(ASSETS / "root_friction.wav")), 0, .8)
        self.assertTrue(all(root.sample() == [0, 0] for _ in range(2400)))

    def test_recording_mix_retains_output_safety(self):
        mixer = TextureMixer()
        mixer.start(dict(textures=[dict(kind="Water Flow", path=str(ASSETS / "water_flow.wav")),
                                   dict(kind="Root Friction", path=str(ASSETS / "root_friction.wav"))],
                         strength=1, mix=.5, seconds=.2))
        frames = list(struct.iter_unpack("<hhhh", mixer.render(10000)))
        self.assertTrue(all(a == b == 0 for a, b, _l, _r in frames))
        self.assertLessEqual(max(abs(v) for frame in frames for v in frame), round(LIMIT * 32767))
        self.assertEqual(frames[-1], (0, 0, 0, 0))

    def test_converter_rejects_silent_sources(self):
        with self.assertRaises(ValueError):
            tactile(np.zeros((4800, 2)), 48000, RECIPES["water_flow"])

    def test_faithful_water_preserves_waveform_timing_and_stereo_balance(self):
        rate = 48000
        t = np.arange(rate) / rate
        shape = .35 + .65 * np.exp(-((t - .35) / .06) ** 2)
        mono = shape * sum(amplitude * np.sin(2 * np.pi * hz * t)
                           for hz, amplitude in ((70, .09), (240, .06), (480, .05), (1100, .04)))
        signal = np.column_stack((mono, mono * .45))
        for name in ("water_flow", "water_turbulence", "water_splash"):
            recipe = RECIPES[name]
            pcm, info = tactile(signal, rate, recipe)
            reference = band(signal, rate, recipe["low"], recipe["high"])
            crop = slice(1440, -1440)
            with self.subTest(name=name):
                self.assertEqual(len(pcm), len(signal))
                self.assertGreater(np.corrcoef(reference[crop].ravel(), pcm[crop].ravel())[0, 1], .999)
                self.assertGreater(info["source_band_correlation"], .999)
                self.assertLessEqual(np.max(np.abs(pcm[:, 1].astype(float) - .45 * pcm[:, 0])), 1)

    def test_water_no_longer_uses_frequency_translation_or_envelope_repainting(self):
        rng = np.random.default_rng(42)
        signal = rng.normal(0, .05, (48000, 2))
        recipe = RECIPES["water_flow"]
        with patch("bake_haptic_samples.envelope", side_effect=AssertionError("extra envelope")):
            faithful, _ = tactile(signal, 48000, recipe)
        legacy = dict(source="stream1.ogg", low=22, high=280, center=1000, detail=.25,
                      attack=.03, release=.14, rms=.22, stretch=1)
        previous, _ = tactile(signal, 48000, legacy)
        reference = band(signal, 48000, recipe["low"], recipe["high"])[1440:-1440].ravel()
        new_corr = np.corrcoef(reference, faithful[1440:-1440].ravel())[0, 1]
        old_corr = np.corrcoef(reference, previous[1440:-1440].ravel())[0, 1]
        self.assertGreater(new_corr, old_corr + .05)

    def test_water_only_rebuild_preserves_nonwater_assets(self):
        old = json.loads((ASSETS / "water_before_fidelity/BAKE.json").read_text())
        current = json.loads((ASSETS / "BAKE.json").read_text())
        for name in ("root_friction", "predator_disturbance"):
            self.assertEqual(current[name], old[name])
        for name in ("water_flow", "water_turbulence", "water_splash"):
            self.assertGreater(current[name]["source_band_correlation"], .999)

    def test_real_recordings_have_stronger_output_without_changing_assets(self):
        for name in RECIPES:
            descriptor = dict(kind="WAV", path=str(ASSETS / (name + ".wav")))
            def render(gain, ceiling):
                mixer = TextureMixer()
                mixer.start(dict(textures=[descriptor, descriptor], mix=0, strength=1,
                                 output_gain=gain, seconds=.5, fade_in=.02, fade_out=.02))
                with patch("haptic_pcm.LIMIT", ceiling):
                    return np.frombuffer(mixer.render(24000), dtype="<i2").reshape(-1, 4)[:, 2:].astype(float)
            # Old 0.35*tanh(v) is exactly gain=.35 with ceiling=.35 in the new law.
            before, after = render(.35, .35), render(3, LIMIT)
            with self.subTest(name=name):
                self.assertGreater(np.sqrt(np.mean(after ** 2)), 5 * np.sqrt(np.mean(before ** 2)))
                self.assertLessEqual(np.max(np.abs(after)), round(LIMIT * 32767))

    def test_output_gain_zero_and_invalid_values(self):
        descriptor = dict(kind="Water Flow")
        mixer = TextureMixer()
        mixer.start(dict(textures=[descriptor, descriptor], output_gain=0))
        self.assertEqual(mixer.render(4800), bytes(4800 * 8))
        for value in (-1, 4.1, float("nan"), True):
            with self.assertRaises(ValueError):
                TextureMixer().start(dict(textures=[descriptor, descriptor], output_gain=value))

    def test_output_gain_changes_crossfade_instead_of_cutting_old_voice(self):
        descriptor = dict(kind="WAV", path=str(ASSETS / "water_flow.wav"))
        command = dict(textures=[descriptor, descriptor], seconds=1, crossfade=.1)
        mixer = TextureMixer()
        mixer.start(dict(command, output_gain=1))
        mixer.render(4800)
        mixer.start(dict(command, output_gain=0))
        self.assertNotEqual(mixer.render(480), bytes(480 * 8))
        mixer.render(4800)
        self.assertEqual(mixer.render(480), bytes(480 * 8))


if __name__ == "__main__":
    unittest.main()
