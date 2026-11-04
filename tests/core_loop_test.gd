extends SceneTree
## Actual F5 scene + synthetic perception; no obstacle/road scenes are created.

class PerceptionProbe extends "res://scripts/behavior/mother.gd":
	var blocked: bool = false
	var bend: bool = false
	func _is_clear(yaw: float, motion: Vector3) -> bool:
		return not blocked and (not bend or motion.is_zero_approx() or yaw > 0.4)

var game
var failures: int = 0
const ACTIONS := ["intent_forward", "intent_back", "intent_left", "intent_right", "intent_attack"]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	_begin_demo()
	game.guard_seconds = 1000.0
	await _movement()
	_perception()
	_continuous_steering()
	await _return_conditions()
	await _cycles()
	game.free()
	# Let the audio mix thread release stopped semantic cues before shutdown.
	OS.delay_msec(150) # --fixed-fps advances timers faster than the real audio thread.
	print("CORE_LOOP_TEST: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)


func _movement() -> void:
	Input.action_press("intent_forward")
	Input.action_press("intent_left")
	await _step(1)
	_check(game.mother.rotation.y > 0.0 and game.mother.rotation.y < 0.03, "A turns gradually")
	await _step(25)
	_check(game.mother.position.x < game.mother.home.x, "travel follows actual left heading")
	Input.action_release("intent_left")
	await _step(40)
	var yaw: float = game.mother.rotation.y
	await _step(30)
	_check(is_equal_approx(yaw, game.mother.rotation.y), "neutral holds heading, no waypoint/enemy tracking")
	_release()
	var position: Vector3 = game.mother.position
	await _step(100)
	_check(game.mother.position == position and is_equal_approx(yaw, game.mother.rotation.y), "idle neither advances nor turns")
	Input.action_press("intent_back")
	await _step(15)
	var displacement: Vector3 = game.mother.position - position
	_check(displacement.dot(game.mother._heading(yaw)) < 0.0, "S reverses along heading")
	_release()
	Input.action_press("intent_right")
	await _step(20)
	_check(game.mother.rotation.y < yaw, "D turns right")
	_release()
	var key := InputEventKey.new()
	key.keycode = KEY_R
	key.pressed = true
	Input.parse_input_event(key)
	await _step(2)
	_check(game.mother.position == game.mother.home, "R resets position")
	_check(game.director.phase == game.director.Phase.INTRO, "R resets level phase")
	_begin_demo()
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)


func _perception() -> void:
	var probe := PerceptionProbe.new()
	root.add_child(probe)
	var intent := {"side": 1, "forward": 1.0}
	probe.blocked = true
	probe.advance(intent, 1.0 / 60.0)
	_check(probe.motion_state == probe.Motion.BLOCKED and probe.position == probe.home, "impassable direction refuses forward")
	probe.blocked = false
	probe.bend = true
	for frame in range(40):
		probe.advance(intent, 1.0 / 60.0)
	_check(probe.rotation.y > 0.0, "avoidance overrides player right intent toward clear left bend")
	probe.bend = false
	probe.reset_actor()
	probe.set_branch_context(true, 1.0, -1.0)
	probe.advance({"side": -1, "forward": 0.0}, 1.0 / 60.0)
	_check(probe.motion_state == probe.Motion.BRANCH, "confirmed narrow branch accepts choice")
	probe.advance({"side": 0, "forward": 1.0}, 1.0 / 60.0)
	_check(probe.motion_state == probe.Motion.BRANCH, "neutral preserves branch only inside junction")
	probe.set_branch_context(false)
	probe.advance({"side": 0, "forward": 0.0}, 1.0 / 60.0)
	_check(probe.motion_state == probe.Motion.MANUAL, "open water clears branch behavior")
	probe.begin_return(Vector3(0, 0, 10), 3.2)
	probe.blocked = true
	_check(not probe.advance(intent, 1.0 / 60.0) and probe.returning, "blocked RETURN cannot falsely arrive")
	_check(probe.motion_state == probe.Motion.BLOCKED, "safety also overrides RETURN")
	probe.free()


func _continuous_steering() -> void:
	var slow := PerceptionProbe.new()
	var fast := PerceptionProbe.new()
	root.add_child(slow)
	root.add_child(fast)
	for frame in range(60):
		slow.advance({"side": -1, "turn": -0.25, "forward": 0.0}, 1.0 / 60.0)
		fast.advance({"side": -1, "turn": -1.0, "forward": 0.0}, 1.0 / 60.0)
	_check(fast.rotation.y > slow.rotation.y * 2.0, "larger shoulder offset gives faster turn")
	var yaw: float = fast.rotation.y
	fast.advance({"side": 0, "turn": 0.0, "forward": 0.0}, 1.0 / 60.0)
	_check(fast.rotation.y > yaw and fast._yaw_rate < fast.turn_speed, "neutral brakes with finite inertia")
	for frame in range(40):
		fast.advance({"side": 0, "turn": 0.0, "forward": 0.0}, 1.0 / 60.0)
	_check(fast._yaw_rate == 0.0, "neutral inertia settles without steering toward zero heading")
	slow.free()
	fast.free()


func _faded() -> void:
	_release()
	game.reset_loop()
	_begin_demo()
	game.guard_seconds = 1000.0
	game.mother.position = Vector3(0, game.mother.home.y, -8)
	game.enemy.position = Vector3(0, game.enemy.spawn.y, -30)
	game.enemy.behavior = game.enemy.Behavior.FLEE
	game.enemy.threat_level = 0.0
	game.enemy.resolved = true
	game.enemy.flee_speed = 0.0
	game.state = game.State.DISENGAGE


func _return_conditions() -> void:
	_check(not game.pursuit_return_enabled, "pursuit return is paused by default")
	_faded()
	game._pursuit_elapsed = game.pursuit_seconds
	var start: Vector3 = game.mother.position
	Input.action_press("intent_forward")
	await _step(150)
	_check(game.mother.position.distance_to(start) > 2.0, "paused pursuit still permits actual forward travel")
	_check(game.state == game.State.DISENGAGE and not game.mother.returning and game._pursuit_elapsed == 0.0,
		"sustained pursuit cannot trigger return or retain its timer while paused")
	_check(not game.attack_message.contains("triggers return"), "paused pursuit does not advertise automatic return")
	# Keep the original return regression available for explicitly re-enabling it.
	game.pursuit_return_enabled = true
	_faded()
	var position: Vector3 = game.mother.position
	await _step(150)
	_check(game.state == game.State.DISENGAGE and game.mother.position == position, "far + safe + idle never auto-returns")
	game.mother.rotation.y = PI
	Input.action_press("intent_forward")
	await _step(45)
	_check(game.state == game.State.DISENGAGE, "voluntary homeward travel does not trigger RETURN")
	_faded()
	game.mother.rotation.y = PI / 2.0
	Input.action_press("intent_forward")
	await _step(90)
	_check(game.state == game.State.DISENGAGE, "lateral exploration is not pursuit")
	_faded()
	game.mother.rotation.y = PI
	Input.action_press("intent_back")
	await _step(90)
	_check(game.state == game.State.DISENGAGE, "reverse travel is not forward pursuit intent")
	_faded()
	game.enemy.threat_level = 1.0
	game.enemy.fade_seconds = 10000.0
	Input.action_press("intent_forward")
	await _step(100)
	_check(game.state == game.State.DISENGAGE, "active threat prevents RETURN")
	game.enemy.fade_seconds = 1.5
	_faded()
	for frame in range(100):
		game._update_pursuit({"forward": 1.0}, game.mother.position, 1.0 / 60.0)
	_check(game.state == game.State.DISENGAGE, "blocked/no displacement cannot accumulate pursuit")
	Input.action_press("intent_forward")
	await _step(40)
	_check(game.state == game.State.DISENGAGE, "brief pursuit is insufficient")
	_release()
	await _step(2)
	_check(game._pursuit_elapsed == 0.0, "interrupted pursuit resets evidence")
	Input.action_press("intent_forward")
	await _wait_state(game.State.RETURN, 150)
	await _complete_return()
	var stopped: Vector3 = game.mother.position
	var yaw: float = game.mother.rotation.y
	await _step(90)
	_check(game.mother.position == stopped and game.mother.rotation.y == yaw, "no autonomous travel after reaching nest radius")


func _cycles() -> void:
	for cycle in range(2):
		# Independent near-field starts isolate the legacy keyboard-hit path.
		# Default E patrol / visual fleeing is covered by tegu_test without overrides.
		game.reset_loop()
		_begin_demo()
		game.enemy.position = Vector3(5, game.enemy.spawn.y, 0)
		game.enemy.start_approach(true)
		game.enemy.approach_speed = 0.0
		game.enemy.flee_speed = 4.0
		game.enemy.perception.sight_gain = 0.0
		game.enemy.perception.near_gain = 0.0
		await _wait_state(game.State.ALERT, 1000)
		_check(game.warning.visible, "offspring warning")
		Input.action_press("intent_attack")
		await _step(2)
		_check(game.state == game.State.ALERT, "out-of-range attack rejected")
		for frame in range(1200):
			if game.mother.position.distance_to(game.enemy.position) < game.combat.attack_radius - 0.15:
				break
			_pilot()
			await _step(1)
		_release()
		_check(game.state == game.State.APPROACH, "held Space never automatically attacks in range")
		await _step(60)
		Input.action_press("intent_attack")
		await _step(14)
		_release()
		_check(game.state == game.State.DISENGAGE, "new Space triggers enemy flee")
		var position: Vector3 = game.mother.position
		await _step(110)
		_check(game.state == game.State.DISENGAGE and game.mother.position == position, "attack alone does not cause return")
		for frame in range(1200):
			if game.state == game.State.RETURN:
				break
			_pilot()
			await _step(1)
		_check(game.state == game.State.RETURN, "sustained excessive pursuit triggers RETURN")
		await _complete_return()
		_check(game.completed_cycles == 1, "R/reset permits a repeatable encounter without automatic respawn")


func _pilot() -> void:
	var direction: Vector3 = game.enemy.position - game.mother.position
	var error := angle_difference(game.mother.rotation.y, atan2(-direction.x, -direction.z))
	# Test driver sends the same normalized keyboard actions as a human.
	var correction: float = error - game.mother._yaw_rate * 0.2
	_set_action("intent_left", correction > 0.07)
	_set_action("intent_right", correction < -0.07)
	_set_action("intent_forward", absf(error) < 0.6)


func _complete_return() -> void:
	_check(game.debug_text().contains("AUTONOMOUS_RETURN"), "return reason visible")
	Input.action_press("intent_right")
	Input.action_press("intent_forward")
	Input.action_press("intent_attack")
	await _wait_state(game.State.GUARD, 1000)
	_release()
	_check(game.mother.distance_to_offspring(game.offspring) <= game.return_home_radius, "RETURN ignores pursuit inputs and reaches reasonable radius")
	_check(game.mother.position != game.mother.home, "RETURN does not snap to spawn")


func _begin_demo() -> void:
	game.director.start_level()
	game.director.finish_learning(true)


func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _release() -> void:
	for action in ACTIONS:
		Input.action_release(action)


func _step(frames: int) -> void:
	for frame in range(frames):
		await physics_frame
		await process_frame


func _wait_state(expected: int, limit: int) -> void:
	for frame in range(limit):
		if game.state == expected:
			return
		await _step(1)
	_check(false, "timeout: expected %d, actual %d; %s" % [expected, game.state, game.debug_text()])


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("CORE_LOOP_TEST: " + message)
