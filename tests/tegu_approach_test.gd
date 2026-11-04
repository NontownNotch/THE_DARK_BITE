extends SceneTree
## Task B: authored routes/real physics and actual game-loop warning wiring.
const DT := 1.0 / 60.0
var game
var enemy
var checks := 0
var failures := 0
var prepares := 0
var strikes := 0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	enemy = game.enemy
	enemy.enemy_attack_preparing.connect(func(): prepares += 1)
	enemy.enemy_attacked_offspring.connect(func(): strikes += 1)
	await physics_frame
	await physics_frame
	setup()
	enemy.global_position = game.mother.routes.anchor("D")
	enemy.global_position.y = enemy.spawn.y
	var origin: Vector3 = enemy.global_position
	var first: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	check(first.ok, "D has reachable authored nest approach")
	if not first.ok:
		finish()
		return
	check(first.points[-1].distance_to(Vector3(game.offspring.x, enemy.spawn.y, game.offspring.z)) <= enemy.offspring_stop_radius + 0.001,
		"all approach objectives end at offspring, never at player")
	check(enemy.approach_planner.candidates.size() == 3, "B/C/G authored entrance candidates considered")
	# A real point on the initially chosen corridor becomes a remembered blocker.
	var blocker: Vector3 = first.points[floori(first.points.size() / 2.0)]
	for point: Vector3 in first.points:
		if Vector2(point.x - game.offspring.x, point.z - game.offspring.z).length() > 12.0 and point.distance_to(origin) > 12.0:
			blocker = point
			break
	remember(blocker)
	enemy.nest_route = first.route
	var alternate: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	print("B_ROUTES: ", first.route, " -> ", alternate.route, " blocker=", blocker)
	check(alternate.ok and alternate.route != first.route, "blocking first corridor selects another reachable entrance")
	if alternate.ok:
		check(path_avoids(alternate.points, blocker, enemy.approach_block_radius), "entire alternative path avoids remembered mother clearance")
	var known: Vector3 = enemy.perception.last_seen_position
	game.mother.global_position = Vector3(80, 0.35, 50)
	var hidden_move: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	check(hidden_move.route == alternate.route and hidden_move.points == alternate.points and enemy.perception.last_seen_position == known,
		"hidden player movement cannot alter cached route evidence")
	enemy.perception.time_since_seen = enemy.perception.memory_seconds + 1.0
	enemy.nest_route = "none"
	var expired: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	check(expired.ok and expired.route == first.route, "expired visual memory no longer blocks route")
	game.mother.routes.disabled_routes = ["b", "c", "g", "home_west", "home_east", "home_g"]
	var closed: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	check(not closed.ok and closed.points.is_empty() and enemy.global_position == origin and not enemy.resolved,
		"unreachable approaches cannot teleport, attack, or resolve")
	game.mother.routes.disabled_routes = []
	check_stationary_guard(origin)
	# Actual travel from D with no mother evidence; the destination remains nest.
	setup()
	enemy.global_position = origin
	enemy.start_approach(true)
	var safe_steps := true
	var traveled := 0.0
	for i in 6000:
		var before: Vector3 = enemy.global_position
		game._physics_process(DT)
		traveled += before.distance_to(enemy.global_position)
		safe_steps = safe_steps and before.distance_to(enemy.global_position) <= enemy.approach_speed * DT + 0.001 and clear_actor()
		if enemy.behavior == enemy.Behavior.ATTACK_PREPARE:
			break
	check(enemy.behavior == enemy.Behavior.ATTACK_PREPARE and traveled > 30.0 and safe_steps,
		"actual D-to-nest approach reaches preparation with bounded collision-safe movement")
	check(enemy.current_goal == "prepare_offspring_attack" and enemy.nest_route != "none", "F1 exposes active nest goal and selected route")
	check(game.warning.visible and game.warning.text.contains("准备扑咬") and game.warning.modulate.r > game.warning.modulate.g,
		"imminent nest danger has explicit orange-red countdown warning")
	check(game.feedback.history.any(func(line): return line.begins_with("offspring_warning")), "preparation triggers existing feedback manager warning")
	check(prepares == 1 and strikes == 0 and enemy.attack_prepare_remaining == enemy.attack_prepare_seconds,
		"warning precedes full Inspector preparation window")
	ticks(floori(enemy.attack_prepare_seconds / DT * 0.5))
	check(strikes == 0 and enemy.behavior == enemy.Behavior.ATTACK_PREPARE, "offspring attack cannot occur halfway through warning")
	ticks(ceili(enemy.attack_prepare_seconds / DT))
	check(strikes == 1 and enemy.behavior == enemy.Behavior.ATTACK_NEST and enemy.offspring_attack_count == 1,
		"unblocked preparation emits one semantic offspring attack")
	ticks(120)
	check(strikes == 1 and not game.weak_threat_cleared and game.director.phase in [game.director.Phase.WARNING, game.director.Phase.APPROACH],
		"attack does not clear encounter or emit every frame")
	# Real close evidence interrupts before expiry; a hidden mother is not sensed.
	setup_at_nest()
	var before_strikes := strikes
	game._physics_process(DT)
	check(enemy.behavior == enemy.Behavior.ATTACK_PREPARE, "unopposed near-nest actor starts fresh warning")
	game.mother.global_position = enemy.global_position + Vector3(0, 0, -1.5)
	enemy.look_at(game.mother.global_position)
	for i in 100:
		game._physics_process(DT)
		if enemy.behavior == enemy.Behavior.EVADE:
			break
	check(enemy.behavior == enemy.Behavior.EVADE and strikes == before_strikes and enemy.attack_prepare_remaining == 0.0,
		"confirmed close blocking interrupts preparation and preserves weak-enemy fear")
	# Hearing behind the observer turns attention and resets attack preparation.
	setup_at_nest()
	game._physics_process(DT)
	enemy.receive_noise({"world_position": enemy.global_position + Vector3(0, 0, 4), "radius": 12.0,
		"intensity": 1.0, "emitter_id": 888, "timestamp": 1.0, "kind": "fast_swim"})
	game._physics_process(DT)
	check(enemy.behavior == enemy.Behavior.SUSPICIOUS and not enemy.perception.target_confirmed and strikes == before_strikes,
		"heard evidence interrupts windup without inventing visual confirmation")
	check(enemy.attack_prepare_remaining == 0.0, "hearing cancels preparation progress rather than pausing a nearly ready strike")
	ticks(ceili(enemy.suspicious_seconds / DT) + 2)
	check(strikes == before_strikes and enemy.behavior == enemy.Behavior.ATTACK_PREPARE
		and enemy.attack_prepare_remaining > enemy.attack_prepare_seconds - 0.1,
		"resuming after suspicion gives offspring a fresh full warning window")
	# One accepted hit kills; pending nest strike must never survive it.
	setup_at_nest()
	game._physics_process(DT)
	ticks(floori(enemy.attack_prepare_seconds / DT) - 1)
	check(enemy.behavior == enemy.Behavior.ATTACK_PREPARE and enemy.attack_prepare_remaining < 0.05 and strikes == before_strikes,
		"last-moment intervention still has a real preparation frame")
	check(enemy.receive_attack({"attacker_id": 999, "attack_id": 1}), "preparing weak enemy accepts lethal hit")
	ticks(150)
	check(game.enemy == null and game.weak_outcome.reason == "killed" and strikes == before_strikes,
		"lethal hit cancels pending offspring attack")
	game.reset_loop()
	enemy = game.enemy
	check(enemy.nest_route == "none" and enemy.attack_prepare_remaining == 0.0 and enemy.offspring_attack_count == 0 and enemy.approach_planner.candidates.is_empty(),
		"R resets B route selection and preparation state")
	# Reachable vicinity does not authorize striking through a solid barrier.
	setup_at_nest()
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = Vector3(1, 3, 1)
	wall.position = Vector3(game.offspring.x, enemy.spawn.y, game.offspring.z)
	wall.add_child(collision)
	root.add_child(wall)
	await physics_frame
	await physics_frame
	game._physics_process(DT)
	check(enemy.behavior != enemy.Behavior.ATTACK_PREPARE and enemy._path.is_empty() and strikes == before_strikes and not enemy.resolved,
		"solid obstruction at nest rejects attack lines instead of striking through cover")
	wall.free()
	finish()


func setup() -> void:
	game.reset_loop()
	enemy = game.enemy
	game.director.start_level()
	game.director.finish_learning(true)
	game.mother.global_position = Vector3(80, 0.35, 50)


func check_stationary_guard(origin: Vector3) -> void:
	game.reset_loop()
	enemy = game.enemy
	game.director.start_level()
	game.director.finish_learning(true)
	enemy.global_position = origin
	enemy.start_approach(true)
	var corridors: Array[String] = []
	var reached_west := false
	var reached_east := false
	var retained_failure := false
	var swept := true
	for i in 9000:
		var previous: Vector3 = enemy.global_position
		game._physics_process(DT)
		swept = swept and previous.distance_to(enemy.global_position) <= enemy.flee_speed * DT + 0.001 and clear_actor()
		if enemy.behavior == enemy.Behavior.APPROACH and enemy.nest_route != "none":
			var corridor := "east" if enemy.nest_route == "C_east" else "west"
			if corridor not in corridors:
				corridors.append(corridor)
		reached_west = reached_west or enemy.global_position.x < -6.0
		reached_east = reached_east or enemy.global_position.x > 6.0
		retained_failure = retained_failure or (not enemy.approach_planner.has_visual_memory(enemy) and not enemy.approach_planner.failures.is_empty())
	check(corridors == ["west", "east"] and reached_west and reached_east,
		"stationary guard causes a real west-to-east corridor change, not B/G relabeling")
	check(swept and retained_failure, "safe actual detour retains failure knowledge beyond brief visual memory")
	check(enemy.approach_planner.failures.size() == 2 and enemy.behavior == enemy.Behavior.REPOSITION,
		"both guarded entrances are remembered and wait for changed conditions")
	var waiting: Vector3 = enemy.global_position
	ticks(240)
	check(enemy.global_position == waiting and enemy.behavior == enemy.Behavior.REPOSITION,
		"stationary guard no longer produces repeated advance/retreat on the same path")
	check(not enemy.resolved and not enemy.has_abandoned_target and enemy._blocked_attempts == 0
		and not game.weak_threat_cleared and enemy.offspring_attack_count == 0,
		"learned route failures neither auto-abandon nor falsely attack/complete")
	var before: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	game.mother.global_position = Vector3(20, 0.35, 2.3)
	var hidden: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	check(hidden.ok == before.ok and hidden.points == before.points and enemy.approach_planner.failures.size() == 2,
		"hidden guard relocation cannot release learned failures")
	# Isolate reaction to an observed relocation, without supplying live player
	# coordinates to the planner itself.
	enemy.perception.visible_now = true
	enemy.perception.has_last_known = true
	enemy.perception.last_seen_position = game.mother.global_position
	enemy.perception.time_since_seen = 0.0
	enemy.approach_planner.advance(enemy, DT)
	var reopened: Dictionary = enemy.approach_planner.choose(enemy, game.offspring)
	check(enemy.approach_planner.failures.is_empty() and reopened.ok and not reopened.get("staging", false),
		"observed guard displacement releases failures and restores direct nest opportunity")
	enemy.approach_planner.remember_blocked(enemy)
	enemy.perception.visible_now = false
	enemy.approach_planner.advance(enemy, enemy.approach_failure_memory_seconds + DT)
	check(enemy.approach_planner.failures.is_empty(), "unrefreshed route knowledge has bounded Inspector memory duration")
	enemy.approach_planner.remember_blocked(enemy)
	game.reset_loop()
	enemy = game.enemy
	check(enemy.approach_planner.failures.is_empty() and not enemy.approach_staging and enemy.approach_planner.revision == 0,
		"R clears learned routes and entrance probing state")


func setup_at_nest() -> void:
	setup()
	enemy.global_position = Vector3(game.offspring.x, enemy.spawn.y, game.offspring.z - enemy.offspring_stop_radius)
	enemy.start_approach(true)


func remember(point: Vector3) -> void:
	enemy.perception.has_last_known = true
	enemy.perception.last_seen_position = point
	enemy.perception.last_known_position = point
	enemy.perception.time_since_seen = 0.0


func path_avoids(path: PackedVector3Array, point: Vector3, radius: float) -> bool:
	for i in range(1, path.size()):
		var start := Vector2(path[i - 1].x, path[i - 1].z)
		var end := Vector2(path[i].x, path[i].z)
		var nearest := Geometry2D.get_closest_point_to_segment(Vector2(point.x, point.z), start, end)
		if nearest.distance_to(Vector2(point.x, point.z)) < radius - 0.05:
			return false
	return true


func clear_actor() -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = enemy._body
	query.collision_mask = enemy.obstacle_mask
	query.transform = Transform3D(Basis.IDENTITY, enemy.global_position)
	query.margin = 0.015
	return enemy.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func ticks(count: int) -> void:
	for i in count:
		game._physics_process(DT)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TEGU_APPROACH_TEST: " + label)


func finish() -> void:
	game.free()
	OS.delay_msec(150)
	print("TEGU_APPROACH_TEST: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)
