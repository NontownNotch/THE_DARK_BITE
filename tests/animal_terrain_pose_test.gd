extends SceneTree

const Scene = preload("res://scenes/tests/animal_terrain_pose_lab.tscn")
var lab
var failures := 0
var checks := 0

class PoseObserver extends SkeletonModifier3D:
	var capture: Callable

	func _process_modification_with_delta(_delta: float) -> void:
		capture.call()

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	checks += 1
	print("%s %s" % ["PASS" if ok else "FAIL", message])
	if not ok:
		failures += 1

func _frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame

func _run() -> void:
	lab = Scene.instantiate()
	root.add_child(lab)
	for index in [0, 2, 4]:
		await _species(index)
	await _caiman_gait(KEY_W, &"low_walk")
	await _caiman_gait(KEY_S, &"reverse")
	await _native_swing(2)
	await _native_swing(4)
	await _water_death()
	await _contact()
	await _splash_animation()
	print("P13 %s/%s passed" % [checks - failures, checks])
	lab.queue_free()
	await process_frame
	quit(int(failures > 0))

func _species(index: int) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = [KEY_7, KEY_8, KEY_9][index / 2]
	event.pressed = true
	root.push_input(event)
	_check(lab.terrain_actor == index and lab.selected == index, "slope shortcut %s" % event.physical_keycode)
	await _frames(45)
	var actor: AnimalActor = lab.actors[index]
	var part = lab.pairs.participants[str(actor.actor_id)]
	var pose = part.terrain_pose
	var tag := str(actor.profile.species_id)
	_check(pose.legs.size() == 4 and pose.tail.size() >= 2, tag + " semantic chains")
	_check(actor.motor.grounded(actor) and pose.weight > 0.95, tag + " settled at slope")
	var planted: Array = pose.legs.filter(func(leg): return leg.planted)
	_check(planted.size() >= 2 and pose.body_angles.length() > 0.03 and
		pose.body_angles.length() <= lab.pose_settings.max_body_tilt_rad + 0.00001,
		tag + " slope support and limited body tilt (%s pads, %s)" % [planted.size(), pose.body_angles])
	var anchors := planted.map(func(leg): return leg.anchor)
	await _frames(4)
	var still := true
	for i in planted.size():
		still = still and planted[i].planted and planted[i].anchor.distance_to(anchors[i]) < 0.0001
	_check(still and not planted.is_empty(), tag + " world pad anchors stay fixed")
	var samples: Array = []
	var callback := func(): samples.append(part.skeleton.get_bone_global_pose(pose.pelvis).basis)
	pose.modification_processed.connect(callback)
	await _frames(4)
	pose.modification_processed.disconnect(callback)
	var base: Basis = part.skeleton.get_bone_global_pose(pose.pelvis).basis
	_check(not samples.is_empty() and not base.is_equal_approx(samples[-1]), tag + " actual render modifier evaluated")
	_extreme(part, tag)
	var query_count: int = pose.tail_queries
	pose.tail_elapsed = 0.0
	pose.sample(actor, 1.0 / 60.0, false, false)
	_check(pose.tail_queries == query_count, tag + " distant tail probe throttled")
	pose.sample(actor, 1.0 / 60.0, false, true)
	_check(pose.tail_queries == query_count + 1, tag + " near tail probe updated")
	var previous: float = pose.weight
	actor.state.locomotion = &"SurfaceSwim"
	pose.sample(actor, 1.0 / 60.0, false, true)
	_check(pose.weight < previous and pose.weight > 0.0 and pose.legs.all(func(leg): return not leg.planted),
		tag + " loss of land releases anchors and fades")
	actor.state.life = &"Dead"
	var death = part.get_node("DeathPose")
	var sk: Skeleton3D = part.skeleton
	var rig := actor.profile.rig_map
	var measured := {}
	var scale_error := [0.0, 0]
	var sample_scale := func():
		for name in [&"pelvis", &"chest", &"head", &"hand.L", &"foot.L"]:
			var id := sk.find_bone(rig.bones[name])
			var current := (sk.global_transform * sk.get_bone_global_pose(id)).basis.get_scale()
			if death.engaged and measured.has(name):
				var relative: Vector3 = current / measured[name]
				scale_error[0] = maxf(scale_error[0], (relative - Vector3.ONE).abs().length())
				scale_error[1] += 1
			else:
				measured[name] = current
	sk.skeleton_updated.connect(sample_scale)
	var death_duration: float = part.driver.animation_set.gait_metadata.clips.death.duration_s
	await _frames(ceili(death_duration * Engine.physics_ticks_per_second) + 12)
	_check(pose.weight == 0.0 and pose.body_angles.is_zero_approx() and is_zero_approx(pose.tail_angle),
		tag + " death clears layers")
	var death_time: float = part.driver._death_time_s
	_check(death_time >= part.driver.animation_set.gait_metadata.clips.death.duration_s and actor.state.life == &"Dead",
		tag + " stays in death")
	_check(death.engaged and actor.collision_mask == 0 and part.peer_core.collision_layer == 0 and
		death.bones.all(func(bone): return bone.collision_layer == lab.config.actor_layer and bone.collision_mask == lab.config.world_layer),
		tag + " death physics has exclusive collision ownership")
	var start: Vector3 = actor.global_position
	var stable: bool = death.engaged
	for i in 35:
		await _frames(1)
		for bone in death.bones:
			stable = stable and bone.global_position.is_finite() and bone.global_position.distance_to(start) < actor.profile.body_length_m + actor.profile.tail_length_m \
				and bone.linear_velocity.length() <= lab.pose_settings.death_speed_mps + 0.01 \
				and bone.angular_velocity.length() <= lab.pose_settings.death_spin_radps + 0.01
	_check(stable, tag + " constrained death stays bounded")
	sk.skeleton_updated.disconnect(sample_scale)
	_check(scale_error[1] > 0 and scale_error[0] < 0.002,
		"%s rendered scale retained after physical takeover (relative error %.6f)" % [tag, scale_error[0]])
	lab.setup_terrain(index)
	await _frames(2)
	_check(actor.state.life == &"Alive" and part.driver._death_time_s == 0.0 and not death.engaged
		and actor.collision_mask == (lab.config.actor_layer | lab.config.world_layer) and part.peer_core.collision_layer == lab.config.actor_layer
		and death.bones.all(func(bone): return not bone.is_simulating_physics() and bone.collision_layer == 0),
		tag + " reset clears death and restores body collision")

func _extreme(part: Node, tag: String) -> void:
	var sk: Skeleton3D = part.skeleton
	var pose = part.terrain_pose
	var leg = pose.legs[0]
	var original_target: Vector3 = leg.target
	var before: Array[Transform3D] = []
	for id in [leg.upper, leg.lower, leg.paw]:
		before.append(sk.get_bone_pose(id))
	var shoulder := sk.get_bone_global_pose(leg.upper).origin
	var knee := sk.get_bone_global_pose(leg.lower).origin
	var paw := sk.get_bone_global_pose(leg.paw).origin
	var length := shoulder.distance_to(knee) + knee.distance_to(paw)
	var base_axis := (paw - shoulder).normalized()
	var bend := (knee - shoulder).slide(base_axis).normalized()
	var maximum := maxf(shoulder.distance_to(paw), length * part.driver.settings.gait_reach_ratio)
	leg.target = sk.to_global(shoulder + base_axis * length * 4.0)
	leg.solve(1.0, part.driver.settings.gait_reach_ratio)
	knee = sk.get_bone_global_pose(leg.lower).origin
	paw = sk.get_bone_global_pose(leg.paw).origin
	var axis := (paw - shoulder).normalized()
	var expected := Quaternion(base_axis, axis) * bend
	_check(paw.is_finite() and shoulder.distance_to(paw) <= maximum + length * 0.001 and
		(knee - shoulder).slide(axis).dot(expected) > 0.0, tag + " pit reach and stable pole")
	for i in before.size():
		var id: int = [leg.upper, leg.lower, leg.paw][i]
		sk.set_bone_pose_position(id, before[i].origin)
		sk.set_bone_pose_rotation(id, before[i].basis.get_rotation_quaternion())
		sk.set_bone_pose_scale(id, before[i].basis.get_scale())
	leg.target = original_target

func _caiman_gait(key: Key, alias: StringName) -> void:
	lab.setup_terrain(0)
	await _frames(35)
	var actor: AnimalActor = lab.actors[0]
	var driver = actor.get_node("AnimationDriver")
	var support = actor.get_node("GroundingSolver")
	var origin := actor.global_position
	_press(key, true)
	await _frames(8)
	var min_speed := INF
	var max_speed := 0.0
	var rate_ok := true
	var grounded := true
	var phase: float = support.phase_total
	for frame in 30:
		await _frames(1)
		var measured := actor.motor.actual_velocity_mps.slide(Vector3.UP).length()
		min_speed = minf(min_speed, measured)
		max_speed = maxf(max_speed, measured)
		grounded = grounded and driver.clip == alias and actor.state.locomotion == &"Ground"
		var cadence: float = maxf(driver.settings.walk_cadence_hz, measured / support.max_stride_m)
		rate_ok = rate_ok and absf(support.cadence_hz - cadence) < 0.01
	_press(key, false)
	var speed: float = driver.settings.walk_speed_mps
	_check(grounded and support.phase_total > phase and actor.global_position.distance_to(origin) > 0.3,
		"caiman %s animates while grounded on the ramp" % alias)
	_check(min_speed >= speed * 0.95 and max_speed <= speed * 1.03 and rate_ok,
		"caiman %s uses P06 walk pace (%.3f–%.3f m/s)" % [alias, min_speed, max_speed])

func _native_swing(index: int) -> void:
	lab.setup_terrain(index)
	await _frames(35)
	var actor: AnimalActor = lab.actors[index]
	var part = lab.pairs.participants[str(actor.actor_id)]
	var pose = part.terrain_pose
	var sk: Skeleton3D = part.skeleton
	var swinging := {}
	var tested := {}
	var partial_contacts := {}
	var max_angle := [0.0]
	var observer := PoseObserver.new()
	observer.capture = func():
		swinging.clear()
		for leg in pose.legs:
			if leg.planted and leg.support_weight > 0.0 and leg.support_weight < 1.0:
				partial_contacts[leg.name] = true
			if leg.planted or leg.has_target or pose.weight <= 0.0:
				continue
			swinging[leg.name] = [sk.get_bone_pose_rotation(leg.upper), sk.get_bone_pose_rotation(leg.lower)]
	sk.add_child(observer)
	sk.move_child(observer, pose.get_index())
	var record := func():
		for leg in pose.legs:
			if not swinging.has(leg.name):
				continue
			var rotations: Array = swinging[leg.name]
			tested[leg.name] = true
			max_angle[0] = maxf(max_angle[0], sk.get_bone_pose_rotation(leg.upper).angle_to(rotations[0]))
			max_angle[0] = maxf(max_angle[0], sk.get_bone_pose_rotation(leg.lower).angle_to(rotations[1]))
	pose.modification_processed.connect(record)
	_press(KEY_W, true)
	await _frames(45)
	_press(KEY_W, false)
	pose.modification_processed.disconnect(record)
	observer.queue_free()
	_check(tested.size() == 4 and max_angle[0] < 0.002,
		"%s retains all four authored swing chains (max %.5f rad)" % [actor.profile.species_id, max_angle[0]])
	_check(partial_contacts.size() == 4, "%s eases terrain correction for all four support chains" % actor.profile.species_id)

func _press(key: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = down
	root.push_input(event)

func _water_death() -> void:
	lab.setup_terrain(0)
	_press(KEY_N, true)
	for index in [0, 2, 4]:
		var key: Key = [KEY_7, KEY_8, KEY_9][index / 2]
		_press(key, true)
		var actor: AnimalActor = lab.actors[index]
		var part = lab.pairs.participants[str(actor.actor_id)]
		var death = part.get_node("DeathPose")
		var tag := str(actor.profile.species_id)
		_check(lab.water_death_demo and lab.volume.enabled and lab.selected == index, tag + " water demonstration preset")
		_press(KEY_Y, true)
		_check(lab._water_death_requested and actor.state.life == &"Alive", tag + " early death input waits for flotation")
		var floated := false
		for frame in 90:
			await _frames(1)
			if actor.state.life == &"Dead":
				floated = actor.state.locomotion == &"SurfaceSwim"
				break
		_check(floated, tag + " starts death from a floating state")
		var duration: float = part.driver.animation_set.gait_metadata.clips.death.duration_s
		await _frames(ceili((duration + 1.5) * Engine.physics_ticks_per_second))
		var surface: float = lab.volume.global_position.y
		var max_depth := 0.0
		var finite: bool = death.engaged
		for bone in death.bones:
			finite = finite and is_equal_approx(float(bone.water_height_m), surface) and bone.global_position.is_finite()
			max_depth = maxf(max_depth, surface - bone.global_position.y)
		_check(finite and max_depth < actor.profile.body_size_m.y + actor.profile.floor_snap_m and
			actor.collision_mask == 0 and part.peer_core.collision_layer == 0,
			"%s water ragdoll stays near the surface (max depth %.3f m)" % [tag, max_depth])
		_press(KEY_R, true)
		_check(lab.water_death_demo and actor.state.life == &"Alive" and not death.engaged
			and death.bones.all(func(bone): return bone.water_height_m == null and not bone.is_simulating_physics())
			and part.peer_core.collision_layer == lab.config.actor_layer, tag + " water reset clears ragdoll and restores the actor")

func _splash_animation() -> void:
	lab.setup_terrain(0)
	_press(KEY_G, true)
	await _frames(2)
	var splash = lab.splash_preview
	_check(splash.reason == "not_water" and splash.visual_phase < 0.0, "dry splash input leaves the pose idle")
	_press(KEY_N, true)
	await _frames(50)
	var actor: AnimalActor = lab.actors[0]
	var part = lab.pairs.participants[str(actor.actor_id)]
	var sk: Skeleton3D = part.skeleton
	var modifier := sk.get_node("SplashPose") as SkeletonModifier3D
	var ids := [sk.find_bone(&"chest"), sk.find_bone(&"neck_01"), sk.find_bone(&"tail_01")]
	var before := []
	var observed := [false, false, false]
	var observer := PoseObserver.new()
	observer.capture = func():
		before.clear()
		for id in ids:
			before.append(sk.get_bone_pose_rotation(id))
	sk.add_child(observer)
	sk.move_child(observer, modifier.get_index())
	var verify_bones := func():
		for i in ids.size():
			observed[i] = observed[i] or sk.get_bone_pose_rotation(ids[i]).angle_to(before[i]) > 0.002
	modifier.modification_processed.connect(verify_bones)
	var releases: Array[float] = []
	var record := func(_point): releases.append(splash.visual_phase)
	splash.splashed.connect(record)
	_press(KEY_G, true)
	await _frames(7)
	_check(splash.pending and splash.last_noise.is_empty(), "water splash animation starts before release")
	await _frames(60)
	_check(observed.all(func(changed): return changed), "splash visibly drives chest, neck and tail bones")
	_check(releases == [1.0] and splash.last_noise.get("type") == "SPLASH_ESCAPE", "water splash uses the gameplay clock and emits once")
	_check(splash.visual_phase < 0.0 and modifier.angles.is_zero_approx(), "splash rig recovers to the base pose")
	_press(KEY_R, true)
	await _frames(50)
	_press(KEY_G, true)
	await _frames(5)
	_press(KEY_R, true)
	_check(splash.visual_phase < 0.0 and splash.last_noise.is_empty(), "water restage cancels the splash pose and pending release")
	splash.splashed.disconnect(record)
	modifier.modification_processed.disconnect(verify_bones)
	observer.queue_free()

func _contact() -> void:
	lab.setup_match(0)
	await _frames(12)
	var source: AnimalActor = lab.actors[0]
	var victim = lab.pairs.participants[str(lab.actors[4].actor_id)]
	var events := [0, 0]
	lab.pairs.reaction_started.connect(func(_event): events[0] += 1)
	lab.pairs.reaction_released.connect(func(_event): events[1] += 1)
	_check(lab.request_attack(source), "original attack starts")
	var suppress := false
	var lethal_shown := false
	for i in 95:
		await _frames(1)
		if lab._in_contact(victim):
			suppress = suppress or (not lab._allow_look(victim) and victim.terrain_pose.weight == 0.0
				and victim.driver.tree.get("parameters/Look/blend_amount") == 0.0)
			if not lethal_shown and lab.pairs.locked(victim):
				lab.mark_victim_dead(victim.actor)
				lethal_shown = victim.actor.state.life == &"Alive"
	_check(suppress, "bite has priority over terrain pose and look")
	_check(events == [1, 1] and is_zero_approx(victim.limp.envelope), "single reaction and automatic release")
	_check(lethal_shown and victim.actor.state.life == &"Dead", "lethal bite presents contact before death")
	lab.compare_enabled = false
	await _frames(2)
	_check(victim.terrain_pose.weight == 0.0 and victim.terrain_pose.body_angles.is_zero_approx(), "comparison clears added layers")
