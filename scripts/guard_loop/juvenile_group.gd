extends Node
## Cross-water steering. Local movement belongs to each member of the shoal.

const WaterRoam = preload("res://scripts/guard_loop/juvenile_water_roam.gd")
const Shoal = preload("res://scripts/guard_loop/juvenile_shoal.gd")
const SWIM_SPEED_LIMIT_MPS := 0.42
const ARRIVAL_GRAPH_CELLS_PER_TICK := 8

@export var swim_speed_mps: float = SWIM_SPEED_LIMIT_MPS
@export var swim_accel_mps2: float = 0.32
@export var turn_speed_degrees_per_sec: float = 65.0
@export var swim_seconds := Vector2(8.0, 20.0)
@export var pause_seconds := Vector2(1.5, 4.5)
@export var slow_pace_ratio: float = 0.48
@export var pace_period_s: float = 7.5
@export var curve_degrees: float = 9.0
@export var corner_lookahead_m: float = 0.70
@export var member_radius_m: float = 2.5
@export var member_activity_seconds := Vector2(3.0, 8.0)
@export var passage_probe_m: float = 2.0
@export var alarm_wander_radius_m: float = 0.15

var _map
var _mother: Node3D
var _juveniles: Array[Node3D]
var _shapes: Array[CylinderShape3D] = []
var _clearance_offsets := PackedVector3Array()
var _minimum_member_radius := 0.0
var _travel_center := Vector3.ZERO
var _shoal := Shoal.new()
var _rng := RandomNumberGenerator.new()
var _roam := WaterRoam.new()
var _preparing_roam := false
var _route := PackedVector3Array()
var _route_index := 0
var _route_mother := Vector3.ZERO
var _yaw := 0.0
var _speed_mps := 0.0
var _phase := 0.0
var _swim_remaining := -1.0
var _rest_remaining := 0.0
var _alarm_frozen := false
var _alarm_gathering := false
var _alarm_center := Vector3.ZERO
var _approach_radius := -1.0
var _approach_settled := false
var _respite_circle := false
var _mother_clearance := AABB()


func bind(map, mother: Node3D, juveniles: Array[Node3D], mother_clearance: AABB, prepare_roam := false) -> void:
	_map = map
	_mother = mother
	_juveniles = juveniles
	_mother_clearance = mother_clearance
	_rng.randomize()
	_travel_center = _center()
	if not juveniles.is_empty():
		_yaw = juveniles[0].global_rotation.y
	var positions := PackedVector3Array()
	for juvenile in juveniles:
		positions.append(juvenile.global_position)
	_set_formation(juveniles, positions, _travel_center)
	_shoal.bind(map, juveniles, _shapes, _clearance_offsets, _rng)
	_preparing_roam = prepare_roam and not positions.is_empty()
	if _preparing_roam:
		_roam.begin_graph(_travel_center)


func _set_formation(juveniles: Array[Node3D], positions: PackedVector3Array, center: Vector3) -> void:
	_clearance_offsets.clear()
	_shapes.clear()
	_minimum_member_radius = 0.0
	for index in juveniles.size():
		var offset := positions[index] - center
		_clearance_offsets.append(offset)
		_minimum_member_radius = maxf(_minimum_member_radius, offset.length())
		var juvenile := juveniles[index]
		var bounds := (juvenile as MeshInstance3D).get_aabb().size * juvenile.global_basis.get_scale()
		# Keep enough clearance for the body to turn after entering a bend.
		var shape := CylinderShape3D.new()
		shape.radius = Vector2(bounds.x, bounds.z).length() * 0.5
		shape.height = bounds.y
		_shapes.append(shape)


func set_alarm_frozen(frozen: bool, gather := false) -> void:
	if _alarm_gathering and not frozen:
		_travel_center = _center()
		_route.clear()
		_shoal.end_alarm_gather()
	_alarm_frozen = frozen
	_alarm_gathering = frozen and gather
	if frozen:
		_speed_mps = 0.0
		_shoal.freeze()
	if _alarm_gathering:
		_alarm_center = _center()
		_shoal.begin_alarm_gather(_alarm_center, effective_member_radius(), maxf(0.0, alarm_wander_radius_m))


func is_alarm_frozen() -> bool:
	return _alarm_frozen


func is_mother_near(radius: float, include_circle := false) -> bool:
	if _juveniles.is_empty():
		return false
	var center := _center()
	return _horizontal_offset(center, _mother.global_position).length() <= radius \
		or (include_circle and _respite_circle and _horizontal_offset(center, _circle_center()).length() <= radius)


func set_respite_circle(enabled: bool) -> void:
	if enabled == _respite_circle:
		return
	_respite_circle = enabled
	set_safe_approach(false)
	_travel_center = _center()
	_route.clear()
	_speed_mps = 0.0
	_shoal.reset_respite_circle()


func _circle_center() -> Vector3:
	return _mother.global_transform * _mother_clearance.get_center()


func set_safe_approach(enabled: bool, stop_radius_m: float = 0.0) -> void:
	if enabled != (_approach_radius >= 0.0):
		_route.clear()
		_rest_remaining = 0.0
		_swim_remaining = -1.0
		_speed_mps = 0.0
		_approach_settled = false
	_approach_radius = maxf(0.0, stop_radius_m) if enabled else -1.0


func is_gathered() -> bool:
	return _approach_settled and _shoal.compact \
		and _shoal.allows_travel(_travel_center, _travel_center, effective_member_radius())


func teleport_near_mother() -> bool:
	if _juveniles.is_empty():
		return false
	var body_radius := Vector2(_mother_clearance.size.x, _mother_clearance.size.z).length() * 0.5
	var formation_radius := 0.0
	for index in _juveniles.size():
		formation_radius = maxf(formation_radius,
			_clearance_offsets[index].slide(Vector3.UP).length() + _shapes[index].radius)
	var near := body_radius + formation_radius + Shoal.PEER_BUFFER_M
	var origin := _circle_center()
	origin.y = _travel_center.y
	var side := Vector3.RIGHT.rotated(Vector3.UP, _mother.global_rotation.y)
	var headings := _juveniles.size() * 2
	for distance: float in [near, near + effective_member_radius()]:
		for index in headings:
			var center := origin + side.rotated(Vector3.UP, TAU * index / headings) * distance
			if _can_place_formation(center):
				_place_formation(center)
				return true
	return false


func _can_place_formation(center: Vector3) -> bool:
	for index in _juveniles.size():
		var point := center + _clearance_offsets[index]
		if not _map.can_swim_step(point, Vector3.ZERO, Basis.IDENTITY, _shapes[index]):
			return false
	return true


func _place_formation(center: Vector3) -> void:
	for index in _juveniles.size():
		_juveniles[index].global_position = center + _clearance_offsets[index]
		_juveniles[index].reset_physics_interpolation()
	_travel_center = center
	_route.clear()
	_speed_mps = 0.0
	_swim_remaining = -1.0
	_rest_remaining = 0.0
	_approach_settled = false
	_shoal.reset_respite_circle()
	if _alarm_gathering:
		set_alarm_frozen(true, true)


func advance(delta: float) -> void:
	if _juveniles.is_empty() or delta <= 0.0:
		return
	var radius := effective_member_radius()
	var cap := clampf(swim_speed_mps, 0.0, SWIM_SPEED_LIMIT_MPS)
	var acceleration := maxf(0.0, swim_accel_mps2)
	var turn := deg_to_rad(maxf(0.0, turn_speed_degrees_per_sec))
	if _alarm_frozen:
		if _alarm_gathering:
			_shoal.advance_alarm_gather(_alarm_center, radius, cap, acceleration, turn,
				member_activity_seconds, pause_seconds, delta)
		return
	if _respite_circle:
		advance_reunion_circle(_shoal, _mother, _mother_clearance, _center(), radius, delta)
		return
	_advance_route(delta)
	_shoal.advance(_travel_center, radius, cap, acceleration, turn, member_activity_seconds, pause_seconds, delta)


func advance_reunion_circle(shoal: Shoal, mother: Node3D, clearance: AABB,
		center: Vector3, radius: float, delta: float) -> void:
	var body_radius := Vector2(clearance.size.x, clearance.size.z).length() * 0.5
	var pose := Transform3D(Basis(Vector3.UP, mother.global_rotation.y), mother.global_transform * clearance.get_center())
	shoal.advance_respite_circle(pose, body_radius, maxf(0.0, corner_lookahead_m), pace_period_s,
		center, radius, clampf(swim_speed_mps, 0.0, SWIM_SPEED_LIMIT_MPS),
		maxf(0.0, swim_accel_mps2), deg_to_rad(maxf(0.0, turn_speed_degrees_per_sec)), delta)


func effective_member_radius() -> float:
	return maxf(member_radius_m, _minimum_member_radius)


func _advance_route(delta: float) -> void:
	if _preparing_roam:
		_roam.build_graph_step(_clear_between, ARRIVAL_GRAPH_CELLS_PER_TICK)
		_preparing_roam = _roam.is_building()
		if _preparing_roam:
			return
	var center := _travel_center
	var acceleration := maxf(0.0, swim_accel_mps2)
	var speed_limit := clampf(swim_speed_mps, 0.0, SWIM_SPEED_LIMIT_MPS)
	if _approach_radius >= 0.0:
		_shoal.prepare_passage(center, Vector3.ZERO, effective_member_radius(), true)
		var approach := _horizontal_offset(center, _mother.global_position)
		var distance := maxf(0.0, approach.length() - _approach_radius)
		_approach_settled = distance <= Shoal.PASSAGE_READY_M
		if distance > 0.0:
			var speed := minf(speed_limit, sqrt(2.0 * acceleration * distance))
			if not _steer(center, approach, distance, speed, 0.0, delta):
				_approach_settled = true
		else:
			_speed_mps = 0.0
		return
	if _rest_remaining > 0.0:
		_rest_remaining = maxf(0.0, _rest_remaining - delta)
		return
	if _swim_remaining < 0.0:
		_swim_remaining = _sample_seconds(swim_seconds)
	_roam.note_position(center)
	var direction := _guidance(center)
	if direction.is_zero_approx() and not _route.is_empty():
		direction = _guidance(center)
	if direction.is_zero_approx():
		_begin_rest()
		return
	if pace_period_s > 0.0:
		_phase = fposmod(_phase + TAU * delta / pace_period_s, TAU)
	_swim_remaining = maxf(0.0, _swim_remaining - delta)
	var pace := lerpf(clampf(slow_pace_ratio, 0.0, 1.0), 1.0, (1.0 + sin(_phase)) * 0.5)
	var speed := minf(speed_limit * pace, acceleration * _swim_remaining)
	var curve := deg_to_rad(curve_degrees) * cos(_phase)
	if not _steer(center, direction, direction.length(), speed, curve, delta):
		_route.clear()
	if _swim_remaining <= 0.0 and is_zero_approx(_speed_mps):
		_begin_rest()


func _guidance(center: Vector3) -> Vector3:
	var mother := _mother.global_position
	var mother_moved := _horizontal_offset(_route_mother, mother).length() >= WaterRoam.MOTHER_BIAS_RANGE_M
	if _route_index >= _route.size() or mother_moved:
		_route = _roam.route_from(center, mother, _clear_between, _rng)
		_route_index = 0
		_route_mother = mother
	while _route_index < _route.size():
		var offset := _horizontal_offset(center, _route[_route_index])
		if offset.is_zero_approx():
			_route_index += 1
			continue
		if _route_index + 1 < _route.size() and offset.length() < corner_lookahead_m:
			if _clear_between(center, _route[_route_index + 1]):
				_route_index += 1
				continue
		return offset
	return Vector3.ZERO


func _steer(center: Vector3, direction: Vector3, distance: float, desired_speed: float,
		curve: float, delta: float) -> bool:
	var target_yaw := atan2(-direction.x, -direction.z)
	var max_turn := deg_to_rad(maxf(0.0, turn_speed_degrees_per_sec)) * delta
	var curve_weight := clampf(distance / maxf(corner_lookahead_m, 0.001) - 1.0, 0.0, 1.0)
	var next_yaw := rotate_toward(_yaw, target_yaw + curve * curve_weight, max_turn)
	if _try_step(center, next_yaw, target_yaw, distance, desired_speed, delta):
		return true
	next_yaw = rotate_toward(_yaw, target_yaw, max_turn)
	if _try_step(center, next_yaw, target_yaw, distance, desired_speed, delta):
		return true
	if not is_equal_approx(next_yaw, _yaw) and _try_step(center, next_yaw, target_yaw, 0.0, 0.0, delta):
		return true
	_speed_mps = 0.0
	return false


func _try_step(center: Vector3, yaw: float, target_yaw: float, distance: float,
		desired_speed: float, delta: float) -> bool:
	var facing := Basis(Vector3.UP, yaw)
	var alignment := maxf(0.0, cos(angle_difference(yaw, target_yaw)))
	var speed := move_toward(_speed_mps, desired_speed * alignment, maxf(0.0, swim_accel_mps2) * delta)
	var next_center := center - facing.z * minf(distance, speed * delta)
	if next_center == center and is_equal_approx(yaw, _yaw):
		_speed_mps = speed
		return true
	for index in _juveniles.size():
		var at := center + _clearance_offsets[index]
		var target := next_center + _clearance_offsets[index]
		if not _map.can_swim_step(at, target - at, facing, _shapes[index]):
			return false
	_yaw = yaw
	var radius := effective_member_radius()
	_shoal.prepare_passage(center, -facing.z * maxf(0.0, passage_probe_m), radius, _approach_radius >= 0.0)
	if not _shoal.allows_travel(center, next_center, radius):
		_speed_mps = 0.0
		return true
	_speed_mps = speed
	_travel_center = next_center
	return true


func _clear_between(from: Vector3, to: Vector3) -> bool:
	var motion := _horizontal_offset(from, to)
	if motion.is_zero_approx():
		return true
	var facing := Basis.looking_at(motion)
	for index in _clearance_offsets.size():
		var at := from + _clearance_offsets[index]
		if not _map.can_swim_step(at, Vector3.ZERO, facing, _shapes[index]):
			return false
		if not _map.can_swim_step(at, motion, facing, _shapes[index]):
			return false
	return true


func _begin_rest() -> void:
	_speed_mps = 0.0
	_swim_remaining = -1.0
	_rest_remaining = _sample_seconds(pause_seconds)


func _sample_seconds(bounds: Vector2) -> float:
	return maxf(0.0, _rng.randf_range(minf(bounds.x, bounds.y), maxf(bounds.x, bounds.y)))


func _horizontal_offset(from: Vector3, to: Vector3) -> Vector3:
	return (to - from).slide(Vector3.UP)


func _center() -> Vector3:
	return center_of(_juveniles)


static func center_of(juveniles: Array[Node3D]) -> Vector3:
	var sum := Vector3.ZERO
	for juvenile in juveniles:
		sum += juvenile.global_position
	return sum / maxi(1, juveniles.size())
