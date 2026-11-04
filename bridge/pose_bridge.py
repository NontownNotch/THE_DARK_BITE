"""Windows shoulder tracking -> localhost UDP; annotated preview stays local."""
import argparse
from collections import deque
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import math
import os
from pathlib import Path
import queue
import socket
import statistics
import sys
import threading
import time


class IntentFilter:
    """Fixed neutral shoulder width; continuous turn, never integrate position."""
    def __init__(self, config):
        self.c = config
        self.neutral = self.width = None
        self.samples = deque(maxlen=180)
        self.smooth = 0.0
        self.side = 0
        self.valid = self.paused = False
        self.last_capture = self.last_valid = self.last_center = None
        self.jump = None
        self.rejected_jumps = 0
        self.limits = (0.0, 0.0)

    def _invalid(self, now, stale=False):
        self.valid = False
        self.side, self.smooth = 0, 0.0
        if self.neutral is not None and (stale or self.last_valid is None or now - self.last_valid > self.c.lost_seconds):
            self.paused = True
        return 0, False

    def deadzone_for(self, limit):
        # Preserve travel near frame edges while allowing a useful central band.
        return min(self.c.deadzone, limit * .6)

    def update(self, center, quality, now, width=.4, captured=None):
        captured = now if captured is None else captured
        if not math.isfinite(captured) or not 0 <= now - captured <= self.c.max_age:
            return self._invalid(now, stale=True)
        if self.last_capture is not None and captured <= self.last_capture:
            return self.side, self.valid
        self.last_capture = captured
        if self.neutral is not None and self.last_valid is not None and now - self.last_valid > self.c.lost_seconds:
            self.paused = True
        threshold = self.c.quality if self.neutral is None else (
            self.c.tracking_quality if not self.paused and self.last_valid is not None and now - self.last_valid <= self.c.lost_seconds else self.c.reacquire_quality)
        usable = (center is not None and math.isfinite(center) and .005 < center < .995
                  and math.isfinite(width) and .06 < width < .8
                  and math.isfinite(quality) and threshold <= quality <= 1)
        if not usable:
            return self._invalid(now)
        self.paused = False  # A fresh, reacquired observation releases loss pause.
        if self.neutral is None:
            if self.samples and captured - self.samples[-1][0] > .35:
                self.samples.clear()
            self.samples.append((captured, center, width))
            if len(self.samples) < self.c.calibration_samples or captured - self.samples[0][0] < self.c.calibration_seconds:
                return 0, False
            centers, widths = [s[1] for s in self.samples], [s[2] for s in self.samples]
            w0 = statistics.median(widths)
            if statistics.pstdev(centers) / w0 > .08 or statistics.pstdev(widths) / w0 > .12:
                self.samples.clear()
                self.samples.append((captured, center, width))
                return 0, False
            self.neutral, self.width = statistics.median(centers), w0
            low = min(self.c.range_units, .75 * max(1e-6, (self.neutral - w0 / 2 - .005) / w0))
            high = min(self.c.range_units, .75 * max(1e-6, (.995 - self.neutral - w0 / 2) / w0))
            self.limits = (high, low) if self.c.mirror else (low, high)
            self.samples.clear()
        if self.last_center is not None and abs(center - self.last_center) > max(.10, self.width * .65):
            if not (self.jump and 0 < captured - self.jump[0] < .3 and abs(center - self.jump[1]) < self.width * .18):
                self.jump = (captured, center)
                self.rejected_jumps += 1
                return self._invalid(now)
        self.jump = None
        units = (center - self.neutral) / self.width * (-1 if self.c.mirror else 1)
        limit = self.limits[1] if units > 0 else self.limits[0]
        dead = self.deadzone_for(limit)
        target = 0.0 if abs(units) <= dead else math.copysign(min(1.0, (abs(units) - dead) / max(1e-7, limit - dead)), units)
        if target == 0.0:
            self.smooth = 0.0  # No residual input from pre-deadzone smoothing; mother retains braking inertia.
        dt = .1 if self.last_valid is None else min(.1, max(0.0, captured - self.last_valid))
        self.smooth += (target - self.smooth) * (1 - math.exp(-dt / self.c.smoothing))
        if abs(self.smooth) < .01:
            self.smooth = 0.0
        self.side = (1 if self.smooth > 0 else -1) if self.smooth else 0
        self.last_valid, self.last_center, self.valid = captured, center, True
        return self.side, True


def arguments(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--simulate', action='store_true')
    p.add_argument('--managed', action='store_true', help='read JSON commands from parent stdin; EOF exits')
    p.add_argument('--preview', action=argparse.BooleanOptionalAction, default=True)
    p.add_argument('--duration', type=float, default=0)
    p.add_argument('--camera', type=int, default=0)
    p.add_argument('--preview-port', type=int, default=0, help='loopback in-memory JPEG preview; 0 uses OpenCV window')
    p.add_argument('--model', type=Path, default=Path(__file__).parent / 'models/pose_landmarker.task')
    p.add_argument('--mirror', action=argparse.BooleanOptionalAction, default=True)
    p.add_argument('--calibration-samples', type=int, default=12)
    for name, default in [('hz', 15), ('deadzone', .12), ('range-units', .25), ('smoothing', .08),
                          ('quality', .6), ('tracking-quality', .4), ('reacquire-quality', .55),
                          ('max-age', .3), ('lost-seconds', .75), ('calibration-seconds', 1.0),
                          ('preview-hz', 5), ('detection-quality', .45)]:
        p.add_argument('--' + name, type=float, default=default)
    c = p.parse_args(argv)
    if (not all(math.isfinite(v) for v in vars(c).values() if type(v) is float) or
            not 10 <= c.hz <= 20 or not 0 < c.range_units <= 1 or not 0 <= c.deadzone < c.range_units or
            not 0 <= c.tracking_quality <= c.reacquire_quality <= c.quality <= 1 or
            not 0 < c.detection_quality <= 1 or not 0 < c.preview_hz <= 15 or c.calibration_samples < 2 or
            min(c.smoothing, c.max_age, c.lost_seconds, c.calibration_seconds) <= 0 or c.duration < 0 or
            not 0 <= c.preview_port <= 65535):
        p.error('invalid thresholds, duration, sample count or Hz')
    return c


class PreviewServer:
    """One low-resolution annotated JPEG in RAM; never affects Pose readiness."""
    def __init__(self, port):
        self.frame = b''
        owner = self

        class Handler(BaseHTTPRequestHandler):
            def setup(self):
                self.request.settimeout(.1)
                super().setup()

            def do_GET(self):
                frame = owner.frame  # Immutable snapshot; no frame history or files.
                code = 200 if self.path == '/preview.jpg' and frame else 503
                self.send_response(code)
                self.send_header('Content-Type', 'image/jpeg')
                self.send_header('Content-Length', str(len(frame) if code == 200 else 0))
                self.send_header('Cache-Control', 'no-store')
                self.end_headers()
                if code == 200:
                    try:
                        self.wfile.write(frame)
                    except OSError:
                        pass

            def log_message(self, *_args):
                pass

        self.server = HTTPServer(('127.0.0.1', port), Handler)
        self.server.timeout = .1
        self.stop = threading.Event()
        self.thread = threading.Thread(target=self._serve, daemon=True)
        self.thread.start()

    def _serve(self):
        while not self.stop.is_set():
            self.server.handle_request()

    def close(self):
        self.stop.set()
        self.thread.join(timeout=1)
        self.server.server_close()
        self.frame = b''


class CameraSource:
    """Capacity-one capture slot; inference consumes latest, not a frame queue."""
    window = 'THE DARK BITE - MediaPipe shoulders'

    def __init__(self, c):
        if not c.model.is_file():
            raise RuntimeError(f'Missing model: {c.model}. See bridge/README.md.')
        try:
            import cv2
            import mediapipe as mp
            from mediapipe.tasks.python import vision
        except ImportError as exc:
            raise RuntimeError('Missing dependency; see bridge/README.md installation steps.') from exc
        self.c, self.cv, self.mp = c, cv2, mp
        print('STARTUP: dependencies loaded; creating Pose Landmarker', file=sys.stderr, flush=True)
        options = vision.PoseLandmarkerOptions(base_options=mp.tasks.BaseOptions(model_asset_path=str(c.model)),
            running_mode=vision.RunningMode.VIDEO, num_poses=1,
            min_pose_detection_confidence=c.detection_quality, min_pose_presence_confidence=c.detection_quality,
            min_tracking_confidence=c.detection_quality)
        self.landmarker = vision.PoseLandmarker.create_from_options(options)
        print('STARTUP: model ready; opening Windows camera', file=sys.stderr, flush=True)
        self.cap = cv2.VideoCapture(c.camera)  # Keep the already-tested Windows CAP_ANY backend.
        if not self.cap.isOpened():
            self.cap.release()
            self.landmarker.close()
            raise RuntimeError('Camera unavailable. Check Windows camera privacy/other camera apps.')
        self.lock, self.stop = threading.Lock(), threading.Event()
        print('STARTUP: camera opened; starting latest-frame capture', file=sys.stderr, flush=True)
        self.latest = self.frame = self.points = None
        self.error, self.overwritten, self.discarded = '', 0, 0
        self.last_ms, self.preview_time, self.preview_open = -1, 0.0, False
        self.inference_ms = 0.0
        self.observation = (None, 0.0, 0.0, None)
        self.thread = threading.Thread(target=self._capture, daemon=True)
        self.thread.start()

    def _capture(self):
        try:
            while not self.stop.is_set():
                ok, frame = self.cap.read()
                captured = time.monotonic_ns()  # Read-completion time, not exposure time.
                if not ok:
                    self.error = 'Camera read failed; press F2 off/on to restart.'
                    break
                with self.lock:
                    self.overwritten += int(self.latest is not None)
                    self.latest = (captured, frame)
        finally:
            self.cap.release()

    def sample(self):
        if self.error:
            raise RuntimeError(self.error)
        with self.lock:
            latest, self.latest = self.latest, None
        if latest is None:
            return self.observation
        captured_ns, frame = latest
        captured = captured_ns / 1e9
        self.frame, self.points = frame, None
        if time.monotonic() - captured > self.c.max_age:
            self.discarded += 1
            self.observation = (None, 0.0, 0.0, captured)
            return self.observation
        scale = min(1.0, 640 / frame.shape[1])
        image = self.cv.resize(frame, None, fx=scale, fy=scale) if scale < 1 else frame
        center, width, quality = None, 0.0, 0.0
        if image.std() >= 5:
            self.last_ms = max(self.last_ms + 1, captured_ns // 1_000_000)
            inference_start = time.monotonic()
            result = self.landmarker.detect_for_video(self.mp.Image(image_format=self.mp.ImageFormat.SRGB,
                data=self.cv.cvtColor(image, self.cv.COLOR_BGR2RGB)), self.last_ms)
            self.inference_ms = (time.monotonic() - inference_start) * 1000
            if result.pose_landmarks:
                shoulders = result.pose_landmarks[0][11:13]
                if all(.005 < s.x < .995 and .005 < s.y < .995 for s in shoulders):
                    center = sum(s.x for s in shoulders) / 2
                    width = abs(shoulders[0].x - shoulders[1].x)
                    quality = min(min(s.visibility or 0, s.presence or 0) for s in shoulders)
                    self.points = [(s.x, s.y) for s in shoulders]
        self.observation = (center, width, quality, captured)
        return self.observation

    def preview(self, tracker, age_ms, stream=None):
        key = ''
        if (not self.c.preview and stream is None) or self.frame is None:
            return key
        cv = self.cv
        if time.monotonic() - self.preview_time >= 1 / self.c.preview_hz:
            self.preview_time = time.monotonic()
            frame = cv.resize(self.frame, (384, round(384 * self.frame.shape[0] / self.frame.shape[1])))
            h, w = frame.shape[:2]
            if self.points:
                pts = [(round(x * w), round(y * h)) for x, y in self.points]
                cv.line(frame, pts[0], pts[1], (0, 200, 255), 2)
                for point in pts:
                    cv.circle(frame, point, 5, (0, 200, 255), -1)
                cv.circle(frame, ((pts[0][0] + pts[1][0]) // 2, (pts[0][1] + pts[1][1]) // 2), 5, (255, 200, 0), -1)
            if tracker.neutral is not None:
                cv.line(frame, (round(tracker.neutral * w), 0), (round(tracker.neutral * w), h), (255, 160, 0), 1)
                left, right = tracker.limits[::-1] if self.c.mirror else tracker.limits
                x1 = round((tracker.neutral - tracker.deadzone_for(left) * tracker.width) * w)
                x2 = round((tracker.neutral + tracker.deadzone_for(right) * tracker.width) * w)
                cv.rectangle(frame, (x1, 0), (x2, h - 1), (180, 140, 40), 1)
            if self.c.mirror:
                frame = cv.flip(frame, 1)  # Display only; inference always uses the unmirrored image.
            phase = 'LOST - waiting to reacquire' if tracker.paused else ('READY' if tracker.valid else 'CALIBRATING / LOST')
            if tracker.valid and tracker.smooth == 0.0:
                phase = 'READY: CENTER'
            if tracker.neutral is None:
                phase = f'NEUTRAL {len(tracker.samples)}/{self.c.calibration_samples} (1s)'
            cv.rectangle(frame, (0, h - 56), (w, h), (10, 20, 25), -1)
            controls = 'V: preview | R: recenter | F2: camera' if stream else 'C/R: recenter | M: mirror | Q: close bridge'
            for i, text in enumerate([f'{phase} x={tracker.smooth:+.2f} q={self.observation[2]:.2f} age={age_ms:.0f}ms', controls]):
                cv.putText(frame, text, (5, h - 34 + i * 20), cv.FONT_HERSHEY_SIMPLEX, .39, (200, 240, 240), 1)
            if stream:
                ok, jpeg = cv.imencode('.jpg', frame, [cv.IMWRITE_JPEG_QUALITY, 75])
                if ok:
                    stream.frame = jpeg.tobytes()
                return key
            cv.imshow(self.window, frame)
            self.preview_open = True
        if stream:
            return key
        code = cv.waitKey(1) & 0xff
        if code in (ord('c'), ord('r'), ord('m'), ord('q')):
            key = chr(code)
        if self.preview_open and cv.getWindowProperty(self.window, cv.WND_PROP_VISIBLE) < 1:
            key = 'q'
        return key

    def close(self):
        self.stop.set()
        self.thread.join(timeout=1.0)
        self.landmarker.close()
        if self.preview_open:
            try:
                self.cv.destroyWindow(self.window)
            except self.cv.error:
                pass  # Window may already have been closed with its X button.


def key_pressed():
    try:
        import msvcrt
        return msvcrt.getwch().lower() if msvcrt.kbhit() else ''
    except (ImportError, OSError):
        return ''


def control_reader(commands, stop):
    # Reading TextIOWrapper on a daemon thread can hold stdin's buffered lock
    # while cv2/MediaPipe imports inspect the stream on Windows. Use the raw fd.
    pending = b''
    discarding = False
    try:
        while True:
            chunk = os.read(sys.stdin.fileno(), 1024)
            if not chunk:
                break
            pending += chunk
            while b'\n' in pending:
                line, pending = pending.split(b'\n', 1)
                try:
                    command = json.loads(line).get('command') if not discarding and len(line) <= 1024 else None
                    if command in ('calibrate', 'mirror', 'quit'):
                        commands.put_nowait({'calibrate': 'r', 'mirror': 'm', 'quit': 'q'}[command])
                except (ValueError, AttributeError, queue.Full):
                    pass
                discarding = False
            if len(pending) > 1024:
                pending = b''
                discarding = True
    except OSError:
        pass
    finally:
        stop.set()  # Parent EOF: release camera instead of leaving an orphan bridge.


def main():
    c, commands, stop = arguments(), queue.Queue(maxsize=16), threading.Event()
    tracker, source, preview_stream = IntentFilter(c), None, None
    start, seq, revision = time.monotonic(), 0, 0
    session = str(time.monotonic_ns())
    print('C/R: recenter 1s; M: mirror; Q: quit. Local preview only.', flush=True)
    try:
        source = None if c.simulate else CameraSource(c)
        if c.preview_port and source:
            try:
                preview_stream = PreviewServer(c.preview_port)
            except OSError as exc:
                print(f'PREVIEW unavailable (Pose continues): {exc}', file=sys.stderr, flush=True)
                c.preview = False
        # Initialize native modules before a blocked Windows CRT stdin read can
        # contend with their console-stream inspection during import.
        if c.managed:
            threading.Thread(target=control_reader, args=(commands, stop), daemon=True).start()
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sender:
            while not stop.is_set() and (not c.duration or time.monotonic() - start < c.duration):
                tick = time.monotonic()
                key = commands.get_nowait() if not commands.empty() else ('' if c.managed else key_pressed())
                if key == 'q':
                    break
                if key in ('c', 'r', 'm'):
                    if key == 'm':
                        c.mirror = not c.mirror
                    tracker, revision = IntentFilter(c), revision + 1
                if source:
                    center, width, quality, captured = source.sample()
                else:
                    elapsed = max(0, tick - start - 1.25)
                    phase = int(elapsed) % 6
                    center = .5 if tick - start < 1.25 else [.60, .5, .40, .5, None, .5][phase]
                    if phase == 4 and elapsed % 1 >= .25:
                        center = .5  # Short loss then fresh neutral, so exit timeout is testable.
                    width, quality, captured = .4, (0.0 if center is None else 1.0), tick
                now = time.monotonic()
                age = (now - captured) * 1000 if captured is not None else 1e6
                side, valid = tracker.update(center, quality, now, width, captured if captured is not None else now - c.max_age - 1)
                packet = dict(v=2, seq=seq, session=session, revision=revision, side=side, x=round(tracker.smooth, 5),
                    valid=valid, quality=round(quality, 3), calibrated=tracker.neutral is not None, paused=tracker.paused,
                    capture_id=round(captured * 1e9) if captured is not None else 0,
                    capture_age_ms=round(age, 2), sent_unix_ms=time.time() * 1000,
                    preview_shown=bool(source and (source.preview_open or (preview_stream and preview_stream.frame))), rejected_jumps=tracker.rejected_jumps,
                    inference_ms=round(source.inference_ms, 2) if source else 0,
                    overwritten=source.overwritten if source else 0, discarded=source.discarded if source else 0)
                sender.sendto(json.dumps(packet, allow_nan=False).encode(), ('127.0.0.1', 5055))
                print(json.dumps(packet), flush=True)
                if source:
                    preview_key = source.preview(tracker, age, preview_stream)
                    if preview_key:
                        commands.put_nowait(preview_key)
                seq += 1
                stop.wait(max(0, 1 / c.hz - (time.monotonic() - tick)))
    except KeyboardInterrupt:
        pass
    except (RuntimeError, OSError, ValueError, queue.Full) as exc:
        print(f'ERROR: {exc}', flush=True)
        return 1
    finally:
        if preview_stream:
            preview_stream.close()
        if source:
            source.close()
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
