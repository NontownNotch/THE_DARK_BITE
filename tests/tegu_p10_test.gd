extends SceneTree

const DT := 1.0 / 60.0
var checks := 0
var failures := 0
var lab

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	lab = load("res://scenes/tests/tegu_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	await physics_frame
	await physics_frame
	var body: AnimalActor = lab.actors[0]
	var ai = lab.ai
	var driver = body.get_node("AnimationDriver")
	var port = body.get_node("CombatAdapter")
	check(lab.actors.size() == 3, "three actors")
	for actor: AnimalActor in lab.actors:
		var animation = actor.get_node("AnimationDriver")
		check(animation.available and animation.loader.skeleton.get_bone_count() == 95, "intact rig + Tree")
		for alias in lab.clips:
			check(animation.loader.has_clip(alias), "authored alias " + alias)
		for alias in [&"idle", &"walk", &"run", &"swim", &"alert", &"struggle"]:
			var clip: Animation = animation.loader.player.get_animation(alias)
			var seamless := clip.loop_mode == Animation.LOOP_LINEAR
			for track in clip.get_track_count():
				var last := clip.track_get_key_count(track) - 1
				var first: Variant = clip.track_get_key_value(track, 0)
				var end: Variant = clip.track_get_key_value(track, last)
				seamless = seamless and first.is_equal_approx(end)
			check(seamless, "loop pose seam " + alias)
	check(lab.actors[1].get_node("AnimationDriver").tree.tree_root != driver.tree.tree_root, "independent graphs")
	check(lab.actors[1].rotation.y != lab.actors[2].rotation.y, "different headings")
	check(lab.actors[1].get_node("AnimationDriver").loader.model.scale != lab.actors[2].get_node("AnimationDriver").loader.model.scale, "different display scale")
	check(lab.actors[1].get_node("BodyCollision").shape.size == body.get_node("BodyCollision").shape.size, "display independent of collision")
	var start := body.global_position
	steps(240)
	print("MAP_PATROL ", start, " -> ", body.global_position, " ", ai.route_reason, " ", ai.behavior, " yaw ", body.rotation.y, " mode ", body.state.locomotion, " remaining ", ai._path, " wp ", ai._index)
	check(flat_distance(start, body.global_position) > ai.waypoint_tolerance and body.global_position.y > start.y - 3, "original map patrol moves on supported ground or water")
	ai.start_approach(true)
	steps(1)
	check(ai.approach_planner.candidates.size() == 3, "original main evaluates all three entrance options")
	# Controlled floor leaves perception and the legacy decision code in place.
	var floor_body := box(Vector3(100, 4.5, 100), Vector3(60, 1, 60))
	var spawn := Vector3(100, 5.0 + body.profile.body_size_m.y / 2, 100)
	body.spawn_pose = Transform3D(Basis.IDENTITY, spawn)
	ai._navigation_height = spawn.y
	lab.level.mother.global_position = Vector3(-80, 0.35, -80)
	var nest: Vector3 = spawn + Vector3.FORWARD * (ai.offspring_stop_radius * 0.8)
	ai.reset_actor()
	steps(3, nest)
	check(lab.test_lunge(), "short lunge accepted")
	await physics_frame
	steps(65, nest)
	print("HIT ", lab.bridge.last, " port ", port.snapshot, " at ", body.global_position, " target ", lab.target.global_position)
	check(lab.target.accepted_hits == 1 and lab.bridge.results == 1 and lab.bridge.major_feedback == 1, "one hit and one confirmed feedback")
	check(flat_distance(spawn, body.global_position) > 0.24, "Motor applies lunge")
	ai.reset_actor()
	lab.bridge.bind_identity(body.identity())
	steps(3, nest)
	var front := body.profile.body_size_m.z / 2 + body.profile.head_extent_m.z
	var wall := box(spawn + Vector3.FORWARD * (front + 0.12), Vector3(2, 2, 0.1))
	await physics_frame
	check(lab.test_lunge(), "blocked lunge attempt accepted")
	lab.target.global_position = wall.global_position + Vector3.FORWARD * front
	await physics_frame
	steps(65, nest)
	print("WALL ", body.global_position, " ", lab.target.accepted_hits)
	check(flat_distance(spawn, body.global_position) < 0.10 and lab.target.accepted_hits == 1, "compound head stops at wall and no hit through wall")
	wall.free()
	await physics_frame
	ai.reset_actor()
	ai.behavior = ai.Behavior.APPROACH
	steps(1, nest)
	check(ai.behavior == ai.Behavior.ATTACK_PREPARE and driver.clock.alias == &"alert", "original prepare requests alert pose")
	check(lab.actors[1].get_node("AnimationDriver").clock.alias == &"", "alert changes just one actor")
	steps(ceili(ai.attack_prepare_seconds / DT) + 2, nest)
	check(ai.offspring_attack_count == 1 and driver.clock.alias == &"lunge_short", "legacy nest attack starts the same lunge once")
	var before_generation := body.spawn_generation
	var old_stamp := body.identity()
	check(ai.receive_attack({"attacker_id": 901, "attack_id": 7}), "legacy hit accepted")
	steps(1, nest)
	check(driver.clock.alias == &"hurt_L" and port.identity.is_empty(), "hurt cancels contact window")
	steps(90, nest)
	check(ai.resolved and ai.removal_reason == "killed" and body.state.life == &"Dead" and driver._base_name == "Dead", "authority death and final pose")
	ai.reset_actor()
	check(body.spawn_generation == before_generation + 1 and not body.accepts_identity(old_stamp), "reset invalidates stale actions")
	check(not ai.receive_attack({"attacker_id": 901, "attack_id": 7}), "legacy dedupe preserved")
	check(body.state.life == &"Alive" and lab.actors[1].state.life == &"Alive", "reset restores life independently")
	ai.behavior = ai.Behavior.REPOSITION
	ai._blocked_attempts = ai.max_blocked_attempts
	steps(1, nest)
	check(ai.behavior == ai.Behavior.FLEE and ai.abandon_reason == "effective_blocks", "original pressure evidence starts abandonment only")
	ai._plan_failed = false
	var exit: Vector3 = spawn + Vector3.FORWARD * (ai.nest_danger_radius + 1)
	ai._path = PackedVector3Array([spawn, exit])
	var escape_nest := spawn + Vector3.BACK
	steps(60, escape_nest)
	check(not ai.exit_confirmed and not ai.resolved, "FLEE is not an exit")
	check(driver.clip == &"burst" and driver.clock.alias == &"", "actual escape uses the run animation")
	steps(600, escape_nest)
	print("EXIT ", body.global_position, " goal ", exit, " outside ", ai._outside, " at_exit ", ai._at_exit)
	check(ai.exit_confirmed and ai.resolution_reason == "repelled" and ai.removal_reason == "exited", "actual Motor arrival and outside dwell confirms exit")
	check(flat_distance(body.global_position, exit) <= ai.waypoint_tolerance, "confirmed exit reflects physical position")
	check_swim_presentation(lab.actors[1], start)
	floor_body.free()
	lab.free()
	print("TEGU_P10_TEST: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check_swim_presentation(body: AnimalActor, water_spawn: Vector3) -> void:
	body.spawn_pose = Transform3D(Basis.IDENTITY, water_spawn)
	body.reset_actor()
	var driver = body.get_node("AnimationDriver")
	var probe: AnimalWaterProbe = body.get_node("WaterProbe")
	var skeleton: Skeleton3D = driver.loader.skeleton
	var jaw_tip := skeleton.find_bone(body.profile.rig_map.bones[&"jaw_tip"])
	var model: Node3D = driver.loader.model
	var dry_y := model.position.y
	for i in 180:
		swim_step(body, 0.0, 0.0)
	check(body.state.locomotion == &"SurfaceSwim", "tegu reaches actual float state")
	var surface_y: float = probe.snapshot.get("surface_m", 0.0)
	var mouth_clearance := mouth_position(skeleton, jaw_tip).y - surface_y
	var lift: float = driver.animation_set.gait_metadata.surface_reveal_m
	check(is_equal_approx(model.position.y - dry_y, lift), "only presentation is raised by authored surface reveal")
	check(mouth_clearance > 0.05, "floating mouth clears the physical waterline")
	var min_clearance := mouth_clearance
	var max_step := 0.0
	var previous := body.to_local(mouth_position(skeleton, jaw_tip))
	var origin := previous
	var max_excursion := 0.0
	for controls in [Vector2(0, 0.65), Vector2(-1, 0.65), Vector2(1, 0.65), Vector2.ZERO]:
		for i in 60:
			swim_step(body, controls.x, controls.y)
			var tip := mouth_position(skeleton, jaw_tip)
			var local := body.to_local(tip)
			max_step = maxf(max_step, local.distance_to(previous))
			max_excursion = maxf(max_excursion, local.distance_to(origin))
			previous = local
			min_clearance = minf(min_clearance, tip.y - surface_y)
		if controls.x != 0:
			check(absf(driver.swim_turn_weight) > 0.9 and signf(driver.swim_turn_weight) == -signf(controls.x), "left and right use signed aquatic turn limits")
	check(max_excursion > 0.01 and max_step < lift / 2 and min_clearance > 0.05, "mouth stays above water with continuous swim and reversal poses")
	print("TEGU_SURFACE clearance_idle_m=", mouth_clearance, " min_m=", min_clearance, " max_local_step_m=", max_step, " excursion_m=", max_excursion)
	var volume: AnimalWaterVolume = instance_from_id(probe.samples[0].water.volume_id)
	volume.enabled = false
	swim_step(body, 0.0, 0.0)
	check(driver.surface_lift_m > 0 and driver.surface_lift_m < lift, "leaving water starts a gradual reveal fade")
	for i in ceili(probe.settings.blend_s / DT):
		swim_step(body, 0.0, 0.0)
	check(is_equal_approx(model.position.y, dry_y), "reveal fades back to dry alignment")
	volume.enabled = true
	body.reset_actor()
	check(is_equal_approx(model.position.y, dry_y) and is_zero_approx(driver.swim_turn_weight), "reset clears reveal and turn blend")

func mouth_position(skeleton: Skeleton3D, jaw_tip: int) -> Vector3:
	skeleton.force_update_all_bone_transforms()
	return skeleton.to_global(skeleton.get_bone_global_pose(jaw_tip).origin)

func swim_step(body: AnimalActor, turn: float, forward: float) -> void:
	var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
	intent.legacy = true
	intent.forward = forward
	intent.turn = turn
	body.adapter.submit(intent)
	lab.tick += 1
	body.advance(DT, lab.tick)

func flat_distance(a: Vector3, b: Vector3) -> float:
	return (a - b).slide(Vector3.UP).length()

func steps(count: int, nest := Vector3.INF) -> void:
	for i in count:
		lab.tick += 1
		lab.ai.drive(lab.level.offspring if nest == Vector3.INF else nest, DT, lab.tick)

func box(position: Vector3, size: Vector3) -> StaticBody3D:
	var fixture := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	fixture.add_child(shape)
	fixture.position = position
	lab.add_child(fixture)
	return fixture

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TEGU_P10_TEST: " + message)
