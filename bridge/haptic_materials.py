"""Original stochastic material cues, not measured water/root recordings.

Pressure fields, spatial stick/slip and damped contact bands run at 3kHz;
sample() interpolates to 48kHz before the existing DC/lowpass/safety stage.
All timing/band presets live here. No hardware calls or external dependencies.
"""
from collections import deque
import math
import random

RATE = 3000
UPSAMPLE = 16
PROFILES = {
    "Water Flow": dict(bands=((.5, .65, .65), (1.15, .7, .42), (2.3, .8, .22)),
                       pressure=.65, events=(.8, 3), attack=.025, decay=.16, delay=.026, coherence=.78),
    "Root Friction": dict(bands=((.28, .85, .55), (.85, 1.1, .55), (1.9, .9, .35)),
                          pressure=2.5, events=(0, 7), attack=.008, decay=.1, delay=.012, coherence=.42),
    "Water Turbulence": dict(bands=((.35, .7, .7), (.9, .75, .55), (2.1, .8, .4)),
                            pressure=3.5, events=(2, 14), attack=.018, decay=.18, delay=.019, coherence=.52),
    "Predator Disturbance": dict(bands=((.65, 1.5, 1), (1.2, 1.1, .65), (2.5, .8, .22)),
                                pressure=.45, events=(.65, .55), attack=.085, decay=.55, delay=.045, coherence=.9),
}


class Band:
    """Unity-peak biquad bandpass: stochastic drive, no looping sine carrier."""
    def __init__(self, hz, q):
        omega = math.tau * max(22, min(500, hz)) / RATE
        alpha = math.sin(omega) / (2 * q)
        self.b = alpha / (1 + alpha)
        self.a1 = -2 * math.cos(omega) / (1 + alpha)
        self.a2 = (1 - alpha) / (1 + alpha)
        self.x1 = self.x2 = self.y1 = self.y2 = 0.0

    def step(self, value):
        result = self.b * (value - self.x2) - self.a1 * self.y1 - self.a2 * self.y2
        self.x2, self.x1 = self.x1, value
        self.y2, self.y1 = self.y1, result
        return result


class Material:
    def __init__(self, kind, hz, speed, roughness, seed=None):
        self.kind, self.speed, self.rough = kind, speed, roughness
        self.profile = p = PROFILES[kind]
        self.rng = random.Random(seed)
        self.pressure_a = math.exp(-math.tau * p["pressure"] / RATE)
        self.pressure_gain = math.sqrt(1 - self.pressure_a ** 2)
        self.attack = 1 - math.exp(-1 / (p["attack"] * RATE))
        self.decay = math.exp(-1 / (p["decay"] * RATE))
        self.pressure = self.event = self.target = self.strain = 0.0
        self.threshold = self.rng.uniform(.012, .038)
        self.until_event = self.rng.uniform(.08, .3)
        self.delay = max(1, round(p["delay"] * RATE))
        self.history = deque([(0.0, 0.0, 0.0)] * (self.delay + 1), maxlen=self.delay + 1)
        self.bands = [[Band(hz * ratio * (.85 + .3 * speed) * (1 - .018 * ch), q)
                       for ratio, q, _weight in p["bands"]] for ch in range(2)]
        self.previous = self.next = (0.0, 0.0)
        self.fraction = UPSAMPLE

    def _fields(self):
        n = self.rng.uniform(-1, 1)
        self.pressure = self.pressure_a * self.pressure + self.pressure_gain * n
        self.until_event -= 1 / RATE
        if self.until_event <= 0:
            rate = self.profile["events"][0] + self.profile["events"][1] * self.speed
            self.target = min(1.8, self.target + self.rng.uniform(.65, 1.15)) if rate else 0
            self.until_event = max(.035, self.rng.expovariate(rate)) if rate else math.inf
        self.event += self.attack * (self.target - self.event)
        self.target *= self.decay
        return math.tanh(self.pressure), self.event

    def _drive(self, pressure, event):
        speed, rough = self.speed, self.rough
        n, grain = self.rng.uniform(-1, 1), self.rng.uniform(-1, 1)
        if self.kind == "Water Flow":
            bed = (.65 + .3 * speed) * (1 + .35 * pressure)
            return (2.8 * n * bed, 1.7 * grain * bed,
                    grain * (.12 + .65 * rough) * (.35 + event))
        if self.kind == "Root Friction":
            # Elastic contact loads with distance, then breaks at an irregular threshold.
            self.strain += speed * (1 + .25 * pressure) / RATE
            catch = self.threshold * (1 + .7 * event)
            kick = 0.0
            if self.strain >= catch:
                kick = -self.rng.uniform(.65, 1.1) * (.4 + .6 * rough)
                self.strain *= self.rng.uniform(.02, .15)
                self.threshold = self.rng.uniform(.009, .04) / (1 + .45 * rough)
            load = min(1, self.strain / catch)
            return (kick * 12 + n * speed * (.35 + event),
                    kick * 8 + grain * speed * (.3 + 2 * rough) * (.2 + load),
                    kick * 4 + grain * speed * rough * (1 + event))
        if self.kind == "Water Turbulence":
            eddy = (.2 + .8 * speed) * (.65 + .35 * pressure + 1.5 * event)
            return (3.4 * n * eddy, 2.4 * grain * eddy,
                    2 * grain * speed * (.2 + rough) * (.35 + event))
        # Broad, slowly rising pressure fronts and a delayed, weaker fine wake.
        front = (.15 + event) * (1 + .25 * pressure)
        return (6 * n * front, 3.5 * grain * front,
                grain * rough * event * .6)

    def _tick(self):
        pressure, event = self._fields()
        drive = self._drive(pressure, event)
        self.history.append(drive)
        pair = []
        for ch in range(2):
            source = drive if ch == 0 else self.history[0]
            value = 0.0
            for index, band in enumerate(self.bands[ch]):
                coherence = self.profile["coherence"]
                # Fine grains differ between grips; large pressure fronts propagate.
                excitation = source[index]
                if ch and index:
                    excitation = coherence * excitation + (1 - coherence) * self.rng.uniform(-1, 1) * abs(source[index])
                value += self.profile["bands"][index][2] * band.step(excitation)
            pair.append(value)
        return pair

    def sample(self):
        if self.fraction == UPSAMPLE:
            self.previous, self.next = self.next, self._tick()
            self.fraction = 0
        f = self.fraction / UPSAMPLE
        self.fraction += 1
        return [a + (b - a) * f for a, b in zip(self.previous, self.next)]
