extends SceneTree
## Drives the real P10 encounter and navigation in a controlled map instance.
const DT := 1.0 / 60.0
var lab
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	lab = preload("res://scenes/tests/tegu_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	await physics_frame
	await physics_frame
	var ai = lab.ai
	var body: AnimalActor = lab.actors[0]
	var driver = body.get_node("AnimationDriver")
	var port = body.get_node("CombatAdapter")
	away()
	ai.behavior = ai.Behavior.ATTACK_NEST
	for i in 180:
		step()
	var strike_start := body.global_position
	check(body.state.locomotion == &"SurfaceSwim" and lab.test_lunge(), "open water accepts a short lunge")
	check(driver.clock.alias == &"swim_lunge_short" and driver.motion.water, "water action uses aquatic pose and Motor")
	await physics_frame
	for i in 45:
		step()
	check(lab.target.accepted_hits == 1 and lab.bridge.results == 1 and lab.bridge.major_feedback == 1, "water lunge resolves once")
	check(body.global_position.slide(Vector3.UP).distance_to(strike_start.slide(Vector3.UP)) > 0.24
		and absf(body.global_position.y - strike_start.y) < body.profile.collision_margin_m, "water lunge maintains height and advances")

	var origin: Vector3 = lab.level.mother.routes.anchor("D")
	origin.y = ai.spawn.y
	body.spawn_pose.origin = origin
	lab.reset()
	away()
	var nest: Vector3 = lab.level.offspring
	check(ai._select_approach(nest), "original planner selects an approach from D")
	var first: String = ai.nest_route
	var blocker: Vector3 = ai._path[ai._path.size() / 2] if not ai._path.is_empty() else origin
	for point: Vector3 in ai._path:
		if flat_distance(point, nest) > 12.0 and point.distance_to(origin) > 12.0:
			blocker = point
			break
	ai.perception.has_last_known = true
	ai.perception.last_seen_position = blocker
	ai.perception.last_known_position = blocker
	ai.perception.time_since_seen = 0.0
	check(ai._select_approach(nest) and ai.nest_route != first, "remembered blocker changes the actual map approach")
	print("P10_ROUTES ", first, " -> ", ai.nest_route)

	lab.reset()
	away()
	ai.start_approach(true)
	var max_step_m := 0.0
	var travel_m := 0.0
	var shoreline := false
	var warning_tick := -1
	for i in 4200:
		var before := body.global_position
		step()
		var distance := flat_distance(before, body.global_position)
		max_step_m = maxf(distance, max_step_m)
		travel_m += distance
		shoreline = shoreline or body.state.locomotion in [&"Wade", &"BankTransition", &"Ground"]
		if warning_tick < 0 and ai.behavior == ai.Behavior.ATTACK_PREPARE:
			warning_tick = lab.tick
		if ai.behavior == ai.Behavior.ATTACK_NEST:
			break
	check(ai.behavior == ai.Behavior.ATTACK_NEST and ai.offspring_attack_count == 1 and driver.clock.alias == &"swim_lunge_short",
		"authored map approach reaches the warning and starts the same surface action once")
	check(warning_tick >= 0 and (lab.tick - warning_tick) * DT >= ai.attack_prepare_seconds,
		"original warning precedes the strike by the full preparation interval")
	check(not shoreline and max_step_m <= ai.approach_speed * DT and travel_m > origin.distance_to(nest),
		"whole approach follows the existing water route at bounded speed")
	print("P10_APPROACH ", travel_m, " m max_step=", max_step_m, " warning_tick=", warning_tick, " attack_tick=", lab.tick)
	for i in 45:
		step()
	# Seed already accepted blocker evidence and let the original decision
	# choose and execute a real authored exit with no injected waypoint.
	ai._enter_reposition()
	ai._blocked_attempts = ai.max_blocked_attempts
	step()
	check(ai.behavior == ai.Behavior.FLEE and not ai.resolved and ai.abandon_reason == "effective_blocks", "effective pressure starts a real retreat")
	var exit_point: Vector3 = ai._path[-1] if not ai._path.is_empty() else Vector3.INF
	shoreline = false
	for i in 5400:
		step()
		shoreline = shoreline or body.state.locomotion in [&"Wade", &"BankTransition", &"Ground"]
		if ai.exit_confirmed:
			break
	check(ai.exit_confirmed and ai.removal_reason == "exited" and lab.level.weak_threat_cleared, "legacy result consumes one confirmed map exit")
	check(not shoreline and flat_distance(body.global_position, exit_point) <= ai.waypoint_tolerance
		and ai._outside >= ai.resolved_seconds, "real exit reaches the final point and completes outside dwell")
	print("P10_ESCAPE ", body.global_position, " goal=", exit_point, " outside_s=", ai._outside)
	lab.free()
	print("TEGU_P10_MAP checks=", checks, " failures=", failures)
	quit(1 if failures else 0)

func step() -> void:
	lab.tick += 1
	lab.ai.drive(lab.level.offspring, DT, lab.tick)

func away() -> void:
	lab.level.mother.global_position = Vector3(80, 0.35, 50)

func flat_distance(a: Vector3, b: Vector3) -> float:
	return (a - b).slide(Vector3.UP).length()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TEGU_P10_MAP: " + message)
