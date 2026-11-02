"""Local-only Pose Landmarker -> UDP v1. --simulate needs only Python 3.11."""
import argparse
import json
import math
from pathlib import Path
import socket
import time


class IntentFilter:
    def __init__(self, config):
        self.c = config
        self.neutral = self.smooth = self.last_time = None
        self.samples = []
        self.side = self.pending = 0
        self.since = 0.0

    def update(self, center, quality, now):
        valid = (center is not None and math.isfinite(center) and
                 0 <= center <= 1 and math.isfinite(quality) and quality >= self.c.quality)
        gap = self.last_time is None or now - self.last_time > self.c.max_age
        dt = 0 if gap else now - self.last_time
        self.last_time = now
        if not valid or gap:
            self.smooth = None
            self.side = self.pending = 0
            self.samples.clear()
        if not valid:
            return 0, False
        if self.neutral is None:
            self.samples.append((now, center))
            values = [value for _, value in self.samples]
            if max(values) - min(values) > self.c.calibration_jitter:
                self.samples = [(now, center)]
            if now - self.samples[0][0] < self.c.calibration_seconds:
                return 0, False
            self.neutral = sum(value for _, value in self.samples) / len(self.samples)
            self.samples.clear()
        delta = (center - self.neutral) * (-1 if self.c.mirror else 1)
        alpha = 1 - math.exp(-dt / self.c.smoothing)
        self.smooth = delta if self.smooth is None else self.smooth + alpha * (delta - self.smooth)
        target = 0
        if abs(self.smooth) >= self.c.deadzone:
            target = 1 if self.smooth > 0 else -1
        elif self.side * self.smooth > self.c.release:
            target = self.side
        if target != self.pending:
            self.pending, self.since = target, now
        if now - self.since >= self.c.hold:
            self.side = target
        return self.side, True


def arguments(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--simulate', action='store_true')
    p.add_argument('--duration', type=float, default=0, help='seconds; 0 runs until Q/Ctrl+C')
    p.add_argument('--camera', type=int, default=0)
    p.add_argument('--model', type=Path, default=Path(__file__).parent / 'models/pose_landmarker.task')
    p.add_argument('--mirror', action=argparse.BooleanOptionalAction, default=True)
    for name, default in [('hz', 15), ('deadzone', .08), ('release', .05), ('hold', .15),
                          ('smoothing', .12), ('quality', .6), ('max-age', .25),
                          ('calibration-seconds', .5), ('calibration-jitter', .02)]:
        p.add_argument('--' + name, type=float, default=default)
    c = p.parse_args(argv)
    if (not all(math.isfinite(v) for v in vars(c).values() if type(v) is float) or
            not 10 <= c.hz <= 20 or not 0 <= c.release < c.deadzone <= 1 or
            not 0 <= c.quality <= 1 or min(c.hold, c.smoothing, c.max_age,
                                         c.calibration_seconds, c.calibration_jitter) <= 0 or c.duration < 0):
        p.error('invalid thresholds, duration, or Hz (10..20)')
    return c


def key_pressed():
    # Terminal focus is required; the project targets Windows 11.
    try:
        import msvcrt
        return msvcrt.getwch().lower() if msvcrt.kbhit() else ''
    except ImportError:
        return ''


def camera_samples(c):
    if not c.model.is_file():
        raise RuntimeError(f'Missing model: {c.model}. See bridge/README.md official download.')
    try:
        import cv2
        import mediapipe as mp
        from mediapipe.tasks.python import vision
    except ImportError as exc:
        raise RuntimeError('Missing dependency; see bridge/README.md installation steps.') from exc
    options = vision.PoseLandmarkerOptions(
        base_options=mp.tasks.BaseOptions(model_asset_path=str(c.model)),
        running_mode=vision.RunningMode.VIDEO, num_poses=1,
        min_pose_detection_confidence=c.quality, min_pose_presence_confidence=c.quality,
        min_tracking_confidence=c.quality)
    cap = cv2.VideoCapture(c.camera)
    try:
        if not cap.isOpened():
            raise RuntimeError('Camera unavailable. Check Windows camera privacy/other camera apps.')
        with vision.PoseLandmarker.create_from_options(options) as landmarker:
            timestamp = -1
            while True:
                captured = time.monotonic()
                ok, frame = cap.read()
                center, quality = None, 0.0
                if ok:
                    timestamp = max(timestamp + 1, int(captured * 1000))
                    image = mp.Image(image_format=mp.ImageFormat.SRGB,
                                     data=cv2.cvtColor(frame, cv2.COLOR_BGR2RGB))
                    result = landmarker.detect_for_video(image, timestamp)
                    if result.pose_landmarks:
                        shoulders = result.pose_landmarks[0][11:13]
                        if all(0 <= s.x <= 1 and 0 <= s.y <= 1 for s in shoulders):
                            center = sum(s.x for s in shoulders) / 2
                            quality = min(min(s.visibility or 0, s.presence or 0) for s in shoulders)
                if time.monotonic() - captured > c.max_age:
                    center, quality = None, 0.0
                yield center, quality
    finally:
        cap.release()


def simulated_samples():
    start = time.monotonic()
    while True:
        elapsed = time.monotonic() - start
        # Stable calibration, physical left, neutral, right, invalid, neutral.
        phase = int(max(0, elapsed - 1)) % 6
        yield (.5 if elapsed < 1 else [.68, .5, .32, .5, None, .5][phase]), (0 if phase == 4 else 1)


def main():
    c = arguments()
    tracker = IntentFilter(c)
    samples = simulated_samples() if c.simulate else camera_samples(c)
    start, seq = time.monotonic(), 0
    print('C/R: calibrate (hold neutral 0.5s); M: mirror; Q: quit. Focus this terminal.', flush=True)
    print(f'UDP 127.0.0.1:5055, mirror={c.mirror}, target={c.hz:g}Hz; calibrating...', flush=True)
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sender:
            while not c.duration or time.monotonic() - start < c.duration:
                tick = time.monotonic()
                key = key_pressed()
                if key == 'q':
                    break
                if key == 'm':
                    c.mirror = not c.mirror
                    print(f'mirror={c.mirror}; recalibrating...', flush=True)
                if key in ('c', 'r', 'm'):
                    tracker = IntentFilter(c)
                center, quality = next(samples)
                side, valid = tracker.update(center, quality, time.monotonic())
                packet = dict(v=1, seq=seq, side=side, valid=valid, quality=round(quality, 3))
                sender.sendto(json.dumps(packet, allow_nan=False).encode(), ('127.0.0.1', 5055))
                print(json.dumps(packet) + (' CALIBRATING' if tracker.neutral is None else ''), flush=True)
                seq += 1
                time.sleep(max(0, 1 / c.hz - (time.monotonic() - tick)))
    except KeyboardInterrupt:
        pass
    except (RuntimeError, OSError, ValueError) as exc:
        print(f'ERROR: {exc}', flush=True)
        return 1
    finally:
        samples.close()
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
