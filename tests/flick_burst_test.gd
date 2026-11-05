extends SceneTree
## Synthetic sensors and real Godot collision queries; USB feel UNVERIFIED.

const Flick = preload("res://scripts/input/pitch_flick.gd")
const Adapter = preload("res://scripts/input/dualsense_adapter.gd")
const Mother = preload("res://scripts/behavior/mother.gd")

class ControllerProbe extends "res://scripts/input/dualsense_adapter.gd":
	var frame := {"connected": true, "calibrating": false, "valid": true, "gesture_valid": true,
		"forward": 0.0, "left": 0.0, "right": 0.0, "source": "synthetic flick",
		"dash_pressed": false, "quick_turn_pressed": false}
	func sample(_delta: float) -> Dictionary:
		return frame.duplicate()

var checks := 0
var failures := 0
var world: Node3D
var mother
var neutral := {"side": 0, "turn": 0.0, "forward": 0.0, "attack_pressed": false}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_sensors()
	world = Node3D.new()
	root.add_child(world)
	mother = Mother.new()
	mother.mesh = BoxMesh.new()
	mother.mesh.size = Vector3(0.8, 0.5, 1.8)
	world.add_child(mother)
	await physics_frame
	for fps in [30, 60, 120]:
		mother.reset_actor()
		var intent := neutral.merged({"dash_pressed": true, "attack_pressed": true, "attack_strength": "strong"}, true)
		mother.advance(intent, 1.0 / fps)
		_check(mother.is_dashing(), "dash starts at %d Hz" % fps)
		for index in range(int(0.5 * fps)):
			mother.advance(neutral, 1.0 / fps)
		_check(is_equal_approx(mother.position.z, -5.0), "dash travels exactly 5m at %d Hz" % fps)
		_check(mother.take_chained_attack() == "strong" and mother.take_chained_attack().is_empty(), "buffered attack consumed once at %d Hz" % fps)
		mother.advance(intent, 1.0 / fps)
		_check(not mother.is_dashing(), "cooldown rejects rapid repeat at %d Hz" % fps)
		mother.reset_actor()
		mother.advance(neutral.merged({"quick_turn_pressed": true}, true), 1.0 / fps)
		for index in range(int(0.5 * fps)):
			mother.advance(neutral, 1.0 / fps)
		_check(absf(angle_difference(PI, mother.rotation.y)) < 0.001 and mother.position.is_zero_approx(), "quick turn is 180 degrees without displacement at %d Hz" % fps)
	await _obstacles()
	_cancellations()
	world.free()
	await _combo()
	print("FLICK_BURST_TEST: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _sensors() -> void:
	_short_window_regression()
	_acceleration_regression()
	for fps in [30, 60, 120]:
		var detector = Flick.new()
		for index in range(fps):
			detector.sample(0.0, Vector3.ZERO, 1.0 / fps)
		var down := 0
		var steps := int(fps * 0.15)
		for index in range(1, steps + 1):
			down += maxi(0, detector.sample(240.0 * index / fps, Vector3(4, 0, 0), 1.0 / fps, Vector3(0, 0, 4)))
		_check(down == 1, "single down stroke triggers immediately without rebound at %d Hz" % fps)
		for index in range(steps - 1, -1, -1):
			down += detector.sample(240.0 * index / fps, Vector3(-4, 0, 0), 1.0 / fps)
		for index in range(int(fps * 0.1)):
			down += detector.sample(0.0, Vector3.ZERO, 1.0 / fps)
		_check(down == 1, "return cannot add another dash or opposite action at %d Hz" % fps)
		var rebound := 0
		for index in range(int(fps * 0.15)):
			rebound += absi(detector.sample(36.0 - 240.0 * index / fps, Vector3(-4, 0, 0), 1.0 / fps))
		_check(rebound == 0, "immediate rebound cannot quick-turn at %d Hz" % fps)
		for index in range(fps * 2):
			detector.sample(0.0, Vector3.ZERO, 1.0 / fps)
		var up := 0
		for index in range(1, steps + 1):
			up += mini(0, detector.sample(-240.0 * index / fps, Vector3(-4, 0, 0), 1.0 / fps, Vector3(0, 0, -4)))
		_check(up == -1, "single up stroke triggers immediately without rebound at %d Hz" % fps)
		for index in range(steps - 1, -1, -1):
			up += detector.sample(-240.0 * index / fps, Vector3(4, 0, 0), 1.0 / fps)
		for index in range(int(fps * 0.1)):
			up += detector.sample(0.0, Vector3.ZERO, 1.0 / fps)
		_check(up == -1, "return cannot add another quick turn at %d Hz" % fps)
	var detector = Flick.new()
	for index in range(60):
		detector.sample(0.0, Vector3.ZERO, 1.0 / 60.0)
	var slow := 0
	for index in range(120):
		slow += absi(detector.sample(index * 0.5, Vector3(0.5, 0, 0), 1.0 / 60.0))
	_check(slow == 0, "ordinary tilting selects gears without a flick")
	detector.reset()
	_check(detector.sample(50.0, Vector3(4, 0, 0), 0.016) == 0 and detector.sample(NAN, Vector3.ZERO, 0.016) == 0, "reset and corrupt data cannot create an edge")
	var adapter = Adapter.new()
	adapter.neutral_valid = true
	for index in range(60):
		_motion(adapter, 0.0, Vector3.ZERO, Vector3.DOWN * 9.81)
	var spikes := 0
	for index in range(1, 8):
		var sample := _motion(adapter, index * 4.0, Vector3(4, 0, 0), Vector3.DOWN * 18.0)
		spikes += int(sample.dash_pressed)
		_check(not sample.valid and sample.forward == 0.0, "acceleration spike never drives stale forward")
	for index in range(6, -1, -1):
		spikes += int(_motion(adapter, index * 4.0, Vector3(-4, 0, 0), Vector3.DOWN * 18.0).dash_pressed)
	for index in range(8):
		spikes += int(_motion(adapter, 0.0, Vector3.ZERO, Vector3.DOWN * 18.0).dash_pressed)
	_check(spikes == 1, "valid gyro/gravity can detect a real flick despite transient linear acceleration")
	adapter.calibrate()
	var sample := _motion(adapter, -40.0, Vector3(-4, 0, 0), Vector3.DOWN * 9.81)
	_check(not sample.dash_pressed and not sample.quick_turn_pressed, "calibration suppresses gesture edges")
	adapter.free()


func _short_window_regression() -> void:
	for fps in [30, 60, 120]:
		for direction in [-1.0, 1.0]:
			var detector = Flick.new()
			for index in range(fps):
				detector.sample(0.0, Vector3.ZERO, 1.0 / fps)
			var events := 0
			# At 160 deg/s, reaching 18 deg takes >0.10s: original 0.18s passed it.
			var steps := int(fps * 0.30)
			for index in range(1, steps + 1):
				events += absi(detector.sample(direction * 160.0 * index / fps, Vector3(4, 0, 0), 1.0 / fps, Vector3(0, 0, 4)))
			for index in range(fps):
				events += absi(detector.sample(direction * 160.0 * steps / fps, Vector3.ZERO, 1.0 / fps))
			_check(events == 0, "stroke outside 0.10s window cannot trigger later at %d Hz / %d" % [fps, direction])
	var original_window = Flick.new()
	original_window.window_seconds = 0.18
	for index in range(60):
		original_window.sample(0.0, Vector3.ZERO, 1.0 / 60.0)
	var original_events := 0
	for index in range(1, 19):
		original_events += absi(original_window.sample(160.0 * index / 60.0, Vector3(4, 0, 0), 1.0 / 60.0, Vector3(0, 0, 4)))
	_check(original_events == 1, "same moderate tilt would pass the original 0.18s window")


func _acceleration_regression() -> void:
	for fps in [30, 60, 120]:
		for direction in [-1.0, 1.0]:
			for magnitude in [0.0, 2.0, 4.0]:
				var detector = Flick.new()
				for index in range(fps):
					detector.sample(0.0, Vector3.ZERO, 1.0 / fps)
				var events := 0
				for index in range(1, int(fps * 0.15) + 1):
					events += absi(detector.sample(direction * 240.0 * index / fps, Vector3(4, 0, 0), 1.0 / fps, Vector3(0, 0, magnitude)))
				_check(events == (1 if magnitude >= 2.5 else 0), "acceleration and gyro must both qualify at %d Hz, direction %.0f, accel %.1f" % [fps, direction, magnitude])
	var adapter = Adapter.new()
	adapter.neutral_valid = true
	for index in range(60):
		_motion(adapter, 0.0, Vector3.ZERO, Vector3.DOWN * 9.81)
	var rotation_only := 0
	for index in range(1, 10):
		var angle := deg_to_rad(index * 4.0)
		var gravity := Vector3(0, -cos(angle), -sin(angle)) * 9.81
		rotation_only += int(_motion(adapter, index * 4.0, Vector3(4, 0, 0), gravity).dash_pressed)
	_check(rotation_only == 0, "raw 1g rotation is removed before acceleration confirmation")
	adapter.free()
	var detector = Flick.new()
	for index in range(60):
		detector.sample(0.0, Vector3.ZERO, 1.0 / 60.0)
	var translation_only := 0
	for index in range(12):
		translation_only += absi(detector.sample(0.0, Vector3.ZERO, 1.0 / 60.0, Vector3(0, 0, 8)))
	_check(translation_only == 0, "acceleration without rotation cannot trigger a burst")
	# An earlier bump must not qualify a later rotation.
	for index in range(18):
		detector.sample(0.0, Vector3.ZERO, 1.0 / 60.0)
	var stale := 0
	for index in range(1, 10):
		stale += absi(detector.sample(index * 4.0, Vector3(4, 0, 0), 1.0 / 60.0))
	_check(stale == 0, "acceleration older than the window cannot confirm a later flick")
	_check(detector.sample(0.0, Vector3.ZERO, 0.016, Vector3(NAN, 0, 0)) == 0, "nonfinite acceleration clears the gesture")
	detector = Flick.new()
	for index in range(60):
		detector.sample(0.0, Vector3.ZERO, 1.0 / 60.0)
	var short_peak := 0
	for index in range(1, 10):
		short_peak += absi(detector.sample(index * 4.0, Vector3(4, 0, 0), 1.0 / 60.0, Vector3(0, 0, 4) if index == 1 else Vector3.ZERO))
	_check(short_peak == 1, "brief acceleration peak inside the same window can confirm the stroke")


func _motion(adapter, degrees: float, gyro: Vector3, acceleration: Vector3) -> Dictionary:
	var angle := deg_to_rad(degrees)
	return adapter._sample_motion({"valid": false, "forward": 0.0}, {
		"gravity": Vector3(0, -cos(angle), -sin(angle)) * 9.81,
		"gyro": gyro, "acceleration": acceleration, "ready": true}, 1.0 / 60.0)


func _wall(position: Vector3, size: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	wall.position = position
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = size
	wall.add_child(collision)
	world.add_child(wall)
	return wall


func _obstacles() -> void:
	mother.reset_actor()
	var wall := _wall(Vector3(0, 0, -1.6), Vector3(10, 2, 0.2))
	await physics_frame
	mother.advance(neutral.merged({"dash_pressed": true}, true), 0.016)
	for index in range(30):
		mother.advance(neutral, 0.016)
	_check(mother.position.z > -0.61 and mother.position.z < -0.1 and mother._is_clear(0.0, Vector3.ZERO), "dash truncates safely at a wall without tunnelling")
	wall.free()
	mother.reset_actor()
	wall = _wall(Vector3(0.9, 0, 0), Vector3(0.1, 2, 10))
	await physics_frame
	_check(mother._is_clear(PI, Vector3.ZERO) and not mother._is_clear(PI * 0.5, Vector3.ZERO), "rotation obstacle has clear final pose but blocked middle")
	mother.advance(neutral.merged({"quick_turn_pressed": true}, true), 0.1)
	for index in range(6):
		mother.advance(neutral, 0.1)
	_check(mother.rotation.y < PI * 0.5 and mother._is_clear(mother.rotation.y, Vector3.ZERO), "quick turn checks intermediate orientations and stops before obstruction")
	wall.free()


func _cancellations() -> void:
	mother.reset_actor()
	mother.advance(neutral.merged({"dash_pressed": true, "attack_pressed": true}, true), 0.016)
	var before: Vector3 = mother.position
	mother.advance(neutral.merged({"motion_paused": true}, true), 0.016)
	_check(not mother.is_dashing() and mother.position == before and mother.take_chained_attack().is_empty(), "calibration pause cancels dash and pending attack")
	mother.reset_actor()
	mother.advance(neutral.merged({"dash_pressed": true}, true), 0.016)
	mother.begin_return(Vector3(0, 0, 10), 1.0)
	mother.advance(neutral.merged({"dash_pressed": true, "quick_turn_pressed": true}, true), 0.016)
	_check(mother.returning and mother._burst.active.is_empty(), "autonomous return cancels and rejects burst requests")


func _combo() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.feedback.audio_gain = 0.0 # This test measures actions, not audio playback lifetime.
	Input.action_press("intent_dash")
	await physics_frame # Synthetic just-pressed edges belong to the next physics tick.
	_check(game.gateway.read_intent().dash_pressed, "Shift action provides keyboard dash fallback")
	Input.action_release("intent_dash")
	await physics_frame
	Input.action_press("intent_quick_turn")
	await physics_frame
	_check(game.gateway.read_intent().quick_turn_pressed, "Q action provides keyboard quick-turn fallback")
	Input.action_release("intent_quick_turn")
	await physics_frame
	game.director.start_level()
	game.director.finish_learning(true)
	game.guard_seconds = 1000.0
	game.mother.obstacle_mask = 0
	game.gateway.controller.free()
	game.gateway.controller = ControllerProbe.new()
	game.gateway.add_child(game.gateway.controller)
	game.gateway.mode = "live_hardware"
	var frame: Dictionary = game.gateway.controller.frame
	game._physics_process(0.016) # Arm trigger edge, no camera.
	frame.dash_pressed = true
	game._physics_process(0.016)
	frame.dash_pressed = false
	frame.left = 0.9
	frame.right = 0.9
	game._physics_process(0.016)
	_check(game.mother.is_dashing() and game.combat.attack_id == 0, "attack press during dash is buffered, not spent early")
	for index in range(30):
		game._physics_process(0.016)
	_check(game.combat.attack_id == 1 and game.combat._grade == "strong", "dash completion enters existing combat with buffered strong attack once")
	game.mother._burst.clear(true)
	frame.dash_pressed = true
	game._physics_process(0.016)
	frame.dash_pressed = false
	game.mother._burst._queued_attack = "weak"
	for index in range(23):
		game._physics_process(0.016)
	_check(game.combat.attack_id == 1, "buffered follow-up cannot bypass existing combat recovery")
	frame.quick_turn_pressed = true
	game.mother._burst.clear(true)
	game._physics_process(0.016)
	game.gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(game.mother._burst.active.is_empty(), "focus loss cancels an active turn")
	game.gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	frame.quick_turn_pressed = false
	frame.dash_pressed = true
	game.mother._burst.clear(true)
	game._physics_process(0.016)
	frame.dash_pressed = false
	frame.gesture_valid = false
	frame.valid = false
	game._physics_process(0.016)
	_check(not game.mother.is_dashing(), "sensor loss cancels an active dash")
	game.mother._burst.clear(true)
	game.mother.advance(neutral.merged({"dash_pressed": true}, true), 0.016)
	game.gateway.set_live(false)
	_check(not game.mother.is_dashing(), "F2 mode change cancels a burst")
	for key in [KEY_T, KEY_R]:
		game.mother._burst.clear(true)
		game.mother.advance(neutral.merged({"dash_pressed": true, "attack_pressed": true}, true), 0.016)
		var event := InputEventKey.new()
		event.keycode = key
		event.pressed = true
		game.gateway._unhandled_key_input(event)
		_check(not game.mother.is_dashing() and game.mother.take_chained_attack().is_empty(), "calibrate/reset cancels dash and queued attack: %d" % key)
	game.free()


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
