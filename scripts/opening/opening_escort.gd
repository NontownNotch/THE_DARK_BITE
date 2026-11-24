extends Node
## Opening-only escort along the bay's existing water route.

const Flow = preload("res://scripts/opening/opening_flow.gd")
# Setback and lateral offset, in multiples of the follow gap, from leader to tail.
const JUVENILE_FORMATION := [Vector2(0.0, -0.15), Vector2(0.32, 0.48),
	Vector2(0.85, -0.52), Vector2(1.45, 0.52), Vector2(2.18, -0.24)]

@export var swim_speed_mps := 5.0
@export var follow_gap_m := 2.0
@export var camera_extra_arm_m := 3.0
@export_range(0.0, 0.25, 0.01) var formation_weave_ratio := 0.10

@onready var _route: Path3D = $"../Bay/Routes/Juveniles"
@onready var _refuge_bed: CSGPolygon3D = $"../Bay/Terrain/RefugeBed"
@onready var _refuge: Marker3D = $"../Bay/Marks/Refuge"
@onready var _bypass_entrance: Marker3D = $"../Bay/Marks/BypassEntrance"
@onready var _cave_cut: CSGPolygon3D = $"../Bay/Terrain/MudBank/CaveCut"

var _opening
var _jaguar
var _edge_id := 0
var _group: Array[MeshInstance3D] = []
var _progress_m := PackedFloat32Array()
var _settled: Array[bool] = []
var _finish_m := 0.0
var _approach_curve: Curve3D
var _approach_end_m := 0.0
var _departure_elapsed := 0.0
var _camera_profile: Vector3
var _cave_block: StaticBody3D
var at_bypass_controls := false
var arrived_count := 0


func bind(opening) -> void:
	_opening = opening
	_jaguar = opening.counter.jaguar
	_camera_profile = opening.camera_rig.default_profile
	_finish_m = _route.curve.get_baked_length()
	_approach_curve = _route.curve.duplicate() as Curve3D
	_approach_curve.add_point(_route.to_local(_bypass_entrance.global_position))
	_approach_end_m = _approach_curve.get_baked_length()
	opening.splash.targets.append(_jaguar)
	_jaguar.attack.attack_resolved.connect(_on_pursuit_attack)
	_install_cave_block()
	opening.flow.gate_changed.connect(_update_cave_access)


func _install_cave_block() -> void:
	_cave_block = StaticBody3D.new()
	_cave_block.name = "EscortCaveBlock"
	_cave_block.collision_layer = 0
	_cave_block.collision_mask = 0
	add_child(_cave_block)
	_cave_block.global_transform = _cave_cut.global_transform
	# Fill the exact carved volume so the same block covers both entrances.
	for polygon in Geometry2D.decompose_polygon_in_convex(_cave_cut.polygon):
		var points := PackedVector3Array()
		for vertex in polygon:
			points.append(Vector3(vertex.x, vertex.y, 0.0))
			points.append(Vector3(vertex.x, vertex.y, -_cave_cut.depth))
		var prism := ConvexPolygonShape3D.new()
		prism.points = points
		var collision := CollisionShape3D.new()
		collision.shape = prism
		_cave_block.add_child(collision)


func _update_cave_access(_ticket: Vector3i, _prompt: String) -> void:
	var bank := _cave_cut.get_parent() as CSGPolygon3D
	_cave_block.collision_layer = bank.collision_layer if _opening.flow.beat == Flow.Beat.ESCORT else 0


func reset() -> void:
	_group.clear()
	_progress_m.clear()
	_settled.clear()
	_departure_elapsed = 0.0
	arrived_count = 0
	at_bypass_controls = false
	_opening.camera_rig.default_profile = _camera_profile


func stage_preview() -> void:
	_begin_swimming()


func stage_at_refuge() -> void:
	var group: Array[MeshInstance3D] = _opening.rescue.regrouped_juveniles()
	for index in group.size():
		var slot: float = _finish_m - follow_gap_m * JUVENILE_FORMATION[index].x
		var juvenile := group[index]
		juvenile.global_position = _juvenile_point(slot, slot, index, group.size())
		juvenile.position.y -= juvenile.get_aabb().size.y * 0.5
		juvenile.get_node("JuvenileVisual").show_alarm(false)


func steer(intent: Dictionary, delta: float, auto_to_bypass := false) -> Dictionary:
	var beat: int = _opening.flow.beat
	var active_ambush := beat == Flow.Beat.AMBUSH and at_bypass_controls
	var splash_available := beat in [Flow.Beat.SPLASH, Flow.Beat.ESCORT] or active_ambush
	_jaguar.splash_enabled = splash_available and (not active_ambush or _opening.flow.expected() == &"jaguar_ambush_hit")
	if beat < Flow.Beat.SPLASH:
		return intent
	var result := intent.duplicate()
	result.splash_escape = splash_available and intent.get("splash_escape", false)
	if beat == Flow.Beat.SPLASH:
		result.attack_pressed = false
	elif beat == Flow.Beat.ESCORT:
		_steer_downstream(result, delta, _route.curve, _project(_refuge.global_position))
	elif beat == Flow.Beat.AMBUSH:
		if at_bypass_controls:
			return result
		result.forward = 1.0 if auto_to_bypass and intent.source != "unfocused" else 0.0
		result.quick_turn_pressed = false
		result.attack_pressed = false
		_steer_downstream(result, delta, _approach_curve, _approach_limit())
	return result


func _approach_limit() -> float:
	# The staging reach stops the leading edge of the body short of the junction.
	var mother = _opening.mother
	var front_corner := Vector2(_opening.mother_body_z_bounds_m.x, mother._body_shape.size.x * 0.5)
	return _approach_end_m - front_corner.length() - mother.collision_margin


func at_bypass_junction() -> bool:
	var mother = _opening.mother
	var limit := _approach_limit()
	var local := _route.to_local(mother.global_position)
	var offset := _approach_curve.sample_baked(limit) - local
	var progress := _approach_curve.get_closest_offset(local)
	return limit - progress <= mother.collision_margin and offset.slide(Vector3.UP).length() <= mother._body_shape.size.x * 0.5


func _steer_downstream(intent: Dictionary, delta: float, curve: Curve3D, limit: float) -> void:
	var forward := float(intent.forward)
	intent.forward = 0.0
	intent.turn = 0.0
	intent.side = 0
	intent.dash_pressed = false
	if is_zero_approx(forward) or intent.get("quick_turn_pressed", false):
		return
	var mother = _opening.mother
	var position: Vector3 = mother.global_position
	var progress := curve.get_closest_offset(_route.to_local(position))
	var look_ahead := follow_gap_m
	if curve == _route.curve and forward > 0.0:
		# Aim farther downstream from the shallows so forward never requests a sideways entry.
		var center := _route.to_global(curve.sample_baked(progress))
		look_ahead += (center - position).slide(Vector3.UP).length()
	var next := _route.to_global(curve.sample_baked(progress + look_ahead))
	var offset := (next - position).slide(Vector3.UP)
	if offset.is_zero_approx():
		return
	var yaw_error := angle_difference(mother.global_rotation.y, atan2(-offset.x, -offset.z))
	intent.turn = clampf(-yaw_error, -1.0, 1.0)
	var alignment := maxf(0.0, cos(yaw_error))
	if forward < 0.0:
		intent.forward = forward * alignment
		return
	var room := limit - progress
	var travel := maxf(mother.continuous_speed_limit_mps() * delta, mother.collision_margin)
	intent.forward = minf(forward, clampf(room / travel, 0.0, 1.0)) * alignment


func advance(intent: Dictionary, was_pending: bool, delta: float) -> void:
	var beat: int = _opening.flow.beat
	if beat not in [Flow.Beat.SPLASH, Flow.Beat.ESCORT]:
		return
	_jaguar.watch_escort(_opening.counter._group_center, delta, _opening.noise.current_time(), beat == Flow.Beat.ESCORT)
	if beat == Flow.Beat.SPLASH:
		_check_splash(intent.get("splash_escape", false), was_pending)
	if _opening.flow.beat == Flow.Beat.ESCORT:
		_advance_group(delta)


func _on_pursuit_attack(result: Dictionary) -> void:
	if _opening.flow.beat != Flow.Beat.ESCORT or result.hits == 0:
		return
	if _opening._bite_available:
		_opening.bite.show_jaguar_contact(_jaguar.global_position)
	_opening.feedback.emit_event("attack_weak")


func _check_splash(pressed: bool, was_pending: bool) -> void:
	var splash = _opening.splash
	if splash.pending:
		return
	var released: bool = was_pending and splash.reason == "released"
	var flow = _opening.flow
	if released and splash.hit_target == str(_jaguar.name) and _jaguar.senses.visual_interference > 0.0:
		if flow.report(flow.ticket(), &"jaguar_sight_disrupted", &"escort/confirmed_splash"):
			_begin_swimming()
		return
	var left_water: bool = was_pending and splash.reason == "left_water"
	var rejected_press: bool = pressed and splash.reason in ["not_water", "cooldown"]
	if released or left_water or rejected_press:
		_edge_id += 1
		flow.report(flow.ticket(), &"jaguar_sight_disrupted", StringName("escort/splash_miss/%d" % _edge_id), false)


func _begin_swimming() -> void:
	_group = _opening.rescue.regrouped_juveniles()
	_group.sort_custom(func(a: Node3D, b: Node3D) -> bool:
		return _project(a.global_position) > _project(b.global_position))
	for juvenile in _group:
		_progress_m.append(_project(juvenile.global_position))
		_settled.append(false)
	var wider := _camera_profile
	wider.x += camera_extra_arm_m
	_opening.camera_rig.default_profile = wider


func _advance_group(delta: float) -> void:
	if swim_speed_mps <= 0.0:
		return
	_departure_elapsed += delta
	for index in _group.size():
		var formation: Vector2 = JUVENILE_FORMATION[index]
		var setback := follow_gap_m * formation.x
		if _settled[index] or _departure_elapsed < setback / swim_speed_mps:
			continue
		var slot := _finish_m - setback
		var underway := _docking_weight(_progress_m[index], slot)
		var step := swim_speed_mps * lerpf(0.5, 1.0, underway) * delta
		var juvenile := _group[index]
		var join := _juvenile_point(_progress_m[index], slot, index, _group.size())
		if juvenile.global_position.distance_to(join) <= step:
			_progress_m[index] = move_toward(_progress_m[index], slot, step)
		var target := _juvenile_point(_progress_m[index], slot, index, _group.size())
		var offset := target - juvenile.global_position
		if not offset.slide(Vector3.UP).is_zero_approx():
			juvenile.rotation.y = atan2(-offset.x, -offset.z)
		juvenile.global_position = juvenile.global_position.move_toward(target, step)
		if not is_equal_approx(_progress_m[index], slot) or not juvenile.global_position.is_equal_approx(target) or not _in_refuge(target):
			continue
		_settled[index] = true
		arrived_count += 1
	if arrived_count != _group.size() or not _in_refuge(_opening.mother.global_position):
		return
	if _opening.flow.report(_opening.flow.ticket(), &"all_juveniles_in_refuge", &"escort/physical_arrival"):
		_opening.care_position = _refuge.global_position
		for juvenile in _group:
			juvenile.get_node("JuvenileVisual").show_alarm(false)
			juvenile.position.y -= juvenile.get_aabb().size.y * 0.5
		_opening.camera_rig.default_profile = _camera_profile


func _project(point: Vector3) -> float:
	return _route.curve.get_closest_offset(_route.to_local(point))


func _point(progress: float) -> Vector3:
	return _route.to_global(_route.curve.sample_baked(progress))


func _docking_weight(progress: float, slot: float) -> float:
	return smoothstep(0.0, maxf(follow_gap_m, _opening.mother.collision_margin), slot - progress)


func _juvenile_point(progress: float, slot: float, index: int, group_size: int) -> Vector3:
	var before := _point(maxf(0.0, progress - follow_gap_m))
	var after := _point(minf(_finish_m, progress + follow_gap_m))
	var across := (after - before).cross(Vector3.UP).normalized()
	var wavelength := maxf(follow_gap_m * (group_size + 1), _opening.mother.collision_margin)
	var phase := TAU * (progress / wavelength + float(index) / group_size)
	var weave := sin(phase) * formation_weave_ratio * _docking_weight(progress, slot)
	return _point(progress) + across * follow_gap_m * (JUVENILE_FORMATION[index].y + weave)


func _in_refuge(point: Vector3) -> bool:
	var local := _refuge_bed.to_local(point)
	return Geometry2D.is_point_in_polygon(Vector2(local.x, local.y), _refuge_bed.polygon) and wet_at(point)


func wet_at(point: Vector3) -> bool:
	var sample: Dictionary = _opening.water.sample_at(point)
	if not sample.get("bottom_known", false) or float(sample.depth_m) <= 0.0:
		return false
	# The bed extends under the bank. Check for solid land above the waterline.
	var margin: float = _opening.mother.collision_margin
	var top := Vector3(point.x, maxf(point.y, sample.height_m) + _opening.mother._body_shape.size.y, point.z)
	var bottom := Vector3(point.x, sample.height_m - margin, point.z)
	var query := PhysicsRayQueryParameters3D.create(top, bottom, _opening.mother.obstacle_mask)
	return _opening.water.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
