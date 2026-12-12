extends Node3D
## Joins the authored river and the guard terrain in the opening's world.

const Flow = preload("res://scripts/opening/opening_flow.gd")

@export var guard_scene: PackedScene
@export var opening_inlet: Rect2
@export var shore_openings: Array[NodePath]

@onready var _origin: Marker3D = $GuardTerrainOrigin
@onready var _outlet: StaticBody3D = $"../Bay/Terrain/OutletEnd"
@onready var _downstream: Path3D = $"../Bay/Routes/Downstream"
@onready var _closed_outlet_layer := _outlet.collision_layer
@onready var _river_visuals = $RiverVisuals

var guard
var _opening
var _channel := Curve3D.new()
var _group: Array[MeshInstance3D] = []
var _guides := PackedVector3Array()
var _front_m := 0.0
var _reach_m := 0.0
var _seam_z := 0.0
var _guard_queued := false


func bind(opening) -> void:
	var seam := _prepare_guard(opening)
	_join_river(seam, _attach_guard())


func bind_staged(opening) -> void:
	var seam := _prepare_guard(opening)
	await get_tree().process_frame
	var river_backdrop := _attach_guard()
	await get_tree().process_frame
	await guard.finish_staged_opening()
	await get_tree().process_frame
	_join_river(seam, river_backdrop)


func _prepare_guard(opening) -> Vector3:
	_opening = opening
	guard = guard_scene.instantiate()
	guard.name = "GuardReach"
	guard.get_node("GuardMap").connected_inlet = opening_inlet
	for path in shore_openings:
		guard.get_node(path).free()
	# The standalone preview floor is a flat slab above the connected riverbed.
	guard.get_node("Ground").hide()
	guard.prepare_embedded(opening)
	# Keep world-space encounter actors under an unrotated round root.
	for child in guard.get_children():
		if child is Node3D:
			child.transform = _origin.transform * child.transform
	var opening_surface: MeshInstance3D = opening.get_node("Bay/Water/Surface")
	_seam_z = opening.water.global_position.z + opening.water.size_m.y * 0.5
	var seam := Vector3(_origin.global_position.x, opening_surface.global_position.y, _seam_z)
	_river_visuals.arrange_forest(guard.get_node("TerrainRoot"), opening.to_local(seam))
	return seam


func _attach_guard() -> Color:
	_opening.add_child(guard)
	return _opening.camera_rig.camera.environment.background_color


func _join_river(seam: Vector3, river_backdrop: Color) -> void:
	_river_visuals.build(_opening.get_node("Bay/Water/Surface"), guard.map.water_plane,
		_opening.get_node("Bay/Terrain"), _opening.get_node("Bay/Props"), seam, river_backdrop)
	for index in _downstream.curve.point_count:
		_channel.add_point(_downstream.to_global(_downstream.curve.get_point_position(index)))
	var entry: Vector3 = guard.get_node("OpeningArrival").global_position
	entry.y = _channel.get_point_position(_channel.point_count - 1).y
	_channel.add_point(entry)
	_reach_m = _channel.get_baked_length()


func departure_open() -> bool:
	return not _group.is_empty()


func open_outlet() -> void:
	if departure_open():
		return
	_outlet.collision_layer = 0
	_group = _opening.rescue.regrouped_juveniles()
	for juvenile in _group:
		_guides.append(juvenile.global_position)
	_opening.mother._motor.enable_connected_swim()
	guard.begin_river()


func reset() -> void:
	_outlet.collision_layer = _closed_outlet_layer
	if departure_open():
		_opening.mother._motor.disable_connected_swim()
	guard.encounter_clock.cancel_initial_countdowns()
	guard.reset_river()
	_group.clear()
	_guides.clear()
	_front_m = 0.0
	_guard_queued = false


func is_guard_water(point: Vector3) -> bool:
	return point.z > _seam_z and guard.map.can_swim_at(point)


func beyond_opening(point: Vector3) -> bool:
	return point.z > _seam_z


func stage_guard_preview() -> void:
	var entry: Marker3D = guard.get_node("OpeningArrival")
	var pose := entry.global_transform
	var motor = _opening.mother._motor
	pose.origin.y = motor._water_probe.settings.float_center_y(
		guard.map.water_plane.global_position.y, motor.body.profile.body_size_m.y)
	motor.reset_main_at(pose)
	_front_m = _reach_m
	for index in _group.size():
		_group[index].global_position = _juvenile_target(index, _reach_m)
	guard.reset_juvenile_samples()
	update_view()
	_opening.camera_rig._snap()
	_guard_queued = true
	_activate_guard(_opening.flow.ticket())


func update_view() -> void:
	var distance := _channel.get_closest_offset(_opening.mother.global_position)
	guard.blend_river_view(smoothstep(0.0, _reach_m, distance))


func _juvenile_surface(point: Vector3) -> Dictionary:
	return guard.map.surface_at(point) if beyond_opening(point) else _opening.water.column_surface_at(point)


func advance(delta: float) -> void:
	if _guard_queued:
		return
	update_view()
	if _front_m <= 0.0 and _opening.opening_juveniles.advance_reunion(delta):
		for index in _group.size():
			_guides[index] = _group[index].global_position
		guard._sample_juvenile_water(delta, _juvenile_surface)
		return
	var mother_position: Vector3 = _opening.mother.global_position
	var gap: float = _opening.escort.follow_gap_m
	var progress := _channel.get_closest_offset(mother_position)
	var arrival := _channel.sample_baked(_reach_m)
	var mother_arrived := mother_position.z >= arrival.z and is_guard_water(mother_position)
	var front_target := _reach_m if mother_arrived else maxf(0.0, progress - gap)
	# A pause lets the shoal catch up. It does not send swimmers back up the channel.
	var step: float = _opening.escort.swim_speed_mps * delta
	_front_m = move_toward(_front_m, maxf(_front_m, front_target), step)
	if _front_m > 0.0:
		for index in _guides.size():
			if _group[index].global_position.distance_to(_guides[index]) <= gap:
				_guides[index] = _guides[index].move_toward(_juvenile_target(index, _front_m), step)
	_opening.opening_juveniles.advance_guided(_group, _guides, step, delta, true)
	var arrived := mother_arrived and is_equal_approx(_front_m, _reach_m)
	var tail_setback: float = _opening.escort.JUVENILE_FORMATION[_group.size() - 1].x * gap
	var tail_arrival := _reach_m - tail_setback - gap
	for juvenile in _group:
		arrived = arrived and is_guard_water(juvenile.global_position) \
			and _channel.get_closest_offset(juvenile.global_position) >= tail_arrival
	guard._sample_juvenile_water(delta, _juvenile_surface)
	if arrived and _opening.flow.beat == Flow.Beat.COMPLETE:
		_guard_queued = true
		_activate_guard.call_deferred(_opening.flow.ticket())


func _juvenile_target(index: int, front_m: float) -> Vector3:
	var slot: Vector2 = _opening.escort.JUVENILE_FORMATION[index]
	var gap: float = _opening.escort.follow_gap_m
	var offset := maxf(0.0, front_m - gap * slot.x)
	var target := _channel.sample_baked(offset)
	var ahead := _channel.sample_baked(minf(_reach_m, offset + gap))
	var behind := _channel.sample_baked(maxf(0.0, offset - gap))
	var forward := (ahead - behind).normalized()
	target += forward.cross(Vector3.UP) * gap * slot.y
	target.y = _group[index].global_position.y
	return target


func _activate_guard(ticket: Vector3i) -> void:
	if not _guard_queued or _opening.flow.ticket() != ticket:
		return
	_opening.open_encounter_area(_channel)
