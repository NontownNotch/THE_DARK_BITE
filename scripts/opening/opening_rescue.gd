extends Node3D
## Physical producers for beats 1–2. Later beats listen to the opening flow.

const Flow = preload("res://scripts/opening/opening_flow.gd")
const JuvenileVisual = preload("res://scenes/guard_loop/juvenile_water_visual.tscn")
const CollisionFit = preload("res://resources/animal/p11_collision_fit.tres")
const TeguFlanks = preload("res://scripts/opening/opening_tegu_flanks.gd")

signal tegu_positioned
signal mother_positioned
enum Approach { WAITING, LAND, ENTRY, WATER, READY }

@export var alarm_distance_m := 3.4
@export var juvenile_swim_speed_mps := 8.0
@export var bite_gap_m := 0.25

@onready var dropout: MeshInstance3D = $"../Bay/Blocking/Dropout"
@onready var companion: MeshInstance3D = $"../Bay/Blocking/SecondJuvenile"
@onready var tegu = $"../Bay/Blocking/TeguEntrance"
@onready var _shore: Marker3D = $Shore
@onready var water_entry: Marker3D = $WaterEntry
@onready var _threat: Marker3D = $Threat
@onready var _exit: Marker3D = $Exit
@onready var _regroup: Marker3D = $Regroup
@onready var calibration_mother: Marker3D = $CalibrationMother
@onready var _calibration_group: Node3D = $CalibrationGroup

var _opening
var _flow
var _dropout_visual
var _companion_visual
var _dropout_home: Transform3D
var _approach := Approach.WAITING
var flanks := TeguFlanks.new()
var _seen_attack_id := 0
var _alarm_started := false
var _regroup_speed_mps := 0.0
var _shoal_juveniles: Array[MeshInstance3D] = []
var _mother_front_m: float
var _tegu_bounds: AABB
var tegu_clips: AnimationLibrary


func bind(opening: Node3D, staged_start := false) -> void:
	_opening = opening
	_flow = opening.flow
	_dropout_home = dropout.global_transform
	_dropout_visual = _add_juvenile_visual(dropout)
	if staged_start:
		await get_tree().process_frame
	_companion_visual = _add_juvenile_visual(companion)
	_shoal_juveniles.append(companion)
	for index in range(1, _calibration_group.get_child_count()):
		if staged_start:
			await get_tree().process_frame
		var juvenile := MeshInstance3D.new()
		juvenile.name = "CalibrationJuvenile%d" % (index + 1)
		juvenile.mesh = dropout.mesh
		add_child(juvenile)
		_add_juvenile_visual(juvenile)
		_shoal_juveniles.append(juvenile)
	if staged_start:
		await get_tree().process_frame
	var flank_clips := await flanks.bind(self, $FlankRoutes, tegu, opening.combat, opening.mother, staged_start)
	tegu_clips = await tegu.bind(opening.combat, opening.mother, flank_clips, staged_start)
	opening._combat_targets = [tegu]
	_bind_bite_geometry()


func _bind_bite_geometry() -> void:
	var area: Area3D = tegu.get_node("Hurtbox")
	var shape_node: CollisionShape3D = area.get_node("Shape")
	var box: BoxShape3D = shape_node.shape
	var shape_pose: Transform3D = tegu.global_transform.affine_inverse() * shape_node.global_transform
	var hurtbox_bounds := shape_pose * AABB(-box.size * 0.5, box.size)
	var fit: AABB = CollisionFit.hull_bounds(&"tegu")
	var display_scale: float = tegu.visual_scale
	var display_bounds: AABB = AABB(fit.position * display_scale, fit.size * display_scale) if tegu.layers == 0 else tegu.get_aabb()
	_tegu_bounds = hurtbox_bounds.merge(display_bounds)
	var mother = _opening.mother
	_mother_front_m = mother._body_shape.size.z * 0.5 - mother._body_shape_offset.z
	if not _opening._bite_available:
		return
	var head: AABB = CollisionFit.hulls[&"caiman"][1]
	var snout_m: float = -head.position.z * _opening.mother_visual_scale
	_mother_front_m = maxf(_mother_front_m, snout_m)
	# The default resource is shared with Main. Fit only this encounter's sweep.
	var bite = _opening.bite
	bite.settings = bite.settings.duplicate()
	bite.settings.mouth_offset_m.z = -snout_m
	bite.sweep.settings = bite.settings
	area.collision_layer = bite.settings.hurtbox_mask
	var contact_range: float = bite.settings.mouth_bound_radius_m() + hurtbox_bounds.size.length() * 0.5
	_opening.combat.attack_radius = maxf(_opening.combat.attack_radius, contact_range)


func reset_encounter() -> void:
	tegu.reset_encounter()
	tegu.hide()
	flanks.reset()
	if _opening._bite_available:
		var bite = _opening.bite
		bite.sweep.bindings.clear()
		bite.register_target(tegu, [tegu.get_node("Hurtbox")], "opening_tegu", tegu.spawn_generation)
	_dropout_visual.reset_display()
	_companion_visual.reset_display()
	dropout.global_transform = _dropout_home
	_face(dropout, _regroup.global_position - dropout.global_position)
	_approach = Approach.WAITING
	_alarm_started = false
	_regroup_speed_mps = 0.0
	_seen_attack_id = _opening.combat.attack_id
	for index in _shoal_juveniles.size():
		var juvenile := _shoal_juveniles[index]
		juvenile.global_position = _slot(index).global_position
		_face(juvenile, calibration_mother.global_position - juvenile.global_position)
		juvenile.get_node("JuvenileVisual").reset_display()


func begin_whitewood() -> void:
	_approach = Approach.LAND
	tegu.show()
	flanks.show_approach()


func stage_rescue_preview() -> void:
	_place_tegu_at_whitewood()
	_approach = Approach.READY
	_face(dropout, tegu.global_position - dropout.global_position)
	_alarm_started = _opening.report_juvenile_danger(_flow.ticket(), &"whitewood/alarm",
		dropout, tegu, dropout.global_position, true, "白木旁的小家伙")
	flanks.stage_at_pressure()
	tegu_positioned.emit()


func stage_regrouped_preview() -> Transform3D:
	_place_tegu_at_whitewood()
	var pose := calibration_mother.global_transform
	var toward := (_threat.global_position - pose.origin).slide(Vector3.UP).normalized()
	var stop := _threat.global_position - toward * _bite_stop_distance()
	pose.origin = Vector3(stop.x, pose.origin.y, stop.z)
	pose.basis = Basis.looking_at(toward)
	tegu.global_position = _exit.global_position
	tegu.hide()
	dropout.global_position = _regroup.global_position
	return pose


func _place_tegu_at_whitewood() -> void:
	tegu.show()
	tegu.global_position = _threat.global_position
	tegu.swim_to(_threat.global_position, dropout.global_position, 0.0)
	tegu.hold(0.0)


func whitewood_travel_seconds() -> float:
	var land_distance := _shore.global_position.distance_to(tegu.global_position)
	land_distance += _shore.global_position.distance_to(water_entry.global_position)
	var swim_distance := water_entry.global_position.distance_to(_threat.global_position)
	return land_distance / tegu.approach_speed_mps + swim_distance / tegu.swim_approach_speed_mps


func whitewood_focus() -> Vector3:
	var center := dropout.global_position + _threat.global_position
	for flank in flanks.members:
		center += flank.points[-1].global_position
	return center / (2 + flanks.members.size())


func playing_water_approach() -> bool:
	return _alarm_started and _approach != Approach.READY


func advance(delta: float) -> void:
	tegu.advance_death(delta)
	if _flow == null or _flow.beat > Flow.Beat.RESCUE or _flow.expected() == &"calibration_ready":
		return
	if not tegu.dead:
		flanks.advance_approach(delta, _alarm_started)
	if _flow.beat == Flow.Beat.STRAGGLER or _flow.expected() == &"tegu_approached":
		_advance_approach(delta)
	elif _flow.expected() == &"tegu_hit":
		_read_bite_result()
		if tegu.accepted_attack_id == 0:
			tegu.hold(delta)
	elif _flow.expected() == &"tegu_withdrawn":
		_advance_retreat(delta)
	if _regroup_speed_mps > 0.0 and _swim_home(delta) and _flow.expected() == &"juveniles_regrouped":
		_report(&"juveniles_regrouped", &"whitewood/swimming_complete")


func steer(intent: Dictionary) -> Dictionary:
	var gate: StringName = _flow.expected()
	if gate not in [&"tegu_approached", &"tegu_hit"] or intent.get("motion_paused", false) or float(intent.forward) <= 0.0:
		return intent
	var mother = _opening.mother
	var offset := _target_offset()
	var yaw_error := angle_difference(mother.global_rotation.y, atan2(-offset.x, -offset.z))
	var margin: float = mother.waypoint_tolerance
	var remaining := offset.length() - _bite_stop_distance()
	# Ease the speed to zero over the braking distance and still reach the stop in finite time.
	var speed_limit := sqrt(clampf(remaining / margin, 0.0, 1.0))
	var steered := intent.duplicate()
	steered.forward = minf(float(intent.forward), speed_limit)
	if (absf(float(intent.get("turn", 0.0))) > mother.turn_intent_threshold
			or intent.get("attack_pressed", false) or intent.get("quick_turn_pressed", false)):
		return steered
	steered.turn = clampf(-yaw_error, -1.0, 1.0)
	steered.forward *= maxf(0.0, cos(yaw_error))
	return steered


func _advance_approach(delta: float) -> void:
	match _approach:
		Approach.LAND:
			if tegu.approach(_shore.global_position, delta):
				_approach = Approach.ENTRY
		Approach.ENTRY:
			if tegu.approach(water_entry.global_position, delta):
				_approach = Approach.WATER
				_alert_on_water_entry()
		Approach.WATER:
			var arrived: bool = tegu.swim_to(_threat.global_position, dropout.global_position, delta)
			_alert_on_water_entry()
			if arrived and _alarm_started and flanks.is_ready():
				_approach = Approach.READY
				tegu_positioned.emit()
				return
		Approach.READY:
			tegu.hold(delta)
	if _approach == Approach.READY and _flow.expected() == &"tegu_approached" and _within_bite_prompt():
		_seen_attack_id = _opening.combat.attack_id
		tegu.active_in_level = true
		_report(&"tegu_approached", &"whitewood/in_bite_reach")
		mother_positioned.emit()


func _alert_on_water_entry() -> void:
	if _alarm_started or _flow.expected() != &"juvenile_danger_started" or not _tegu_in_water():
		return
	_alarm_started = _opening.report_juvenile_danger(_flow.ticket(), &"whitewood/alarm",
		dropout, tegu, dropout.global_position, true, "白木旁的小家伙")
	if _alarm_started:
		_face(dropout, tegu.global_position - dropout.global_position)


func _tegu_in_water() -> bool:
	var point: Vector3 = tegu.global_position
	var sample: Dictionary = _opening.water.sample_at(point)
	if not sample.get("bottom_known", false) or float(sample.depth_m) <= 0.0:
		return false
	# The water volume samples the bed; the bank collider may sit over it.
	var surface := Vector3(point.x, sample.height_m, point.z)
	var above_bank := Vector3(point.x, _shore.global_position.y, point.z)
	var ray := PhysicsRayQueryParameters3D.create(above_bank, surface, _opening.mother.obstacle_mask)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _read_bite_result() -> void:
	var result: Dictionary = _opening.combat.last_result
	var id := int(result.get("attack_id", 0))
	if id <= _seen_attack_id:
		return
	_seen_attack_id = id
	var hit: bool = result.hits > 0 and tegu.accepted_attack_id == id
	if not _flow.report(_flow.ticket(), &"tegu_hit", StringName("whitewood/bite/%d" % id), hit) or not hit:
		return
	_regroup_speed_mps = juvenile_swim_speed_mps
	flanks.begin_withdrawal()
	report_tegu_alarm(tegu, &"whitewood/lead_killed", false)


func _advance_retreat(delta: float) -> void:
	if flanks.advance_withdrawal(delta, _dropout_home.origin, alarm_distance_m):
		_report(&"tegu_withdrawn", &"whitewood/flanks_exited")


func report_tegu_alarm(actor: Node3D, id: StringName, active: bool) -> bool:
	var point := dropout.global_position if active else _dropout_home.origin
	return _opening.report_juvenile_danger(_flow.ticket(), id, dropout, actor,
		point, active, "白木旁的小家伙")


func _within_bite_prompt() -> bool:
	var offset := _target_offset()
	var mother = _opening.mother
	var facing: Vector3 = -mother.global_basis.z
	return offset.length() <= _bite_stop_distance() and facing.dot(offset.normalized()) >= cos(mother.turn_intent_threshold)


func _bite_stop_distance() -> float:
	var toward_mother: Vector3 = tegu.global_basis.inverse() * -_target_offset().normalized()
	var edge := _tegu_bounds.get_center().dot(toward_mother) + (_tegu_bounds.size * 0.5).dot(toward_mother.abs())
	return _mother_front_m + edge + bite_gap_m


func _target_offset() -> Vector3:
	return (tegu.global_position - _opening.mother.global_position).slide(Vector3.UP)


func _report(result: StringName, id: StringName) -> void:
	_flow.report(_flow.ticket(), result, id)


func _slot(index: int) -> Node3D:
	return _calibration_group.get_child(index) as Node3D


func regrouped_juveniles() -> Array[MeshInstance3D]:
	var group := _shoal_juveniles.duplicate()
	group.append(dropout)
	return group


func face_group_at(point: Vector3) -> Vector3:
	var group := regrouped_juveniles()
	var center := Vector3.ZERO
	for juvenile in group:
		_face(juvenile, point - juvenile.global_position)
		center += juvenile.global_position
	return center / group.size()


func _face(juvenile: Node3D, heading: Vector3) -> void:
	juvenile.rotation.y = atan2(-heading.x, -heading.z)


func _swim_home(delta: float) -> bool:
	var destination := _regroup.global_position
	var direction := destination - dropout.global_position
	if direction.is_zero_approx():
		return true
	var turn := deg_to_rad(float(_opening.downstream.guard.juvenile_group.turn_speed_degrees_per_sec)) * delta
	dropout.rotation.y = rotate_toward(dropout.rotation.y, atan2(-direction.x, -direction.z), turn)
	dropout.global_position = dropout.global_position.move_toward(destination, _regroup_speed_mps * delta)
	return dropout.global_position.is_equal_approx(destination)


func _add_juvenile_visual(anchor: MeshInstance3D) -> Node3D:
	var visual := JuvenileVisual.instantiate()
	anchor.add_child(visual)
	visual.set_enabled(true, false)
	return visual
