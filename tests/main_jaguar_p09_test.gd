extends SceneTree

const DT := 1.0 / 60.0
var checks := 0
var failures := 0
var game
var jaguar

class PoseObserver extends SkeletonModifier3D:
	var capture: Callable

	func _process_modification_with_delta(_delta: float) -> void:
		capture.call()

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func place_mother(point: Vector3) -> void:
	game.mother.global_position = point
	game.mother._motor.body.global_transform = game.mother.global_transform

func place_jaguar(point: Vector3) -> void:
	var motor = jaguar.main_motor
	motor.body.global_position = point
	motor.clear_request()
	motor.sync_proxy()

func steps(count: int) -> void:
	for step in count:
		game._physics_process(DT)

func verify_opening_slope(part) -> void:
	var pose = part.terrain_pose
	var skeleton: Skeleton3D = part.skeleton
	var swinging := {}
	var tested := {}
	var contacts := {}
	var peak_tilt := 0.0
	var swing_error := [0.0]
	var observer := PoseObserver.new()
	observer.capture = func():
		swinging.clear()
		for leg in pose.legs:
			if leg.planted and 0.0 < leg.support_weight and leg.support_weight < 1.0:
				contacts[leg.name] = true
			if not leg.planted and not leg.has_target and pose.weight > 0.0:
				swinging[leg.name] = [skeleton.get_bone_pose_rotation(leg.upper), skeleton.get_bone_pose_rotation(leg.lower)]
	skeleton.add_child(observer)
	skeleton.move_child(observer, pose.get_index())
	var record := func():
		for leg in pose.legs:
			if not swinging.has(leg.name):
				continue
			tested[leg.name] = true
			swing_error[0] = maxf(swing_error[0], skeleton.get_bone_pose_rotation(leg.upper).angle_to(swinging[leg.name][0]))
			swing_error[0] = maxf(swing_error[0], skeleton.get_bone_pose_rotation(leg.lower).angle_to(swinging[leg.name][1]))
	pose.modification_processed.connect(record)
	for frame in 220:
		await physics_frame
		game._physics_process(DT)
		peak_tilt = maxf(peak_tilt, pose.body_angles.length())
	pose.modification_processed.disconnect(record)
	observer.queue_free()
	check(peak_tilt > 0.03 and peak_tilt <= pose.settings.max_body_tilt_rad + 0.0001, "P13 corrects and caps chest/pelvis tilt on Main F slope")
	check(contacts.size() == 4, "Main F slope eases support corrections for all four feet")
	check(tested.size() == 4 and swing_error[0] < 0.002, "Main P13 preserves all four authored swing legs")
	print("P14_JAGUAR_SLOPE tilt=", peak_tilt, " support=", contacts.size(), " swing=", tested.size(), " swing_error=", swing_error[0])

func run() -> void:
	game = preload("res://scenes/main.tscn").instantiate()
	game.use_jaguar_p09 = true
	game.use_tegu_p10 = true
	game.use_mother_p13_pose = true
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	jaguar = game.jaguar
	var motor = jaguar.main_motor
	check(motor != null, "P09 Jaguar initializes in Main")
	if motor == null:
		quit(1)
		return
	var body: AnimalActor = motor.body
	var driver = body.get_node("AnimationDriver")
	check(driver.available and body.is_visible_in_tree() and jaguar.mesh == null, "Native skeleton is visible")
	check(jaguar.routine.motion == motor and motor.permission.is_valid(), "Original routine and territory permission drive the port")
	check(get_nodes_in_group(&"animal_water_volumes").size() == 1, "All three actors use the same authored water volume")
	var blocked := body.global_transform
	blocked.origin = game.offspring
	check(not motor.allows_pose(body.global_transform, blocked), "Motor cannot cross the original nest exclusion")
	var start := body.global_position
	var enter := InputEventKey.new()
	enter.keycode = KEY_ENTER
	enter.pressed = true
	root.push_input(enter)
	check(game.director.phase == game.director.Phase.LEARN, "Actual Enter starts teaching with all ports installed")
	root.push_input(enter)
	await verify_opening_slope(game._bite_reactions._jaguar_part)
	game.reset_loop()
	root.push_input(enter)
	root.push_input(enter)
	var tick: int = motor._tick
	var scent_reached := false
	var departed := false
	var advanced := 0
	for step in 2400:
		game._physics_process(DT)
		advanced += 1
		var distance := (body.global_position - Vector3(motor._opening_goal)).slide(Vector3.UP).length()
		scent_reached = scent_reached or (jaguar.routine.state == "SCENT_CHECK" and distance <= motor.waypoint_tolerance)
		if scent_reached and distance > body.profile.body_length_m:
			departed = true
			break
	check(motor._tick == tick + advanced and body.last_tick == motor._tick, "Main advances Jaguar exactly once per tick")
	check(scent_reached and departed, "Jaguar reaches F scent and continues autonomous patrol")
	print("P14_JAGUAR_OPEN ", start, " -> ", body.global_position, " ", jaguar.routine.state, " ", motor.reason)

	var channel: Vector3 = jaguar.territory.ground(jaguar.territory.get_zone("F").search_anchors[0])
	var surface: float = game.splash.surface_height_m()
	var drop := Vector3(channel.x, surface + body.profile.body_size_m.y, channel.z)
	body.global_rotation.y = PI / 2.0
	place_jaguar(drop)
	place_mother(Vector3(80, 0.35, 50))
	jaguar.routine._start_action("OBSERVE")
	steps(120)
	check(body.state.locomotion == &"SurfaceSwim", "Main Jaguar settles into actual water")
	var chase_start := body.global_position
	place_mother(jaguar.global_position + Vector3.LEFT * (jaguar.attack.attack_radius + jaguar.encounter.chase_distance) / 2.0)
	var chased := false
	for step in 240:
		game._physics_process(DT)
		chased = chased or jaguar.encounter.state == "CHASE"
		if chased and chase_start.x - body.global_position.x > body.profile.body_radius_m:
			break
	check(chased and chase_start.x - body.global_position.x > body.profile.body_radius_m and driver.swim_phase > 0.0,
		"Visible mother causes real water pursuit and advances the swim animation")
	print("P14_JAGUAR_CHASE ", chase_start, " -> ", body.global_position, " ", jaguar.encounter.state, " ", jaguar.encounter.reason, " ", motor.reason)
	check(motor.display.mother_length_m > 0.0 and is_equal_approx(driver.loader.model.scale.z, motor.display.scale),
		"Main uses the P09 encounter display proportions and waterline")
	var pairs = game._bite_reactions
	check(pairs._jaguar_part.terrain_pose != null and pairs._tegu_part.terrain_pose != null,
		"P13 real-map support is bound to both enemy skeletons")
	var reactions: Array[Dictionary] = []
	var releases: Array[Dictionary] = []
	pairs.reaction_started.connect(func(event): reactions.append(event))
	pairs.reaction_released.connect(func(event): releases.append(event))
	place_mother(jaguar.global_position + Vector3.LEFT * jaguar.attack.attack_radius * 0.75)
	for step in 240:
		game._physics_process(DT)
		if not releases.is_empty() and not reactions.is_empty():
			break
	check(jaguar.receiver.accepted_hits == 1 and reactions.size() == 1 and releases.size() == 1,
		"Main P12 confirms a single aquatic bite and P11 begins then releases its paired reaction")
	print("P14_JAGUAR_REACTION accepted=", jaguar.receiver.accepted_hits, " begins=", reactions.size(),
		" releases=", releases.size(), " reason=", pairs.last_reason)

	var stamp := body.identity()
	game.reset_loop()
	game.reset_loop()
	check(motor.body == body and body.spawn_generation == int(stamp.spawn_generation) + 2
		and not body.accepts_identity(stamp), "R retains one body and invalidates old identities")
	root.push_input(enter)
	root.push_input(enter)
	steps(90)
	var enemy = game.enemy
	enemy.body.global_position = game.mother.global_position - game.mother.global_basis.z * game.combat.attack_radius
	enemy.behavior = enemy.Behavior.ATTACK_NEST
	game._try_attack()
	steps(240)
	check(game.weak_threat_cleared and game.weak_outcome.get("reason") == "killed"
		and game.director.phase == game.director.Phase.SEARCH_ENCOUNTER, "Real P06 versus P10 weak defeat progresses to Jaguar")
	check(is_instance_valid(pairs._tegu_corpse) and pairs._tegu_death.engaged and game.enemy == null,
		"P13 keeps the Tegu death display after Director removes the weak AI")
	place_jaguar(jaguar.motion.home)
	place_mother(jaguar.motion.ground(Vector3(-8, 0, -32)))
	jaguar.perception.observe(jaguar, game.mother, DT, {})
	jaguar.bypass.advance()
	place_mother(jaguar.motion.ground(Vector3(-27, 0, 0)))
	jaguar.perception.reset()
	jaguar.bypass.advance()
	check(jaguar.bypass.completed and jaguar.active_in_level
		and game.director.strong_outcome == "strong_encounter_bypassed", "Authored safe-zone route records living bypass")
	place_mother(Vector3(-25.65061, 0.35, -17.42114))
	jaguar.encounter.state = "SEARCH"
	game.jaguar_integration.advance(DT, {}, game.mother.position)
	var key := InputEventKey.new()
	key.keycode = KEY_T
	key.pressed = true
	var phase: int = game.director.phase
	game.gateway._unhandled_key_input(key)
	check(game.director.phase == phase and game.director.strong_outcome == "strong_encounter_bypassed", "T preserves progression")
	game.gateway._await_neutral = false
	for step in 1800:
		game._physics_process(DT)
		if game.director.phase == game.director.Phase.COMPLETE:
			break
	check(game.director.phase == game.director.Phase.COMPLETE and game.completed_cycles == 1
		and game.mother.distance_to_offspring(game.offspring) <= game.return_home_radius, "B route physically reaches the juveniles once")
	game.reset_loop()
	# Isolate the confirmed contact from F's trees and sloping bank.
	check(pairs._tegu_corpse == null, "R removes the old Tegu death display")
	place_jaguar(body.global_position + Vector3.UP * jaguar.perception.sight_distance)
	var contact_spot := body.global_position
	body.rotation = Vector3.ZERO
	motor.sync_proxy()
	place_mother(jaguar.global_position - jaguar.global_basis.z * (jaguar.attack.attack_radius / 2.0))
	jaguar.receiver.global_transform = game.mother.global_transform
	var attack = jaguar.attack
	var mother_driver = game._mother_bite._driver
	check(attack.request_attack() and mother_driver.light_hurt_time_s < 0.0, "Windup alone cannot trigger the mother's reaction")
	attack.advance(attack.windup_seconds, jaguar, [jaguar.receiver])
	print("P14_JAGUAR_CONTACT ", attack.last_result, " accepted=", jaguar.receiver.accepted_hits)
	check(jaguar.receiver.accepted_hits == 1 and mother_driver.light_hurt_time_s == 0.0, "Only accepted Jaguar damage starts the visible mother reaction")
	motor.finish_step(jaguar, DT)
	check(driver.encounter_bite_time_s >= float(driver.animation_set.gait_metadata.clips.bite.markers_s.close)
		and body.global_position.distance_to(contact_spot) < 0.1, "Encounter impact samples native jaw closure")
	var mask := body.collision_mask
	jaguar.active_in_level = false
	body.state.life = &"Dead"
	for step in 120:
		jaguar.advance(DT)
		pairs.sample_main(DT, false)
	check(pairs._jaguar_death.engaged and body.collision_mask == 0,
		"P13 physical bones take over from the native death clip")
	game.reset_loop()
	check(not pairs._jaguar_death.engaged and body.collision_mask == mask and body.state.life == &"Alive",
		"R returns collision ownership and clears P13 death simulation")
	root.push_input(enter)
	root.push_input(enter)
	place_mother(Vector3(channel.x, surface, channel.z))
	steps(1)
	var attack_id: int = game.combat.attack_id
	game._try_attack()
	check(game._mother_bite._water_request and game.combat.attack_id == attack_id,
		"P12 holds one first press while the mother settles into water")
	var saw_queued_bite := false
	for step in 180:
		game._physics_process(DT)
		saw_queued_bite = saw_queued_bite or mother_driver.clock.alias == game._mother_bite.attack_profile.water_action_id
	check(saw_queued_bite and game.combat.attack_id == attack_id + 1 and not game._mother_bite._water_request,
		"The queued press commits one water action after floating")
	game.queue_free()
	await process_frame
	print("P14_MAIN_JAGUAR checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
