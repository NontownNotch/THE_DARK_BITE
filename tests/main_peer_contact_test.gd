extends SceneTree

const DT := 1.0 / 60.0
var game
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func box(at: Vector3, size: Vector3) -> void:
	var solid := StaticBody3D.new()
	solid.collision_layer = game.mother.obstacle_mask
	solid.position = at
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	solid.add_child(collider)
	game.add_child(solid)

func run() -> void:
	game = preload("res://scenes/main.tscn").instantiate()
	game.use_mother_p07_water = true
	game.use_tegu_p10 = true
	game.use_jaguar_p09 = true
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	var source: AnimalActor = game.mother._motor.body
	var target: AnimalActor = game.enemy.body
	var pairs = game._bite_reactions
	var source_core: StaticBody3D = pairs._mother_part.peer_core
	var target_core: StaticBody3D = pairs._tegu_part.peer_core
	var fit = preload("res://resources/animal/p11_collision_fit.tres")
	var torso: CollisionShape3D = source.get_node("BodyCollision")
	var peer_shape: CollisionShape3D = source_core.get_child(0)
	check(source_core.transform == torso.transform and peer_shape.shape.size.is_equal_approx(
		torso.shape.size * Vector3(fit.peer_core_horizontal_ratio, 1.0, fit.peer_core_horizontal_ratio)),
		"Main peer core follows its authored torso offset and existing P11 ratio")
	check(source.motor.world_mask(source) == game.mother.obstacle_mask
		and source.motor.get_attack_contact_bodies().has(target_core.get_rid())
		and target.motor.get_attack_contact_bodies().is_empty(),
		"World queries and legal attack cores stay separate")
	var center := Vector3(100, 5, 100)
	var floor_y := center.y - source.profile.body_size_m.y / 2
	box(Vector3(center.x, floor_y - 0.5, center.z), Vector3(12, 1, 12))
	await physics_frame
	await physics_frame
	game.director.start_level()
	game.director.finish_learning(true)
	source.global_transform = Transform3D(Basis.IDENTITY, center)
	game.mother.global_transform = source.global_transform
	var prey_center := Vector3(center.x, floor_y + target.profile.body_size_m.y / 2, center.z - 2.3)
	target.global_transform = Transform3D(Basis.IDENTITY, prey_center)
	game.enemy.behavior = game.enemy.Behavior.ATTACK_NEST
	for step in 10:
		await physics_frame
		game._physics_process(DT)
	var driver = game._mother_bite._driver
	var reactions: Array[Dictionary] = []
	var releases: Array[Dictionary] = []
	pairs.reaction_started.connect(func(event): reactions.append(event))
	pairs.reaction_released.connect(func(event): releases.append(event))
	game._try_attack()
	var stop_time := -1.0
	var latest_after_stop := -1.0
	var stopped_at := Vector3.ZERO
	var original_id: int = game.combat.attack_id
	for step in 100:
		await physics_frame
		game._physics_process(DT)
		if driver.motion.contact_stopped and stop_time < 0.0:
			stop_time = driver.clock.time_s
			stopped_at = source.global_position
		if stop_time >= 0.0 and not driver.clock.alias.is_empty():
			latest_after_stop = maxf(latest_after_stop, driver.clock.time_s)
	check(stop_time >= 0.0 and latest_after_stop > stop_time and source.global_position.z >= stopped_at.z - source.safe_margin,
		"Legal target stops Main P06 travel while the original action clock continues")
	check(game.combat.attack_id == original_id and game.combat.last_result.get("hits", 0) == 1,
		"Close contact settles exactly one attack through Main Resolver")
	check(reactions.size() == 1 and releases.size() == 1, "Close contact starts and releases one matched P11 reaction")
	print("P14_CLOSE stop=", stop_time, " clock=", latest_after_stop, " root=", source.global_position,
		" hit=", game.combat.last_result, " reaction=", reactions.size(), " release=", releases.size())
	game.reset_loop()
	target = game.enemy.body
	check(target.get_node_or_null("PeerCore") != null and pairs.active.is_empty(),
		"R recreates one active peer core and clears the old interaction")
	game.director.start_level()
	game.director.finish_learning(true)
	source.global_transform = Transform3D(Basis.IDENTITY, stopped_at)
	game.mother.global_transform = source.global_transform
	target.global_transform = Transform3D(Basis.IDENTITY, prey_center)
	game.enemy.behavior = game.enemy.Behavior.ATTACK_NEST
	await physics_frame
	var solver = source.motor.avoidance
	solver.sync_pose()
	var reverse := Vector3.BACK * source.profile.floor_snap_m
	check(solver._is_clear_from(source.rotation.y, reverse, Vector3.ZERO)
		and not solver._is_clear_from(source.rotation.y, -reverse, Vector3.ZERO),
		"Main permits separating retreat and rejects driving deeper into the core")
	Input.action_press("intent_back")
	for step in 10:
		await physics_frame
		game._physics_process(DT)
	Input.action_release("intent_back")
	check(source.global_position.z > stopped_at.z + source.safe_margin, "Main keyboard retreat physically separates the actors")
	var rear: float = source.global_position.z + torso.position.z + torso.shape.size.z / 2
	box(Vector3(source.global_position.x, source.global_position.y, rear + 0.075), Vector3(2, 2, 0.1))
	await physics_frame
	solver.sync_pose()
	check(not solver._is_clear_from(source.rotation.y, reverse, Vector3.ZERO), "Wall clearance still blocks retreat")
	game.queue_free()
	await process_frame
	print("P14_CLOSE checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
