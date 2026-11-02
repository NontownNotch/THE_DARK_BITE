extends SceneTree
## Headless integration checks against the actual F5 scene and InputGateway.

var game
var failures: int = 0
var visited: Array[int] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.guard_seconds = 0.1
	await _step(2)
	# Left intent persists after neutral, and S actually moves back along the route.
	Input.action_press("intent_left")
	Input.action_press("intent_forward")
	await _step(20)
	Input.action_release("intent_left")
	await _step(5)
	_check(game.mother.route_side == -1, "neutral preserves left route")
	Input.action_release("intent_forward")
	var before: float = game.mother.position.distance_to(game.mother.home)
	Input.action_press("intent_back")
	await _step(8)
	_check(game.mother.position.distance_to(game.mother.home) < before, "S retreats")
	Input.action_release("intent_back")
	await _reset_with_r()
	_check(game.state == game.State.GUARD and game.completed_cycles == 0, "R resets loop")
	_check(game.mother.position == game.mother.home, "R restores mother home")

	for cycle in range(2):
		await _wait_state(game.State.ALERT, 1000)
		_check(game.warning.visible, "offspring alarm visible")
		Input.action_press("intent_attack")
		await _step(2)
		_check(game.state == game.State.ALERT, "out-of-range attack rejected")
		Input.action_press("intent_left" if cycle == 1 else "intent_right")
		Input.action_press("intent_forward")
		await _step(2)
		Input.action_release("intent_left")
		Input.action_release("intent_right")
		for frame in range(900):
			if game.mother.position.distance_to(game.enemy.position) < game.attack_radius - 0.1:
				break
			await _step(1)
		Input.action_release("intent_forward")
		_check(game.state == game.State.APPROACH, "held Space does not retrigger in range")
		_check(game.mother.distance_to_offspring(game.offspring) > game.return_distance,
			"attack approach is outside nest return radius")
		# The initial miss consumes cooldown; keep Space held beyond it as well.
		await _step(60)
		_check(game.state == game.State.APPROACH, "held attack stays single-shot after cooldown")
		Input.action_release("intent_attack")
		await _step(2)
		Input.action_press("intent_attack")
		await _step(2)
		if game.state != game.State.DISENGAGE:
			print("cycle %d attack diagnostic: %s" % [cycle + 1, game.debug_text()])
		_check(game.state == game.State.DISENGAGE, "fresh Space makes threat flee")
		_check(game.enemy.behavior == game.enemy.Behavior.FLEE, "enemy fleeing")
		Input.action_release("intent_attack")
		await _wait_state(game.State.RETURN, 180)
		_check(game.enemy.threat_level <= game.safe_threat, "return waits for threat fade")
		_check(game.debug_text().contains("AUTONOMOUS_RETURN: protecting offspring"), "return status")
		var route: int = game.mother.route_side
		Input.action_press("intent_forward")
		Input.action_press("intent_left" if route == 1 else "intent_right")
		Input.action_press("intent_attack")
		for frame in range(600):
			if game.state != game.State.RETURN:
				break
			_check(game.mother.route_side == route, "RETURN rejects route override")
			await _step(1)
		Input.action_release("intent_forward")
		Input.action_release("intent_left")
		Input.action_release("intent_right")
		Input.action_release("intent_attack")
		_check(game.state == game.State.GUARD, "return reaches GUARD")
		_check(game.mother.position == game.mother.home, "return reaches home despite pursuit input")
		_check(game.completed_cycles == cycle + 1, "completed cycle count")
		_check(not game.warning.visible, "alarm clears")
	for required in [game.State.GUARD, game.State.ALERT, game.State.APPROACH,
		game.State.DISENGAGE, game.State.RETURN]:
		_check(required in visited, "visited state %d" % required)
	await _reset_with_r()
	_check(game.completed_cycles == 0, "R clears completed cycles")
	await _wait_state(game.State.ALERT, 1000)
	_check(game.enemy.threat_level == 1.0, "reset allows another threat")
	print("CORE_LOOP_TEST: %s (%d failures)" % ["PASS" if failures == 0 else "FAIL", failures])
	quit(0 if failures == 0 else 1)


func _step(frames: int) -> void:
	for frame in range(frames):
		await physics_frame
		await process_frame
		if game.state not in visited:
			visited.append(game.state)


func _wait_state(expected: int, limit: int) -> void:
	for frame in range(limit):
		if game.state == expected:
			return
		await _step(1)
	_check(false, "timed out waiting for state %d (actual %d)" % [expected, game.state])


func _reset_with_r() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_R
	event.physical_keycode = KEY_R
	event.pressed = true
	Input.parse_input_event(event)
	await _step(1)
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await _step(1)


func _check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("CORE_LOOP_TEST: " + message)
