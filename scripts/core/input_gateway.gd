extends Node
## Hardware is normalized here; the mother only receives intent.

signal reset_requested
signal recalibration_requested
signal motion_interrupted

const KEY_BINDINGS := {
	"intent_forward": KEY_W, "intent_back": KEY_S,
	"intent_left": KEY_A, "intent_right": KEY_D, "intent_attack": KEY_SPACE,
	"intent_dash": KEY_SHIFT, "intent_quick_turn": KEY_Q,
}
const PoseReceiver = preload("res://scripts/input/pose_receiver.gd")
const Controller = preload("res://scripts/input/dualsense_adapter.gd")

@export_range(0.0, 1.0) var trigger_press := 0.20
@export_range(0.0, 1.0) var trigger_release := 0.10
@export_range(0.0, 1.0) var strong_threshold := 0.85
@export var attack_cooldown := 0.8
@export var recalibration_timeout_seconds := 8.0

var mode := "keyboard_demo"
var note := "F2: live input; T: recalibrate only; R: reset + calibration"
var source := "keyboard_demo"
var pose = PoseReceiver.new()
var controller = Controller.new()
var _armed := false
var _next_attack_ms := 0
var _focused := true
var _sample: Dictionary = {}
var _recalibration_started_ms := -1
var _wait_pose_calibration := false
var _await_neutral := false
var _motion_was_ready := false


func _ready() -> void:
	for action in KEY_BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = KEY_BINDINGS[action]
			InputMap.action_add_event(action, key)
	pose.name = "PoseReceiver"
	controller.name = "DualSenseAdapter"
	add_child(pose)
	add_child(controller)
	Input.joy_connection_changed.connect(_connection_changed)


func set_live(enabled: bool) -> void:
	motion_interrupted.emit()
	_motion_was_ready = false
	_armed = false
	_recalibration_started_ms = -1
	_await_neutral = false
	controller.select(-1)
	mode = "keyboard_demo"
	if enabled:
		var ids := Input.get_connected_joypads()
		var device: int = ids[0] if not ids.is_empty() else -1
		for id in ids:
			if "dualsense" in Input.get_joy_name(id).to_lower():
				device = id
				break
		controller.select(device)
		controller.calibrate()
		mode = "live_hardware"
		pose.start_bridge()
		note = "Hold body/controller neutral; camera starts automatically."
		if device < 0:
			note += " No controller: W/S + Space fallback."
	else:
		pose.stop_bridge()
		note = "Keyboard demo"


func read_intent() -> Dictionary:
	var keyboard := {
		"side": int(Input.get_axis("intent_left", "intent_right")),
		"turn": Input.get_axis("intent_left", "intent_right"),
		"forward": Input.get_axis("intent_back", "intent_forward"),
		"attack_pressed": Input.is_action_just_pressed("intent_attack"),
		"dash_pressed": Input.is_action_just_pressed("intent_dash"),
		"quick_turn_pressed": Input.is_action_just_pressed("intent_quick_turn"),
		"source": "keyboard_demo",
	}
	if not _focused:
		return {"side": 0, "forward": 0.0, "attack_pressed": false, "source": "unfocused", "motion_paused": _await_neutral}
	if mode == "live_hardware":
		_sample = controller.sample(get_physics_process_delta_time())
		var ready: bool = _sample.connected and not _sample.calibrating and _sample.get("gesture_valid", _sample.valid)
		if _motion_was_ready and not ready:
			motion_interrupted.emit()
		_motion_was_ready = ready
		if not _sample.connected and controller.device >= 0:
			set_live(false)
			note = "Controller disconnected; keyboard fallback. Reconnect then F2."
		else:
			# Check freshness at consumption, including slow frames/process ordering.
			pose._check_timeout(Time.get_ticks_msec())
	if _await_neutral and _calibration_blocks(keyboard):
		controller.clear_drive_intent()
		source = "recalibrating / motion stopped"
		return {"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false, "source": source, "motion_paused": true}
	if mode == "live_hardware":
		keyboard = _live_intent(keyboard, _sample, pose.tracking_lost, pose.side, pose.turn)
	source = keyboard.source
	return keyboard


func recalibrate_inputs() -> void:
	_armed = false
	_sample.clear()
	controller.calibrate()
	_wait_pose_calibration = pose.calibrate_bridge()
	_recalibration_started_ms = Time.get_ticks_msec()
	_await_neutral = true
	note = "Recalibrating: hold body/controller neutral; level continues."
	if not _wait_pose_calibration:
		note += " Pose command unavailable: F2 enables owned bridge; external bridge uses C/R."
	recalibration_requested.emit()


func _calibration_blocks(keyboard: Dictionary) -> bool:
	if _recalibration_started_ms >= 0:
		if mode != "live_hardware":
			_sample = controller.sample(get_physics_process_delta_time())
		var waiting: bool = (_wait_pose_calibration and pose.tracking_lost) or _sample.get("calibrating", false)
		var timed_out := Time.get_ticks_msec() - _recalibration_started_ms >= recalibration_timeout_seconds * 1000.0
		if waiting and not timed_out:
			return true
		_recalibration_started_ms = -1
		note += " Timed out: invalid channels use keyboard." if timed_out else " Capture finished."
		note += " Release movement/attack controls to resume (F2: keyboard)."
		return true
	if keyboard.side != 0 or not is_zero_approx(float(keyboard.forward)) or Input.is_action_pressed("intent_attack") or Input.is_action_pressed("intent_dash") or Input.is_action_pressed("intent_quick_turn"):
		return true
	if not _sample.get("motion_neutral", absf(float(_sample.get("forward", 0.0))) <= 0.01) or maxf(float(_sample.get("left", 0.0)), float(_sample.get("right", 0.0))) > trigger_release:
		return true
	if not pose.tracking_lost and not is_zero_approx(pose.turn):
		return true
	_await_neutral = false
	note += " Motion resumed."
	return false


func _live_intent(keyboard: Dictionary, sample: Dictionary, lost: bool, side: int, turn: float = NAN) -> Dictionary:
	var intent := keyboard.duplicate()
	intent.turn = float(keyboard.side)
	# Independent channels: missing Pose must not suppress fresh controller input.
	var forward_ready: bool = sample.connected and not sample.calibrating and sample.valid
	var hardware_attack := false
	if sample.connected:
		hardware_attack = _trigger(sample.left, sample.right, Time.get_ticks_msec())
	else:
		_armed = false
	if keyboard.side == 0 and not lost:
		intent.side = side
		intent.turn = float(side) if is_nan(turn) else turn
	if is_zero_approx(float(keyboard.forward)) and forward_ready:
		intent.forward = sample.forward
	elif not is_zero_approx(float(keyboard.forward)):
		controller.clear_drive_intent()
	var gestures_ready: bool = sample.connected and not sample.calibrating and sample.get("gesture_valid", sample.valid)
	if gestures_ready and is_zero_approx(float(keyboard.forward)):
		intent.dash_pressed = intent.get("dash_pressed", false) or sample.get("dash_pressed", false)
		intent.quick_turn_pressed = intent.get("quick_turn_pressed", false) or sample.get("quick_turn_pressed", false)
	intent.source = "live_hardware / side: %s / forward: %s / triggers" % [
		"Pose lost (A/D)" if lost else "Pose",
		sample.source if forward_ready else "calibrating/invalid (W/S)"]
	intent.attack_pressed = keyboard.attack_pressed or hardware_attack
	intent.attack_released = sample.connected and maxf(sample.left, sample.right) <= trigger_release
	intent.attack_strength = "strong" if minf(sample.left, sample.right) > strong_threshold else "weak"
	if keyboard.side != 0 or not is_zero_approx(float(keyboard.forward)) or keyboard.attack_pressed or keyboard.get("dash_pressed", false) or keyboard.get("quick_turn_pressed", false):
		intent.source += " + keyboard override"
	return intent


func _trigger(left: float, right: float, now: int) -> bool:
	if left <= trigger_release and right <= trigger_release:
		_armed = true
	if not _armed or left <= trigger_press or right <= trigger_press:
		return false
	_armed = false
	if now < _next_attack_ms:
		return false
	_next_attack_ms = now + int(attack_cooldown * 1000.0)
	return true


func _connection_changed(id: int, connected: bool) -> void:
	if not connected and id == controller.device:
		set_live(false)
		note = "Controller disconnected; keyboard fallback. Reconnect then F2."


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_F2:
			set_live(mode != "live_hardware")
		KEY_T:
			recalibrate_inputs()
		KEY_R:
			_armed = false
			controller.clear_drive_intent()
			_recalibration_started_ms = -1
			_await_neutral = false
			if mode == "live_hardware":
				controller.calibrate()
				pose.calibrate_bridge()
			reset_requested.emit()


func debug_text() -> String:
	return ("Shift: dash | Q: quick turn | F2: mode | T: recalibrate only | R: reset + neutral | mode: %s | source: %s\n"
		+ "Pose: %s side=%d turn=%.2f quality=%.2f | controller: %s\n%s\nbridge: %s\n"
		+ controller.feedback_capabilities()) % [
		mode, source, "LOST" if pose.tracking_lost else "OK", pose.side, pose.turn, pose.quality,
		controller.status, note, pose.bridge_status]


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_focused = false
		controller.clear_drive_intent()
		motion_interrupted.emit()
		_armed = false
		note = "Focus paused: preview continues; return to game for fresh input."
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focused = true


func _exit_tree() -> void:
	controller.select(-1)
