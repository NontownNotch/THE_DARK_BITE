extends SceneTree
## Real F5 composition and terrain; independent case starts may position actors.
var game
var enemy
var checks := 0
var failures := 0
var resolved_events := 0
var fled_events := 0
var danger_events := 0
var event_outside := true
const DT := 1.0 / 60.0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	enemy = game.enemy
	enemy.weak_threat_resolved.connect(func():
		resolved_events += 1
		event_outside = event_outside and enemy._nest_distance(game.offspring) > enemy.nest_danger_radius and enemy._outside >= enemy.resolved_seconds)
	enemy.enemy_fled.connect(func(): fled_events += 1)
	enemy.enemy_started_threatening_nest.connect(func(): danger_events += 1)
	await physics_frame
	await physics_frame
	var start: Vector3 = game.mother.position
	Input.action_press("intent_forward")
	ticks(20)
	check(game.mother.position == start and enemy.global_position == enemy.spawn, "INTRO gates actors")
	game.director.start_level()
	game.director.finish_learning(true)
	ticks(20)
	Input.action_release("intent_forward")
	check(game.mother.position.distance_to(start) > 0.3, "original normalized keyboard moves mother")
	var stopped: Vector3 = game.mother.position
	ticks(10)
	check(game.mother.position == stopped, "keyboard release stops")
	Input.action_press("intent_left")
	ticks(20)
	Input.action_release("intent_left")
	check(game.mother.rotation.y > 0.0, "keyboard turn remains gradual")
	game.reset_loop()
	begin_guard()
	# Default, fully enabled perception: idle guarding must receive an alarm before
	# visual intimidation. Early retreat is tested separately below.
	var visited: Array[bool] = [false, false, false, false]
	var swept_ok := true
	var moved := 0.0
	for i in 9000:
		var before: Vector3 = enemy.global_position
		game._physics_process(DT)
		moved += before.distance_to(enemy.global_position)
		swept_ok = swept_ok and before.distance_to(enemy.global_position) <= enemy.approach_speed * DT + 0.001 and clear_actor()
		for p in 4:
			if enemy.global_position.distance_to(enemy.patrol_points[p]) < 0.1:
				visited[p] = true
		if game.warning.visible:
			break
	check(visited.all(func(value): return value), "all four E patrol points visited")
	check(moved > 60.0 and swept_ok, "actual E to nest route has bounded steps and no solid overlap")
	check(game.warning.visible and danger_events == 1 and game.director.phase == game.director.Phase.WARNING, "real danger event raises one offspring alarm")
	check(not enemy.resolved and resolved_events == 0, "alarm does not resolve threat")
	for i in 180:
		game._physics_process(DT)
		if enemy.behavior == enemy.Behavior.FLEE:
			break
	check(enemy.behavior == enemy.Behavior.FLEE and enemy.perception.target_confirmed, "seeing mother causes flee without attack")
	check(not game.warning.visible and resolved_events == 0, "flee starts before resolution; warning clears")
	for i in 9000:
		var before: Vector3 = enemy.global_position
		game._physics_process(DT)
		swept_ok = swept_ok and clear_actor() and before.distance_to(enemy.global_position) <= enemy.flee_speed * DT + 0.001
		if enemy.behavior == enemy.Behavior.EXITED:
			break
	check(enemy.behavior == enemy.Behavior.EXITED and not enemy.active_in_level, "flee reaches reachable exit and remains as inactive node")
	check(event_outside and resolved_events == 1 and fled_events == 1 and game.weak_threat_cleared, "one resolution after actual outside dwell and one arrival event")
	check(swept_ok and enemy.threat_level == 0.0 and not enemy.threat_to_offspring, "escape never overlaps banks and ends threat")
	ticks(180)
	check(resolved_events == 1 and enemy.behavior == enemy.Behavior.EXITED and game.completed_cycles == 1,
		"existing exited node neither respawns nor double-counts completed encounter")
	var expected_phase = game.director.Phase.THREAT_FADING if game.jaguar.cleared else game.director.Phase.SEARCH_ENCOUNTER
	check(game.director.phase == expected_phase, "F03 consumes actual flee resolution; E04 advances only after its semantic clearance")
	# Retain the original safety/intent boundary after a resolved encounter.
	game.mother.global_position = Vector3(0, 0.35, -6)
	game.mother.rotation.y = 0.0
	game.state = game.State.DISENGAGE
	ticks(100)
	check(not game.mother.returning, "safe distant idle does not seize control")
	Input.action_press("intent_forward")
	for i in 180:
		game._physics_process(DT)
		if game.mother.returning:
			break
	Input.action_release("intent_forward")
	check(game.mother.returning, "sustained actual distant pursuit still requests autonomous return")
	for i in 1200:
		game._physics_process(DT)
		if game.state == game.State.GUARD:
			break
	check(game.state == game.State.GUARD and game.mother.distance_to_offspring(game.offspring) <= game.return_home_radius,
		"original autonomous route reaches nest without respawning exited tegu")
	# Hearing behind the observer uses a snapshot and cannot confirm a target.
	game.reset_loop()
	begin_guard()
	enemy.global_position = Vector3(21, enemy.spawn.y, -18)
	enemy.rotation.y = PI
	enemy.start_approach(true)
	game.mother.global_position = Vector3(21, 0.35, -26)
	var heard: Vector3 = game.mother.global_position
	enemy.receive_noise({"world_position": heard, "radius": 30.0, "intensity": 1.0,
		"kind": "fast_swim", "emitter_id": game.mother.get_instance_id(), "timestamp": 50.0})
	game.mother.global_position.z -= 1.0
	enemy.advance(game.offspring, DT)
	check(enemy.behavior == enemy.Behavior.SUSPICIOUS and not enemy.perception.target_confirmed, "hearing only causes suspicion")
	check(enemy.last_known_target_position == heard, "hearing never tracks live mother")
	# The actor turns toward the heard snapshot; remove live visual evidence to
	# isolate the timeout (remaining in view would correctly trigger fleeing).
	game.mother.global_position.z = -40.0
	for i in 100:
		enemy.advance(game.offspring, DT)
	check(enemy.behavior == enemy.Behavior.APPROACH, "suspicion has bounded timeout")
	# Debug button/U: early retreat outside danger still resolves without a kill.
	game.reset_loop()
	begin_guard()
	var flee_key := InputEventKey.new()
	flee_key.keycode = KEY_U
	flee_key.pressed = true
	game._unhandled_key_input(flee_key)
	game.get_node("DebugOverlay/EarlyTeguFlee").pressed.emit()
	check(enemy.behavior == enemy.Behavior.FLEE and not enemy.resolved, "debug button requests real flee")
	ticks(190)
	check(enemy.behavior == enemy.Behavior.EXITED and game.weak_threat_cleared and resolved_events == 2, "early flee resolves once and leaves node present")
	# Existing hit and cooldown path. Pin motion to isolate inside-danger semantics.
	game.reset_loop()
	begin_guard()
	enemy.global_position = Vector3(5, enemy.spawn.y, 0)
	game.mother.global_position = Vector3(5, 0.35, 1.5)
	enemy.start_approach(true)
	enemy.flee_speed = 0.0
	game._try_attack()
	var cooldown: float = game.combat.remaining
	game._try_attack()
	check(game.enemy.last_hit.is_empty() and game.combat.remaining == cooldown and cooldown > 0.0, "windup delays hit; repeated request respects cooldown")
	ticks(24)
	check(enemy.behavior == enemy.Behavior.FLEE, "single impact recoils then flees")
	ticks(240)
	check(not enemy.resolved and enemy.threat_level > game.safe_threat and resolved_events == 2, "cannot resolve or return merely because flee timer elapsed inside danger")
	# A new physical obstruction stops the actor; no fake exit or teleport.
	enemy.flee_speed = 4.0
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = Vector3(4, 4, 4)
	wall.position = enemy.global_position
	wall.add_child(collision)
	root.add_child(wall)
	await physics_frame
	await physics_frame
	var blocked: Vector3 = enemy.global_position
	ticks(240)
	check(enemy.global_position == blocked and not enemy.resolved and enemy.route_reason.begins_with("path_unreachable"), "dynamic blocked route stops safely inside danger")
	wall.free()
	game.reset_loop()
	check(game.director.phase == game.director.Phase.INTRO and enemy.global_position == enemy.spawn and not game.weak_threat_cleared, "R/reset restores the same E actor and clears evidence")
	var overlay = game.get_node("DebugOverlay")
	var key := InputEventKey.new()
	key.keycode = KEY_F1
	key.pressed = true
	overlay._input(key)
	check(not overlay.visible, "F1 retains original visibility owner")
	game.free()
	OS.delay_msec(150)
	print("TEGU_TEST: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)


func begin_guard() -> void:
	game.director.start_level()
	game.director.finish_learning(true)


func ticks(count: int) -> void:
	for i in count:
		game._physics_process(DT)


func clear_actor() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = enemy._body
	query.collision_mask = enemy.obstacle_mask
	query.transform = Transform3D(Basis.IDENTITY, enemy.global_position)
	query.margin = 0.015
	return enemy.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TEGU_TEST: " + label)
