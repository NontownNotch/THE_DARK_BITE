extends Node
## Hardware is normalized here; the mother only receives intent.

signal reset_requested
signal game_restart_requested
signal recalibration_requested
signal motion_interrupted
signal movement_noise_toggle_requested
signal camera_look_requested(value: float, enabled: bool, pitch_value: float)
signal reveal_skip_requested
signal opening_beat_requested(index: int)
signal guard_preview_requested

const KEYBOARD_QUICK_TURN_KEY := KEY_E
const KEY_BINDINGS := {
	"intent_forward": KEY_W, "intent_back": KEY_S,
	"intent_left": KEY_A, "intent_right": KEY_D, "intent_attack": KEY_SPACE,
	"intent_dash": KEY_SHIFT,
	"camera_look_left": KEY_LEFT, "camera_look_right": KEY_RIGHT,
	"camera_look_down": KEY_DOWN, "camera_look_up": KEY_UP,
}
const PoseReceiver = preload("res://scripts/input/pose_receiver.gd")
const Controller = preload("res://scripts/input/dualsense_adapter.gd")

@export_range(0.0, 1.0) var trigger_press := 0.20
@export_range(0.0, 1.0) var trigger_release := 0.10
@export_range(0.0, 1.0) var strong_threshold := 0.85
@export var attack_cooldown := 0.8
@export var recalibration_timeout_seconds := 8.0
@export var start_live := true
@export var splash_key: Key = KEY_Q
@export var keyboard_quick_turn := false
@export var opening_controls := false
@export var opening_reveals := false
@export_node_path("Node3D") var pose_mother_path: NodePath

var mode := "keyboard_demo"
var pose_enabled := true
var note := "F2: live input; T: recalibrate only; R: reset + calibration"
var source := "keyboard_demo"
var opening_beat_previews_blocked := false
var pose = PoseReceiver.new()
var controller = Controller.new()
var _armed := false
var _quick_turn_armed := false
var _keyboard_turn_armed := false
var _opening_attack_key_armed := false
var _opening_splash_key_armed := false
var _opening_lateral_key_armed := false
var _opening_lateral_pose_armed := false
var _keyboard_turn_binding: InputEventKey
var _next_attack_ms := 0
var _focused := true
var _sample: Dictionary = {}
var _recalibration_started_ms := -1
var _wait_pose_calibration := false
var _await_neutral := false
var _motion_was_ready := false


func _ready() -> void:
	set_process_input(opening_reveals and OS.is_debug_build())
	if not InputMap.has_action("splash_escape"):
		InputMap.add_action("splash_escape")
		var splash := InputEventKey.new()
		splash.physical_keycode = splash_key
		InputMap.action_add_event("splash_escape", splash)
	for action in KEY_BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = KEY_BINDINGS[action]
			InputMap.action_add_event(action, key)
	if not InputMap.has_action("intent_quick_turn"):
		InputMap.add_action("intent_quick_turn")
	if opening_controls or keyboard_quick_turn:
		var turn_key := InputEventKey.new()
		turn_key.physical_keycode = KEYBOARD_QUICK_TURN_KEY
		if not InputMap.action_has_event("intent_quick_turn", turn_key):
			InputMap.action_add_event("intent_quick_turn", turn_key)
			_keyboard_turn_binding = turn_key
	pose.name = "PoseReceiver"
	if not pose_mother_path.is_empty():
		pose.mother_context_path = NodePath("../" + String(pose_mother_path))
	controller.name = "DualSenseAdapter"
	add_child(pose)
	add_child(controller)
	Input.joy_connection_changed.connect(_connection_changed)
	set_live(start_live)


func use_guard_controls() -> void:
	opening_controls = false
	opening_reveals = false
	keyboard_quick_turn = true
	set_process_input(game_restart_requested.has_connections())


func bind_game_restart(callback: Callable) -> void:
	game_restart_requested.connect(callback)
	set_process_input(true)


func set_live(enabled: bool, use_pose: bool = true) -> void:
	pose.clear_head_shake()
	_quick_turn_armed = false
	_keyboard_turn_armed = false
	camera_look_requested.emit(0.0, false, 0.0)
	motion_interrupted.emit()
	_motion_was_ready = false
	_armed = false
	_recalibration_started_ms = -1
	_await_neutral = opening_controls
	pose_enabled = use_pose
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
		if pose_enabled:
			pose.start_bridge()
			note = "Hold body/controller neutral; camera starts automatically."
		else:
			pose.stop_bridge()
			note = "USB mode; use keyboard movement."
		if device < 0:
			note += " No controller: camera movement + Space fallback." if pose_enabled else " No controller: keyboard fallback."
	else:
		pose.stop_bridge()
		note = "Keyboard demo"
	source = mode


func read_intent(allow_camera_look := true, forward_only := false) -> Dictionary:
	var turn := 0.0 if forward_only else Input.get_axis("intent_left", "intent_right")
	var keyboard := {
		"splash_escape": not forward_only and Input.is_action_just_pressed("splash_escape"),
		"side": int(turn),
		"turn": turn,
		"forward": Input.get_action_strength("intent_forward") if forward_only else Input.get_axis("intent_back", "intent_forward"),
		"attack_pressed": not forward_only and Input.is_action_just_pressed("intent_attack"),
		"dash_pressed": false,
		"quick_turn_pressed": false,
		"source": "keyboard_demo",
	}
	if not _focused:
		camera_look_requested.emit(0.0, false, 0.0)
		return {"side": 0, "forward": 0.0, "attack_pressed": false, "source": "unfocused", "motion_paused": _await_neutral}
	if mode == "live_hardware":
		_sample = controller.sample(get_physics_process_delta_time())
		var ready: bool = pose_enabled and not pose.tracking_lost
		if _motion_was_ready and not ready:
			motion_interrupted.emit()
		_motion_was_ready = ready
		pose._check_timeout(Time.get_ticks_msec())
	if _await_neutral and _calibration_blocks(keyboard, forward_only):
		pose.clear_head_shake()
		_quick_turn_armed = false
		camera_look_requested.emit(0.0, false, 0.0)
		controller.clear_drive_intent()
		source = "recalibrating / motion stopped"
		return {"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false, "source": source, "motion_paused": true}
	if opening_controls or keyboard_quick_turn:
		keyboard.quick_turn_pressed = _read_keyboard_quick_turn(not forward_only)
	if mode == "live_hardware":
		keyboard = _live_intent(keyboard, _sample, not pose_enabled or pose.tracking_lost, pose.side, pose.turn, pose.forward, forward_only)
		if pose_enabled:
			var head_shake: bool = pose.take_head_shake()
			keyboard.splash_escape = keyboard.splash_escape or (not forward_only and head_shake)
	source = keyboard.source
	if allow_camera_look and not forward_only:
		_publish_camera_look()
	else:
		camera_look_requested.emit(0.0, false, 0.0)
	return keyboard


func _publish_camera_look() -> void:
	var look := Input.get_axis("camera_look_left", "camera_look_right")
	var pitch := Input.get_axis("camera_look_down", "camera_look_up")
	if mode == "keyboard_demo" or not is_zero_approx(look) or not is_zero_approx(pitch):
		# Released keyboard look is neutral input, so the rig can recenter gradually.
		camera_look_requested.emit(look, true, pitch)
		return
	var enabled: bool = mode == "live_hardware" and _sample.get("connected", false) and _sample.get("valid", false) and not _sample.get("calibrating", false)
	var value := float(_sample.get("camera_look", 0.0)) if enabled else 0.0
	pitch = float(_sample.get("camera_look_pitch", 0.0)) if enabled else 0.0
	camera_look_requested.emit(clampf(value, -1.0, 1.0) if is_finite(value) else 0.0,
		enabled, clampf(pitch, -1.0, 1.0) if is_finite(pitch) else 0.0)


func require_fresh_opening_intent() -> void:
	pose.clear_head_shake()
	_quick_turn_armed = false
	_keyboard_turn_armed = false
	_armed = false
	controller.clear_drive_intent()
	_await_neutral = true


func require_fresh_opening_attack() -> void:
	require_fresh_opening_intent()
	_opening_attack_key_armed = not Input.is_action_pressed("intent_attack")


func require_fresh_opening_turn() -> void:
	require_fresh_opening_intent()
	_keyboard_turn_armed = not Input.is_action_pressed("intent_quick_turn")
	camera_look_requested.emit(0.0, false, 0.0)


func require_fresh_opening_splash() -> void:
	require_fresh_opening_intent()
	_opening_splash_key_armed = not Input.is_action_pressed("splash_escape")


func read_opening_splash_intent() -> Dictionary:
	var intent := {"source": mode if _focused else "unfocused",
		"side": 0, "turn": 0.0, "forward": 0.0, "splash_escape": false}
	if not _focused:
		_opening_splash_key_armed = false
		return intent
	var keyboard := _opening_splash_key_armed and Input.is_action_just_pressed("splash_escape")
	_opening_splash_key_armed = not Input.is_action_pressed("splash_escape")
	var head_shake := false
	if mode == "live_hardware" and pose_enabled:
		pose._check_timeout(Time.get_ticks_msec())
		head_shake = pose.has_calibrated_tracking() and pose.take_head_shake()
	intent.splash_escape = keyboard or head_shake
	return intent


func require_fresh_opening_lateral(threshold: float) -> void:
	require_fresh_opening_intent()
	_opening_lateral_key_armed = not _opening_lateral_keys_held()
	_opening_lateral_pose_armed = absf(_opening_lateral_pose_turn()) <= threshold
	camera_look_requested.emit(0.0, false, 0.0)


func read_opening_lateral_intent(threshold: float) -> Dictionary:
	var intent := {"source": mode if _focused else "unfocused",
		"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false}
	if not _focused:
		_opening_lateral_key_armed = false
		_opening_lateral_pose_armed = false
		return intent
	var key_turn := Input.get_axis("intent_left", "intent_right")
	var pose_turn := _opening_lateral_pose_turn()
	if _opening_lateral_key_armed and absf(key_turn) > threshold:
		intent.turn = key_turn
	elif _opening_lateral_pose_armed and is_finite(pose_turn) and absf(pose_turn) > threshold:
		intent.turn = pose_turn
	_opening_lateral_key_armed = not _opening_lateral_keys_held()
	_opening_lateral_pose_armed = absf(pose_turn) <= threshold
	if is_zero_approx(float(intent.turn)):
		return intent
	intent.side = int(signf(float(intent.turn)))
	if mode == "live_hardware":
		_sample = controller.sample(get_physics_process_delta_time())
	# Held actions excluded from the lesson still need their normal neutral gate.
	_await_neutral = _recalibration_started_ms >= 0 or _controls_held(intent, true)
	pose.clear_head_shake()
	return intent


func _opening_lateral_keys_held() -> bool:
	return Input.is_action_pressed("intent_left") or Input.is_action_pressed("intent_right")


func _opening_lateral_pose_turn() -> float:
	if mode == "live_hardware" and pose_enabled:
		pose._check_timeout(Time.get_ticks_msec())
		if pose.has_calibrated_tracking():
			return pose.turn
	return NAN


func read_opening_turn_intent() -> Dictionary:
	var intent := {"source": mode if _focused else "unfocused",
		"side": 0, "turn": 0.0, "forward": 0.0, "quick_turn_pressed": false}
	if not _focused:
		return intent
	var keyboard_turn := _read_keyboard_quick_turn()
	var shoulder_turn: bool = mode == "live_hardware" and _quick_turn(controller.sample(get_physics_process_delta_time()))
	intent.quick_turn_pressed = keyboard_turn or shoulder_turn
	return intent


func _read_keyboard_quick_turn(allow_press := true) -> bool:
	var pressed := allow_press and _keyboard_turn_armed and Input.is_action_just_pressed("intent_quick_turn")
	_keyboard_turn_armed = not Input.is_action_pressed("intent_quick_turn")
	return pressed


func read_opening_attack_intent(allow_press := true) -> Dictionary:
	var intent := {"source": mode if _focused else "unfocused",
		"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false}
	if not _focused:
		return intent
	intent.attack_pressed = allow_press and _opening_attack_key_armed and Input.is_action_just_pressed("intent_attack")
	_opening_attack_key_armed = not Input.is_action_pressed("intent_attack")
	if mode == "live_hardware":
		_merge_trigger_intent(intent, controller.sample(get_physics_process_delta_time()), allow_press)
	return intent


func opening_calibration_status() -> StringName:
	if mode != "live_hardware":
		return &"keyboard"
	if pose_enabled and not pose.has_calibrated_tracking():
		return &"camera"
	if pose_enabled and (not is_zero_approx(pose.turn) or not is_zero_approx(pose.forward)):
		return &"neutral"
	if _sample.get("connected", false):
		if _sample.get("calibrating", false) or not _sample.get("valid", false) or not _sample.get("motion_neutral", false):
			return &"controller"
	elif not pose_enabled:
		return &"no_usb"
	return &"ready" if _focused and not _await_neutral else &"neutral"


func recalibrate_inputs() -> void:
	pose.clear_head_shake()
	_quick_turn_armed = false
	_keyboard_turn_armed = false
	camera_look_requested.emit(0.0, false, 0.0)
	_armed = false
	_sample.clear()
	controller.calibrate()
	_wait_pose_calibration = pose_enabled and pose.calibrate_bridge()
	_recalibration_started_ms = Time.get_ticks_msec()
	_await_neutral = true
	note = "Recalibrating: hold body/controller neutral; level continues."
	if not _wait_pose_calibration:
		note += " Pose command unavailable: F2 enables owned bridge; external bridge uses C/R."
	recalibration_requested.emit()


func _calibration_blocks(keyboard: Dictionary, forward_only := false) -> bool:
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
	if forward_only:
		if float(keyboard.forward) > 0.0 or (mode == "live_hardware" and pose_enabled and not pose.tracking_lost and pose.forward > 0.0):
			return true
	elif _controls_held(keyboard):
		return true
	_await_neutral = false
	note += " Motion resumed."
	return false


func _controls_held(keyboard: Dictionary, ignore_lateral := false) -> bool:
	if not ignore_lateral and (keyboard.side != 0 or (opening_controls and _opening_lateral_keys_held())):
		return true
	if not is_zero_approx(float(keyboard.forward)) or Input.is_action_pressed("splash_escape") or Input.is_action_pressed("intent_attack") or Input.is_action_pressed("intent_dash") or Input.is_action_pressed("intent_quick_turn"):
		return true
	if opening_controls:
		for action in ["intent_forward", "intent_back",
			"camera_look_left", "camera_look_right", "camera_look_down", "camera_look_up"]:
			if Input.is_action_pressed(action):
				return true
	if maxf(float(_sample.get("left", 0.0)), float(_sample.get("right", 0.0))) > trigger_release:
		return true
	if _sample.get("l1", false) or _sample.get("r1", false):
		return true
	return pose_enabled and not pose.tracking_lost and (not is_zero_approx(pose.forward) or (not ignore_lateral and not is_zero_approx(pose.turn)))


func _live_intent(keyboard: Dictionary, sample: Dictionary, lost: bool, side: int, turn: float = NAN,
		forward: float = 0.0, forward_only := false) -> Dictionary:
	var intent := keyboard.duplicate()
	intent.turn = float(keyboard.side)
	# Camera owns movement; controller triggers remain independent.
	var forward_ready: bool = not lost
	if not forward_only and keyboard.side == 0 and not lost:
		intent.side = side
		intent.turn = float(side) if is_nan(turn) else turn
	if is_zero_approx(float(keyboard.forward)) and forward_ready:
		intent.forward = maxf(0.0, forward) if forward_only else forward
	elif not is_zero_approx(float(keyboard.forward)):
		controller.clear_drive_intent()
	intent.dash_pressed = false
	var shoulder_turn := not forward_only and _quick_turn(sample)
	intent.quick_turn_pressed = keyboard.get("quick_turn_pressed", false) or shoulder_turn
	intent.source = "live_hardware / head+shoulders: %s / triggers" % ("lost (WASD)" if lost else "Pose")
	_merge_trigger_intent(intent, sample, not forward_only)
	if forward_only:
		intent.attack_released = false
	if keyboard.side != 0 or not is_zero_approx(float(keyboard.forward)) or keyboard.attack_pressed or keyboard.get("dash_pressed", false) or keyboard.get("quick_turn_pressed", false):
		intent.source += " + keyboard override"
	return intent


func _merge_trigger_intent(intent: Dictionary, sample: Dictionary, allow_press: bool) -> void:
	if allow_press and sample.connected:
		var hardware_attack := _trigger(sample.left, sample.right, Time.get_ticks_msec())
		intent.attack_pressed = intent.attack_pressed or hardware_attack
	else:
		_armed = false
	intent.attack_released = sample.connected and maxf(sample.left, sample.right) <= trigger_release
	intent.attack_strength = "strong" if minf(sample.left, sample.right) > strong_threshold else "weak"


func _quick_turn(sample: Dictionary) -> bool:
	if not sample.get("connected", false) or sample.get("calibrating", false):
		_quick_turn_armed = false
		return false
	var l1: bool = sample.get("l1", false)
	var r1: bool = sample.get("r1", false)
	if not l1 and not r1:
		_quick_turn_armed = true
	if not _quick_turn_armed or not l1 or not r1:
		return false
	_quick_turn_armed = false
	return true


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
		_quick_turn_armed = false
		motion_interrupted.emit()
		controller.select(-1)
		_armed = false
		note = "Controller disconnected; camera movement + Space remain available."



func _input(event: InputEvent) -> void:
	if not _focused or not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_R and _can_restart_game():
		get_viewport().set_input_as_handled()
		game_restart_requested.emit()
		return
	if not opening_reveals or not OS.is_debug_build():
		return
	if not event.shift_pressed or event.ctrl_pressed or event.meta_pressed or event.alt_pressed:
		return
	var key: int = event.physical_keycode if event.physical_keycode else event.keycode
	if key == KEY_0:
		get_viewport().set_input_as_handled()
		guard_preview_requested.emit()
	elif not opening_beat_previews_blocked and key >= KEY_1 and key <= KEY_9:
		get_viewport().set_input_as_handled()
		opening_beat_requested.emit(key - KEY_1)


func _can_restart_game() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.is_ancestor_of(self) and game_restart_requested.has_connections()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_H:
			if OS.is_debug_build() and _focused:
				movement_noise_toggle_requested.emit()
		KEY_F2:
			set_live(mode != "live_hardware" or not pose_enabled)
		KEY_F3:
			if opening_controls:
				set_live(mode != "live_hardware" or pose_enabled, false)
		KEY_T:
			recalibrate_inputs()
		KEY_ENTER:
			if opening_reveals and _focused:
				reveal_skip_requested.emit()
				get_viewport().set_input_as_handled()
		KEY_R:
			pose.clear_head_shake()
			_quick_turn_armed = false
			_keyboard_turn_armed = false
			camera_look_requested.emit(0.0, false, 0.0)
			_armed = false
			controller.clear_drive_intent()
			_recalibration_started_ms = -1
			_await_neutral = opening_controls
			if mode == "live_hardware":
				controller.calibrate()
				if pose_enabled:
					pose.calibrate_bridge()
			reset_requested.emit()


func debug_text() -> String:
	var turn_keys := "E / L1+R1" if opening_controls or keyboard_quick_turn else "L1+R1"
	var reset_hint := "restart game" if _can_restart_game() else "reset"
	return ("%s: quick turn | Dash disabled | F2: mode | T: recalibrate | R: %s | mode: %s | source: %s\n"
		+ "Pose: %s side=%d turn=%.2f quality=%.2f | controller: %s\n%s\nbridge: %s\n"
		+ controller.feedback_capabilities()) % [
		turn_keys, reset_hint, mode, source, "LOST" if pose.tracking_lost else "OK", pose.side, pose.turn, pose.quality,
		controller.status, note, pose.bridge_status]


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		pose.clear_head_shake()
		_quick_turn_armed = false
		_keyboard_turn_armed = false
		if opening_controls:
			_await_neutral = true
		camera_look_requested.emit(0.0, false, 0.0)
		_focused = false
		controller.clear_drive_intent()
		motion_interrupted.emit()
		_armed = false
		note = "Focus paused: preview continues; return to game for fresh input."
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		pose.clear_head_shake()
		_focused = true


func _exit_tree() -> void:
	if _keyboard_turn_binding != null:
		InputMap.action_erase_event("intent_quick_turn", _keyboard_turn_binding)
	controller.select(-1)
