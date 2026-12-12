extends CharacterBody3D
## Bay staging around the shared vision, attack, and P09 animations.

const ClipLoader = preload("res://scripts/animal/animation_clip_loader.gd")
const Animations = preload("res://resources/animal/jaguar_p09_v1.tres")
const Rig = preload("res://assets/models/animals/jaguar/p09/jaguar_native_review_v3.rig.tres")
const ProfileFactory = preload("res://scripts/animal/jaguar_animation_lab.gd")
const LabProfiles = preload("res://resources/animal/lab_config.tres")
const Routine = preload("res://scripts/level01/jaguar_routine.gd")
const Display = preload("res://scripts/animal/jaguar_encounter_display.gd")
const Perception = preload("res://scripts/level01/jaguar_perception.gd")
const Combat = preload("res://scripts/level01/combat_resolver.gd")
const Receiver = preload("res://scripts/level01/jaguar_mother_receiver.gd")

var senses := Perception.new()
var attack := Combat.new()
var receiver := Receiver.new()
var routine := Routine.new()
var loader := ClipLoader.new()
var profile: AnimalAttackProfile = Animations.attack_profile
var launch: Vector3
var body_radius: float
var bite_area := Area3D.new()
var active_in_level := false
var spawn_generation := 0
var _mother_front: float
var _mother_hull: AABB
var _mother: Node3D
var _mother_combat
var _mother_discovered := false
var _water: AnimalWaterVolume
var _ingress: PackedVector3Array
var _ingress_index := 0
var _home: Vector3
var _pounce_pose: Transform3D
var _pounce_blocked := false
var _pounce_path: Array[Vector3] = []
var _clip: StringName
var _display
var splash_enabled := false
var splash_origin := Vector3.ZERO
var ambush_contact: Callable
var _splash_focus := false
var _head_turn := 0.0
var _head_bone := -1
var _head_base := Quaternion.IDENTITY


func bind(opening, home: Vector3, shore: Vector3, water_point: Vector3) -> void:
	var native := ProfileFactory.make_profile(LabProfiles)
	_water = opening.water
	body_radius = native.body_size_m.y * 0.5
	_home = home + Vector3.UP * body_radius
	var shore_center := shore + Vector3.UP * body_radius
	launch = water_point
	launch.y = _water.global_position.y + native.body_size_m.y * (0.5 - _water.settings.float_fraction)
	_ingress = PackedVector3Array([shore_center, Vector3(launch.x, shore_center.y, launch.z), launch])
	_mother_front = opening.mother._body_shape.size.z * 0.5 - opening.mother._body_shape_offset.z
	var mother_size: Vector3 = opening.mother._body_shape.size
	_mother_hull = AABB(opening.mother._body_shape_offset - mother_size * 0.5, mother_size)
	_mother = opening.mother
	_mother_combat = opening.combat
	# Terrain still stops the leopard. Its bite target is the separate hurtbox,
	# so a hit doesn't trap the mother inside the leopard in the recoil sweep.
	collision_layer = 0
	collision_mask = attack.obstacle_mask
	var hull := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = body_radius
	hull.shape = sphere
	add_child(hull)
	bite_area.collision_layer = opening.bite.settings.hurtbox_mask
	bite_area.collision_mask = 0
	bite_area.monitoring = false
	var bite_shape := CollisionShape3D.new()
	bite_shape.shape = sphere
	bite_area.add_child(bite_shape)
	add_child(bite_area)
	add_child(senses)
	add_child(routine)
	add_child(receiver)
	receiver.top_level = true
	add_child(attack)
	attack.windup_seconds = profile.phases_seconds[0] + profile.phases_seconds[1]
	attack.active_seconds = 0.0
	attack.recovery_seconds = profile.phases_seconds[2]
	attack.attack_cooldown = attack.windup_seconds + attack.recovery_seconds

	var visual := Node3D.new()
	visual.position.y = -body_radius
	add_child(visual)
	var animation_set := loader.compatible_set(Animations)
	var built: bool
	if opening.staged_start:
		built = await loader.build_staged(visual, animation_set, Rig)
	else:
		built = loader.build(visual, animation_set, Rig)
	if built and opening._bite_available:
		_display = Display.new()
		_display.configure_model(loader.model, Animations.gait_metadata, opening.mother,
			opening.bite._driver.loader.model)
	if loader.skeleton != null:
		_head_bone = loader.skeleton.find_bone(Rig.bones[&"head"])
	reset_encounter()


func reset_encounter() -> void:
	hide()
	spawn_generation += 1
	active_in_level = false
	splash_enabled = false
	_splash_focus = false
	_clear_head_turn()
	_head_turn = 0.0
	_mother_discovered = false
	_ingress_index = 0
	global_position = _home
	senses.reset()
	attack.reset()
	_pounce_path.clear()
	receiver.protection_remaining = 0.0
	receiver.accepted_hits = 0
	_play(&"idle")


func stage_at_launch() -> void:
	_ingress_index = _ingress.size()
	global_position = launch
	_play(&"float_idle")


func stalk(point: Vector3, delta: float) -> void:
	var destination := _ingress[_ingress_index] if _ingress_index < _ingress.size() else launch
	var offset := destination - global_position
	if offset.length() > safe_margin:
		_face(destination if not offset.slide(Vector3.UP).is_zero_approx() else point, delta)
		move_and_collide(offset.limit_length(routine.stalk_speed * delta))
		_play(&"swim" if _touching_water() else &"stalk")
	elif _ingress_index < _ingress.size():
		_ingress_index += 1
	else:
		_face(point, delta)
		_play(&"float_idle")
	_sample(delta)


func return_to_launch(point: Vector3, delta: float) -> void:
	if _pounce_path.is_empty():
		stalk(point, delta)
		return
	var next: Vector3 = _pounce_path.back()
	_face(next, delta)
	move_and_collide(next - global_position)
	if global_position.distance_to(next) <= safe_margin:
		_pounce_path.pop_back()
	_play(&"swim")
	_sample(delta)


func watch(target: Node3D, idle_focus: Vector3, delta: float, now: float) -> void:
	receiver.advance(delta)
	senses.observe(self, target, delta, {"now": now})
	_mother_discovered = _mother_discovered or senses.target_confirmed
	# A committed pounce keeps its launch direction. Vision still checks cover.
	if attack.stage == attack.Stage.READY and at_launch():
		_face(senses.last_seen_position if senses.visible_now else idle_focus, delta)
		float_in_place(delta)


func float_in_place(delta: float) -> void:
	_play(&"float_idle")
	_sample(delta)


func receive_splash(origin: Vector3, forward: Vector3, duration: float) -> bool:
	if not active_in_level or not splash_enabled or duration <= 0.0:
		return false
	var was_confirmed := senses.target_confirmed
	if not senses.apply_visual_interference(self, origin, forward, duration):
		return false
	splash_origin = origin
	_splash_focus = true
	if was_confirmed:
		senses.mother_lost.emit(senses.last_seen_position)
	return true


func watch_escort(idle_focus: Vector3, delta: float, now: float, pursue: bool) -> void:
	var blurred := senses.visual_interference > 0.0
	if attack.stage == attack.Stage.READY and not blurred:
		var focus := senses.last_seen_position if senses.has_last_known else idle_focus
		if pursue and senses.target_confirmed:
			focus = _escort_contact_point()
		_face(splash_origin if _splash_focus else focus, delta)
	receiver.advance(delta)
	senses.observe(self, _mother, delta, {"now": now})
	_mother_discovered = _mother_discovered or senses.target_confirmed
	if senses.target_confirmed:
		_splash_focus = false
	_clear_head_turn()
	if attack.stage != attack.Stage.READY:
		if pursue and not blurred:
			advance_pounce(_mother, delta, true)
			return
		# Confirmed splash cancels impact while the existing cooldown keeps ticking.
		attack.advance(delta, self, [], false)
	if pursue and senses.target_confirmed and not blurred:
		_head_turn = 0.0
		_pursue_mother(delta)
		return
	float_in_place(delta)
	if _head_bone < 0 or (not blurred and is_zero_approx(_head_turn)):
		return
	var away := -signf(global_basis.x.dot(splash_origin - global_position))
	if is_zero_approx(away):
		away = 1.0
	var limit := deg_to_rad(senses.fov_degrees) * 0.25
	_head_turn = move_toward(_head_turn, away * limit if blurred else 0.0, routine.turn_speed * delta)
	_head_base = loader.skeleton.get_bone_pose_rotation(_head_bone)
	var head_basis: Basis = loader.skeleton.global_basis * loader.skeleton.get_bone_global_pose(_head_bone).basis
	var world_to_head := head_basis.inverse()
	var yaw_axis := (world_to_head * Vector3.UP).normalized()
	var pitch_axis := (world_to_head * global_basis.x).normalized()
	var flinch := Quaternion(yaw_axis, _head_turn) * Quaternion(pitch_axis, -absf(_head_turn))
	loader.skeleton.set_bone_pose_rotation(_head_bone, _head_base * flinch)


func _pursue_mother(delta: float) -> void:
	if _approach_pounce_point(_escort_contact_point(), delta):
		advance_pounce(_mother, delta, true)


func _approach_pounce_point(point: Vector3, delta: float) -> bool:
	var offset := point - global_position
	var direction := offset.slide(Vector3.UP).normalized()
	var alignment := 1.0 if direction.is_zero_approx() else -global_basis.z.dot(direction)
	if offset.length() <= attack.attack_radius and alignment >= cos(deg_to_rad(attack.arc_degrees * 0.5)):
		if _start_swim_pounce():
			return true
		float_in_place(delta)
		return false
	var step := minf(offset.slide(Vector3.UP).length(), routine.stalk_speed * delta * maxf(0.0, alignment))
	if step > 0.0:
		move_and_collide(direction * step)
		_play(&"swim" if _touching_water() else &"stalk")
		_sample(delta)
	else:
		float_in_place(delta)
	return false


func _escort_contact_point() -> Vector3:
	var local := _mother.to_local(global_position).clamp(_mother_hull.position, _mother_hull.end)
	local.y = _mother_hull.get_center().y
	return _mother.to_global(local)


func _clear_head_turn() -> void:
	if _head_bone >= 0 and not is_zero_approx(_head_turn):
		loader.skeleton.set_bone_pose_rotation(_head_bone, _head_base)


func _touching_water() -> bool:
	var surface := _water.surface_at(global_position)
	return not surface.is_empty() and global_position.y - body_radius <= float(surface.height_m)


func at_launch() -> bool:
	return not entering_water() and global_position.distance_to(launch) <= safe_margin


func entering_water() -> bool:
	return _ingress_index < _ingress.size()


func ready_to_pounce(target: Node3D) -> bool:
	var direction := (target.global_position - global_position).slide(Vector3.UP).normalized()
	return at_launch() and senses.target_confirmed and -global_basis.z.dot(direction) >= cos(deg_to_rad(attack.arc_degrees * 0.5))


func begin_pounce(pursuing := false) -> bool:
	if (not pursuing and not at_launch()) or not senses.target_confirmed:
		return false
	return _start_swim_pounce()


func _start_swim_pounce() -> bool:
	if not attack.request_attack("strong"):
		return false
	_pounce_pose = global_transform
	_pounce_path.clear()
	_pounce_blocked = false
	_play(&"swim_bite")
	return true


func mother_contact_point(target: Node3D) -> Vector3:
	return target.to_global(Vector3(0.0, 0.0, -_mother_front))


func reach_to_mother_root() -> float:
	return attack.attack_radius + _mother_front


func receive_attack(data: Dictionary) -> bool:
	if not active_in_level or data.attacker_id != _mother.get_instance_id() or data.attack_id != _mother_combat.attack_id:
		return false
	if _mother_combat.contact_candidates.is_valid() and not _mother_combat.is_committing_contact(self, _mother, data):
		return false
	if ambush_contact.is_valid():
		if not _mother_combat.contact_candidates.is_valid() and (not _mother_combat._hit_targets.has(get_instance_id())
				or int(_mother_combat.last_result.get("attack_id", -1)) == _mother_combat.attack_id):
			return false
		return ambush_contact.call(data)
	return not _mother_discovered


func travel_on_bay_route(destination: Vector3, speed: float, land_clip: StringName, delta: float) -> bool:
	var offset := destination - global_position
	if offset.length() > safe_margin:
		_face(destination, delta)
		move_and_collide(offset.limit_length(speed * delta))
	_play(&"swim" if _touching_water() else land_clip)
	_sample(delta)
	return global_position.distance_to(destination) <= safe_margin


func finish_splash_glance() -> void:
	_clear_head_turn()
	_head_turn = 0.0
	_splash_focus = false


func inspect_bay(point: Vector3, delta: float) -> void:
	_face(point, delta)
	_play(&"float_idle" if _touching_water() else &"alert")
	_sample(delta)


func observe_bay_mother(delta: float, now: float) -> void:
	receiver.advance(delta)
	senses.observe(self, _mother, delta, {"now": now})


func sample_bay_encounter(previous: Vector3, delta: float) -> void:
	var moving := not global_position.is_equal_approx(previous)
	if moving:
		_play(&"swim" if _touching_water() else &"stalk")
		_sample(delta)
	else:
		float_in_place(delta)


func advance_juvenile_attack(target: Node3D, delta: float) -> void:
	if attack.stage == attack.Stage.READY:
		_face(target.global_position, delta)
		if not _approach_pounce_point(target.global_position, delta):
			return
	_advance_pounce_motion(delta)
	_resolve_swim_pounce(target, true, delta)


func advance_pounce(target: Node3D, delta: float, pursuing := false) -> void:
	_advance_pounce_motion(delta)
	receiver.global_transform = target.global_transform
	receiver.global_position = _escort_contact_point() if pursuing else mother_contact_point(target)
	_resolve_swim_pounce(receiver, senses.visible_now, delta)


func _advance_pounce_motion(delta: float) -> void:
	if attack.stage == attack.Stage.WINDUP and not _pounce_blocked:
		var time := attack._elapsed + delta
		var phase := clampf((time - profile.phases_seconds[0]) / profile.phases_seconds[1], 0.0, 1.0)
		var sample_time := lerpf(profile.phases_seconds[0], profile.duration_seconds(), phase)
		var offset := profile.sample_trajectory(sample_time, true).slide(Vector3.UP)
		var full_travel := profile.trajectory_for(true)[-1].slide(Vector3.UP).length()
		var travel := minf(full_travel, routine.stalk_speed * profile.phases_seconds[1])
		if full_travel > 0.0:
			var scale_xz := travel / full_travel
			offset.x *= scale_xz
			offset.z *= scale_xz
		var motion := _pounce_pose * offset - global_position
		if not motion.is_zero_approx():
			_pounce_path.append(global_position)
			_pounce_blocked = move_and_collide(motion) != null


func _resolve_swim_pounce(contact: Node3D, visible_target: bool, delta: float) -> void:
	attack.advance(delta, self, [contact] if visible_target and not _pounce_blocked else [])
	if attack.stage == attack.Stage.READY:
		float_in_place(delta)
	elif _clip == &"swim_bite":
		_sample_water_bite()


func _sample_water_bite() -> void:
	var close := float(Animations.gait_metadata.native_clips.swim_bite.markers_s.close)
	var duration := loader.player.get_animation(&"swim_bite").length
	var approach := clampf(attack._elapsed / attack.windup_seconds, 0.0, 1.0)
	var recovery := clampf((attack._elapsed - attack.windup_seconds) / attack.recovery_seconds, 0.0, 1.0)
	loader.player.seek(close * approach + (duration - close) * recovery, true)
	_update_display_waterline()


func _face(point: Vector3, delta: float) -> void:
	var direction := (point - global_position).slide(Vector3.UP)
	if not direction.is_zero_approx():
		rotation.y = rotate_toward(rotation.y, atan2(-direction.x, -direction.z), routine.turn_speed * delta)


func _play(clip: StringName) -> void:
	_update_display_waterline()
	if _clip == clip or not loader.has_clip(clip):
		return
	_clip = clip
	loader.player.play(clip)
	loader.player.advance(0.0)


func _update_display_waterline() -> void:
	if _display == null:
		return
	var surface := _water.surface_at(global_position)
	var immersion := 0.0
	if not surface.is_empty():
		var body_bottom := global_position.y - body_radius
		immersion = clampf(float(surface.height_m) - body_bottom, 0.0, body_radius * 2.0)
	_display.apply_waterline(loader.model, immersion)


func _sample(delta: float) -> void:
	if not _clip.is_empty():
		loader.player.advance(delta)
