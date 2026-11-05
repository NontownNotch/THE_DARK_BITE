"""Bounded PCM validation/conversion and off-Godot-thread texture composition."""
import array
import math
import random
import struct
import wave
from pathlib import Path
from haptic_materials import Material

RATE = 48000
MAX_SECONDS = 6.0
LIMIT = 0.85
KINDS = ("Water Flow", "Root Friction", "Water Turbulence", "Predator Disturbance", "WAV")


def number(data, key, low, high, default):
    value = data.get(key, default)
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value) or not low <= value <= high:
        raise ValueError("Invalid " + key)
    return float(value)


def read_wav(path, converted=False):
    path = Path(path)
    if path.suffix.lower() != ".wav" or path.stat().st_size > 2400000:
        raise ValueError("WAV only, at most 2.4 MB")
    with wave.open(str(path), "rb") as wav:
        rate, channels, frames = wav.getframerate(), wav.getnchannels(), wav.getnframes()
        if (wav.getcomptype() != "NONE" or wav.getsampwidth() != 2 or channels not in (2, 4)
                or not 3000 <= rate <= 192000 or not 0 < frames <= MAX_SECONDS * rate
                or (converted and rate != RATE)):
            raise ValueError("Need PCM16 stereo/quad <=6s; playback requires 48000Hz; use --convert")
        raw = wav.readframes(frames)
        if len(raw) != frames * channels * 2:
            raise ValueError("Truncated WAV")
    samples = list(struct.iter_unpack("<" + "h" * channels, raw))
    if channels == 4 and any(abs(v) > 1 for frame in samples for v in frame[:2]):
        raise ValueError("Quad WAV channels 1/2 must be silent (haptics-only export)")
    return rate, [(frame[-2] / 32768.0, frame[-1] / 32768.0) for frame in samples]


def convert(source, target, rate=RATE):
    """Offline windowed-sinc anti-alias filter, tactile bandwidth <=600Hz.

    Target 3000 is for an explicitly selected future native backend, never USB playback.
    No naive dropping of 48kHz samples into a 3kHz frame API.
    """
    if rate not in (3000, RATE) or Path(source).resolve() == Path(target).resolve():
        raise ValueError("New target path; rate must be 3000 or 48000")
    source_rate, samples = read_wav(source)
    cutoff = min(600.0, 0.45 * min(source_rate, rate)) / source_rate
    radius = max(32, math.ceil(4 * source_rate / min(rate, 3000)))
    output = []
    for i in range(round(len(samples) * rate / source_rate)):
        position = i * source_rate / rate
        center = int(position)
        left = right = weight = 0.0
        for j in range(max(0, center - radius), min(len(samples), center + radius + 1)):
            x = j - position
            sinc = 2 * cutoff if abs(x) < 1e-10 else math.sin(2 * math.pi * cutoff * x) / (math.pi * x)
            kernel = sinc * (0.5 + 0.5 * math.cos(math.pi * x / (radius + 1)))
            left += samples[j][0] * kernel
            right += samples[j][1] * kernel
            weight += kernel
        output.append((left / weight, right / weight))
    peak = max(abs(v) for frame in output for v in frame)
    gain = min(1.0, 0.8 / max(peak, 1e-12))
    with wave.open(str(target), "wb") as wav:
        wav.setparams((2, 2, rate, 0, "NONE", "not compressed"))
        wav.writeframes(b"".join(struct.pack("<hh", *(round(v * gain * 32767) for v in frame)) for frame in output))


class Voice:
    def __init__(self, spec, speed, roughness, looping=False):
        self.kind = spec.get("kind")
        if self.kind not in KINDS:
            raise ValueError("Unknown texture")
        self.hz = number(spec, "frequency", 20, 450, 90)
        self.gain = number(spec, "gain", 0, 1, 0.5)
        self.rough = number(spec, "roughness", 0, 1, 0.3) * roughness
        self.position = 0
        self.low = [0.0, 0.0]
        self.dc = [0.0, 0.0]
        path = spec.get("path", "")
        self.wav = read_wav(path, converted=True)[1] if self.kind == "WAV" or path else None
        self.looping = looping
        self.seam = min(round(RATE * .12), len(self.wav) // 4) if self.wav is not None else 0
        if looping and (self.wav is None or self.seam < 1):
            raise ValueError("Environment requires a loopable PCM recording")
        self.material = None if self.wav is not None else Material(
            self.kind, self.hz, speed, self.rough, seed=random.getrandbits(64))
        self.motion_gain, self.low_alpha = 1.0, .061
        if self.wav is not None and self.kind != "WAV":
            # Named recording textures retain motion/roughness controls; no live resampling.
            self.motion_gain = {"Root Friction": math.sqrt(speed), "Water Flow": .75 + .25 * speed,
                                "Water Turbulence": .25 + .75 * speed}.get(self.kind, 1.0)
            cutoff = {"Water Flow": 230, "Root Friction": 260,
                      "Water Turbulence": 280, "Predator Disturbance": 120}[self.kind]
            self.low_alpha = 1 - math.exp(-math.tau * (cutoff + 160 * self.rough) / RATE)
            if self.kind in ("Water Flow", "Water Turbulence"):
                self.low_alpha = 1.0 # Baked water is already band-limited; preserve its original detail.

    def sample(self):
        if self.looping and self.position >= len(self.wav):
            self.position = self.seam # Head already heard in the tail/head overlap.
        self.position += 1
        pair = [0.0, 0.0]
        source = self.material.sample() if self.material is not None else (0, 0)
        for ch in range(2):
            if self.wav is not None:
                value = self.wav[self.position - 1][ch] if self.position <= len(self.wav) else 0.0
                if self.looping:
                    head = self.position - 1 - (len(self.wav) - self.seam)
                    if head >= 0:
                        phase = head / self.seam * math.pi / 2
                        value = value * math.cos(phase) + self.wav[head][ch] * math.sin(phase)
                else:
                    value *= max(0, min(1, (self.position - 1) / 480, (len(self.wav) - self.position) / 480))
            else:
                value = source[ch]
            self.dc[ch] += 0.0013 * (value - self.dc[ch])  # ~10Hz highpass
            self.low[ch] += self.low_alpha * (value - self.dc[ch] - self.low[ch])
            pair[ch] = self.low[ch] * self.gain * self.motion_gain
        return pair


class TextureMixer:
    def __init__(self):
        self.current = self.previous = None
        self.age = self.cross_age = 0

    def start(self, command):
        # Reject rapid re-entry while crossfading; never abruptly discard an audible mix.
        if self.previous is not None:
            return False
        textures = command.get("textures")
        if not isinstance(textures, list) or len(textures) != 2 or not all(isinstance(s, dict) for s in textures):
            raise ValueError("Exactly two texture descriptors required")
        speed = number(command, "speed", 0, 1, 0.5)
        rough = number(command, "roughness", 0, 1, 0.5)
        setting = {key: number(command, key, lo, hi, default) for key, lo, hi, default in [
            ("strength", 0, 1, .25), ("output_gain", 0, 4, 3),
            ("mix", 0, 1, .5), ("left", 0, 1, 1), ("right", 0, 1, 1),
            ("seconds", .2, MAX_SECONDS, 3), ("fade_in", .02, 1, .15),
            ("fade_out", .02, 1, .3), ("crossfade", .02, 1, .2)]}
        setting["voices"] = [Voice(s, speed, rough) for s in textures]
        for key in ("fade_in", "fade_out", "crossfade"):
            setting[key] = min(setting[key], setting["seconds"] / 2)
        self.old_envelope = getattr(self, "envelope", 0.0)
        self.previous, self.current = self.current, setting
        self.age = self.cross_age = 0
        return True

    @staticmethod
    def pair(setting):
        a, b = [voice.sample() for voice in setting["voices"]]
        mix = setting["mix"]
        return [(a[ch] * (1 - mix) + b[ch] * mix) * setting["strength"] * setting["output_gain"] * setting[key]
                for ch, key in enumerate(("left", "right"))]

    def render(self, frames):
        output = array.array("h")
        for _ in range(frames):
            pair = [0.0, 0.0]
            if self.current is not None:
                setting = self.current
                t = self.age / RATE
                envelope = max(0, min(1, t / setting["fade_in"], (setting["seconds"] - t) / setting["fade_out"]))
                pair = [v * envelope for v in self.pair(setting)]
                if self.previous is not None:
                    f = min(1, self.cross_age / (RATE * setting["crossfade"]))
                    old = self.pair(self.previous)
                    pair = [old[ch] * (1 - f) * self.old_envelope + pair[ch] * f for ch in range(2)]
                    self.cross_age += 1
                    if f >= 1:
                        self.previous = None
                self.age += 1
                self.envelope = envelope
                if self.age >= setting["seconds"] * RATE:
                    self.current = self.previous = None
            output.extend((0, 0, *(round(LIMIT * math.tanh(v / LIMIT) * 32767) for v in pair)))
        return output.tobytes()  # Windows host is little-endian; first two channels always zero.

    def stop(self):
        self.current = self.previous = None
