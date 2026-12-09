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
var tracked_ids: Array[int] = []
const DT := 1.0 / 60.0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.use_mother_motor = false
	game.use_mother_p06 = false
	game.use_mother_p07_water = false
	game.use_mother_p13_pose = false
	game.use_tegu_p10 = false
	game.use_jaguar_p09 = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	track_enemy()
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
	track_enemy()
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
	var risk_response := false
	for i in 180:
		game._physics_process(DT)
		risk_response = enemy.perception.target_confirmed and (enemy.behavior == enemy.Behavior.EVADE
			or (enemy.behavior == enemy.Behavior.APPROACH and enemy.nest_route != "none"))
		if risk_response:
			break
	check(risk_response and not enemy.has_abandoned_target, "visual risk causes evasion or safer nest route, never automatic abandonment")
	check(game.warning.visible and resolved_events == 0, "evasion/replanning retains warning and does not resolve")
	var saw_reposition := false
	for i in 9000:
		game._physics_process(DT)
		saw_reposition = saw_reposition or enemy.behavior == enemy.Behavior.REPOSITION
	check(saw_reposition and enemy.attempt_count > 1, "risk reduction allows REPOSITION and renewed approach")
	check(not enemy.resolved and not enemy.has_abandoned_target and resolved_events == 0 and fled_events == 0,
		"150 seconds of standing still cannot resolve weak encounter")
	check(enemy._blocked_attempts == 0 and enemy._pressure == 0.0 and game.completed_cycles == 0,
		"static visibility is not effective pressure or failed blocking")
	check(game.director.phase in [game.director.Phase.WARNING, game.director.Phase.APPROACH], "EVADE never advances director")
	# Explicit developer override isolates the preserved FLEE -> exit path.
	enemy.debug_flee()
	for i in 9000:
		var before: Vector3 = enemy.global_position
		game._physics_process(DT)
		swept_ok = swept_ok and (game.enemy == null or (clear_actor() and before.distance_to(enemy.global_position) <= enemy.flee_speed * DT + 0.001))
		if enemy.behavior == enemy.Behavior.EXITED:
			break
	check(enemy.behavior == enemy.Behavior.EXITED and game.enemy == null, "flee reaches reachable exit and actor is removed")
	check(event_outside and resolved_events == 1 and fled_events == 1 and game.weak_threat_cleared, "one resolution after actual outside dwell and one arrival event")
	check(swept_ok and enemy.threat_level == 0.0 and not enemy.threat_to_offspring, "escape never overlaps banks and ends threat")
	ticks(180)
	check(resolved_events == 1 and enemy.behavior == enemy.Behavior.EXITED and game.completed_cycles == 1,
		"removed actor neither respawns nor double-counts completed encounter")
	var strong_cleared: bool = game.jaguar.bypass.completed or not game.jaguar.active_in_level
	var expected_phase = game.director.Phase.THREAT_FADING if strong_cleared else game.director.Phase.SEARCH_ENCOUNTER
	check(game.director.phase == expected_phase, "F03 consumes actual flee resolution; E04 advances only after its semantic clearance")
	# C defers guardian-boundary work; keyboard remains available after removal.
	game.mother.global_position = Vector3(0, 0.35, -6)
	game.mother.rotation.y = 0.0
	game.state = game.State.DISENGAGE
	var free_position: Vector3 = game.mother.global_position
	Input.action_press("intent_forward")
	ticks(20)
	Input.action_release("intent_forward")
	check(not game.pursuit_return_enabled and not game.mother.returning and game.mother.global_position != free_position,
		"post-removal control remains free; guardian boundary stays deferred")
	# Hearing behind the observer uses a snapshot and cannot confirm a target.
	game.reset_loop()
	track_enemy()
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
	# Isolate refuge selection on a real authored E bend with an actual blocker.
	# The snapshot is fixed: moving a hidden mother must not change this target.
	game.reset_loop()
	track_enemy()
	begin_guard()
	var terrain: Node3D = game.get_node("TerrainRoot")
	var bend: Vector2 = terrain.get_meta("route_e")[8]
	enemy.global_position = terrain.to_global(Vector3(bend.x, enemy.spawn.y, bend.y))
	var refuge_start: Vector3 = enemy.global_position
	var known: Vector3 = refuge_start + Vector3(6, 0, 0)
	enemy.perception.last_seen_position = known
	enemy._begin_evade()
	check(enemy.approach_route == "evade_cover" and not enemy._path.is_empty(), "existing reachable E bend selects occluded refuge")
	var retreat_length := 0.0
	var previous: Vector3 = refuge_start
	for point: Vector3 in enemy._path:
		retreat_length += previous.distance_to(point)
		previous = point
	check(retreat_length <= enemy.evade_distance + 0.001, "local evade path respects Inspector distance budget")
	var ray := PhysicsRayQueryParameters3D.create(known + enemy.perception.eye_offset, previous + enemy.perception.eye_offset, enemy.perception.occluder_mask)
	check(not enemy.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(), "refuge has actual solid sight blocker, not just a route label")
	check_evade_vigilance()
	# Only headless evidence: visual legibility remains a Godot manual check.
	# Debug button/U: early retreat outside danger still resolves without a kill.
	game.reset_loop()
	track_enemy()
	begin_guard()
	var flee_key := InputEventKey.new()
	flee_key.keycode = KEY_U
	flee_key.pressed = true
	game._unhandled_key_input(flee_key)
	game.get_node("DebugOverlay/EarlyTeguFlee").pressed.emit()
	check(enemy.behavior == enemy.Behavior.FLEE and not enemy.resolved, "debug button requests real flee")
	ticks(190)
	check(enemy.behavior == enemy.Behavior.EXITED and game.weak_threat_cleared and resolved_events == 2, "early flee resolves once and removes node")
	# Close static presence cannot abandon; observed advancing motion can.
	game.reset_loop()
	track_enemy()
	begin_guard()
	enemy.global_position = Vector3(5, enemy.spawn.y, 0)
	game.mother.global_position = Vector3(5, 0.35, 2.8)
	enemy.start_approach(true)
	enemy.flee_speed = 0.0
	enemy.approach_speed = 0.0 # Isolate pressure: otherwise actor walks past the observer before confirmation.
	enemy.look_at(game.mother.global_position)
	# Nest shadow slows evidence gain; wait for actual confirmation rather than
	# assuming a fixed 100-frame gain outside the real cover context.
	for i in 600:
		enemy.advance(game.offspring, DT)
		if enemy.behavior == enemy.Behavior.EVADE:
			break
	check(enemy.behavior == enemy.Behavior.EVADE and enemy._pressure == 0.0, "point-blank static mother only causes EVADE")
	for i in 240:
		game.mother.global_position.z -= 0.006
		enemy.advance(game.offspring, DT)
		if enemy.behavior == enemy.Behavior.FLEE:
			break
	check(enemy.behavior == enemy.Behavior.FLEE and enemy.has_abandoned_target and enemy.last_hit.is_empty(), "sustained effective advancing pressure causes nonlethal abandonment")
	ticks(240)
	check(not enemy.resolved and resolved_events == 2, "abandoned live enemy inside danger cannot resolve on a timer")
	# Separate failed approach starts exercise A's effective-blocking budget;
	# selecting alternate nest routes belongs to B.
	game.reset_loop()
	track_enemy()
	begin_guard()
	enemy.global_position = Vector3(5, enemy.spawn.y, 0)
	game.mother.global_position = Vector3(5, 0.35, 3)
	enemy.start_approach(true)
	enemy.look_at(game.mother.global_position)
	for i in 600:
		enemy.advance(game.offspring, DT)
		if enemy.behavior == enemy.Behavior.EVADE:
			break
	for attempt in enemy.max_blocked_attempts:
		enemy.behavior = enemy.Behavior.APPROACH
		if attempt == enemy.max_blocked_attempts - 1:
			enemy.behavior = enemy.Behavior.SUSPICIOUS
			enemy._resume = enemy.Behavior.APPROACH
		enemy.receive_noise({"world_position": game.mother.global_position, "radius": 12.0, "intensity": 1.0,
			"kind": "attack_impact", "emitter_id": 999, "timestamp": float(attempt)})
		enemy.advance(game.offspring, DT)
	check(enemy.behavior == enemy.Behavior.FLEE and enemy._blocked_attempts == enemy.max_blocked_attempts,
		"repeated effectively blocked approaches can abandon without hit")
	enemy.approach_speed = 3.0
	# Existing hit/cooldown path now kills the weak enemy instead of causing flee.
	game.reset_loop()
	track_enemy()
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
	check(enemy.behavior == enemy.Behavior.DEAD and not enemy.active_in_level, "single impact kills after reaction")
	ticks(240)
	check(enemy.resolved and enemy.threat_level == 0.0 and resolved_events == 3 and fled_events == 2 and not enemy.visible and enemy.get_parent() == null,
		"death resolves once without false flee and promptly removes corpse")
	check(game.director.weak_resolution.get("method") == "killed", "director records lethal outcome")
	# A new physical obstruction stops the actor; no fake exit or teleport.
	game.reset_loop()
	track_enemy()
	begin_guard()
	enemy.global_position = Vector3(5, enemy.spawn.y, 0)
	enemy.flee_speed = 4.0
	enemy.debug_flee()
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
	# Fleeing enemies remain hittable; reset keeps attack replay protection.
	check(enemy.receive_attack({"attacker_id": 777, "attack_id": 1}), "fleeing weak enemy accepts lethal hit")
	check(not enemy.receive_attack({"attacker_id": 777, "attack_id": 1}), "duplicate lethal hit rejected")
	ticks(30)
	check(enemy.behavior == enemy.Behavior.DEAD and resolved_events == 4, "fleeing enemy dies and resolves once")
	game.reset_loop()
	track_enemy()
	check(game.director.phase == game.director.Phase.INTRO and enemy.global_position == enemy.spawn and not game.weak_threat_cleared
		and not enemy.has_abandoned_target and enemy.attempt_count == 0 and enemy._blocked_attempts == 0 and enemy.visible and enemy.active_in_level,
		"R/reset restores the enemy definition and clears all transient state")
	for field in ["current_goal", "risk_level", "approach_route", "attempt_count", "has_abandoned_target"]:
		check(enemy.debug_text().contains(field), "F1 exposes " + field)
	var overlay = game.get_node("DebugOverlay")
	var key := InputEventKey.new()
	key.keycode = KEY_F1
	key.pressed = true
	overlay._input(key)
	check(overlay.visible, "F1 shows the original panel from the hidden startup state")
	game.free()
	OS.delay_msec(150)
	print("TEGU_TEST: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)


func track_enemy() -> void:
	enemy = game.enemy
	var actor = enemy
	if actor.get_instance_id() in tracked_ids:
		return
	tracked_ids.append(actor.get_instance_id())
	actor.weak_threat_resolved.connect(func():
		resolved_events += 1
		if actor.behavior != actor.Behavior.DEAD:
			event_outside = event_outside and actor._nest_distance(game.offspring) > actor.nest_danger_radius and actor._outside >= actor.resolved_seconds)
	actor.enemy_fled.connect(func(): fled_events += 1)
	actor.enemy_started_threatening_nest.connect(func(): danger_events += 1)


func begin_guard() -> void:
	game.director.start_level()
	game.director.finish_learning(true)


func check_evade_vigilance() -> void:
	game.reset_loop()
	track_enemy()
	begin_guard()
	var saved_speed: float = enemy.flee_speed
	var before_resolved := resolved_events
	enemy.flee_speed = 0.0 # Isolate perception/replanning from travel.
	enemy.global_position = Vector3(5, enemy.spawn.y, 0)
	game.mother.global_position = Vector3(5, 0.35, 3)
	enemy.start_approach(true)
	enemy.approach_speed = 0.0
	enemy.look_at(game.mother.global_position)
	for i in 600:
		enemy.advance(game.offspring, DT)
		if enemy.behavior == enemy.Behavior.EVADE:
			break
	# A settled refuge is still exposed: confirmation must start another retreat,
	# even with a stationary mother and no pressure/no failed-approach evidence.
	enemy._path.clear()
	enemy._evade_arrived = true
	var attempts: int = enemy.attempt_count
	for i in 120:
		enemy.advance(game.offspring, DT)
		if not enemy._path.is_empty():
			break
	check(enemy.behavior == enemy.Behavior.EVADE and not enemy._evade_arrived and not enemy._path.is_empty(), "confirmed danger at hiding point starts a new evade without intimidation")
	check(enemy.attempt_count == attempts and enemy._blocked_attempts == 0 and not enemy.has_abandoned_target and resolved_events == before_resolved,
		"re-hiding neither consumes approach budget nor resolves encounter")
	var previous_threat: Vector3 = enemy._evade_threat_position
	var previous_path: PackedVector3Array = enemy._path.duplicate()
	game.mother.global_position.x += enemy.evade_threat_move_distance + 0.5
	enemy.advance(game.offspring, DT)
	check(enemy._evade_threat_position == previous_threat and enemy._path == previous_path,
		"moving visible threat cannot force a per-frame evade replan")
	for i in ceili(enemy.evade_replan_seconds / DT) + 2:
		enemy.advance(game.offspring, DT)
		if enemy._evade_threat_position != previous_threat:
			break
	check(enemy._evade_threat_position == game.mother.global_position and not enemy._path.is_empty(),
		"moving threat refreshes retreat after Inspector replan interval")
	# Reconsidering the nest is also interruptible solely by visual danger.
	enemy.behavior = enemy.Behavior.REPOSITION
	enemy._path.clear()
	enemy._pause = 5.0
	enemy.advance(game.offspring, DT)
	check(enemy.behavior == enemy.Behavior.EVADE and not enemy._path.is_empty(), "REPOSITION re-hides on confirmation without active pressure")
	# Clear remembered evidence and approach from behind a settled hiding actor.
	# Only the original FOV/ray tests may discover the mother during scanning.
	enemy.perception.reset()
	enemy.behavior = enemy.Behavior.EVADE
	enemy._path.clear()
	enemy._evade_arrived = true
	enemy.rotation = Vector3(0, PI, 0)
	game.mother.global_position = Vector3(5, 0.35, -3)
	var scanned_visible := false
	for i in 900:
		enemy.advance(game.offspring, DT)
		scanned_visible = scanned_visible or enemy.perception.visible_now
		if not enemy._path.is_empty():
			break
	check(scanned_visible and not enemy._path.is_empty() and enemy.behavior == enemy.Behavior.EVADE,
		"settled EVADE scans behind, confirms through real perception, and hides again")
	check(not enemy.has_abandoned_target and resolved_events == before_resolved, "continued vigilance cannot passively clear encounter")
	game.reset_loop()
	track_enemy()
	check(enemy._evade_replan_remaining == 0.0 and enemy._evade_threat_position == Vector3.ZERO and enemy._vigilance_angle == 0.0,
		"R resets vigilance and replan evidence")
	enemy.flee_speed = saved_speed
	enemy.approach_speed = 3.0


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
