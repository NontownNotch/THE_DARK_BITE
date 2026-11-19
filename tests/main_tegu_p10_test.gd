extends SceneTree
## Drives the optional P10 port through Main's normal tick and result routing.
const DT := 1.0 / 60.0
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func begin(game) -> void:
	game.director.start_level()
	game.director.finish_learning(true)

func place_mother(game, point: Vector3) -> void:
	game.mother.global_position = point
	game.mother._motor.body.global_transform = game.mother.global_transform

func run() -> void:
	var game = preload("res://scenes/main.tscn").instantiate()
	game.use_tegu_p10 = true
	game.use_mother_p06 = true
	game.use_mother_p07_water = false
	game.use_mother_p13_pose = false
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var ai = game.enemy
	var body: AnimalActor = ai.body
	check(body != null, "Main builds the P10 rig with valid action timing")
	if body == null:
		game.queue_free()
		quit(1)
		return
	var driver = body.get_node("AnimationDriver")
	var mother_limit: float = game.mother.continuous_speed_limit_mps()
	check(ai.flee_speed <= mother_limit and body.motor.settings.speed_mps <= mother_limit
		and ai.approach_speed > 3.0 and ai.abandon_pressure_seconds < 3.0,
		"Main pressure and approach respond faster while water and retreat respect the current mother limit")
	check(driver.available and body.is_visible_in_tree() and not ai.get_node("VisualRoot").visible,
		"One visible P10 skeleton replaces the static model")
	check(driver.loader.model.scale.is_equal_approx(Vector3.ONE * game.tegu_p10_visual_scale)
		and body.get_node("BodyCollision").shape.size == body.profile.body_size_m,
		"Main scales the Tegu display while retaining the fitted gameplay hull")
	var generation := body.spawn_generation
	var stamp := body.identity()
	for step in 2:
		game.reset_loop()
	check(ai.body == body and body.spawn_generation == generation + 2 and not body.accepts_identity(stamp),
		"Repeated R reuses the live port and invalidates previous generations")
	game._physics_process(DT)
	check(body.last_tick == -1, "Intro does not advance the P10 actor")

	begin(game)
	place_mother(game, Vector3(80, 0.35, 50))
	var origin: Vector3 = game.mother.routes.anchor("D")
	origin.y = ai.spawn.y
	body.global_position = origin
	ai.start_approach(true)
	var saw_warning := false
	var bounded := true
	var peak_approach := 0.0
	for step in 4200:
		var before := body.global_position
		var tick: int = ai._main_tick
		game._physics_process(DT)
		var speed := flat_distance(before, body.global_position) / DT
		peak_approach = maxf(peak_approach, speed)
		bounded = bounded and body.last_tick == tick + 1 and speed <= ai.approach_speed + 0.001
		saw_warning = saw_warning or (game.warning.visible and ai.behavior == ai.Behavior.ATTACK_PREPARE)
		if ai.behavior == ai.Behavior.ATTACK_NEST:
			break
	check(saw_warning and ai.offspring_attack_count == 1 and driver.clock.alias == &"swim_lunge_short",
		"Actual D approach raises the Main warning before a single aquatic lunge")
	check(bounded and flat_distance(origin, body.global_position) > 1.0, "Main runs one bounded P10 Motor step per tick")
	var phase: int = game.director.phase
	var key := InputEventKey.new()
	key.keycode = KEY_T
	key.pressed = true
	game.gateway._unhandled_key_input(key)
	check(game.director.phase == phase and ai.offspring_attack_count == 1 and driver.clock.alias.is_empty(),
		"T clears the active lunge and preserves the original encounter")
	ai._enter_reposition()
	ai._blocked_attempts = ai.max_blocked_attempts
	game._physics_process(DT)
	check(ai.behavior == ai.Behavior.FLEE and not game.weak_threat_cleared, "Abandonment enters FLEE without clearing the threat")
	var exit_point: Vector3 = ai._path[-1] if not ai._path.is_empty() else Vector3.INF
	ai._path.clear()
	var rerouted := false
	var peak_escape := 0.0
	for step in 5400:
		var before := body.global_position
		game._physics_process(DT)
		if game.enemy == null:
			break
		peak_escape = maxf(peak_escape, flat_distance(before, body.global_position) / DT)
		rerouted = rerouted or not ai._path.is_empty()
	check(rerouted, "A lost FLEE route is replanned while the threat is still active")
	check(peak_approach > 2.6 and peak_escape > 2.6 and peak_escape <= mother_limit + 0.001,
		"Actual approach and escape are faster while escape stays below the mother limit")
	print("P14_TEGU_PACE approach=", peak_approach, " escape=", peak_escape, " cap=", mother_limit)
	check(game.enemy == null and game.weak_threat_cleared and game.weak_outcome.get("exit_confirmed", false)
		and flat_distance(game.weak_outcome.position, exit_point) <= ai.waypoint_tolerance and ai._outside >= ai.resolved_seconds,
		"Authored route reaches its exit and resolves after outside dwell")
	check(not game.noise.noise_emitted.is_connected(ai.receive_noise), "Removed AI disconnects from live noise")
	var removed: int = ai.get_instance_id()

	game.reset_loop()
	ai = game.enemy
	body = ai.body
	driver = body.get_node("AnimationDriver")
	check(ai.get_instance_id() != removed and game.noise.noise_emitted.is_connected(ai.receive_noise),
		"R rebuilds a distinct P10 actor and wires noise")
	check(driver.loader.model.scale.is_equal_approx(Vector3.ONE * game.tegu_p10_visual_scale),
		"Rebuilt Tegu retains the Main display scale")
	begin(game)
	game.gateway._await_neutral = false
	for step in 90:
		game._physics_process(DT)
	var results: Array[Dictionary] = []
	game.combat.attack_resolved.connect(func(result): results.append(result))
	body.global_position = game.mother.global_position - game.mother.global_basis.z * game.combat.attack_radius
	ai.behavior = ai.Behavior.ATTACK_NEST
	game._try_attack()
	var hurt_seen := false
	var death_seen := false
	for step in 240:
		game._physics_process(DT)
		hurt_seen = hurt_seen or driver.clock.alias == &"hurt_L"
		death_seen = death_seen or driver._base_name == "Dead"
		if game.enemy == null:
			break
	check(results.size() == 1 and results[0].hits == 1 and hurt_seen and death_seen, "One P06 hit drives P10 hurt and death")
	check(game.enemy == null and game.weak_threat_cleared and game.weak_outcome.get("reason") == "killed",
		"One completed death reaches the original Director")
	game.queue_free()
	await process_frame
	await verify_start_with_missing_lunge()
	print("P14_MAIN_TEGU checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)

func verify_start_with_missing_lunge() -> void:
	var attack: AnimalAttackProfile = preload("res://resources/animal/tegu_p10_v1.tres").attack_profile
	var phases := attack.phases_seconds
	var game = preload("res://scenes/main.tscn").instantiate()
	game.use_tegu_p10 = true
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	attack.phases_seconds = PackedFloat32Array()
	root.add_child(game)
	attack.phases_seconds = phases
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	root.push_input(enter)
	check(game.director.phase == game.director.Phase.LEARN, "Enter starts teaching with invalid P10 data")
	root.push_input(enter)
	var start: Vector3 = game.enemy.global_position
	for step in 720:
		game._physics_process(DT)
	check(game.director.phase >= game.director.Phase.GUARD and game.enemy.body == null
		and game.enemy.global_position.distance_to(start) > 0.1,
		"Invalid P10 data uses the legacy patrol after skipping teaching")
	game.queue_free()
	await process_frame

func flat_distance(a: Vector3, b: Vector3) -> float:
	return (a - b).slide(Vector3.UP).length()
