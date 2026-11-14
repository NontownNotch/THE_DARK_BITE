"""Windows face pitch + shoulder-center steering -> localhost UDP; annotated preview stays local."""
import argparse
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import math
import os
from pathlib import Path
import queue
import socket
import sys
import threading
import time


from head_pose import IntentFilter, head_angles


def arguments(argv=None):
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--simulate', action='store_true')
    p.add_argument('--managed', action='store_true', help='read JSON commands from parent stdin; EOF exits')
    p.add_argument('--preview', action=argparse.BooleanOptionalAction, default=True)
    p.add_argument('--duration', type=float, default=0)
    p.add_argument('--camera', type=int, default=0)
    p.add_argument('--preview-port', type=int, default=0, help='loopback in-memory JPEG preview; 0 uses OpenCV window')
    p.add_argument('--model', type=Path, default=Path(__file__).parent / 'models/pose_landmarker.task')
    p.add_argument('--face-model', type=Path, default=Path(__file__).parent / 'models/face_landmarker.task')
    p.add_argument('--pitch-sign', type=int, choices=(-1, 1), default=1)
    p.add_argument('--mirror', action=argparse.BooleanOptionalAction, default=True)
    p.add_argument('--calibration-samples', type=int, default=12)
    for name, default in [('pitch-deadzone', 5), ('pitch-range', 25), ('roll-deadzone', 4), ('roll-range', 22),
                          ('shoulder-weight', .2), ('reverse-ratio', .15), ('reverse-delay', .35),
                          ('acceleration', .8), ('braking', 1.5), ('hz', 15), ('deadzone', .12), ('range-units', .25), ('smoothing', .08),
                          ('quality', .6), ('tracking-quality', .4), ('reacquire-quality', .55),
                          ('max-age', .3), ('lost-seconds', .75), ('calibration-seconds', 1.0),
                          ('preview-hz', 5), ('detection-quality', .45)]:
        p.add_argument('--' + name, type=float, default=default)
    c = p.parse_args(argv)
    if (not all(math.isfinite(v) for v in vars(c).values() if type(v) is float) or
            not 0 <= c.pitch_deadzone < c.pitch_range <= 70 or not 0 <= c.roll_deadzone < c.roll_range <= 70 or
            not 0 <= c.shoulder_weight <= .5 or not 0 <= c.reverse_ratio <= .3 or c.reverse_delay < 0 or
            min(c.acceleration, c.braking) <= 0 or not 10 <= c.hz <= 20 or not 0 < c.range_units <= 1 or not 0 <= c.deadzone < c.range_units or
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
    window = 'THE DARK BITE - MediaPipe head + shoulders'

    def __init__(self, c):
        if not c.model.is_file() or not c.face_model.is_file():
            raise RuntimeError('Missing face/pose model. See bridge/README.md.')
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
        face_options = vision.FaceLandmarkerOptions(
            base_options=mp.tasks.BaseOptions(model_asset_path=str(c.face_model)),
            running_mode=vision.RunningMode.VIDEO, num_faces=1,
            min_face_detection_confidence=c.detection_quality,
            min_face_presence_confidence=c.detection_quality, min_tracking_confidence=c.detection_quality,
            output_facial_transformation_matrixes=True)
        try:
            self.face_landmarker = vision.FaceLandmarker.create_from_options(face_options)
        except Exception:
            self.landmarker.close()
            raise
        print('STARTUP: model ready; opening Windows camera', file=sys.stderr, flush=True)
        self.cap = cv2.VideoCapture(c.camera)  # Keep the already-tested Windows CAP_ANY backend.
        if not self.cap.isOpened():
            self.cap.release()
            self.landmarker.close()
            self.face_landmarker.close()
            raise RuntimeError('Camera unavailable. Check Windows camera privacy/other camera apps.')
        self.lock, self.stop = threading.Lock(), threading.Event()
        print('STARTUP: camera opened; starting latest-frame capture', file=sys.stderr, flush=True)
        self.latest = self.frame = self.points = None
        self.face_points, self.face_axes = [], []
        self.face_status = 'WAITING'
        self.error, self.overwritten, self.discarded = '', 0, 0
        self.last_ms, self.preview_time, self.preview_open = -1, 0.0, False
        self.inference_ms = 0.0
        self.observation = (None, None, 0.0, None)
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
        self.face_points, self.face_axes = [], []
        self.face_status = 'NO FACE'
        if time.monotonic() - captured > self.c.max_age:
            self.face_status = 'STALE'
            self.discarded += 1
            self.observation = (None, None, 0.0, captured)
            return self.observation
        scale = min(1.0, 640 / frame.shape[1])
        image = self.cv.resize(frame, None, fx=scale, fy=scale) if scale < 1 else frame
        center, width, quality = None, None, 0.0
        if image.std() >= 5:
            self.last_ms = max(self.last_ms + 1, captured_ns // 1_000_000)
            inference_start = time.monotonic()
            mp_image = self.mp.Image(image_format=self.mp.ImageFormat.SRGB,
                data=self.cv.cvtColor(image, self.cv.COLOR_BGR2RGB))
            face = self.face_landmarker.detect_for_video(mp_image, self.last_ms)
            if face.face_landmarks and face.facial_transformation_matrixes:
                self.face_points = [(p.x, p.y) for p in face.face_landmarks[0]]
                self.face_status = 'OUT OF FRAME'
                if all(.005 < p.x < .995 and .005 < p.y < .995 for p in face.face_landmarks[0]):
                    try:
                        matrix = face.facial_transformation_matrixes[0]
                        center = head_angles(matrix)
                        self.face_axes = [(float(matrix[0][i]), -float(matrix[1][i])) for i in range(3)]
                        self.face_status = 'OK'
                        quality = 1.0 # Validity gate, NOT a face confidence probability (not exposed by API).
                    except ValueError:
                        self.face_status = 'POSE REJECTED'
            result = self.landmarker.detect_for_video(mp_image, self.last_ms)
            if result.pose_landmarks:
                shoulders = result.pose_landmarks[0][11:13]
                if all(.005 < s.x < .995 and .005 < s.y < .995 for s in shoulders):
                    width = (sum(s.x for s in shoulders)/2, abs(shoulders[0].x-shoulders[1].x),
                             min(min(s.visibility or 0., s.presence or 0.) for s in shoulders))
                    self.points = [(s.x, s.y) for s in shoulders]
            self.inference_ms = (time.monotonic()-inference_start)*1000
        else:
            self.face_status = 'DARK / BLANK'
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
            if self.face_points:
                face_color = (200, 220, 40) if self.face_status == 'OK' else (40, 100, 255)
                pixels = [(round(x*w), round(y*h)) for x, y in self.face_points]
                for x, y in pixels[::3]:
                    if 0 <= x < w and 0 <= y < h:
                        cv.circle(frame, (x, y), 1, face_color, -1)
                origin = (round(sum(x for x, _ in pixels)/len(pixels)),
                          round(sum(y for _, y in pixels)/len(pixels)))
                for (dx, dy), color in zip(self.face_axes, [(60, 60, 255), (60, 255, 60), (255, 120, 60)]):
                    cv.line(frame, origin, (round(origin[0]+dx*35), round(origin[1]+dy*35)), color, 2)
            if self.points:
                pts = [(round(x * w), round(y * h)) for x, y in self.points]
                cv.line(frame, pts[0], pts[1], (0, 200, 255), 2)
                for point in pts:
                    cv.circle(frame, point, 5, (0, 200, 255), -1)
                cv.circle(frame, ((pts[0][0] + pts[1][0]) // 2, (pts[0][1] + pts[1][1]) // 2), 5, (255, 200, 0), -1)
            shoulder_filter = tracker.shoulders
            if shoulder_filter.neutral is not None:
                cx = round(shoulder_filter.neutral*w)
                cv.line(frame, (cx, 20), (cx, h-1), (255, 180, 40), 1)
                low, high = shoulder_filter.limits[::-1] if self.c.mirror else shoulder_filter.limits
                x1 = round((shoulder_filter.neutral-shoulder_filter.deadzone_for(low)*shoulder_filter.width)*w)
                x2 = round((shoulder_filter.neutral+shoulder_filter.deadzone_for(high)*shoulder_filter.width)*w)
                cv.rectangle(frame, (x1, 20), (x2, h-1), (140, 110, 40), 1)
            if self.c.mirror:
                frame = cv.flip(frame, 1)  # Display only; inference always uses the unmirrored image.
            # Keep diagnostics below the camera image so they cannot hide shoulders.
            frame = cv.copyMakeBorder(frame, 0, 88, 0, 0, cv.BORDER_CONSTANT, value=(10, 20, 25))
            h += 88
            fresh = tracker.valid and age_ms <= self.c.max_age*1000
            phase = 'READY' if fresh else ('CALIBRATING' if tracker.neutral is None else 'LOST / INPUT ZERO')
            count = 'SET' if tracker.neutral is not None and shoulder_filter.neutral is not None else f'HEAD {len(tracker.samples)} SH {len(shoulder_filter.samples)}'
            shoulder = 'SHOULDERS OK' if shoulder_filter.valid else 'SHOULDERS LOST'
            turn = 'RIGHT' if tracker.smooth > .01 else ('LEFT' if tracker.smooth < -.01 else 'CENTER')
            drive = 'FWD' if tracker.forward > .01 else ('BACK' if tracker.forward < -.01 else 'STOP')
            if not fresh:
                drive, turn = 'STOP', 'CENTER'
            cv.rectangle(frame, (0, 0), (w, 19), (10, 20, 25), -1)
            cv.putText(frame, f'1 FACE {self.face_status} | 2 AXES RGB=XYZ', (5, 13),
                       cv.FONT_HERSHEY_SIMPLEX, .35, (200, 240, 240), 1)
            cv.rectangle(frame, (0, h-88), (w, h), (10, 20, 25), -1)
            controls = 'T: neutral | V: hide' if stream else 'C/R: neutral | M: mirror | Q: close'
            lines = [f'3 NEUTRAL {count}: {phase} | {shoulder}',
                     f'4 DEADZONE P {self.c.pitch_deadzone:g}deg | SH {self.c.deadzone:g} widths',
                     f'P {tracker.pitch:+.1f} | head {"OK" if tracker.head_valid else "LOST"} | mirror {"ON" if self.c.mirror else "OFF"}',
                     f'5 INTENT {drive} / {turn} | x {tracker.smooth:+.2f} f {tracker.forward:+.2f}',
                     f'age {age_ms:.0f}ms infer {self.inference_ms:.0f}ms | {controls}']
            for i, text in enumerate(lines):
                cv.putText(frame, text, (5, h-73+i*17), cv.FONT_HERSHEY_SIMPLEX, .35, (200, 240, 240), 1)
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
        self.face_landmarker.close()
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
                    center = (0., 0.) if tick-start < 1.25 else [(15., 15.), (0., 0.), (-15., -15.), (0., 0.), None, (0., 0.)][phase]
                    if phase == 4 and elapsed % 1 >= .25:
                        center = (0., 0.)  # Short loss then fresh neutral, so exit timeout is testable.
                    shoulder_x = .5 if tick-start < 1.25 else [.60, .5, .40, .5, None, .5][phase]
                    if phase == 4 and center is not None:
                        shoulder_x = .5
                    width = (shoulder_x, .4, 1.) if shoulder_x is not None else None
                    quality, captured = (0.0 if center is None else 1.0), tick
                now = time.monotonic()
                age = (now - captured) * 1000 if captured is not None else 1e6
                side, valid = tracker.update(center, quality, now, width, captured if captured is not None else now - c.max_age - 1)
                packet = dict(v=3, forward=round(tracker.forward, 5), seq=seq, session=session, revision=revision, side=side, x=round(tracker.smooth, 5),
                    valid=valid, quality=round(tracker.quality, 3), calibrated=tracker.calibrated, paused=tracker.paused,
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
