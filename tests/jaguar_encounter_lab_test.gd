extends SceneTree

const DT := 1.0 / 60.0
var checks := 0
var failures := 0
var lab

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func place_mother(offset: Vector3, facing := 0.0) -> void:
	lab.level.mother.global_position = lab.ai.global_position + offset
	lab.level.mother.rotation.y = facing
	lab.level.mother.clear_motion()

func step(count: int) -> void:
	for i in count:
		await physics_frame
		lab.step_ai(DT)

func run() -> void:
	lab = load("res://scenes/tests/jaguar_encounter_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	await physics_frame
	await physics_frame
	var ai = lab.ai
	var body: AnimalActor = lab.body
	check(ai.routine.motion == lab.motion and ai.encounter.routine == ai.routine, "original Encounter/Routine use the new intent port")
	check(lab.motion.permission.is_valid() and ai.territory.allowed(ai.global_position), "original territory permits the home anchor")
	check(body.get_node("AnimationDriver").available, "native animation attached to the actual Motor body")
	var animation = body.get_node("AnimationDriver")
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://" + str(body.profile.animation_set.gait_metadata.rig_report)))
	var bounds: Array = report.diagnostic_samples[0].blender_xyz_bounds_m
	var model: Node3D = animation.loader.model
	var scaled_length := (float(bounds[1][1]) - float(bounds[1][0])) * model.scale.z
	check(is_equal_approx(scaled_length, lab.mother_visible_length_m * 0.5), "display length is half the previous mother match")
	check(is_equal_approx(model.position.y + float(bounds[2][0]) * model.scale.y, -body.profile.body_size_m.y / 2), "scaled feet retain the existing ground anchor")
	check(body.scale.is_equal_approx(Vector3.ONE) and body.get_node("BodyCollision").shape.size == body.profile.body_size_m, "display sizing preserves logical body")
	print("P09_VISIBLE_LENGTH_M ", scaled_length, " SCALE ", model.scale.x)
	check(lab.hurt_regions.size() == 3, "neck, chest and hip have queryable regions")
	for area: Area3D in lab.hurt_regions.values():
		check(area.get_parent() is BoneAttachment3D and area.collision_layer != 0 and area.collision_mask == 0, "region follows a mapped bone and does not initiate queries")
	var opening_start := body.global_position
	for frame in 360:
		await step(1)
		if ai.routine.state == "SCENT_CHECK":
			break
	var travelled := (body.global_position - opening_start).slide(Vector3.UP).length()
	check(travelled > 0.9 and ai.routine.state == "SCENT_CHECK", "visible Motor body completes the real opening route")
	check(ai.territory.allowed(ai.global_position), "opening route finishes inside the existing territory")
	check(lab.start_shore_test(), "manual shore fixture requests an original permitted route")
	var bank_start := body.global_position
	for frame in 720:
		await step(1)
		if body.state.locomotion == &"SurfaceSwim":
			break
	check((body.global_position - bank_start).slide(Vector3.UP).length() > body.profile.body_length_m and body.state.locomotion == &"SurfaceSwim", "routine travels beyond the former shore stall and enters water")
	var water: AnimalWaterVolume = get_nodes_in_group(&"animal_water_volumes")[0]
	var zone = ai.territory.get_zone("F")
	var channel: Vector3 = ai.territory.ground(zone.search_anchors[0])
	var drop := Transform3D(Basis.looking_at(Vector3.LEFT), Vector3(channel.x, water.global_position.y + body.profile.body_size_m.y, channel.z))
	body.motor.reset_pose(body, drop)
	lab.motion.clear_request()
	lab.motion.sync_proxy()
	ai.routine._start_action("OBSERVE")
	await step(240)
	var float_height: float = water.global_position.y + body.profile.body_size_m.y * (0.5 - water.settings.float_fraction)
	check(body.state.locomotion == &"SurfaceSwim" and absf(body.global_position.y - float_height) < body.profile.floor_snap_m, "fall onto the actual map water settles into a float")
	check(body.get_node("AnimationDriver")._base_name == "SurfaceSwim", "actual water state selects the swim graph")
	var rig := body.profile.rig_map
	var skeleton: Skeleton3D = animation.loader.skeleton
	var mouth_bone := skeleton.find_bone(rig.socket_bones[&"Mouth"])
	var mouth_local: Vector3 = rig.socket_offsets[&"Mouth"].origin
	var floating_mouth := skeleton.to_global(skeleton.get_bone_global_pose(mouth_bone) * mouth_local)
	check(floating_mouth.y > water.global_position.y, "raised floating mouth clears the original waterline")
	print("P09_MOUTH_ABOVE_WATER_M ", floating_mouth.y - water.global_position.y)
	var from: Transform3D = body.global_transform
	var denied := from
	denied.origin = lab.level.offspring
	check(not lab.motion.allows_pose(from, denied), "swimming cannot bypass original nest exclusion")
	var patrol_result: Dictionary = ai.routine.director.evaluate(ai.global_position)
	print("P09_FLOAT_PATROL_SELECTED ", patrol_result.zone_id, " ", patrol_result.reason)
	ai.routine.remaining = 0.0
	var patrol_start := body.global_position
	for frame in 180:
		await step(1)
		if (body.global_position - patrol_start).slide(Vector3.UP).length() > body.profile.body_radius_m:
			break
	check(not patrol_result.zone_id.is_empty() and (body.global_position - patrol_start).slide(Vector3.UP).length() > body.profile.body_radius_m, "routine replans and moves after a floating observation ends")
	body.motor.reset_pose(body, drop)
	lab.motion.clear_request()
	lab.motion.sync_proxy()
	ai.routine._start_action("OBSERVE")
	await step(120)
	place_mother(Vector3.LEFT * (ai.attack.attack_radius + ai.encounter.chase_distance) / 2)
	var chase_start := body.global_position
	var saw_chase := false
	for frame in 180:
		await step(1)
		saw_chase = saw_chase or ai.encounter.state == "CHASE"
		if saw_chase and chase_start.x - body.global_position.x > body.profile.body_radius_m:
			break
	check(saw_chase and chase_start.x - body.global_position.x > body.profile.body_radius_m, "actual water pursuit advances toward the visible mother")
	check(body.state.locomotion == &"SurfaceSwim" and body.get_node("AnimationDriver").swim_phase > 0.0, "moving swimmer advances the stroke clock")
	place_mother(Vector3.LEFT * ai.attack.attack_radius * 0.75)
	var saw_windup := false
	var prior_id: int = ai.attack.attack_id
	var prior_hits: int = ai.receiver.accepted_hits
	var bite_samples := 0
	var impact_time := -1.0
	var sk: Skeleton3D = animation.loader.skeleton
	var jaw := sk.find_bone(body.profile.rig_map.bones.jaw)
	var chest := sk.find_bone(rig.bones.chest)
	var forepaw := sk.find_bone(rig.bones[&"hand.L"])
	var bite: Dictionary = animation.animation_set.gait_metadata.clips.swim_bite
	var open_pose := Quaternion.IDENTITY
	var loaded_chest := Vector3.ZERO
	var loaded_paw := Vector3.ZERO
	for frame in 100:
		await step(1)
		if ai.attack.stage == ai.attack.Stage.WINDUP and ai.attack.attack_id > prior_id:
			saw_windup = true
			if animation.encounter_bite_weight >= 0.99 and animation.encounter_bite_time_s >= float(bite.markers_s.load) and bite_samples == 0:
				open_pose = sk.get_bone_pose_rotation(jaw)
				loaded_chest = sk.get_bone_global_pose(chest).origin
				loaded_paw = sk.get_bone_global_pose(forepaw).origin
				bite_samples += 1
		if int(ai.attack.last_result.get("attack_id", -1)) > prior_id:
			impact_time = animation.encounter_bite_time_s
			break
	check(saw_windup and bite_samples > 0, "accepted Encounter windup poses the native jaw")
	check(impact_time >= float(bite.markers_s.close), "real impact samples the authored jaw closure marker")
	check(animation.tree.get("parameters/EncounterSwimBite/blend_amount") >= 0.99, "floating attack selects the dedicated swim pounce layer")
	var forward := -body.global_basis.z
	var chest_travel := (sk.global_basis * (sk.get_bone_global_pose(chest).origin - loaded_chest)).dot(forward)
	var paw_travel := (sk.global_basis * (sk.get_bone_global_pose(forepaw).origin - loaded_paw)).dot(forward)
	print("P09_SWIM_BITE_FORWARD_M chest=", chest_travel, " paw=", paw_travel)
	check(chest_travel > 0.10 and paw_travel > 0.08, "floating strike drives chest and forepaw forward from the load pose")
	check(open_pose.angle_to(sk.get_bone_pose_rotation(jaw)) > 0.01, "jaw actually closes in the live animation tree")
	check(ai.receiver.accepted_hits == prior_hits + 1 and body.state.locomotion == &"SurfaceSwim", "visual bite preserves one real hit and swimming state")
	var striking_mouth := skeleton.to_global(skeleton.get_bone_global_pose(mouth_bone) * mouth_local)
	check(striking_mouth.y > water.global_position.y, "biting preserves the raised swimming neck")
	lab.reset_lab()
	check(animation.encounter_bite_time_s < 0.0 and animation.encounter_bite_weight == 0.0, "reset clears the visual bite")
	# The home anchor faces foliage. Give the original ray query a controlled
	# clearance above the map without altering its mask, range or thresholds.
	var pose := body.global_transform
	pose.origin.y += ai.perception.sight_distance * 2
	var platform := StaticBody3D.new()
	platform.collision_layer = body.collision_mask
	var surface := CollisionShape3D.new()
	surface.shape = BoxShape3D.new()
	surface.shape.size = Vector3(10, 1, 10)
	surface.position.y = -(body.profile.body_size_m.y + surface.shape.size.y) / 2
	platform.add_child(surface)
	lab.add_child(platform)
	platform.global_position = pose.origin
	body.motor.reset_pose(body, pose)
	lab.motion.sync_proxy()
	place_mother(Vector3(0, 0, -2))
	await physics_frame
	var losses := [0]
	ai.encounter.lost_sight_requested.connect(func(_position): losses[0] += 1)
	await step(ceili(ai.perception.confirmation_seconds / DT) + 4)
	check(ai.perception.target_confirmed, "true visibility confirms on the combined character")
	place_mother(Vector3(0, 0, ai.perception.sight_distance * 2))
	await step(ceili(ai.encounter.lost_sight_seconds / DT) + 30)
	check(losses[0] == 1, "loss of contact requests original search once")
	platform.queue_free()
	lab.reset_lab()
	await physics_frame
	place_mother(Vector3(0, 0, 2))
	var target_position: Vector3 = lab.level.mother.global_position
	check(lab.level.combat.request_attack("normal"), "original resolver accepts a fresh request")
	lab.level.combat.advance(.16, lab.level.mother, [ai])
	check(ai.health.stealth_hit_count == 1 and ai.encounter.state == "HURT", "confirmed rear impact enters actual StealthHealth")
	check(body.get_node("AnimationDriver").clock.alias == &"hurt_L", "accepted hit starts native reaction")
	var id: int = lab.level.combat.attack_id
	check(not ai.receive_attack({"attack_id": id, "attacker_id": lab.level.mother.get_instance_id()}), "repeat attack cannot replay the hit")
	await step(ceili(ai.health.stagger_seconds / DT) + 3)
	check(ai.encounter.search.active and ai.encounter.search.last_known_position.is_equal_approx(target_position), "stagger transitions to search at the frozen clue")
	check(body.last_tick == lab.tick, "single physical advancement keeps the body tick synchronized")
	var generation := body.spawn_generation
	lab.reset_lab()
	check(body.spawn_generation == generation + 1 and ai.health.stealth_hit_count == 0 and body.state.life == &"Alive", "reset clears both sides of the bridge")
	check(lab.level.combat.attack_id == id, "reset preserves the resolver's monotonic ID")
	check(ai.routine.state == "TRAVEL" and not lab.motion.points.is_empty(), "reset queues the same opening route")
	print("P09_ENCOUNTER checks=%d failures=%d" % [checks, failures])
	lab.free()
	quit(1 if failures else 0)
