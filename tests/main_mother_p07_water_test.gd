extends SceneTree

const STEP := 1.0 / 60.0
const NEUTRAL := {"side": 0, "forward": 0.0}
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func place(game, point: Vector3) -> void:
	game.mother.global_position = point
	game.mother._motor.body.global_transform = game.mother.global_transform

func support_box(game, center: Vector3, size: Vector3, pitch := 0.0) -> StaticBody3D:
	var fixture := StaticBody3D.new()
	fixture.collision_layer = game.mother.obstacle_mask
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	fixture.add_child(collider)
	fixture.position = center
	fixture.rotation.x = pitch
	game.add_child(fixture)
	return fixture

func verify_shore(game, surface: float) -> void:
	var motor = game.mother._motor
	var actor: AnimalActor = motor.body
	var driver = actor.get_node("AnimationDriver")
	var gateway = game.get_node("InputGateway")
	var volume: AnimalWaterVolume = game.get_node("TerrainRoot/Water/FloodWater_NoCollision/MotherWaterVolume")
	var start := Vector3(0, 0.35, 2.3)
	var pitch := 0.18
	var along_ramp := Vector3(0, sin(pitch), -cos(pitch))
	var ramp_center := Vector3(start.x, surface - 0.2, start.z - 4.0) + along_ramp * 2.0
	var ramp := support_box(game, ramp_center, Vector3(6, 0.2, 8), pitch)
	await physics_frame
	await physics_frame
	for direction: float in [1.0, -1.0]:
		var yaw := 0.0 if direction > 0.0 else PI
		motor.reset_main_at(Transform3D(Basis(Vector3.UP, yaw), start))
		for step in 240:
			game.mother.advance(NEUTRAL, STEP)
		var safe := true
		var avoided := false
		var action := "intent_forward" if direction > 0.0 else "intent_back"
		Input.action_press(action)
		for step in 300:
			game.mother.advance(gateway.read_intent(false), STEP)
			safe = safe and volume.column_surface_at(actor.global_position).get("medium") == &"water" \
				and actor.state.locomotion == &"SurfaceSwim" and driver._base_name == "SurfaceSwim"
			avoided = avoided or motor.avoidance.motion_state == game.mother.Motion.AVOID
		Input.action_release(action)
		check(safe and avoided and absf(actor.global_position.x - start.x) > 0.5,
			"shore is bypassed while holding %s without steering or leaving swim" % action)
		print("SHORE direction=%s safe=%s avoided=%s final=%s yaw=%s medium=%s" %
			[direction, safe, avoided, actor.global_position, actor.global_rotation.y, actor.state.locomotion])
	ramp.queue_free()
	await process_frame
	await physics_frame

func run() -> void:
	var game = preload("res://scenes/main.tscn").instantiate()
	game.use_mother_p07_water = true
	game.use_mother_p13_pose = true
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var motor = game.mother._motor
	var actor: AnimalActor = motor.body
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	var driver = actor.get_node("AnimationDriver")
	var terrain = driver.loader.skeleton.get_node("TerrainPose")
	check(terrain.legs.size() == 4 and terrain.settings == game.mother_p13_pose_settings
		and actor.get_node("GroundingSolver").external_foot_ik, "P13 is attached to the four real limbs and takes over support")
	var plane: MeshInstance3D = game.get_node("TerrainRoot/Water/FloodWater_NoCollision")
	var volume: AnimalWaterVolume = plane.get_node("MotherWaterVolume")
	check(volume.global_transform.is_equal_approx(plane.global_transform) and volume.size_m == plane.mesh.size, "Real WaterVolume follows the authored visible plane")
	check(driver.physical_water == probe and probe.sample_center_m == actor.get_node("BodyCollision").position, "Animation and probe use the actual offset body")
	var events: Array[Dictionary] = []
	probe.water_edge.connect(func(event): events.append(event))
	for step in 240:
		game._physics_process(STEP)
	var surface := plane.global_position.y
	var equilibrium := surface + actor.profile.body_size_m.y * (0.5 - probe.settings.float_fraction)
	check(actor.state.locomotion == &"SurfaceSwim" and probe.water_weight == 1.0 and driver._base_name == "SurfaceSwim", "Opening drops into P07 float and the grounded state yields")
	check(absf(actor.global_position.y - equilibrium) < 0.005, "Real water settles at the P07 equilibrium: %.4f vs %.4f" % [actor.global_position.y, equilibrium])
	check(absf(probe.snapshot.fraction - probe.settings.float_fraction) < 0.01, "Actual immersion agrees with the configured fraction")
	check(events.size() == 1 and events[0].kind == &"water_enter", "One water-enter event per initial immersion")
	check(is_zero_approx(terrain.weight) and terrain.tail_queries > 0, "Deep water releases P13 foot support while tail probes continue")
	check(game.splash.request(), "Splash is still available from the Main water")
	game._mother_bite.sample_terrain(STEP)
	check(is_zero_approx(terrain.tail_angle) and is_zero_approx(terrain.weight), "Terrain pose yields to the existing water splash")
	var first_edge: int = probe.edge_id
	var first_generation: int = actor.spawn_generation

	game.reset_loop()
	for step in 240:
		game._physics_process(STEP)
	check(events.size() == 2 and probe.edge_id > first_edge and actor.spawn_generation > first_generation, "R clears water state while retaining monotonic event IDs")
	game.director.start_level()
	game.director.finish_learning(true)
	game.enemy.global_position += Vector3.RIGHT * game.return_distance
	game._try_attack()
	check(driver.clock.alias == actor.profile.attack_profile.water_action_id, "P06 selects the real water medium")
	var peak := actor.global_position.y
	var started_at := actor.global_position
	for step in 120:
		game._physics_process(STEP)
		peak = maxf(peak, actor.global_position.y)
	check(peak > started_at.y + 0.1 and actor.global_position.distance_to(started_at) > 0.1, "Water leap executes real trajectory")
	check(actor.state.locomotion == &"SurfaceSwim" and absf(actor.global_position.y - equilibrium) < 0.01, "Motor returns from the water action to the physical float")
	var phase: int = game.director.phase
	game.gateway.recalibrate_inputs()
	check(game.director.phase == phase and is_zero_approx(motor._water_vertical_speed_mps), "T clears motion without changing level progress")

	game.reset_loop()
	place(game, Vector3(-25.65061, 0.35, -17.42114))
	for step in 240:
		game.mother.advance(NEUTRAL, STEP)
	game.mother.begin_return(game.offspring, game.return_home_radius)
	for step in 1800:
		if game.mother.advance(NEUTRAL, STEP):
			break
	check(not game.mother.returning and game.mother.distance_to_offspring(game.offspring) <= game.return_home_radius,
		"Physical water preserves actual B corridor return: %s" % game.mother.return_path_reason)

	# Local submerged shelf demonstrates support overriding the float target.
	game.reset_loop()
	var shelf := StaticBody3D.new()
	shelf.collision_layer = game.mother.obstacle_mask
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(8, 0.4, 8)
	collider.shape = shape
	shelf.position = Vector3(actor.position.x, surface - 0.12 - shape.size.y / 2.0, actor.position.z)
	shelf.add_child(collider)
	game.add_child(shelf)
	await physics_frame
	await physics_frame
	for step in 240:
		game._physics_process(STEP)
	check(not probe.snapshot.supported and actor.state.locomotion == &"SurfaceSwim" and not motor.grounded(actor),
		"Submerged support keeps the mother in SurfaceSwim")
	check(actor.global_position.y > equilibrium + 0.1 and is_zero_approx(probe.ik_weight),
		"A shallow bed blocks further descent while retaining flotation weight")
	var planted := false
	for leg in terrain.legs:
		planted = planted or (leg.has_target and leg.planted)
	check(is_zero_approx(terrain.weight) and not planted, "Main does not plant feet on the submerged shelf")
	game.reset_loop()
	check(is_zero_approx(terrain.weight) and is_zero_approx(terrain.tail_angle), "R clears the terrain pose anchors")
	shelf.queue_free()
	await process_frame
	await physics_frame
	await verify_shore(game, surface)
	game.queue_free()
	await process_frame
	print("P14_MAIN_P07 checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
