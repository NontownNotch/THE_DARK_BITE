"""Offline licensed-audio -> bounded tactile WAV; existing NumPy + Godot only.

No network, playback or hardware API. Runtime remains Python stdlib.
Frequency translation maps otherwise inaudible-to-touch detail into the tactile band;
temporal structure and stereo balance come from the actual source recording/SFX.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import wave
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "assets/haptics"
RATE = 48000
RECIPES = {
    "water_flow": dict(source="stream1.ogg", offset=2, seconds=5.5, low=14, high=600,
                       faithful=True, peak=.72, fade=.005, rms=.22, stretch=1),
    "root_friction": dict(source="wood_rubbing_preview.mp3", offset=0, seconds=5.5, low=28, high=420,
                          center=1600, detail=.5, attack=.004, release=.055, rms=.22, stretch=1),
    "water_turbulence": dict(source="waterfall1.ogg", offset=.5, seconds=5.5, low=18, high=600,
                            faithful=True, peak=.72, fade=.005, rms=.24, stretch=1),
    "predator_disturbance": dict(source="splash_07.ogg", offset=0, seconds=3.6, low=18, high=160,
                                center=700, detail=.18, attack=.045, release=.32, rms=.24, stretch=1.6),
    "water_splash": dict(source="splash_07.ogg", offset=0, seconds=5.5, low=18, high=600,
                         faithful=True, peak=.72, fade=.005, rms=.24, stretch=1),
}


def band(signal, rate, low, high):
    """Zero-padded FFT band shaping; hard stop above 700Hz before any resampling."""
    pad = round(rate * .25)
    size = 1 << (len(signal) + 2 * pad - 1).bit_length()
    padded = np.pad(signal, ((pad, size - pad - len(signal)), (0, 0)))
    frequencies = np.fft.rfftfreq(size, 1 / rate)
    response = (frequencies ** 2 / (frequencies ** 2 + low ** 2)
                / np.sqrt(1 + (frequencies / high) ** 8))
    response[frequencies > min(700, high * 2)] = 0
    spectrum = np.fft.rfft(padded, axis=0) * response[:, None]
    return np.fft.irfft(spectrum, n=size, axis=0)[pad:pad + len(signal)]


def envelope(signal, rate, attack, release):
    stride = max(1, round(rate / 1000))
    count = (len(signal) + stride - 1) // stride
    padded = np.pad(signal ** 2, ((0, count * stride - len(signal)), (0, 0)))
    rms = np.sqrt(padded.reshape(count, stride, 2).mean(axis=1))
    state = np.zeros(2)
    coefficients = (np.exp(-stride / (attack * rate)), np.exp(-stride / (release * rate)))
    for i, target in enumerate(rms):
        coefficient = np.where(target > state, coefficients[0], coefficients[1])
        state = coefficient * state + (1 - coefficient) * target
        rms[i] = state
    positions = np.arange(len(signal)) / stride
    return np.column_stack([np.interp(positions, np.arange(count), rms[:, ch]) for ch in range(2)])


def tactile(signal, rate, recipe, previous=None):
    if not np.isfinite(signal).all() or len(signal) < rate * .02:
        raise ValueError("Invalid decoded recording")
    signal = signal - signal.mean(axis=0)
    low, high = recipe["low"], recipe["high"]
    body = band(signal, rate, low, high)
    faithful = recipe.get("faithful", False)
    if np.max(np.abs(signal)) < 1e-6:
        raise ValueError("Silent recording cannot be normalized")
    shaped = body
    if not faithful:
        oscillator = np.cos(2 * np.pi * (recipe["center"] - 160) * np.arange(len(signal)) / rate)
        detail = band(signal * oscillator[:, None] * 2, rate, low, high)
        env = envelope(signal, rate, recipe["attack"], recipe["release"])
        reference = float(np.percentile(env, 95))
        if reference < 1e-6:
            raise ValueError("Silent recording cannot be normalized")
        shaped = (1 - recipe["detail"]) * body + recipe["detail"] * detail
        shared_envelope = np.sqrt(np.mean(env ** 2, axis=1, keepdims=True))
        shaped *= .3 + .7 * np.clip(shared_envelope / reference, 0, 1.4)
    # Strict band limit precedes interpolation; reshape time only for heavy pressure proxy.
    frames = min(RATE * 6, round(len(signal) * RATE / rate * recipe["stretch"]))
    positions = np.arange(frames) * rate / RATE / recipe["stretch"]
    output = np.column_stack([np.interp(positions, np.arange(len(signal)), shaped[:, ch]) for ch in range(2)])
    if not faithful:
        output = band(output, RATE, low, high)
    level = float(np.sqrt(np.mean(output ** 2)))
    gain = min(64, recipe["rms"] / max(level, 1e-9))  # Shared stereo normalization, max +36dB.
    correlation = {}
    if faithful:
        gain = min(gain, recipe["peak"] / max(float(np.max(np.abs(output))), 1e-9))
        # Single constant gain preserves source waveform, stereo ratio and natural dynamics.
        reference = output.copy()
        output *= gain
        crop = max(1, round(RATE * .03))
        def correlate(candidate):
            count = min(len(reference), len(candidate))
            edge = min(crop, max(1, count // 4))
            return float(np.corrcoef(reference[edge:count-edge].ravel(), candidate[edge:count-edge].ravel())[0, 1])
        if previous is not None:
            correlation["previous_source_band_correlation"] = correlate(previous)
    else:
        output = .72 * np.tanh(output * gain / .72)
    fade = min(round(RATE * recipe.get("fade", .03)), frames // 2)
    output[:fade] *= np.linspace(0, 1, fade)[:, None]
    output[-fade:] *= np.linspace(1, 0, fade)[:, None]
    pcm = np.rint(output * 32767).astype("<i2")
    if faithful:
        correlation["source_band_correlation"] = correlate(pcm.astype(float) / 32768)
    return pcm, dict(seconds=frames / RATE, gain=gain, rms=float(np.sqrt(np.mean(output ** 2))),
                     peak=float(np.max(np.abs(output))), dc=float(np.max(np.abs(output.mean(axis=0)))), **correlation)


def bake(godot, replace=False, only=None):
    report_path = ASSETS / "BAKE.json"
    report = json.loads(report_path.read_text()) if report_path.exists() else {}
    sources = json.loads((ASSETS / "SOURCES.json").read_text(encoding="utf8"))["sources"]
    expected = {Path(source["file"]).name: source["sha256"] for source in sources}
    with tempfile.TemporaryDirectory(prefix="dark-bite-haptic-") as temp:
        for name, recipe in RECIPES.items():
            if only and name not in only:
                continue
            target = ASSETS / (name + ".wav")
            if target.exists() and not replace:
                raise FileExistsError("Use --replace only for these generated WAVs: " + str(target))
            decoded = Path(temp) / (name + ".wav")
            source = ASSETS / "sources" / recipe["source"]
            if hashlib.sha256(source.read_bytes()).hexdigest() != expected[recipe["source"]]:
                raise ValueError("Source checksum mismatch: " + str(source))
            process = subprocess.run([godot, "--headless", "--path", str(ROOT), "--script",
                                      "res://tools/decode_haptic_source.gd", "--", str(source), str(decoded),
                                      str(recipe["offset"]), str(recipe["seconds"])], capture_output=True, text=True)
            if process.returncode or not decoded.exists():
                raise RuntimeError(process.stdout + process.stderr)
            with wave.open(str(decoded), "rb") as wav:
                if (wav.getnchannels(), wav.getsampwidth()) != (2, 2):
                    raise ValueError("Decoder must emit stereo PCM16")
                rate = wav.getframerate()
                signal = np.frombuffer(wav.readframes(wav.getnframes()), dtype="<i2").reshape(-1, 2) / 32768
            previous = None
            if recipe.get("faithful") and target.exists():
                with wave.open(str(target), "rb") as wav:
                    previous = np.frombuffer(wav.readframes(wav.getnframes()), dtype="<i2").reshape(-1, 2) / 32768
            pcm, stats = tactile(signal, rate, recipe, previous)
            with wave.open(str(target), "wb") as wav:
                wav.setparams((2, 2, RATE, 0, "NONE", "not compressed"))
                wav.writeframes(pcm.tobytes())
            report[name] = dict(recipe=recipe, decoded_rate=rate, **stats,
                                sha256=hashlib.sha256(target.read_bytes()).hexdigest())
    report_path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", required=True, help="Existing trusted Godot executable")
    parser.add_argument("--replace", action="store_true", help="Regenerate only the five known derived WAVs")
    parser.add_argument("--only", nargs="+", choices=RECIPES, help="Rebuild only named samples; preserve other WAVs/metadata")
    args = parser.parse_args()
    bake(args.godot, args.replace, args.only)
