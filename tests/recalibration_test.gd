extends SceneTree
## Real managed Python simulation + fake controller; never opens camera/hardware.

class ControllerProbe extends "res://scripts/input/dualsense_adapter.gd":
	var calls := 0
	var frame := {"connected": true, "calibrating": false, "valid": true,
		"forward": 0.0, "left": 0.0, "right": 0.0, "source": "synthetic neutral"}
	func calibrate() -> void:
		calls += 1
		clear_drive_intent()
		frame.calibrating = frame.connected
	func sample(_delta: float) -> Dictionary:
		return frame.duplicate()

var game
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.director.start_level()
	game.director.finish_learning(true)
	game.guard_seconds = 1000.0
	_movement_feedback()
	var gateway = game.gateway
	gateway.controller.free()
	gateway.controller = ControllerProbe.new()
	gateway.add_child(gateway.controller)
	gateway.mode = "live_hardware"
	gateway.pose.bridge_arguments = PackedStringArray(["--simulate"])
	gateway.pose.start_bridge()
	_check(gateway.pose.bridge_pid > 0, "existing Python simulation starts")
	if gateway.pose.bridge_pid <= 0:
		_finish()
		return
	var deadline := Time.get_ticks_msec() + 4000
	while gateway.pose._revision < 0 and Time.get_ticks_msec() < deadline:
		await create_timer(0.02).timeout
	var old_revision: int = gateway.pose._revision
	game.completed_cycles = 2
	game._guard_elapsed = 0.7
	game.mother._yaw_rate = 0.5
	gateway.controller._drive_forward = 0.6
	gateway._next_attack_ms = 123456
	var snapshot := _snapshot()
	_key(KEY_T)
	_check(gateway.controller.calls == 1 and gateway.controller._drive_forward == 0.0, "T calibrates controller and clears drive motion")
	_check(game.mother._yaw_rate == 0.0 and _snapshot() == snapshot, "T stops angular motion without resetting level or transforms")
	_check(gateway._next_attack_ms == 123456, "T preserves attack cooldown")
	_key(KEY_T, true)
	_check(gateway.controller.calls == 1, "held T cannot repeatedly calibrate")
	Input.action_press("intent_forward")
	Input.action_press("intent_left")
	Input.action_press("intent_attack")
	gateway.controller.frame.left = 1.0
	gateway.controller.frame.right = 1.0
	var intent: Dictionary = gateway.read_intent()
	_check(intent.motion_paused and intent.forward == 0.0 and intent.turn == 0.0 and not intent.attack_pressed, "calibration blocks held movement and attack")
	game._physics_process(1.0 / 60.0)
	_check(game._guard_elapsed > snapshot.guard_elapsed and game.director.phase == snapshot.phase, "level timers continue without resetting phase")
	game.mother.begin_return(game.offspring, 1.0)
	var before: Transform3D = game.mother.transform
	var points: PackedVector3Array = game.mother._return_points.duplicate()
	game.mother.advance(intent, 1.0 / 60.0)
	_check(game.mother.transform == before and game.mother.returning and game.mother._return_points == points, "calibration pauses autonomous movement while preserving return task")
	deadline = Time.get_ticks_msec() + 4000
	while gateway.pose._revision <= old_revision and Time.get_ticks_msec() < deadline:
		await create_timer(0.02).timeout
	_check(gateway.pose._revision > old_revision and gateway.pose.tracking_lost, "T reaches Python as a new calibration revision")
	deadline = Time.get_ticks_msec() + 4000
	while gateway.pose.tracking_lost and Time.get_ticks_msec() < deadline:
		await create_timer(0.02).timeout
	_check(not gateway.pose.tracking_lost and gateway.read_intent().motion_paused, "fresh Pose cannot resume motion while controller still calibrates")
	gateway.controller.frame.calibrating = false
	gateway.read_intent() # Completes collection; retains the neutral-release latch.
	_check(gateway.read_intent().motion_paused, "held controls cannot resume on calibration completion")
	for action in ["intent_forward", "intent_left", "intent_attack"]:
		Input.action_release(action)
	gateway.pose._publish(0, false, 1.0)
	gateway.pose._last_valid_ms = Time.get_ticks_msec()
	_check(gateway.read_intent().motion_paused, "held triggers remain blocked after releasing keyboard")
	gateway.controller.frame.left = 0.0
	gateway.controller.frame.right = 0.0
	gateway.controller.frame.motion_neutral = false
	_check(gateway.read_intent().motion_paused, "zero speed at tilted posture cannot release calibration latch")
	gateway.controller.frame.motion_neutral = true
	intent = gateway.read_intent()
	_check(not intent.get("motion_paused", false) and not intent.attack_pressed, "neutral controls resume with no surprise attack")
	_check(game.mother.returning, "resume retains autonomous return")
	_key(KEY_R)
	_check(game.completed_cycles == 0 and game.director.phase == game.director.Phase.INTRO, "R still resets the level")
	gateway.set_live(false)
	gateway.controller.frame.connected = false
	_key(KEY_T)
	_check(gateway.pose.bridge_pid == -1 and "unavailable" in gateway.note, "T without live devices does not start camera and reports unavailable Pose")
	gateway.read_intent()
	_check(not gateway.read_intent().get("motion_paused", false), "missing devices do not block keyboard demo")
	gateway.controller.frame.connected = true
	_key(KEY_T)
	var original_timeout: float = gateway.recalibration_timeout_seconds
	gateway.recalibration_timeout_seconds = 0.0 # Expire without a negative inactive timestamp.
	gateway.read_intent()
	_check("Timed out" in gateway.note and not gateway.read_intent().get("motion_paused", false), "calibration timeout reports failure and releases neutral keyboard fallback")
	gateway.recalibration_timeout_seconds = original_timeout
	_key(KEY_T)
	gateway.mode = "live_hardware"
	_key(KEY_F2)
	Input.action_press("intent_forward")
	intent = gateway.read_intent()
	_check(gateway.mode == "keyboard_demo" and intent.forward == 1.0 and not intent.get("motion_paused", false), "F2 exits calibration into usable keyboard control")
	Input.action_release("intent_forward")
	_finish()


func _movement_feedback() -> void:
	var strengths: Array[float] = []
	var capture := func(event: String, strength: float, _played: bool):
		if event == "water_ripple":
			strengths.append(strength)
	game.feedback.event_reported.connect(capture)
	for ratio in [0.25, 1.0]:
		game._ripple_elapsed = game.feedback.ripple_interval
		game._update_feedback(0.02, game.mother.position + Vector3(game.mother.move_speed * ratio * 0.02, 0, 0))
	_check(strengths.size() == 2 and is_equal_approx(strengths[0], 0.25) and is_equal_approx(strengths[1], 1.0), "actual walk speed produces quieter ripple than fast travel")
	game._ripple_elapsed = game.feedback.ripple_interval
	game._update_feedback(0.02, game.mother.position)
	_check(strengths.size() == 2, "blocked or stopped travel produces no movement ripple")
	game.feedback.event_reported.disconnect(capture)
	game.feedback.reset()


func _snapshot() -> Dictionary:
	return {"phase": game.director.phase, "state": game.state, "cycles": game.completed_cycles,
		"guard_elapsed": game._guard_elapsed, "enemy_id": game.enemy.get_instance_id(),
		"enemy_transform": game.enemy.transform, "enemy_behavior": game.enemy.behavior,
		"mother_transform": game.mother.transform, "weak_cleared": game.weak_threat_cleared,
		"weak_outcome": game.weak_outcome.duplicate(true)}


func _key(key: Key, echo := false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.echo = echo
	game.gateway._unhandled_key_input(event)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func _finish() -> void:
	game.free() # Stops only the owned Python process.
	print("RECALIBRATION_TEST: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
