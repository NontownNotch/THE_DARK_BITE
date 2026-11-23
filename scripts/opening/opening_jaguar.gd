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
	if loader.build(visual, loader.compatible_set(Animations), Rig) and opening._bite_available:
		Display.new().configure_model(loader.model, Animations.gait_metadata, opening.mother,
			opening.bite._driver.loader.model)
	reset_encounter()


func reset_encounter() -> void:
	hide()
	spawn_generation += 1
	active_in_level = false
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


func begin_pounce() -> bool:
	if not at_launch() or not senses.target_confirmed or not attack.request_attack("strong"):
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
	return (active_in_level and not _mother_discovered
		and data.attacker_id == _mother.get_instance_id() and data.attack_id == _mother_combat.attack_id
		and (not _mother_combat.contact_candidates.is_valid()
			or _mother_combat.is_committing_contact(self, _mother, data)))


func advance_pounce(target: Node3D, delta: float) -> void:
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
	receiver.global_transform = target.global_transform
	receiver.global_position = mother_contact_point(target)
	attack.advance(delta, self, [receiver] if senses.visible_now and not _pounce_blocked else [])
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


func _face(point: Vector3, delta: float) -> void:
	var direction := (point - global_position).slide(Vector3.UP)
	if not direction.is_zero_approx():
		rotation.y = rotate_toward(rotation.y, atan2(-direction.x, -direction.z), routine.turn_speed * delta)


func _play(clip: StringName) -> void:
	if _clip == clip or not loader.has_clip(clip):
		return
	_clip = clip
	loader.player.play(clip)
	loader.player.advance(0.0)


func _sample(delta: float) -> void:
	if not _clip.is_empty():
		loader.player.advance(delta)
