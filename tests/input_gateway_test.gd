extends SceneTree
## Native hardware remains UNVERIFIED here; fake samples exercise gateway safety.

const Gateway = preload("res://scripts/core/input_gateway.gd")
const Adapter = preload("res://scripts/input/dualsense_adapter.gd")

class FakeController extends "res://scripts/input/dualsense_adapter.gd":
	var frame := {"connected": true, "calibrating": false, "valid": true,
		"forward": 0.75, "left": 0.0, "right": 0.0, "source": "synthetic pitch"}
	func sample(_delta: float) -> Dictionary:
		return frame.duplicate()
	func select(id: int) -> void:
		device = id
	func calibrate() -> void:
		frame.calibrating = true

class CalibrationProbe extends "res://scripts/input/dualsense_adapter.gd":
	var native_stops := 0
	func _stop_native_calibration() -> bool:
		native_stops += 1
		return false # Gravity neutral must not depend on a native gyro-ready flag.

var gateway
var failures := 0
var checks := 0
var resets := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	gateway = Gateway.new()
	gateway.controller.free()
	gateway.controller = FakeController.new()
	# Configure the child before _ready auto-starts the default live mode.
	var camera := "--camera-smoke" in OS.get_cmdline_user_args() or "--preview-smoke" in OS.get_cmdline_user_args()
	gateway.pose.preview_enabled = "--preview-smoke" in OS.get_cmdline_user_args()
	gateway.pose.bridge_arguments = PackedStringArray(["--duration", "15"] if camera else ["--simulate"])
	root.add_child(gateway)
	if "--bridge-process" in OS.get_cmdline_user_args() or "--camera-smoke" in OS.get_cmdline_user_args() or "--preview-smoke" in OS.get_cmdline_user_args():
		await _bridge_process()
		return
	# The default regression must never open a real camera.
	gateway.pose.bridge_arguments = PackedStringArray(["--simulate"])
	gateway.reset_requested.connect(func(): resets += 1)
	_check(gateway.mode == "live_hardware" and gateway.pose.bridge_pid > 0, "startup defaults to camera/controller and starts owned bridge")
	_key(KEY_F2)
	_check(gateway.mode == "keyboard_demo" and gateway.pose.bridge_pid == -1, "first F2 selects pure keyboard and stops owned camera")
	_check(gateway.read_intent().source == "keyboard_demo", "keyboard mode remains available")
	_camera_keys()
	Input.action_press("intent_forward")
	Input.action_press("intent_left")
	var intent: Dictionary = gateway.read_intent()
	_check(intent.forward == 1.0 and intent.side == -1, "keyboard independent of missing hardware")
	Input.action_release("intent_forward")
	Input.action_release("intent_left")
	_key(KEY_F2)
	if Input.get_connected_joypads().is_empty():
		_check(gateway.mode == "live_hardware", "F2 without controller still enables camera + keyboard fallback")
	_check(gateway.pose.bridge_pid > 0, "F2 starts Python bridge")
	gateway.controller.frame.calibrating = false # Complete synthetic neutral calibration.
	gateway.mode = "live_hardware"
	_key(KEY_F2, true)
	_check(gateway.mode == "live_hardware", "key echo cannot toggle mode")
	_no_camera()
	for side in [-1, 0, 1, 0]:
		_pose(side)
		intent = gateway.read_intent()
		_check(intent.side == side and intent.forward == 0.0, "fresh Pose side %d" % side)
	_pose(1)
	gateway.pose.turn = 0.25
	intent = gateway.read_intent()
	_check(intent.turn == 0.25 and intent.side == 1, "continuous shoulder strength survives gateway")
	# Receiver not processing: consumption itself must expire an old packet.
	gateway.pose._last_valid_ms = Time.get_ticks_msec() - 400
	intent = gateway.read_intent()
	_check(intent.side == 0 and intent.forward == 0.0 and not intent.attack_pressed, "stale Pose clears both movement axes")
	Input.action_press("intent_back")
	Input.action_press("intent_right")
	gateway.controller._drive_forward = 0.6
	intent = gateway.read_intent()
	_check(intent.side == 1 and intent.forward == -1.0 and "keyboard" in intent.source, "lost Pose keyboard takeover")
	_check(gateway.controller._drive_forward == 0.0, "keyboard takeover clears retained hardware speed")
	Input.action_release("intent_back")
	Input.action_release("intent_right")
	_pose(0)
	gateway.controller.frame.valid = false
	_pose(-1)
	intent = gateway.read_intent()
	_check(intent.forward == 0.0 and intent.side == -1, "invalid motion stops forward without blocking fresh Pose")
	gateway.controller.frame.valid = true
	gateway.controller.frame.calibrating = true
	_check(gateway.read_intent().forward == 0.0, "calibration blocks movement")
	gateway.controller.frame.calibrating = false
	_key(KEY_R)
	_check(resets == 1 and gateway.controller.frame.calibrating, "R resets loop and recalibrates")
	gateway.controller.frame.calibrating = false
	_key(KEY_F2)
	_check(gateway.mode == "keyboard_demo", "F2 leaves hardware")
	gateway.mode = "live_hardware"
	_pose(1)
	gateway.pose.forward = 0.6
	_check(gateway.read_intent().forward == 0.6, "head pitch drives alongside roll")
	gateway.controller.frame.dash_pressed = true
	gateway.controller.frame.quick_turn_pressed = true
	Input.action_press("intent_dash")
	Input.action_press("intent_quick_turn")
	intent = gateway.read_intent()
	_check(not intent.dash_pressed and not intent.quick_turn_pressed, "all burst sources disabled")
	Input.action_release("intent_dash")
	Input.action_release("intent_quick_turn")
	gateway.pose._publish(0, true, 0.0)
	_triggers()
	_shoulder_buttons()
	_pitch()
	_motion_recovery()
	_calibration_tolerance()
	gateway.mode = "live_hardware"
	gateway.controller.device = 42
	gateway._connection_changed(42, false)
	_check(gateway.mode == "live_hardware", "disconnect preserves camera mode")
	gateway._connection_changed(42, true)
	_check(gateway.mode == "live_hardware", "reconnect preserves camera mode")
	gateway.mode = "live_hardware"
	gateway.controller.device = 42
	gateway.controller.frame.connected = false
	_check(gateway.read_intent().forward == 0.0 and gateway.mode == "live_hardware", "missing controller cannot disable camera")
	gateway.controller._drive_forward = 0.6
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(gateway.read_intent().source == "unfocused", "focus loss neutralizes input")
	_check(gateway.controller._drive_forward == 0.0, "focus loss clears retained hardware speed")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	print("INPUT_GATEWAY_TEST: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	quit(0 if failures == 0 else 1)


func _camera_keys() -> void:
	var observed := {"look": Vector2.ZERO}
	var receive := func(yaw: float, enabled: bool, pitch: float):
		observed.look = Vector2(yaw, pitch) if enabled else Vector2.ZERO
	gateway.camera_look_requested.connect(receive)
	for key in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_J, KEY_K, KEY_I, KEY_L]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = true
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		gateway.read_intent()
		var expected: Vector2 = {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT,
			KEY_UP: Vector2(0, 1), KEY_DOWN: Vector2(0, -1)}.get(key, Vector2.ZERO)
		_check(observed.look == expected, "physical %s emits expected camera intent without debug-key overlap" % OS.get_keycode_string(key))
		var release := event.duplicate() as InputEventKey
		release.pressed = false
		Input.parse_input_event(release)
		Input.flush_buffered_events()
	gateway.camera_look_requested.disconnect(receive)


func _bridge_process() -> void:
	var camera := "--camera-smoke" in OS.get_cmdline_user_args() or "--preview-smoke" in OS.get_cmdline_user_args()
	gateway.pose.preview_enabled = "--preview-smoke" in OS.get_cmdline_user_args()
	gateway.pose.bridge_arguments = PackedStringArray(["--duration", "15"] if camera else ["--simulate"])
	var pid: int = gateway.pose.bridge_pid
	_check(gateway.mode == "live_hardware" and pid > 0, "startup creates owned Python process in default live mode")
	gateway.pose.start_bridge()
	_check(gateway.pose.bridge_pid == pid, "repeated start cannot duplicate child")
	var deadline := Time.get_ticks_msec() + 12000
	while (gateway.pose.seq < 2 or (camera and gateway.pose._capture_id <= 0) or (gateway.pose.preview_enabled and not gateway.pose.preview_visible)) and Time.get_ticks_msec() < deadline and gateway.pose.bridge_pid > 0:
		await create_timer(0.02).timeout
	_check(gateway.pose.seq >= 2, "F2 child sends real localhost UDP packets")
	if camera:
		_check(gateway.pose._capture_id > 0, "camera delivered a real captured frame")
	if gateway.pose.preview_enabled:
		_check(gateway.pose.preview_visible, "Python generated a local preview frame")
	if gateway.pose.seq < 2:
		print("BRIDGE_DIAGNOSTIC ", gateway.pose._bridge_output)
	print("BRIDGE_SMOKE camera=%s seq=%d lost=%s status=%s" % [camera, gateway.pose.seq, gateway.pose.tracking_lost, gateway.pose.bridge_status])
	var revision: int = gateway.pose._revision
	_key(KEY_R)
	deadline = Time.get_ticks_msec() + 4000
	while gateway.pose._revision <= revision and Time.get_ticks_msec() < deadline:
		await create_timer(0.02).timeout
	_check(gateway.pose._revision > revision and gateway.pose.tracking_lost, "R commands a new Python calibration revision")
	_key(KEY_F2)
	_check(gateway.pose.bridge_pid == -1 and (pid <= 0 or not OS.is_process_running(pid)), "F2 stops owned child")
	_check(gateway.pose.tracking_lost and gateway.pose.side == 0, "stopping clears old Pose")
	_key(KEY_F2)
	pid = gateway.pose.bridge_pid
	_check(pid > 0, "F2 can restart after stop")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(pid > 0 and OS.is_process_running(pid), "preview retains camera while game is unfocused")
	_check(gateway.read_intent().source == "unfocused", "preview focus suppresses all game input")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	_key(KEY_F2)
	# A missing interpreter reports failure without disabling usable controller input.
	gateway.pose.python_executable = "res://missing-python-for-test.exe"
	_key(KEY_F2)
	_check(gateway.pose.bridge_pid == -1 and "FAILED" in gateway.pose.bridge_status, "missing Python has visible failure")
	gateway.controller.frame.calibrating = false
	_check(gateway.read_intent().forward == 0.0, "bridge launch failure keeps movement stopped")
	_key(KEY_F2)
	gateway.pose.python_executable = ""
	gateway.pose.bridge_arguments = PackedStringArray(["--model", "missing-model-for-test.task"])
	_key(KEY_F2)
	deadline = Time.get_ticks_msec() + 5000
	while gateway.pose.bridge_pid > 0 and Time.get_ticks_msec() < deadline:
		await create_timer(0.02).timeout
	_check(gateway.pose.bridge_pid == -1 and "Missing face/pose model" in gateway.pose.bridge_status, "child startup failure reaches status panel")
	_key(KEY_F2)
	var sender := PacketPeerUDP.new()
	sender.set_dest_address("127.0.0.1", 5055)
	sender.put_packet(JSON.stringify({"v": 1, "seq": 0, "side": -1, "quality": 0.9, "valid": true}).to_utf8_buffer())
	await create_timer(0.05).timeout
	_key(KEY_F2)
	_check(gateway.pose.bridge_pid == -1 and "EXTERNAL" in gateway.pose.bridge_status, "fresh external bridge reused")
	_key(KEY_F2)
	sender.put_packet(JSON.stringify({"v": 1, "seq": 1, "side": 1, "quality": 0.9, "valid": true}).to_utf8_buffer())
	await create_timer(0.05).timeout
	_check(gateway.pose.side == 1, "stopping does not terminate external sender")
	sender.close()
	# Exit cleanup uses the same receiver hook as closing the game.
	gateway.pose._last_packet_ms = -1
	gateway.pose.bridge_arguments = PackedStringArray(["--simulate"])
	_key(KEY_F2)
	pid = gateway.pose.bridge_pid
	gateway.free()
	_check(pid > 0 and not OS.is_process_running(pid), "scene exit stops owned child")
	print("BRIDGE_PROCESS_TEST: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	quit(0 if failures == 0 else 1)


func _no_camera() -> void:
	# No Pose packet ever received: use the real gateway read path with fresh controller samples.
	var intent: Dictionary = gateway.read_intent()
	_check(gateway.pose.tracking_lost and intent.side == 0 and intent.forward == 0.0,
		"no camera: controller pitch cannot move mother")
	gateway.controller.frame.forward = -0.5
	_check(gateway.read_intent().forward == 0.0, "no camera: live controller reverse")
	gateway.controller.frame.forward = 0.0
	_check(gateway.read_intent().forward == 0.0, "no camera: controller neutral stops movement")
	gateway.controller.frame.left = 0.9
	gateway.controller.frame.right = 0.9
	_check(gateway.read_intent().attack_pressed, "no camera: joint trigger rising edge reaches game intent")
	_check(not gateway.read_intent().attack_pressed, "no camera: held triggers cannot repeat")
	gateway.controller.frame.left = 0.0
	gateway.controller.frame.right = 0.0
	gateway.controller.frame.forward = 0.75
	gateway._next_attack_ms = 0
	_check("live_hardware" in gateway.read_intent().source, "no camera: source still identifies live controller")


func _pose(side: int) -> void:
	gateway.pose._publish(side, false, 0.95)
	gateway.pose._last_valid_ms = Time.get_ticks_msec()


func _key(key: Key, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.echo = echo
	gateway._unhandled_key_input(event)


func _triggers() -> void:
	gateway._armed = false
	_check(not gateway._trigger(1.0, 1.0, 1000), "held on entry cannot attack")
	gateway._trigger(0.0, 0.0, 1000)
	_check(not gateway._trigger(1.0, 0.0, 1000), "one trigger cannot attack")
	_check(not gateway._trigger(0.19, 0.19, 1000), "shallow press below early threshold does not fire")
	_check(not gateway._trigger(0.21, 0.20, 1000), "both triggers must cross early threshold")
	_check(gateway._trigger(0.21, 0.21, 1000), "early joint press fires once below old threshold")
	_check(not gateway._trigger(1.0, 1.0, 5000), "held cannot repeat after cooldown")
	gateway._trigger(0.2, 0.5, 5000)
	_check(not gateway._trigger(0.9, 0.9, 5000), "both triggers must release")
	gateway._trigger(0.11, 0.11, 5000)
	_check(not gateway._trigger(0.21, 0.21, 5000), "partial release above 10 percent cannot rearm")
	gateway._trigger(0.10, 0.10, 5000)
	_check(gateway._trigger(0.9, 0.9, 5000), "release then press fires again")
	gateway._trigger(0.0, 0.0, 5100)
	_check(not gateway._trigger(0.9, 0.9, 5100), "cooldown rejects rapid re-press")
	_check(not gateway._trigger(0.9, 0.9, 9000), "cooldown does not defer held press")
	gateway._trigger(0.0, 0.0, 9000)
	_check(not gateway._trigger(0.20, 0.20, 9000), "press threshold requires greater than 0.20")
	gateway._next_attack_ms = 0
	var keyboard := {"side": 0, "forward": 0.0, "attack_pressed": false, "source": "keyboard_demo"}
	var frame: Dictionary = gateway.controller.frame.duplicate()
	frame.connected = true
	frame.left = 0.0
	frame.right = 0.0
	_check(gateway._live_intent(keyboard, frame, false, 0).attack_released, "released triggers expose normalized rearm state")
	frame.left = 0.9
	frame.right = 0.9
	var intent: Dictionary = gateway._live_intent(keyboard, frame, false, 0)
	_check(not intent.attack_released, "held triggers cannot rebuild feedback wall")
	_check(intent.attack_pressed and intent.attack_strength == "strong", "combined sample exposes strong single edge")
	_check(not gateway._live_intent(keyboard, frame, true, 1).attack_pressed, "Pose loss cannot repeat a held trigger attack")
	_check(not gateway._live_intent(keyboard, frame, false, 0).attack_pressed, "Pose recovery cannot repeat a held trigger attack")
	frame.left = 0.0
	frame.right = 0.0
	frame.valid = false
	frame.calibrating = true
	gateway._live_intent(keyboard, frame, true, 0)
	frame.left = 0.9
	frame.right = 0.9
	gateway._next_attack_ms = 0
	_check(gateway._live_intent(keyboard, frame, true, 0).attack_pressed,
		"buttons work independently of Pose, invalid motion and calibration")
	frame.valid = true
	frame.calibrating = false
	keyboard.side = -1
	keyboard.forward = -1.0
	intent = gateway._live_intent(keyboard, frame, false, 1)
	_check(intent.side == -1 and intent.forward == -1.0, "keyboard overrides conflicting hardware")
	keyboard.side = 0
	keyboard.forward = 0.0
	frame.l1 = true
	frame.r1 = true
	gateway._armed = true
	gateway._quick_turn_armed = true
	var previous_cooldown: int = gateway._next_attack_ms
	intent = gateway._live_intent(keyboard, frame, false, 1, 0.6, 0.8, true)
	_check(intent.forward == 0.8 and intent.side == 0 and intent.turn == 0.0,
		"forward-only mode keeps head pitch without head steering")
	_check(not intent.attack_pressed and not intent.quick_turn_pressed and gateway._next_attack_ms == previous_cooldown,
		"forward-only mode ignores trigger and bumper combos without consuming attack cooldown")


func _shoulder_buttons() -> void:
	var frame: Dictionary = gateway.controller.frame
	frame.connected = true
	frame.calibrating = false
	frame.valid = false # Digital buttons do not require an IMU sample.
	frame.l1 = true
	frame.r1 = true
	gateway._quick_turn_armed = false
	_check(not gateway.read_intent().quick_turn_pressed, "held on entry cannot quick turn")
	frame.l1 = false
	frame.r1 = false
	_check(not gateway.read_intent().quick_turn_pressed, "released bumpers arm without firing")
	frame.l1 = true
	_check(not gateway.read_intent().quick_turn_pressed, "L1 alone cannot quick turn")
	frame.r1 = true
	var intent: Dictionary = gateway.read_intent()
	_check(intent.quick_turn_pressed, "L1+R1 works with missing Pose and invalid IMU")
	var body = load("res://scripts/behavior/mother.gd").new()
	body.obstacle_mask = 0
	root.add_child(body)
	body.advance(intent, 1.0 / 60.0)
	_check(body.motion_state == body.Motion.QUICK_TURN, "bumper intent starts existing quick-turn action")
	for index in range(35):
		body.advance({"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false}, 1.0 / 60.0)
	_check(absf(angle_difference(PI, body.rotation.y)) < 0.001 and body.position.is_zero_approx(), "bumper action completes 180 degrees without travel")
	body.free()
	_check(not gateway.read_intent().quick_turn_pressed, "held bumpers cannot repeat")
	frame.r1 = false
	gateway.read_intent()
	frame.r1 = true
	_check(not gateway.read_intent().quick_turn_pressed, "both bumpers must release to rearm")
	frame.l1 = false
	frame.r1 = false
	gateway.read_intent()
	frame.l1 = true
	frame.r1 = true
	_check(gateway.read_intent().quick_turn_pressed, "full release permits next quick turn")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(not gateway.read_intent().get("quick_turn_pressed", false), "focus loss blocks quick turn")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	_check(not gateway.read_intent().quick_turn_pressed, "focus return while held cannot fire")
	frame.l1 = false
	frame.r1 = false
	gateway.read_intent()
	_key(KEY_R)
	frame.calibrating = false
	frame.l1 = true
	frame.r1 = true
	_check(not gateway.read_intent().quick_turn_pressed, "R clears bumper arming")
	frame.l1 = false
	frame.r1 = false
	gateway.read_intent()
	frame.calibrating = true
	frame.l1 = true
	frame.r1 = true
	_check(not gateway.read_intent().quick_turn_pressed, "calibration suppresses combo")
	frame.calibrating = false
	_check(not gateway.read_intent().quick_turn_pressed, "held through calibration cannot fire")
	frame.connected = false
	_check(not gateway.read_intent().quick_turn_pressed, "disconnect suppresses combo")
	frame.connected = true
	_check(not gateway.read_intent().quick_turn_pressed, "held through reconnect cannot fire")
	frame.l1 = false
	frame.r1 = false
	frame.valid = true
	gateway.read_intent()


func _pitch() -> void:
	var adapter := Adapter.new()
	_check(adapter.sample(0.016).forward == 0.0, "native adapter without device returns neutral")
	_check(adapter._gravity_valid(Vector3(0, -9.81, 0)) and not adapter._gravity_valid(Vector3.ZERO), "gravity validity")
	_check(not adapter._gravity_valid(Vector3(NAN, 0, 0)), "nonfinite gravity rejected")
	var fixed_walk := true
	for angle in [9.0, 20.0, 30.0, 44.0]:
		fixed_walk = fixed_walk and adapter._forward_target(angle) == adapter.walk_speed_ratio
	_check(fixed_walk, "all downward angles below fast threshold select the same walk gear")
	_check(adapter._forward_target(45.0) == 1.0 and adapter._forward_target(80.0) == 1.0, "45 degrees selects a fixed full-speed gear")
	_check(adapter._forward_target(44.0) == 1.0 and adapter._forward_target(41.0) == adapter.walk_speed_ratio, "gear hysteresis rejects boundary tremor then downshifts")
	adapter.clear_drive_intent()
	var first: float = adapter._pitch_forward(20.0, 1.0 / 60.0)
	var forward := _hold_pitch(adapter, 20.0, 0.5)
	_check(forward > first and forward < 0.25, "walk is still building speed after half a second")
	forward = _hold_pitch(adapter, 20.0, 0.5)
	_check(first > 0.0 and first < forward and is_equal_approx(forward, 0.25), "walk starts gradually and settles at 25 percent")
	first = adapter._pitch_forward(45.0, 1.0 / 60.0)
	forward = _hold_pitch(adapter, 45.0, 1.0)
	_check(forward > 0.25 and forward < 0.7, "upshift is still building speed after one second")
	forward = _hold_pitch(adapter, 45.0, 2.0)
	_check(first > 0.25 and first < 1.0 and is_equal_approx(forward, 1.0), "fast gear accelerates gradually to 100 percent")
	first = adapter._pitch_forward(20.0, 1.0 / 60.0)
	_check(first < 1.0 and first > 0.25 and is_equal_approx(_hold_pitch(adapter, 20.0, 2.0), 0.25), "downshift gradually settles back to fixed walk speed")
	forward = _hold_pitch(adapter, 45.0, 4.0)
	first = adapter._pitch_forward(0.0, 1.0 / 60.0)
	_check(first > 0.0 and first < forward and _hold_pitch(adapter, 0.0, 4.0) == 0.0, "neutral coasts down and stops without reversing")
	_hold_pitch(adapter, 45.0, 5.0)
	first = adapter._pitch_forward(-20.0, 1.0 / 60.0)
	_check(first > 0.0 and first < 1.0, "up tilt brakes forward travel before reversing")
	var stopped := false
	var no_reverse := true
	for index in range(180):
		forward = adapter._pitch_forward(-20.0, 1.0 / 60.0)
		no_reverse = no_reverse and forward >= 0.0
		if forward == 0.0:
			stopped = true
			break
	_check(stopped and no_reverse, "braking reaches an explicit zero-speed frame")
	_check(_hold_pitch(adapter, -20.0, 0.2) == 0.0, "continued pull waits at rest before backing")
	_check(is_equal_approx(_hold_pitch(adapter, -20.0, 1.0), -0.1), "continued up tilt backs at only 10 percent")
	_check(adapter._pitch_forward(20.0, 0.1) < 0.0 and adapter._pitch_forward(20.0, 0.1) == 0.0, "backing must stop before forward acceleration")
	_hold_pitch(adapter, 45.0, 3.0)
	adapter.clear_drive_intent()
	_check(adapter._pitch_forward(0.0, 0.016) == 0.0, "clearing the drive cannot retain coasting speed")
	_hold_pitch(adapter, 45.0, 3.0)
	_check(adapter._pitch_forward(NAN, 0.016) == 0.0, "corrupt pitch clears retained speed")
	_check(adapter._deadzone(0.1, 0.18, 1.0) == 0.0, "stick fallback deadzone")
	adapter.free()
	for fps in [30, 60, 120]:
		adapter = Adapter.new()
		forward = _hold_pitch(adapter, 45.0, 1.0, fps)
		_check(is_equal_approx(forward, 0.35), "acceleration is time-based at %d Hz" % fps)
		_check(is_equal_approx(_hold_pitch(adapter, -45.0, 2.0, fps), -0.1), "brake then reverse works at %d Hz" % fps)
		adapter.free()


func _hold_pitch(adapter, degrees: float, seconds: float, fps: int = 60) -> float:
	var value := 0.0
	for index in range(int(seconds * fps)):
		value = adapter._pitch_forward(degrees, 1.0 / fps)
	return value


func _motion_recovery() -> void:
	var adapter := Adapter.new()
	adapter.neutral_valid = true
	adapter.neutral_pitch = 0.0
	var down := Vector3(0.0, -9.81 * cos(deg_to_rad(25.0)), -9.81 * sin(deg_to_rad(25.0)))
	var motion := {"gravity": down, "gyro": Vector3.ZERO, "acceleration": down, "ready": true}
	var sample: Dictionary
	for index in range(120):
		sample = _motion_tick(adapter, motion)
	_check(sample.valid and sample.forward > 0.0, "controller nose down means forward")
	motion.acceleration = Vector3(0, -18.0, 0) # Brief movement, not a new neutral.
	sample = _motion_tick(adapter, motion)
	_check(not sample.valid and sample.forward == 0.0, "dynamic spike immediately stops movement")
	_check(adapter.neutral_valid and adapter.neutral_pitch == 0.0, "single bad sample preserves calibrated neutral")
	motion.acceleration = down
	sample = _motion_tick(adapter, motion)
	_check(not sample.valid and sample.forward == 0.0, "one good frame cannot instantly resume old movement")
	for index in range(120):
		sample = _motion_tick(adapter, motion)
	_check(sample.valid and sample.forward > 0.0, "fresh stable motion recovers without R")
	# Repeated short failures over 30 seconds must never force recalibration or retain old output.
	var safe := true
	for index in range(1800):
		motion.ready = index % 120 != 0
		sample = _motion_tick(adapter, motion)
		safe = safe and adapter.neutral_valid and (sample.valid or sample.forward == 0.0)
	_check(safe, "30s sensor dropouts preserve neutral and output only fresh valid samples")
	motion.ready = true
	motion.gravity = Vector3(NAN, 0, 0)
	sample = _motion_tick(adapter, motion)
	_check(not sample.valid and sample.forward == 0.0 and adapter.neutral_valid, "corrupt gravity stops output without discarding neutral")
	motion.gravity = Vector3.ZERO
	for index in range(120):
		sample = _motion_tick(adapter, motion)
	_check(not sample.valid and sample.forward == 0.0 and adapter.neutral_valid, "persistent invalid data never reuses last forward")
	motion.gravity = down
	motion.gyro = Vector3(0, NAN, 0)
	sample = _motion_tick(adapter, motion)
	_check(not sample.valid and sample.forward == 0.0, "nonfinite gyro cannot drive movement")
	motion.gyro = Vector3.ZERO
	motion.gravity.z = -down.z
	motion.acceleration = motion.gravity
	for index in range(120):
		sample = _motion_tick(adapter, motion)
	_check(sample.valid and sample.forward < 0.0, "controller nose up means reverse")
	motion.gravity = Vector3(0, -9.81, 0)
	motion.acceleration = motion.gravity
	sample = _motion_tick(adapter, motion)
	_check(sample.forward < 0.0 and _hold_pitch(adapter, 0.0, 1.0) == 0.0, "neutral coasts to a stop after recovery")
	motion.ready = false
	_motion_tick(adapter, motion)
	motion.ready = true
	for index in range(120):
		sample = _motion_tick(adapter, motion)
	_check(sample.forward == 0.0, "sensor recovery at neutral cannot resume old coasting speed")
	adapter.calibrate()
	_check(not adapter.neutral_valid, "explicit recalibration deliberately clears old neutral")
	adapter.neutral_valid = true
	adapter.sample(1.0 / 60.0) # No device: true disconnect must still invalidate neutral.
	_check(not adapter.neutral_valid, "disconnect cannot preserve neutral from an old device")
	adapter.free()


func _calibration_tolerance() -> void:
	var adapter := CalibrationProbe.new()
	adapter._calibration_start = 0
	var motion := {"gravity": Vector3.DOWN * 9.81, "gyro": Vector3.ZERO,
		"acceleration": Vector3.DOWN * 9.81, "ready": true}
	var stayed_stopped := true
	for index in range(140):
		var angle := deg_to_rad(12.0 + sin(index * 0.7) * 2.0)
		motion.gravity = Vector3(0, -cos(angle), sin(angle)) * 9.81
		motion.acceleration = motion.gravity
		motion.gyro = Vector3(1.0 if index in [14, 43, 79] else 0.25, 0, 0)
		var sample: Dictionary = _motion_tick(adapter, motion)
		stayed_stopped = stayed_stopped and not sample.valid and sample.forward == 0.0
		if adapter.neutral_valid:
			break
	_check(adapter.neutral_valid and stayed_stopped, "natural tremor and isolated spikes calibrate while output remains stopped")
	_check(absf(rad_to_deg(adapter.neutral_pitch) - 12.0) < 0.5, "small tremor averages to an accurate gravity neutral")
	_check(adapter.native_stops == 1 and "unconfirmed" in adapter.status, "gravity success reports unconfirmed native gyro honestly")
	adapter._clear_calibration_samples()
	adapter._calibration_start = 0
	adapter.neutral_valid = false
	motion.gravity = Vector3.DOWN * 9.81
	motion.acceleration = motion.gravity
	motion.gyro = Vector3.ZERO
	for index in range(30):
		_motion_tick(adapter, motion)
	var count: int = adapter._neutral_count
	var good_seconds: float = adapter._calibration_good_seconds
	motion.ready = false
	_motion_tick(adapter, motion)
	_check(adapter._neutral_count == count and adapter._calibration_good_seconds == good_seconds, "single bad frame neither contributes nor erases calibration progress")
	for index in range(30):
		_motion_tick(adapter, motion)
	_check(adapter._neutral_count == 0 and adapter._calibration_good_seconds == 0.0, "sustained sensor loss clears stale calibration samples")
	motion.ready = true
	motion.gyro = Vector3(0.8, 0, 0)
	for index in range(180):
		_motion_tick(adapter, motion)
	_check(not adapter.neutral_valid and adapter._neutral_count == 0, "obvious continuous rotation cannot calibrate")
	motion.gyro = Vector3(0.25, 0, 0)
	for index in range(180):
		var angle := deg_to_rad(index * 0.3)
		motion.gravity = Vector3(0, -cos(angle), sin(angle)) * 9.81
		motion.acceleration = motion.gravity
		_motion_tick(adapter, motion)
	_check(not adapter.neutral_valid, "slow sustained posture drift also restarts collection")
	adapter.free()
	for fps in [30, 60, 120]:
		adapter = CalibrationProbe.new()
		adapter._calibration_start = 0
		motion.gravity = Vector3.DOWN * 9.81
		motion.acceleration = motion.gravity
		motion.gyro = Vector3.ZERO
		for index in range(fps * 2 + 2):
			adapter._sample_motion({"valid": false, "forward": 0.0}, motion, 1.0 / fps)
			if adapter.neutral_valid:
				break
		_check(adapter.neutral_valid, "stable neutral succeeds at %d Hz" % fps)
		adapter.free()
	adapter = CalibrationProbe.new()
	adapter._calibration_start = 0
	adapter.calibration_seconds = 0.1
	adapter._sample_motion({"valid": false, "forward": 0.0}, motion, 10.0)
	_check(not adapter.neutral_valid and adapter._neutral_count == 1, "a long frame cannot stand in for enough calibration samples")
	adapter.free()


func _motion_tick(adapter, motion: Dictionary) -> Dictionary:
	return adapter._sample_motion({"valid": false, "forward": 0.0}, motion, 1.0 / 60.0)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
