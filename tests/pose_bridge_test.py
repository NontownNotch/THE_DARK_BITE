"""Shoulder port regressions. No camera, model or third-party imports required."""
import math
import queue
from pathlib import Path
import sys
import subprocess
import threading
from types import SimpleNamespace
import unittest
from urllib.request import urlopen
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'bridge'))
from pose_bridge import IntentFilter, CameraSource, PreviewServer, arguments, control_reader


class PoseBridgeTest(unittest.TestCase):
    def setUp(self):
        self.c = arguments([])
        self.filter = IntentFilter(self.c)
        self.now = 0.0

    def feed(self, center=.5, seconds=1.2, quality=1.0, width=.4):
        result = None
        for _ in range(round(seconds / .05)):
            self.now += .05
            result = self.filter.update(center, quality, self.now, width)
        return result

    def test_quick_calibration_needs_time_count_and_stability(self):
        self.assertEqual(self.feed(seconds=.5), (0, False))
        for x in [.4, .6] * 15:
            self.assertEqual(self.feed(x, .05), (0, False))
        self.assertEqual(self.feed(), (0, True))
        self.assertAlmostEqual(self.filter.width, .4)
        f = IntentFilter(self.c)
        for i in range(20):
            f.update(.5, 1, .1, .4, captured=.1)
        self.assertEqual(len(f.samples), 1)  # Repeated snapshots are not 20 captures.
        self.assertIsNone(f.neutral)

    def test_continuous_strength_neutral_mirror_and_saturation(self):
        self.feed()
        self.feed(.556)
        small = self.filter.smooth
        self.feed(.576)
        medium = self.filter.smooth
        self.feed(.60)
        self.assertTrue(-1 <= self.filter.smooth < medium < small < 0)
        self.assertGreater(abs(self.filter.smooth), .99)
        self.assertEqual(self.feed(), (0, True))
        self.assertEqual(self.feed(.51), (0, True))
        self.feed(.40)
        self.assertGreater(self.filter.smooth, .99)
        self.c.mirror = False
        self.filter = IntentFilter(self.c)
        self.feed()
        self.feed(.60)
        self.assertGreater(self.filter.smooth, .99)

    def test_fixed_shoulder_width_and_edge_reachability(self):
        self.feed()
        self.feed(.55, width=.25)
        a = self.filter.smooth
        self.feed(.55, width=.6)
        self.assertAlmostEqual(a, self.filter.smooth, places=4)
        self.assertAlmostEqual(self.filter.width, .4)
        self.filter = IntentFilter(self.c)
        self.feed(.205)
        self.feed(.204)
        self.assertGreater(self.filter.smooth, .99)  # Tiny edge range must not get a large denominator floor.

    def test_center_deadzone_ignores_small_motion_at_different_distances(self):
        for width in [.2, .4, .6]:
            self.filter = IntentFilter(self.c)
            self.feed(width=width)
            for fraction in [.02, -.04, .07, -.07, .11, -.11, 0]:
                self.assertEqual(self.feed(.5 + fraction * width, .15, width=width), (0, True))
                self.assertEqual(self.filter.smooth, 0.0)

    def test_entering_deadzone_clears_old_turn_without_a_smoothing_tail(self):
        self.feed()
        self.feed(.6)
        self.assertLess(self.filter.smooth, -.99)
        self.assertEqual(self.feed(.525, .05), (0, True))
        self.assertEqual(self.filter.smooth, 0.0)
        self.assertEqual(self.feed(.475, .05), (0, True))

    def test_confidence_hysteresis_and_geometry(self):
        self.assertEqual(self.feed(quality=.55), (0, False))
        self.feed()
        self.assertTrue(self.feed(.55, quality=.45)[1])
        self.assertFalse(self.feed(.55, .05, quality=.39)[1])
        self.assertFalse(self.feed(.5, .05, width=.01)[1])
        self.assertFalse(self.feed(float('nan'), .05)[1])
        self.assertFalse(self.feed(.999, .05)[1])

    def test_short_and_long_loss_recover_without_manual_recenter(self):
        self.feed()
        self.feed(.60)
        self.assertEqual(self.feed(None, .1, 0), (0, False))
        self.assertEqual(self.filter.smooth, 0)
        self.assertFalse(self.filter.paused)
        self.assertTrue(self.feed(.55, .2)[1])
        self.feed(None, 1, 0)
        self.assertTrue(self.filter.paused)
        neutral, width = self.filter.neutral, self.filter.width
        self.assertEqual(self.feed(.55, .2, quality=.54), (0, False))
        self.assertEqual(self.filter.smooth, 0)
        self.assertEqual(self.feed(.5, .05, quality=.55), (0, True))
        self.assertFalse(self.filter.paused)
        self.assertEqual((self.filter.neutral, self.filter.width), (neutral, width))
        self.assertTrue(self.feed(.6)[1])
        self.assertLess(self.filter.smooth, -.99)

    def test_stale_capture_pauses_even_when_snapshots_continue(self):
        self.feed()
        captured = self.now
        self.now += .31
        self.assertEqual(self.filter.update(.5, 1, self.now, .4, captured), (0, False))
        self.assertTrue(self.filter.paused)
        self.assertEqual(self.feed(), (0, True))
        self.assertFalse(self.filter.paused)

    def test_single_jump_needs_a_second_new_capture(self):
        self.feed()
        self.assertFalse(self.feed(.8, .05)[1])
        self.assertEqual(self.filter.rejected_jumps, 1)
        self.assertTrue(self.feed(.8, .05)[1])
        self.assertLess(self.filter.smooth, 0)

    def test_time_based_smoothing_does_not_advance_on_duplicate_capture(self):
        self.feed()
        self.feed(.55, .05)
        old = self.filter.smooth
        for _ in range(5):
            self.filter.update(.55, 1, self.now, .4, self.now)
        self.assertEqual(self.filter.smooth, old)
        self.feed(.55, .05)
        self.assertLess(self.filter.smooth, old)

    def test_capture_slot_keeps_only_latest_and_releases_device(self):
        source = CameraSource.__new__(CameraSource)
        source.stop, source.lock, source.latest = threading.Event(), threading.Lock(), None
        source.overwritten, source.error = 0, ''
        source.cap = Mock()
        source.cap.read.side_effect = [(True, 'a'), (True, 'b'), (True, 'c'), (False, None)]
        source._capture()
        self.assertEqual(source.latest[1], 'c')
        self.assertEqual(source.overwritten, 2)
        self.assertIn('read failed', source.error)
        source.cap.release.assert_called_once()

    def test_old_capture_is_discarded_before_inference(self):
        source = CameraSource.__new__(CameraSource)
        source.c, source.error, source.lock = self.c, '', threading.Lock()
        source.latest, source.discarded = (0, object()), 0
        source.landmarker = Mock()
        center, width, quality, captured = source.sample()
        self.assertIsNone(center)
        self.assertEqual(quality, 0)
        self.assertEqual(source.discarded, 1)
        source.landmarker.detect_for_video.assert_not_called()

    def test_preview_draws_locally_and_only_flips_display(self):
        source = CameraSource.__new__(CameraSource)
        source.c, source.frame = self.c, SimpleNamespace(shape=(480, 640, 3))
        source.points, source.preview_time, source.preview_open = [(.4, .3), (.6, .3)], 0, False
        source.observation = (.5, .4, .9, 0)
        cv = source.cv = Mock()
        cv.resize.return_value = cv.flip.return_value = SimpleNamespace(shape=(288, 384, 3))
        cv.waitKey.return_value, cv.getWindowProperty.return_value = -1, 1
        self.feed()
        self.assertEqual(source.preview(self.filter, 20), '')
        cv.imshow.assert_called_once()
        cv.flip.assert_called_once()
        self.assertEqual(source.points, [(.4, .3), (.6, .3)])
        self.assertTrue(source.preview_open)

    def test_bounded_control_commands_and_parent_eof(self):
        commands, stop = queue.Queue(maxsize=16), threading.Event()
        chunks = [b'x' * 1024, b'x' * 1024, b'{"command":"quit"}\n', b'{"command":"cal', b'ibrate"}\n', b'']
        with patch('pose_bridge.os.read', side_effect=chunks), patch('pose_bridge.sys.stdin'):
            control_reader(commands, stop)
        self.assertEqual(commands.get_nowait(), 'r')
        self.assertTrue(commands.empty())  # Oversized line tail must not become a new command.
        self.assertTrue(stop.is_set())

    def test_integrated_preview_uses_annotated_jpeg_without_native_window(self):
        source = CameraSource.__new__(CameraSource)
        source.c, source.frame = self.c, SimpleNamespace(shape=(480, 640, 3))
        source.points, source.preview_time, source.preview_open = None, 0, False
        source.observation = (.5, .4, .9, 0)
        cv = source.cv = Mock()
        cv.resize.return_value = cv.flip.return_value = SimpleNamespace(shape=(288, 384, 3))
        jpeg = Mock()
        jpeg.tobytes.return_value = b'annotated-jpeg'
        cv.imencode.return_value = (True, jpeg)
        stream = SimpleNamespace(frame=b'')
        self.c.preview = False
        self.feed()
        source.preview(self.filter, 20, stream)
        self.assertEqual(stream.frame, b'annotated-jpeg')
        cv.imshow.assert_not_called()
        cv.waitKey.assert_not_called()

    def test_preview_http_serves_memory_only_and_releases_port(self):
        server = PreviewServer(0)
        port = server.server.server_port
        try:
            server.frame = b'jpeg-snapshot'
            with urlopen(f'http://127.0.0.1:{port}/preview.jpg', timeout=1) as response:
                self.assertEqual(response.read(), b'jpeg-snapshot')
                self.assertEqual(response.headers['Cache-Control'], 'no-store')
        finally:
            server.close()
        self.assertFalse(server.thread.is_alive())
        replacement = PreviewServer(port)
        replacement.close()

    def test_managed_child_exits_on_parent_eof(self):
        bridge = Path(__file__).resolve().parents[1] / 'bridge/pose_bridge.py'
        result = subprocess.run([sys.executable, str(bridge), '--managed', '--simulate'],
            input='{"command":"calibrate"}\n', text=True, capture_output=True, timeout=3)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('Local preview only', result.stdout)


def external_udp(godot):
    """Wait for READY before simulation; do not rely on terminal launch timing."""
    root = Path(__file__).resolve().parents[1]
    receiver = subprocess.Popen([godot, '--headless', '--path', str(root), '--script',
        'tests/pose_receiver_test.gd', '--', '--external'], cwd=root,
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    transcript = ''
    try:
        for line in receiver.stdout:
            transcript += line
            if 'POSE_EXTERNAL_READY' in line:
                break
        else:
            raise RuntimeError('Godot failed before READY: ' + transcript)
        lines = []
        def drain():
            for line in receiver.stdout:
                if len(lines) < 512:
                    lines.append(line)
        reader = threading.Thread(target=drain, daemon=True)
        reader.start()  # Keep engine output drained while Python publishes.
        bridge = subprocess.run([sys.executable, str(root / 'bridge/pose_bridge.py'),
            '--simulate', '--duration', '7'], stdout=subprocess.DEVNULL, timeout=9, cwd=root)
        receiver.wait(timeout=6)
        reader.join(timeout=1)
        transcript += ''.join(lines)
        for line in transcript.splitlines():
            if 'POSE_EXTERNAL_TEST:' in line:
                print(line)
        print(f'PYTHON_EXIT={bridge.returncode} GODOT_EXIT={receiver.returncode}')
        if bridge.returncode or receiver.returncode:
            print(transcript)
        return bridge.returncode or receiver.returncode
    finally:
        if receiver.poll() is None:
            receiver.kill()
            receiver.wait(timeout=3)


if __name__ == '__main__':
    if len(sys.argv) == 3 and sys.argv[1] == '--udp-godot':
        raise SystemExit(external_udp(sys.argv[2]))
    unittest.main()
