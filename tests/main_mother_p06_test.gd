extends SceneTree

var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func sample_turn(actor: AnimalActor, driver, medium: StringName, rate: float) -> Dictionary:
	driver.clear()
	driver.simulated_water = medium
	driver.snapshot = {"actual_velocity_mps": Vector3.ZERO, "grounded": true}
	actor.motor.angular_velocity_radps = rate
	for step in 24:
		driver.sample(actor, 1.0 / 60.0)
	var phase: float = driver.swim_phase if medium == &"SurfaceSwim" else driver.turn_phase
	var weight: float = driver.swim_turn_weight if medium == &"SurfaceSwim" else driver.ground_turn_weight
	# Compare deformation at the same point in the clip.
	driver.turn_phase = 0.25
	driver.swim_phase = 0.25
	driver.sample(actor, 0.0)
	var skeleton: Skeleton3D = driver.loader.skeleton
	var bones := {}
	for name in ["spine_01", "chest", "neck_01", "upperarm.L", "thigh.R"]:
		bones[name] = skeleton.get_bone_pose_rotation(skeleton.find_bone(name))
	return {"weight": weight, "phase": phase, "bones": bones}

func verify_adaptive_turn(actor: AnimalActor, driver) -> void:
	for medium in [&"Ground", &"SurfaceSwim"]:
		var rest := sample_turn(actor, driver, medium, 0.0)
		var rate: float = actor.motor.avoidance.turn_speed
		var light := sample_turn(actor, driver, medium, 0.25 * rate)
		var strong := sample_turn(actor, driver, medium, 0.8 * rate)
		check(rest.weight == 0 and 0.0 < light.weight and light.weight < strong.weight and strong.weight < 1.0,
			"%s uses a graded turn weight" % medium)
		check(0.0 < light.phase and light.phase < strong.phase, "%s turn phase follows angular movement" % medium)
		var light_deformation := 0.0
		var strong_deformation := 0.0
		for name in rest.bones:
			var neutral: Quaternion = rest.bones[name]
			light_deformation += neutral.angle_to(light.bones[name])
			strong_deformation += neutral.angle_to(strong.bones[name])
		check(light_deformation > 0.001 and strong_deformation > light_deformation,
			"%s strong turn deforms the actual skeleton more (%.4f / %.4f rad)" % [medium, light_deformation, strong_deformation])
		print("P14_ADAPTIVE_TURN %s weights %.4f / %.4f; bone deltas %.4f / %.4f rad" %
			[medium, light.weight, strong.weight, light_deformation, strong_deformation])
		actor.motor.angular_velocity_radps = -rate
		driver.sample(actor, 1.0 / 60.0)
		var weight: float = driver.swim_turn_weight if medium == &"SurfaceSwim" else driver.ground_turn_weight
		check(0.0 < weight and weight < strong.weight, "%s reversals fade through neutral" % medium)
		actor.motor.angular_velocity_radps = 0.0
		for step in 24:
			driver.sample(actor, 1.0 / 60.0)
		weight = driver.swim_turn_weight if medium == &"SurfaceSwim" else driver.ground_turn_weight
		check(is_zero_approx(weight), "%s turning fades out on release" % medium)

func fixture_wall(game, center: Vector3, size: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	wall.collision_layer = game.mother.obstacle_mask
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	wall.add_child(collider)
	wall.position = center
	game.add_child(wall)
	return wall


func place_mother(game, pose: Transform3D) -> void:
	game.mother.global_transform = pose
	game.mother._motor.body.global_transform = pose
	game.mother._motor.avoidance.sync_pose()


func verify_collision_display(game) -> void:
	var motor = game.mother._motor
	var torso: CollisionShape3D = motor.body.get_node("BodyCollision")
	var authored: Vector3 = game.mother.mesh.get_aabb().size
	var width: float = game.mother_p06_body_width_scale
	var bounds: Vector2 = game.mother_p06_body_z_bounds_m
	var expected := Vector3(authored.x * width, authored.y, bounds.y - bounds.x)
	check(torso.shape == game.mother._body_shape and torso.shape.size.is_equal_approx(expected)
		and motor.body.profile.body_size_m.is_equal_approx(expected), "Body, facade and route source use the fitted torso size")
	check(is_equal_approx(torso.position.z - expected.z / 2.0, bounds.x)
		and is_equal_approx(torso.position.z + expected.z / 2.0, bounds.y), "The physical front and rear match the authored torso bounds")
	var clear_point := Vector3(0, 12, 0)
	game.mother.routes.request_path(clear_point, clear_point + Vector3.FORWARD)
	check(game.mother.routes._shape_offset == torso.position and game.mother.routes._shape == torso.shape,
		"Waypoints use the same rotated offset and shape")
	check(motor._body_debug == null, "Collision display starts off")
	var key := InputEventKey.new()
	key.keycode = KEY_B
	key.pressed = true
	game._unhandled_key_input(key)
	var torso_debug: MeshInstance3D = motor._body_debug
	var head_debug: MeshInstance3D = motor._head_debug
	check(torso_debug.visible and torso_debug.get_parent() == torso and torso_debug.mesh.get_aabb().size.is_equal_approx(expected),
		"B shows the actual narrowed physical collision box")
	check(head_debug.visible and head_debug.global_position.is_equal_approx(motor.avoidance._head_pose(motor.body.global_transform).origin),
		"Orange preview marks the actual head probe location")
	game.reset_loop()
	check(torso_debug.visible and motor._body_debug == torso_debug, "R preserves the display without duplicating it")
	game.get_node("DebugOverlay/MotherCollisionToggle").pressed.emit()
	check(not torso_debug.visible and not head_debug.visible, "Debug panel button hides both boxes")


func verify_narrow_gap(game) -> void:
	var center := Vector3(0, 12, 0)
	var left := fixture_wall(game, center + Vector3.LEFT * 0.65, Vector3(0.2, 4, 6))
	var right := fixture_wall(game, center + Vector3.RIGHT * 0.65, Vector3(0.2, 4, 6))
	await physics_frame
	await physics_frame
	place_mother(game, Transform3D(Basis.IDENTITY, center))
	var old := BoxShape3D.new()
	old.size = game.mother.mesh.get_aabb().size
	old.size.x *= 0.75
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = old
	query.transform = game.mother.global_transform
	query.collision_mask = game.mother.obstacle_mask
	check(not game.get_world_3d().direct_space_state.intersect_shape(query).is_empty(),
		"The previous width overlaps this side clearance fixture")
	for step in 30:
		game.mother.advance({"side": 0, "forward": 1.0}, 1.0 / 60.0)
	check(game.mother.global_position.z < center.z - 1.0, "The narrower body moves through the same gap")
	left.queue_free()
	right.queue_free()
	await process_frame
	await physics_frame


func verify_shorter_rear(game) -> void:
	var center := Vector3(0, 12, 0)
	var wall := fixture_wall(game, center + Vector3.BACK * 0.6, Vector3(8, 4, 0.2))
	await physics_frame
	await physics_frame
	place_mother(game, Transform3D(Basis.IDENTITY, center))
	var planner = game.mother._motor.avoidance
	planner.clear()
	check(planner._is_clear(0.0, Vector3.BACK * 0.4), "The shortened rear has clearance in the original back box")
	for step in 8:
		game.mother.advance({"side": 0, "forward": -1.0}, 1.0 / 60.0)
	check(game.mother.global_position.distance_to(center) > 0.1, "A nearby wall behind the torso leaves room to move away")
	wall.queue_free()
	await process_frame
	await physics_frame


func verify_head_avoidance(game) -> void:
	var motor = game.mother._motor
	var planner = motor.avoidance
	var center := Vector3(0, 12, 0)
	var wall := fixture_wall(game, center, Vector3(2, 4, 0.2))
	await physics_frame
	await physics_frame
	var near: float = planner._head_reach + 0.1 + game.mother.collision_margin * 2.0
	place_mother(game, Transform3D(Basis.IDENTITY, center + Vector3.BACK * near))
	var forward := Vector3.FORWARD * 0.3
	check(planner._probe(motor.body.global_transform, forward).clear, "Reproduction: the torso alone allows a wall crossing")
	check(not planner._is_clear(0.0, forward), "The nose sweep detects the same wall before torso contact")
	place_mother(game, Transform3D(Basis.IDENTITY, center + Vector3.BACK * (near - 0.12)))
	var before: Vector3 = game.mother.global_position
	game.mother.advance({"side": 0, "forward": -1.0}, 0.1)
	check(game.mother.global_position.z > before.z, "A nose already against the wall can back away")
	place_mother(game, Transform3D(Basis.IDENTITY, center + Vector3.BACK * (near + 2.0)))
	planner.clear()
	var overlapped := false
	for step in 145:
		game.mother.advance({"side": 0, "forward": 1.0}, 1.0 / 60.0)
		var probe: Transform3D = planner._head_pose(motor.body.global_transform)
		for contact in planner._head_contacts(probe, Vector3.ZERO).values():
			overlapped = overlapped or contact.depth > game.mother.collision_margin
	check(not overlapped and absf(game.mother.global_position.x) > 1.0, "Auto-steering skirts the wall without nose penetration")
	wall.queue_free()
	await process_frame
	await physics_frame
	var side_wall := fixture_wall(game, center + Vector3.RIGHT * 1.91, Vector3(0.2, 4.0, 8.0))
	await physics_frame
	place_mother(game, Transform3D(Basis.IDENTITY, center))
	check(planner._probe(Transform3D(Basis(Vector3.UP, -0.55), center), Vector3.ZERO).clear
		and not planner._is_clear(-0.55, Vector3.ZERO), "Turn sweep accounts for the nose swinging sideways")
	side_wall.queue_free()
	await process_frame
	await physics_frame

func run() -> void:
	var game = preload("res://scenes/main.tscn").instantiate()
	game.use_mother_p07_water = false
	game.use_mother_p13_pose = false
	game.use_mother_p06 = true
	game.use_tegu_p10 = false
	game.use_jaguar_p09 = false
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var port = game._mother_bite
	check(port != null and port.resolver == game.combat, "Main keeps a single authoritative resolver")
	if port == null:
		quit(1)
		return
	var driver = port.actor.get_node("AnimationDriver")
	var profile: AnimalAttackProfile = port.attack_profile
	check(driver.available and driver.loader.has_clip(profile.action_id) and driver.loader.has_clip(profile.water_action_id), "P06 clips bind the production skeleton")
	check(game.splash.pose._modifier != null and not game.mother.get_node("VisualRoot").visible, "The same skeleton owns splash presentation")
	verify_collision_display(game)
	verify_adaptive_turn(port.actor, driver)
	await verify_narrow_gap(game)
	await verify_shorter_rear(game)
	await verify_head_avoidance(game)
	game.reset_loop()
	for step in 40:
		game._physics_process(1.0 / 60.0)
	var settings = preload("res://resources/animal/p07_water_settings.tres")
	var plane: MeshInstance3D = game.get_node("TerrainRoot/Water/FloodWater_NoCollision")
	var surface_y := plane.global_position.y
	check(is_equal_approx(game.splash.surface_height_m(), surface_y), "Main reads the authored visible water plane")
	var float_height: float = surface_y + port.actor.profile.body_size_m.y * (0.5 - settings.float_fraction)
	var actual_height: float = game.mother.global_position.y
	check(is_equal_approx(actual_height, float_height), "Main spawn settles to P07 height: %.4f vs %.4f" % [actual_height, float_height])
	check(driver.loader.model.scale.is_equal_approx(Vector3.ONE * game.mother_p06_visual_scale), "Water pose preserves the enlarged skeleton scale")
	var torso_size: Vector3 = port.actor.get_node("BodyCollision").shape.size
	var authored_size: Vector3 = game.mother.mesh.get_aabb().size
	check(is_equal_approx(torso_size.y, authored_size.y) and torso_size.z < authored_size.z,
		"Torso fitting shortens the body without changing the physical height")
	var support = port.actor.get_node("GroundingSolver")
	var snout_y: float = support.head_alignment.tip_world().y
	check(absf(snout_y - surface_y) < 0.04, "Scaled snout reaches the actual Main waterline: %.4f (pitch %.4f, blend %.4f)" %
		[snout_y, support.head_alignment.last_pitch_rad, support.water_weight])
	print("P14_MOTHER_WATERLINE scale=%.2f surface_y=%.4f body_y=%.4f target_y=%.4f snout_y=%.4f" %
		[game.mother_p06_visual_scale, surface_y, actual_height, float_height, snout_y])
	for direction in [-1, 1]:
		var max_error := 0.0
		for step in 30:
			game.mother.advance({"side": direction, "forward": 0.2}, 1.0 / 60.0)
			max_error = maxf(max_error, absf(support.head_alignment.tip_world().y - surface_y))
		check(max_error < 0.04 and signf(driver.swim_turn_weight) == -direction,
			"Swimming and turning preserve the visible waterline (error %.4f)" % max_error)
	game.reset_loop()
	for step in 40:
		game._physics_process(1.0 / 60.0)
	check(game.splash.request(), "Splash remains eligible at the authored spawn")
	game.splash.advance({}, game.splash.windup_seconds)
	check(game.splash.reason == "released" and is_equal_approx(game.splash._effects.global_position.y, surface_y),
		"Q spray originates at the visible water plane")
	game.splash.reset()
	game.director.start_level()
	game.director.finish_learning(true)
	game._physics_process(1.0 / 60.0)
	check(driver.simulated_water == &"SurfaceSwim", "Authored Main spawn uses the surface action")

	var results: Array[Dictionary] = []
	game.combat.attack_resolved.connect(func(result): results.append(result))
	var spawn: Vector3 = game.mother.global_position
	game.enemy.global_position = spawn - game.mother.global_basis.z * (game.combat.attack_radius - game.mother.collision_margin)
	game.enemy.behavior = game.enemy.Behavior.ATTACK_NEST
	game._try_attack("weak")
	var first_attack: int = game.combat.attack_id
	check(driver.clock.alias == profile.water_action_id and driver.clock.identity.attack_id == first_attack,
		"Resolver and the P06 surface action share the monotonic action ID")
	var peak := spawn.y
	var travel := 0.0
	var advanced_pose := false
	for step in ceili(profile.duration_seconds() * 60.0) + 2:
		game._physics_process(1.0 / 60.0)
		peak = maxf(peak, game.mother.global_position.y)
		travel = maxf(travel, game.mother.global_position.slide(Vector3.UP).distance_to(spawn.slide(Vector3.UP)))
		advanced_pose = advanced_pose or (driver.visual_action_time_s > 0.0 and driver.clock.alias == profile.water_action_id)
	check(advanced_pose, "Actual Main physics ticks sample the new animation")
	check(peak > spawn.y and travel > 0.1 and is_equal_approx(game.mother.global_position.y, spawn.y), "P06 surface trajectory advances and returns to the authored plane")
	check(results.size() == 1 and results[0].hits == 1 and results[0].grade == "normal", "One P06 result lands through the legacy weak receiver")
	check(game.weak_threat_cleared and game.weak_outcome.get("reason") == "killed", "Actual weak enemy death advances the director")

	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	# Isolate the authored land action on actual supporting collision. Main's
	# mapped shoreline and buoyancy are separate from this attack fixture.
	var land_spawn := spawn + Vector3.UP * 8.0
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = game.mother.obstacle_mask
	var collider := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3.ONE * 8.0
	collider.shape = floor_shape
	floor_body.add_child(collider)
	floor_body.position = land_spawn - Vector3.UP * (floor_shape.size.y + port.actor.profile.body_size_m.y) / 2.0
	game.add_child(floor_body)
	game.mother.global_position = land_spawn
	port.actor.global_transform = game.mother.global_transform
	port.actor.motor.sample_water = func(): return false
	await physics_frame
	await physics_frame
	game._physics_process(1.0 / 60.0)
	game._try_attack("strong")
	check(driver.clock.alias == profile.action_id and game.combat.attack_id > first_attack and game.combat._grade == "normal", "Land action uses the same normal grade after R")
	for step in ceili(profile.duration_seconds() * 60.0) + 2:
		game._physics_process(1.0 / 60.0)
	check(game.mother.global_position.slide(Vector3.UP).distance_to(land_spawn.slide(Vector3.UP)) > 0.9, "Land action executes the resource's forward trajectory")
	check(results.size() == 2 and results[1].hits == 0 and results[1].grade == "normal", "Unobstructed land miss resolves once at the end of the action")
	port.actor.motor.sample_water = func(): return true
	for step in 4:
		game._physics_process(1.0 / 60.0)
	check(game.mother.global_position.y >= land_spawn.y - game.mother.collision_margin, "An obstructed downward adjustment respects solid support")
	game._try_attack("strong")
	game.gateway.recalibrate_inputs()
	check(driver.clock.alias == &"" and game.combat.stage == game.combat.Stage.RECOVERY and results.size() == 2, "T cancels the action and contact without another result")

	# Isolate the real older Jaguar receiver from patrol movement during this
	# contact fixture. It must accept only the Main Resolver's commit.
	floor_body.queue_free()
	await process_frame
	await physics_frame
	game.reset_loop()
	port.actor.motor.sample_water = game.splash.water_allowed
	for step in 40:
		game._physics_process(1.0 / 60.0)
	game.director.start_level()
	game.director.finish_learning(true)
	game._physics_process(1.0 / 60.0)
	game.enemy.global_position = spawn + Vector3.RIGHT * game.return_distance
	game.jaguar.global_transform = Transform3D(Basis.IDENTITY,
		spawn + Vector3.FORWARD * (game.combat.attack_radius - game.mother.collision_margin))
	game.jaguar.perception.reset()
	game._try_attack()
	for step in ceili(profile.duration_seconds() * 60.0) + 2:
		game.mother.advance({"side": 0, "forward": 0.0}, 1.0 / 60.0)
		port.advance_main(1.0 / 60.0)
	check(game.jaguar.health.stealth_hit_count == 1 and results.size() == 3 and results[2].hits == 1,
		"StealthHealth accepts a single legal contact from Main's real Resolver: %s / hits=%d / mother=%s / Jaguar=%s" %
		[game.combat.last_result, game.jaguar.health.stealth_hit_count, game.mother.global_position, game.jaguar.global_position])
	check(not game.jaguar.receive_attack({"attack_id": game.combat.attack_id, "attacker_id": game.mother.get_instance_id()}),
		"Legacy Jaguar receiver rejects a replay outside contact commit")

	game.reset_loop()
	game.mother.global_position = Vector3(-25.65061, 0.35, -17.42114)
	port.actor.global_transform = game.mother.global_transform
	var neutral := {"side": 0, "forward": 0.0}
	for step in 40:
		game.mother.advance(neutral, 1.0 / 60.0)
	game.mother.begin_return(game.offspring, game.return_home_radius)
	for step in 1800:
		if game.mother.advance(neutral, 1.0 / 60.0):
			break
		if step % 120 == 0 and "--trace-main-return" in OS.get_cmdline_user_args():
			var planner = port.actor.motor.avoidance
			print("P14_RETURN_TRACE t=%.1f pos=%s yaw=%.3f mode=%s index=%d stall=%.2f goal=%.3f" %
				[step / 60.0, game.mother.global_position, game.mother.rotation.y, planner.state, planner._return_index, planner._path_stall, planner._avoid_goal])
	check(not game.mother.returning and game.mother.distance_to_offspring(game.offspring) <= game.return_home_radius,
		"P06 mother still reaches the real nest through B corridor: %s" % game.mother.return_path_reason)
	check(port.actor.motor.avoidance._head_guard_enabled(), "Manual steering restores the head guard after returning")
	game.queue_free()
	await process_frame
	print("P14_MOTHER_P06 checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
