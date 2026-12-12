"""Head/shoulder input regressions. No camera, model or third-party imports required."""
import math
import queue
from pathlib import Path
import sys
import subprocess
import threading
from types import SimpleNamespace
import unittest
from urllib.request import urlopen
from unittest.mock import Mock, call, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'bridge'))
from pose_bridge import IntentFilter, CameraSource, PreviewServer, arguments, control_reader, neutral_context_allowed
from tracking_geometry import face_visible, shoulder_observation
from face_recovery import FaceRecovery


class PoseBridgeTest(unittest.TestCase):
    def setUp(self):
        self.c = arguments([])
        self.filter = IntentFilter(self.c)
        self.now = 0.0

    def feed(self, angles=(0., 0.), seconds=2.2, quality=1., width=(.5, .4, 1.), auto=False):
        result = None
        for _ in range(round(seconds/.05)):
            self.now += .05
            result = self.filter.update(angles, quality, self.now, width, auto_neutral=auto)
        return result

    def test_shoulder_initial_two_seconds_and_reference_width(self):
        self.feed(seconds=1.2)
        self.assertIsNone(self.filter.shoulders.neutral)
        self.feed(seconds=1.1)
        self.assertEqual((self.filter.shoulders.neutral,self.filter.shoulders.width),(.5,.4))

    def test_dynamic_neutral_waits_then_moves_slowly(self):
        self.feed()
        f = self.filter.shoulders
        self.feed(seconds=.9,width=(.508,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'NEUTRAL_CANDIDATE')
        self.assertGreater(f.neutral_progress,.8)
        self.assertLess(f.neutral_progress,1.)
        self.assertEqual(f.neutral_reason,'HOLD STILL')
        self.assertEqual(f.neutral,.5)
        self.feed(seconds=.4,width=(.508,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'NEUTRAL_STABLE')
        self.assertEqual(f.neutral_progress,1.)
        self.assertEqual(f.neutral_reason,'ADJUSTING')
        self.assertGreater(f.neutral,.5)
        self.assertLessEqual(f.neutral-.5,self.c.neutral_drift_speed*.4*.4+1e-8)
        self.assertEqual(f.width,.4)

    def test_turn_hold_freezes_and_hysteresis_retains_candidate(self):
        self.feed()
        f = self.filter.shoulders
        for center in [.6,.4]:
            self.feed(seconds=8.,width=(center,.4,1.),auto=True)
            self.assertEqual((f.neutral_state,f.neutral),('ACTIVE_TURN',.5))
            self.assertGreater(abs(f.smooth),.99)
        self.feed(seconds=.2,width=(.544,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'ACTIVE_TURN')
        self.feed(seconds=.2,width=(.536,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'NEUTRAL_CANDIDATE')
        self.feed(seconds=.2,width=(.544,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'NEUTRAL_CANDIDATE')
        self.feed(seconds=.2,width=(.552,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'ACTIVE_TURN')

    def test_wider_candidate_stays_inside_actual_deadzone(self):
        self.feed()
        f = self.filter.shoulders
        self.feed(seconds=1.3,width=(.538,.4,1.),auto=True) # 9.5% shoulder width.
        self.assertEqual(f.neutral_state,'NEUTRAL_STABLE')
        self.assertGreater(f.neutral,.5)
        self.assertEqual(f.smooth,0.)
        before = f.neutral
        self.feed(seconds=2.,width=(before+.052,.4,1.),auto=True) # 13%, outside deadzone.
        self.assertEqual(f.neutral_state,'ACTIVE_TURN')
        self.assertEqual(f.neutral,before)
        self.assertNotEqual(f.smooth,0.)

    def test_edge_shortened_deadzone_keeps_smaller_candidate_band(self):
        self.feed(width=(.24,.4,1.))
        f = self.filter.shoulders
        self.feed(seconds=.2,width=(.24,.4,1.),auto=True)
        before = f.neutral
        self.feed(seconds=1.3,width=(.224,.4,1.),auto=True) # 4% left exceeds shortened deadzone.
        self.assertEqual(f.neutral_state,'ACTIVE_TURN')
        self.assertEqual(f.neutral,before)

    def test_dynamic_neutral_freezes_for_return_loss_width_and_quality(self):
        self.feed()
        f = self.filter.shoulders
        for observation, allowed in [((.508,.4,1.),False), ((.508,.5,1.),True), ((.508,.4,.6),True)]:
            self.feed(seconds=2.,width=observation,auto=allowed)
            self.assertEqual((f.neutral,f.neutral_state),(.5,'ACTIVE_TURN'))
        self.feed(seconds=.8,width=(.508,.4,1.),auto=True)
        self.feed(seconds=.05,width=None,auto=True)
        self.assertEqual(f.neutral_state,'ACTIVE_TURN')
        self.feed(seconds=.8,width=(.508,.4,1.),auto=True)
        self.assertEqual(f.neutral,.5) # New full stable window required after reacquisition.
        before = len(f.neutral_window)
        self.filter.update((0.,0.),1.,self.now,width=(.508,.4,1.),captured=self.now,auto_neutral=True)
        self.assertEqual(len(f.neutral_window),before)

    def test_neutral_context_requires_fresh_explicit_non_return(self):
        for context in [{}, {'allowed':False,'sent_unix_ms':1000},
                        {'allowed':True,'sent_unix_ms':500}, {'allowed':True,'sent_unix_ms':1001},
                        {'allowed':True,'sent_unix_ms':float('nan')}]:
            self.assertFalse(neutral_context_allowed(context,1000,.35))
        self.assertTrue(neutral_context_allowed({'allowed':True,'sent_unix_ms':950},1000,.35))

    def test_return_duplicate_breaks_stability(self):
        self.feed()
        f = self.filter.shoulders
        self.feed(seconds=.8,width=(.508,.4,1.),auto=True)
        self.filter.update((0.,0.),1.,self.now,width=(.508,.4,1.),captured=self.now,auto_neutral=False)
        self.assertEqual((f.neutral_state,len(f.neutral_window)),('ACTIVE_TURN',0))
        self.feed(seconds=.8,width=(.508,.4,1.),auto=True)
        self.assertEqual(f.neutral,.5)

    def test_small_recognition_jitter_can_finish_stability(self):
        self.feed()
        f = self.filter.shoulders
        for center in [.503,.513]*14:
            self.feed(seconds=.05,width=(center,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'NEUTRAL_STABLE')
        self.assertEqual(f.neutral_progress,1.)
        self.assertGreater(f.neutral,.5)

    def test_occasional_bad_point_does_not_restart_stable_timer(self):
        self.feed()
        f = self.filter.shoulders
        for i in range(30):
            self.feed(seconds=.05,width=(.523 if i in (8,18,28) else .508,.4,1.),auto=True)
        self.assertEqual(f.neutral_state,'NEUTRAL_STABLE')
        self.assertGreater(f.neutral,.5)

    def test_real_continuous_sideways_movement_is_not_stable(self):
        self.feed()
        f = self.filter.shoulders
        for i in range(50):
            self.feed(seconds=.05,width=(.5+i*.0005,.4,1.),auto=True)
        self.assertEqual(f.neutral,.5)
        self.assertNotEqual(f.neutral_state,'NEUTRAL_STABLE')

    def test_control_reader_accepts_bounded_context_without_replacing_calibrate(self):
        commands, stop = queue.Queue(maxsize=16), threading.Event()
        chunks = [b'{"command":"neutral_context","allowed":false,"sent_unix_ms":1000}\n',
                  b'{"command":"calibrate"}\n', b'']
        with patch('pose_bridge.os.read',side_effect=chunks), patch('pose_bridge.sys.stdin'):
            control_reader(commands,stop)
        self.assertFalse(commands.get_nowait()['allowed'])
        self.assertEqual(commands.get_nowait(),'r')

    def test_calibration_time_stability_and_unique_captures(self):
        self.assertEqual(self.feed(seconds=.5), (0, False))
        self.assertIsNone(self.filter.neutral)
        self.feed()
        self.assertEqual(self.filter.neutral, (0., 0.))
        f = IntentFilter(self.c)
        for _ in range(30):
            f.update((0.,0.), 1., .1, captured=.1)
        self.assertIsNone(f.neutral)
        self.filter = IntentFilter(self.c)
        for i in range(40):
            self.feed(((-1)**i*10, 0.), .05)
        self.assertIsNone(self.filter.neutral)

    def test_two_axes_and_neutral_stop(self):
        self.feed()
        self.feed((20., 20.), width=(.4, .4, 1.))
        self.assertGreater(self.filter.forward, .5)
        self.assertGreater(self.filter.smooth, .5)
        self.feed(seconds=2.)
        self.assertEqual((self.filter.forward, self.filter.smooth), (0.,0.))
        self.feed((4., 3.))
        self.assertEqual((self.filter.forward, self.filter.smooth), (0.,0.))

    def test_brake_before_delayed_slow_reverse(self):
        self.feed()
        self.feed((25.,0.), 2.)
        self.feed((-25.,0.), .05) # Jump safety stops both axes first.
        self.assertEqual(self.filter.forward, 0.)
        self.feed((-25.,0.), .25)
        self.assertEqual(self.filter.forward, 0.)
        self.feed((-25.,0.), 1.)
        self.assertAlmostEqual(self.filter.forward, -.15)
        self.feed(seconds=1.)
        self.assertEqual(self.filter.forward, 0.)
        self.feed((20.,0.), 2.)
        self.feed((-10.,0.), .05) # Ordinary non-jump upward command brakes first.
        self.assertGreater(self.filter.forward, 0.)
        self.assertLess(self.filter.forward, .75)

    def test_shoulder_center_only_and_mirror(self):
        self.feed()
        self.feed((0.,20.))
        self.assertEqual(self.filter.smooth, 0.) # Roll no longer steers.
        self.feed(width=(.4,.4,1.))
        self.assertGreater(self.filter.smooth, .99)
        self.feed(width=(.6,.4,1.))
        self.assertLess(self.filter.smooth, -.99)
        self.feed(width=(.525,.4,1.))
        self.assertEqual(self.filter.smooth, 0.)
        self.c.mirror = False
        self.filter = IntentFilter(self.c)
        self.feed()
        self.feed(width=(.6,.4,1.))
        self.assertGreater(self.filter.smooth, .99)

    def test_independent_head_and_shoulder_loss(self):
        self.feed()
        self.feed((20.,0.), width=(.4,.4,1.))
        self.feed((20.,0.), .05, width=None)
        self.assertEqual(self.filter.smooth,0.)
        self.assertGreater(self.filter.forward,0.)
        self.feed(None,.2,quality=0.,width=(.4,.4,1.))
        self.assertEqual(self.filter.forward,0.)
        self.assertGreater(self.filter.smooth,0.)
        self.assertTrue(self.filter.valid)
        self.feed(None,.05,quality=0.,width=None)
        self.assertFalse(self.filter.valid)

    def test_loss_stale_nan_and_duplicate(self):
        self.feed()
        self.feed((20.,20.))
        old = (self.filter.forward,self.filter.smooth)
        self.filter.update((0.,0.),1.,self.now,width=(.4,.4,1.),captured=self.now)
        self.assertEqual(old,(self.filter.forward,self.filter.smooth))
        self.feed(None,.05,width=None)
        self.assertEqual((self.filter.forward,self.filter.smooth),(0.,0.))
        self.feed((0.,0.))
        self.assertTrue(self.filter.valid)
        self.filter.update((20.,20.),1.,self.now+1,captured=self.now)
        self.assertFalse(self.filter.valid)
        self.feed((float('nan'),0.),.05,width=None)
        self.assertEqual(self.filter.forward,0.)

    def test_matrix_pitch_roll_scale_translation(self):
        from head_pose import head_angles
        # Rx=+20 degrees = down; Rz=+15 degrees; scale/translation irrelevant.
        x,z=math.radians(20),math.radians(15)
        m=[[math.cos(z),-math.sin(z)*math.cos(x),math.sin(z)*math.sin(x),12],
           [math.sin(z),math.cos(z)*math.cos(x),-math.cos(z)*math.sin(x),30],
           [0,math.sin(x),math.cos(x),50],[0,0,0,1]]
        for row in m[:3]:
            for i in range(3): row[i]*=2
        pitch,roll=head_angles(m)
        self.assertAlmostEqual(pitch,20.)
        self.assertAlmostEqual(roll,15.)
        with self.assertRaises(ValueError): head_angles([[0]*4]*4)

    def test_matrix_yaw_is_independent_of_pitch_and_roll(self):
        from head_pose import head_angles
        for degrees in (-25, 25):
            yaw = math.radians(degrees)
            cosine, sine = math.cos(yaw), math.sin(yaw)
            matrix = [[cosine, 0, sine, 0], [0, 1, 0, 0],
                      [-sine, 0, cosine, 0], [0, 0, 0, 1]]
            pitch, roll, measured = head_angles(matrix, include_yaw=True)
            self.assertEqual((pitch, roll), (0., 0.))
            self.assertAlmostEqual(measured, degrees)

    def test_face_partial_edge_gate(self):
        inside = [SimpleNamespace(x=.3, y=.4)]*80
        edge = [SimpleNamespace(x=-.03, y=.4)]*20
        self.assertTrue(face_visible(inside+edge))
        self.assertFalse(face_visible(inside[:30]+edge)) # Most face must remain visible.
        self.assertFalse(face_visible(inside+[SimpleNamespace(x=-.3,y=.4)]))
        self.assertFalse(face_visible([SimpleNamespace(x=float('nan'),y=.4)]))
        self.assertFalse(face_visible([]))

    def test_partial_shoulder_requires_calibration_and_fresh_anchor(self):
        def point(x, y=.5, confidence=1.):
            return SimpleNamespace(x=x, y=y, visibility=confidence, presence=confidence)
        points = [point(.37),point(-.03,confidence=.1)]
        self.assertIsNone(shoulder_observation(points,None)[0])
        observation, preview, inferred = shoulder_observation(points,.4)
        self.assertAlmostEqual(observation[0],.17)
        self.assertEqual(observation[1:],(.4,.6))
        self.assertEqual(inferred,1)
        self.assertAlmostEqual(preview[1][0],-.03)
        self.assertEqual(shoulder_observation(points[::-1],.4)[2],0)
        for rejected in [[point(.37,confidence=.4),point(-.03)],
                         [point(.6),point(.2,confidence=.1)], # Interior occlusion is not an edge.
                         [point(1.03),point(1.43)], [point(.2),point(-.2)],
                         [point(.7),point(-.03)]]:
            self.assertIsNone(shoulder_observation(rejected,.4)[0])
        self.assertIsNotNone(shoulder_observation([point(.4),point(0.,confidence=.1)],.4)[0])

    def test_deep_pitch_and_partial_shoulder_keep_independent_loss_stop(self):
        self.feed()
        for pitch in [20.,40.,60.,85.]:
            self.feed((pitch,0.),.1)
        self.assertTrue(self.filter.head_valid)
        self.assertGreater(self.filter.forward,0.)
        partial = [SimpleNamespace(x=.37,y=.5,visibility=1.,presence=1.),
                   SimpleNamespace(x=-.03,y=.5,visibility=.1,presence=.1)]
        observation, _, _ = shoulder_observation(partial,self.filter.shoulders.width)
        self.feed((85.,0.),.2,width=observation)
        self.assertTrue(self.filter.shoulders.valid)
        self.feed(None,.05,quality=0.,width=None)
        self.assertEqual((self.filter.forward,self.filter.smooth),(0.,0.))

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

    def test_crop_retry_reprojects_current_frame_and_expires(self):
        recovery = FaceRecovery.__new__(FaceRecovery)
        recovery.c, recovery.box, recovery.last_seen = self.c, None, None
        recovery.cv, recovery.mp, recovery.landmarker = Mock(), Mock(), Mock()
        frame = Mock(shape=(480,640,3))
        frame.__getitem__ = Mock(return_value=SimpleNamespace(shape=(246,246,3)))
        points = [SimpleNamespace(x=.4,y=.35),SimpleNamespace(x=.6,y=.65)]
        self.assertIsNone(recovery.detect(frame,1.,1.01))
        recovery.remember(points,1.)
        result = SimpleNamespace(face_landmarks=[[SimpleNamespace(x=.5,y=.5)]],
            facial_transformation_matrixes=['new matrix'])
        recovery.landmarker.detect.return_value = result
        bounds = recovery.bounds(frame.shape,1.1)
        actual = recovery.detect(frame,1.1,1.12)
        self.assertAlmostEqual(actual.face_landmarks[0][0].x,(bounds[0]+bounds[2])/2/640)
        self.assertAlmostEqual(actual.face_landmarks[0][0].y,(bounds[1]+bounds[3])/2/480)
        self.assertEqual(actual.facial_transformation_matrixes,['new matrix'])
        self.assertEqual(recovery.last_seen,1.) # Detection alone cannot refresh an unvalidated ROI.
        recovery.landmarker.detect.reset_mock()
        self.assertIsNone(recovery.detect(frame,1.1,1.5)) # Stale captured frame.
        self.assertIsNone(recovery.detect(frame,2.,2.01)) # Expired last location.
        recovery.landmarker.detect.assert_not_called()

    def test_no_face_retry_uses_new_result_and_failure_clears_drive(self):
        source = CameraSource.__new__(CameraSource)
        source.c, source.error, source.lock = self.c, '', threading.Lock()
        source.latest = (1_000_000_000,SimpleNamespace(shape=(480,640,3),std=lambda:10))
        source.cv, source.mp, source.landmarker, source.face_landmarker = Mock(), Mock(), Mock(), Mock()
        source.last_ms, source.inference_ms, source.discarded = -1, 0., 0
        empty = SimpleNamespace(face_landmarks=[],facial_transformation_matrixes=[])
        source.face_landmarker.detect_for_video.return_value = empty
        source.landmarker.detect_for_video.return_value = SimpleNamespace(pose_landmarks=[])
        source.face_recovery = Mock()
        source.face_recovery.last_attempted = True
        source.face_recovery.detect.return_value = SimpleNamespace(
            face_landmarks=[[SimpleNamespace(x=.5,y=.5)]],
            facial_transformation_matrixes=[[[1,0,0,0],[0,1,0,0],[0,0,1,0],[0,0,0,1]]])
        with patch('pose_bridge.time.monotonic',return_value=1.01):
            angles, _, quality, captured = source.sample()
        self.assertEqual((angles,quality,captured),((0.,0.),1.,1.))
        self.assertEqual(source.face_status,'RETRY OK')
        source.face_recovery.remember.assert_called_once()
        self.feed()
        self.feed((20.,0.))
        source.latest = (1_050_000_000,source.frame)
        source.face_recovery.detect.return_value = None
        with patch('pose_bridge.time.monotonic',return_value=1.06):
            angles, _, quality, _ = source.sample()
        self.assertIsNone(angles)
        self.assertEqual(source.face_status,'NO FACE / RETRY FAIL')
        self.feed(angles,.05,quality=quality,width=None)
        self.assertEqual(self.filter.forward,0.)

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
        source.face_points, source.face_axes = [(.4, .2), (.6, .2), (.5, .4)], [(1, 0), (0, -1), (0, 0)]
        source.face_status, source.inference_ms = 'OK', 25.
        cv = source.cv = Mock()
        cv.resize.return_value = cv.flip.return_value = SimpleNamespace(shape=(288, 384, 3))
        cv.waitKey.return_value, cv.getWindowProperty.return_value = -1, 1
        self.feed()
        self.assertEqual(source.preview(self.filter, 20), '')
        cv.imshow.assert_called_once()
        cv.flip.assert_called_once()
        self.assertEqual(source.points, [(.4, .3), (.6, .3)])
        self.assertTrue(source.preview_open)
        labels = [call.args[1] for call in cv.putText.call_args_list]
        self.assertTrue(any('1 FACE OK' in label for label in labels))
        self.assertTrue(any('5 INTENT STOP / CENTER' in label for label in labels))
        self.assertTrue(any('Stable ' in label for label in labels))
        self.assertTrue(any('shift ' in label for label in labels))
        self.assertTrue(any('BLUE range' in label for label in labels))
        self.assertTrue(any('CONTEXT LOCK' in label for label in labels))

    def test_bounded_control_commands_and_parent_eof(self):
        commands, stop = queue.Queue(maxsize=16), threading.Event()
        chunks = [b'x' * 1024, b'x' * 1024, b'{"command":"quit"}\n', b'{"command":"cal', b'ibrate"}\n', b'']
        with patch('pose_bridge.os.read', side_effect=chunks), patch('pose_bridge.sys.stdin'):
            control_reader(commands, stop)
        self.assertEqual(commands.get_nowait(), 'r')
        self.assertTrue(commands.empty())  # Oversized line tail must not become a new command.
        self.assertTrue(stop.is_set())

    def test_integrated_preview_encodes_camera_and_recognition_marks_only(self):
        source = CameraSource.__new__(CameraSource)
        source.c, source.frame = self.c, SimpleNamespace(shape=(480, 640, 3))
        source.points, source.preview_time, source.preview_open = [(.4, .3), (.6, .3)], 0, False
        source.observation = (.5, .4, .9, 0)
        source.face_points, source.face_axes = [(.5, .2)], [(1, 0)]
        source.face_status = 'OK'
        cv = source.cv = Mock()
        cv.resize.return_value = SimpleNamespace(shape=(288, 384, 3))
        clean_frame, marked_frame = object(), object()
        cv.flip.side_effect = [clean_frame, marked_frame]
        camera_jpeg, marked_jpeg = Mock(), Mock()
        camera_jpeg.tobytes.return_value = b'camera-jpeg'
        marked_jpeg.tobytes.return_value = b'annotated-jpeg'
        cv.imencode.side_effect = [(True, camera_jpeg), (True, marked_jpeg)]
        stream = SimpleNamespace(frame=b'', camera_frame=b'')
        self.c.preview = False
        self.feed()
        source.preview(self.filter, 20, stream)
        self.assertEqual(stream.camera_frame, b'camera-jpeg')
        self.assertEqual(stream.frame, b'annotated-jpeg')
        self.assertEqual(cv.mock_calls[:3], [
            call.resize(source.frame, (384, 288)), call.flip(cv.resize.return_value, 1),
            call.imencode('.jpg', clean_frame, [cv.IMWRITE_JPEG_QUALITY, 75])])
        cv.line.assert_any_call(cv.resize.return_value, (154, 86), (230, 86), (0, 200, 255), 2)
        cv.circle.assert_any_call(cv.resize.return_value, (192, 58), 1, (200, 220, 40), -1)
        self.assertEqual(cv.mock_calls[-2:], [call.flip(cv.resize.return_value, 1),
            call.imencode('.jpg', marked_frame, [cv.IMWRITE_JPEG_QUALITY, 75])])
        cv.copyMakeBorder.assert_not_called()
        cv.putText.assert_not_called()
        cv.rectangle.assert_not_called()
        cv.imshow.assert_not_called()
        cv.waitKey.assert_not_called()

    def test_preview_http_serves_memory_only_and_releases_port(self):
        server = PreviewServer(0)
        port = server.server.server_port
        try:
            server.frame = b'jpeg-snapshot'
            server.camera_frame = b'camera-snapshot'
            for path, frame in [('preview.jpg', server.frame), ('camera.jpg', server.camera_frame)]:
                with urlopen(f'http://127.0.0.1:{port}/{path}', timeout=1) as response:
                    self.assertEqual(response.read(), frame)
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
