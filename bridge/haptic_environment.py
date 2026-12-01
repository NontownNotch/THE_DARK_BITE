"""Continuous environmental PCM and a streamed movement recording."""
import array
import json
import math
import struct
import wave
from pathlib import Path
from haptic_pcm import LIMIT, RATE, Voice, number

CONTROL_LEASE = .35
RESPONSE = .15
MOVEMENT_OUTPUT_SCALE = 0.5
MOVEMENT_WAV = (Path(__file__).resolve().parents[1] / "assets" / "haptics" / "raw"
                / "NOX_Footsteps_Water_Run_Loop_42spm_Soft_Long_CalmStream_120s-haptics-stereo.wav")


class EnvironmentMixer:
    def __init__(self):
        self.current = None
        self.voices = []
        self.signature = ""
        self.weights = [0.0, 0.0, 0.0]
        self.target = [0.0, 0.0, 0.0]
        self.deadline = 0.0
        self.movement_wav = None

    def update(self, command, now):
        if "movement" in command:
            self._update_movement(command, now)
            return
        if self.current == "movement":
            self.stop()
        target = [number(command, key, 0, high, default)
                  for key, high, default in (("water", 1, 0), ("friction", 1, 0), ("output_gain", 4, 3))]
        if any(target[:2]):
            specs = command.get("textures")
            if not isinstance(specs, list) or len(specs) != 2 or not all(isinstance(s, dict) for s in specs):
                raise ValueError("Environment needs two recording textures")
            signature = json.dumps(specs, sort_keys=True)
            if signature != self.signature:
                voices = [Voice(spec, 1, .5, looping=True) for spec in specs]
                self.voices, self.signature = voices, signature
            if self.current is None:
                for voice in self.voices:
                    voice.position = 0
                    voice.dc = [0.0, 0.0]
                    voice.low = [0.0, 0.0]
                self.current = True
        self.target = target
        self.deadline = now + CONTROL_LEASE

    def _update_movement(self, command, now):
        speed = number(command, "movement", 0, 1, 0)
        gain = number(command, "output_gain", 0, 4, 3)
        if self.current != "movement":
            if not speed:
                return
            if self.movement_wav is None:
                try:
                    wav = wave.open(str(MOVEMENT_WAV), "rb")
                except (EOFError, wave.Error) as error:
                    raise ValueError("Invalid movement WAV") from error
                if ((wav.getnchannels(), wav.getsampwidth(), wav.getframerate()) != (2, 2, RATE)
                        or wav.getnframes() <= 0):
                    wav.close()
                    raise ValueError("Movement WAV must be stereo PCM16 at 48 kHz")
                self.movement_wav = wav
            self.stop()
            self.current = "movement"
        self.target = [speed, 0.0, gain]
        self.deadline = now + CONTROL_LEASE

    def align_movement(self, frame, queued_frames, tolerance):
        if self.current != "movement":
            return
        wav = self.movement_wav
        total = wav.getnframes()
        if type(frame) is not int or not 0 <= frame < total:
            raise ValueError("Invalid movement sample frame")
        desired = (frame + queued_frames) % total
        lead = (desired - wav.tell()) % total
        if min(lead, total - lead) > tolerance:
            wav.setpos(desired)

    def tick(self, now):
        if now >= self.deadline:
            self.target[0] = self.target[1] = 0.0

    def render(self, frames):
        if self.current == "movement":
            return self._render_movement(frames)
        output = array.array("h")
        for _ in range(frames):
            self._advance_weights()
            pair = [0.0, 0.0]
            if self.current is not None:
                water, roots = [voice.sample() for voice in self.voices]
                pair = [(water[ch] * self.weights[0] + roots[ch] * self.weights[1]) * self.weights[2]
                        for ch in range(2)]
                if self.weights[0] == self.weights[1] == self.target[0] == self.target[1] == 0:
                    self.current = None
            output.extend((0, 0, *(round(LIMIT * math.tanh(v / LIMIT) * 32767) for v in pair)))
        return output.tobytes()

    def _advance_weights(self):
        for i, maximum in enumerate((1, 1, 4)):
            step = maximum / (RATE * RESPONSE)
            self.weights[i] += max(-step, min(step, self.target[i] - self.weights[i]))

    def _render_movement(self, frames):
        output = array.array("h")
        wav = self.movement_wav
        while frames:
            count = min(frames, wav.getnframes() - wav.tell())
            pcm = wav.readframes(count)
            if len(pcm) != count * 4:
                raise ValueError("Truncated movement WAV")
            for left, right in struct.iter_unpack("<hh", pcm):
                self._advance_weights()
                scale = self.weights[0] * self.weights[2]
                output.extend((0, 0, self._pcm16(left * scale), self._pcm16(right * scale)))
            frames -= count
            if wav.tell() == wav.getnframes():
                wav.rewind()
        if self.weights[0] == self.target[0] == 0.0:
            self.current = None
        return output.tobytes()

    @staticmethod
    def _pcm16(value):
        limited = max(-32768, min(32767, round(value)))
        return round(limited * MOVEMENT_OUTPUT_SCALE)

    def stop(self):
        self.current = None
        self.weights = [0.0, 0.0, 0.0]
        self.target = [0.0, 0.0, 0.0]

    def close(self):
        self.stop()
        if self.movement_wav is not None:
            self.movement_wav.close()
            self.movement_wav = None
