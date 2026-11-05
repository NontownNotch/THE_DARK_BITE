"""Cached continuous two-layer PCM, additive weights and an independent control lease."""
import array
import json
import math
from haptic_pcm import LIMIT, RATE, Voice, number

CONTROL_LEASE = .35
RESPONSE = .15


class EnvironmentMixer:
    def __init__(self):
        self.current = None
        self.voices = []
        self.signature = ""
        self.weights = [0.0, 0.0, 0.0]
        self.target = [0.0, 0.0, 0.0]
        self.deadline = 0.0

    def update(self, command, now):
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

    def tick(self, now):
        if now >= self.deadline:
            self.target[0] = self.target[1] = 0.0

    def render(self, frames):
        output = array.array("h")
        for _ in range(frames):
            for i, maximum in enumerate((1, 1, 4)):
                step = maximum / (RATE * RESPONSE)
                self.weights[i] += max(-step, min(step, self.target[i] - self.weights[i]))
            pair = [0.0, 0.0]
            if self.current is not None:
                water, roots = [voice.sample() for voice in self.voices]
                pair = [(water[ch] * self.weights[0] + roots[ch] * self.weights[1]) * self.weights[2]
                        for ch in range(2)]
                if self.weights[0] == self.weights[1] == self.target[0] == self.target[1] == 0:
                    self.current = None
            output.extend((0, 0, *(round(LIMIT * math.tanh(v / LIMIT) * 32767) for v in pair)))
        return output.tobytes()

    def stop(self):
        self.current = None
        self.weights = [0.0, 0.0, 0.0]
        self.target = [0.0, 0.0, 0.0]
