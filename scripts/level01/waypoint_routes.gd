extends Node3D
## Local waypoint adapter. Coordinates come from the authored terrain, never rebuild it.

@export var disabled_routes: PackedStringArray = []
@export var attachment_distance: float = 4.0
@export_flags_3d_physics var obstacle_mask: int = 1
@export var jaguar_radius: float = 0.4
@export var jaguar_height: float = 0.9
@export var jaguar_max_slope: float = 0.8
@export var jaguar_max_step: float = 0.4

var last_result: Dictionary = {"ok": false, "reason": "idle", "points": PackedVector3Array()}
var _points: Array[Vector3] = []
var _links: Array = []
var _keys: Dictionary = {}
var _terrain: Node3D
var debug_round: Node3D
var _space: PhysicsDirectSpaceState3D
var _shape: Shape3D
var _shape_offset := Vector3.ZERO
var _flat_cylinder := false
var _edge_cache: Dictionary = {}
var _jaguar_batch := false
var _batch_points: Array[Vector3] = []
var _cylinder_batch_shape: CylinderShape3D
var _cylinder_clearance: Dictionary = {}

func begin_jaguar_batch() -> void:
	_jaguar_batch = true
	_batch_points.clear()
	_edge_cache.clear()

func end_jaguar_batch() -> void:
	_jaguar_batch = false
	_batch_points.clear()
	_edge_cache.clear()

func begin_cylinder_batch(shape: CylinderShape3D) -> void:
	_cylinder_batch_shape = shape
	_cylinder_clearance.clear()

func end_cylinder_batch() -> void:
	_cylinder_batch_shape = null
	_cylinder_clearance.clear()

func _ready() -> void:
	if _terrain == null:
		_terrain = get_parent().get_parent().get_node("TerrainRoot")
	configure_guard_graph(_terrain)


func configure_guard_graph(terrain: Node3D) -> void:
	set_as_top_level(true)
	global_transform = Transform3D.IDENTITY
	_terrain = terrain
	_points.clear()
	_links.clear()
	_keys.clear()
	for key in ["b", "c", "g", "e", "f", "ef", "b_branch", "c_branch", "b_cross"]:
		_add_route(_terrain.get_meta("route_" + key), key)
	_add_route(PackedVector2Array([Vector2(-2,-32), Vector2(1,-32), Vector2(3,-33)]), "d_join")
	_add_route(PackedVector2Array([Vector2(18,-44), Vector2(20,-44)]), "f_join")
	_add_route(PackedVector2Array([Vector2(-6,1), Vector2(-5,0)]), "g_join")
	for route in [["home_west", Vector2(-5,0)], ["home_east", Vector2(5,0)], ["home_g", Vector2(-6,1)]]:
		_add_route(PackedVector2Array([Vector2(-0.5,5), Vector2(0,2.3), route[1]]), route[0])
	# Follow the existing sloping shore, not the raised rock landmark's nominal Y.
	_add_route(PackedVector2Array([Vector2(28,-48), Vector2(28,-47), Vector2(27,-46), Vector2(27,-45), Vector2(27,-44), Vector2(26,-44), Vector2(24,-44), Vector2(20,-44)]), "jaguar_shore")
	# The elevated sphere's surface ray catches a B root between two samples.
	# A swept east-side water detour connects G without crossing the nest zone.
	_add_route(PackedVector2Array([Vector2(-25.675,-17), Vector2(-25.075,-17), Vector2(-24.943823,-18.24585), Vector2(-25.543823,-18.24585)]), "jaguar_b_detour")
	var debug := preload("res://scripts/level01/waypoint_debug.gd").new()
	debug.name = "WaypointDebug"
	debug.round_root = debug_round
	add_child(debug)

func _add_route(line: PackedVector2Array, tag: String) -> void:
	var previous := -1
	for point in line:
		var key := Vector2(snappedf(point.x, 0.01), snappedf(point.y, 0.01))
		if not _keys.has(key):
			_keys[key] = _points.size()
			_points.append(_terrain.to_global(Vector3(point.x, 0.35, point.y)))
			_links.append([])
		var id: int = _keys[key]
		if previous >= 0 and previous != id:
			_links[previous].append([id, tag])
			_links[id].append([previous, tag])
		previous = id


func add_connected_channel(path: Curve3D) -> void:
	var line := PackedVector2Array()
	for index in path.point_count:
		var local := _terrain.to_local(path.get_point_position(index))
		line.append(Vector2(local.x, local.z))
	_add_route(line, "downstream")

func anchor(zone: String, role: String = "mother") -> Vector3:
	var names := {"A":"A_Nest", "D":"D_Reserved", "E":"E_WaterApproach", "F":"F_Rock" if role == "jaguar" else "F_Water", "G":"G_Shallow"}
	if zone == "F" and role == "mother":
		return _terrain.to_global(Vector3(20, 0.35, -44))
	var point: Vector3 = _terrain.get_node("Landmarks/" + names[zone]).global_position
	if zone == "F" and role == "jaguar":
		point += _terrain.global_basis.x # Use the east shoulder beside the landmark.
	point.y = get_parent().global_position.y if role == "mother" else _surface(point).y
	return point

func path_reachable(from: Vector3, to: Vector3, role: String = "mother") -> bool:
	return request_path(from, to, role).ok

func request_path(from: Vector3, to: Vector3, role: String = "mother", allowed: Callable = Callable()) -> Dictionary:
	return _request_path(from, to, role, allowed, null)

func request_path_with_shape(from: Vector3, to: Vector3, shape: Shape3D, allowed: Callable = Callable()) -> Dictionary:
	return _request_path(from, to, "mother", allowed, shape)

func _request_path(from: Vector3, to: Vector3, role: String, allowed: Callable, local_shape: Shape3D) -> Dictionary:
	if role not in ["mother", "jaguar"]:
		return _result(false, "unsupported_role: " + role)
	_space = get_world_3d().direct_space_state
	_shape = get_parent()._body_shape if role == "mother" else SphereShape3D.new()
	_shape_offset = get_parent()._body_shape_offset if role == "mother" else Vector3.ZERO
	_flat_cylinder = local_shape is CylinderShape3D and role == "mother"
	if role == "mother" and local_shape != null:
		_shape = local_shape
		_shape_offset = Vector3.ZERO
	if role == "jaguar":
		_shape.radius = jaguar_radius
	if not _jaguar_batch or role != "jaguar":
		_edge_cache.clear()
	# Clear open water can use a swept direct segment; never bypass a test closure.
	if disabled_routes.is_empty() and _clear(from, to, role, allowed):
		return _result(true, "direct_clear", _sample_path(PackedVector3Array([from, to]), role))
	var points: Array[Vector3] = []
	if _jaguar_batch and role == "jaguar" and not _batch_points.is_empty():
		points.assign(_batch_points)
	else:
		for point in _points:
			points.append(_surface(point) if role == "jaguar" else Vector3(point.x, from.y, point.z))
		if _jaguar_batch and role == "jaguar":
			_batch_points.assign(points)
	points.append(from)
	points.append(to)
	var start := points.size()-2
	var goal := start+1
	var attachments := {start: [], goal: []}
	for endpoint in [start, goal]:
		for id in _points.size():
			if points[id].distance_to(points[endpoint]) <= attachment_distance and _clear(points[endpoint], points[id], role, allowed):
				attachments[endpoint].append(id)
	if attachments[start].is_empty() or attachments[goal].is_empty():
		return _result(false, "path_unreachable: no clear endpoint attachment")
	var open := [start]
	var cost := {start: 0.0}
	var came: Dictionary = {}
	var use_estimate := role == "jaguar" or _in_cylinder_batch()
	while not open.is_empty():
		var current: int = open[0]
		for id: int in open:
			# Euclidean distance is a lower bound on the remaining graph cost.
			var estimate: float = points[id].distance_to(to) if use_estimate else 0.0
			var best: float = points[current].distance_to(to) if use_estimate else 0.0
			if cost[id] + estimate < cost[current] + best:
				current = id
		open.erase(current)
		if current == goal:
			var path := PackedVector3Array([to])
			while current != start:
				current = came[current]
				path.insert(0, points[current])
			return _result(true, "reachable: " + role, _sample_path(path, role))
		var neighbors: Array = []
		if current == start:
			for id in attachments[start]:
				neighbors.append([id, "attachment"])
		else:
			neighbors = _links[current].duplicate()
			if current in attachments[goal]:
				neighbors.append([goal, "attachment"])
		for edge in neighbors:
			var next: int = edge[0]
			if edge[1] in disabled_routes or (role == "mother" and edge[1] in ["jaguar_shore", "jaguar_b_detour"]):
				continue
			# Endpoint indices are reused for different goals: only graph edges share results.
			var key = Vector2i(mini(current,next), maxi(current,next)) if current < _points.size() and next < _points.size() else [points[current], points[next], role]
			if not _edge_cache.has(key):
				_edge_cache[key] = _clear(points[current], points[next], role, allowed)
			if not _edge_cache[key]:
				continue
			var distance: float = cost[current] + points[current].distance_to(points[next])
			if not cost.has(next) or distance < cost[next]:
				cost[next] = distance
				came[next] = current
				if next not in open:
					open.append(next)
	return _result(false, "path_unreachable: disconnected or obstructed links")

func _surface(point: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(point.x,8,point.z), Vector3(point.x,-0.1,point.z), obstacle_mask))
	return Vector3(point.x, maxf(0.0, hit.position.y if not hit.is_empty() else 0.0) + jaguar_height, point.z)

func _in_cylinder_batch() -> bool:
	return _flat_cylinder and _shape == _cylinder_batch_shape

func _clear(from: Vector3, to: Vector3, role: String, allowed: Callable = Callable()) -> bool:
	var count := maxi(1, ceili(from.distance_to(to)/0.25))
	if _flat_cylinder and from.y == to.y:
		if _in_cylinder_batch():
			var key := [from, to, allowed]
			if not _cylinder_clearance.has(key):
				_cylinder_clearance[key] = _clear_flat_cylinder(from, to, count, allowed)
			return _cylinder_clearance[key]
		return _clear_flat_cylinder(from, to, count, allowed)
	var previous := from
	for i in range(1, count+1):
		var point := from.lerp(to, float(i)/count)
		if role == "jaguar":
			point = _surface(point)
			var horizontal := Vector2(point.x-previous.x, point.z-previous.z).length()
			if absf(point.y-previous.y) > maxf(jaguar_max_step, horizontal*jaguar_max_slope):
				return false
		if allowed.is_valid() and not allowed.call(point):
			return false
		var direction := point-previous
		var yaw := atan2(-direction.x,-direction.z) if direction.length_squared() > 0.000001 else 0.0
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = _shape
		query.collision_mask = obstacle_mask
		query.margin = 0.015
		var basis := Basis(Vector3.UP, yaw)
		var offset := basis * _shape_offset
		query.transform = Transform3D(basis, previous + offset)
		query.motion = direction
		if not _space.intersect_shape(query,1).is_empty() or _space.cast_motion(query)[0] < 1.0:
			return false
		query.transform.origin = point + offset
		query.motion = Vector3.ZERO
		if not _space.intersect_shape(query,1).is_empty():
			return false
		previous = point
	return true


func _clear_flat_cylinder(from: Vector3, to: Vector3, count: int, allowed: Callable) -> bool:
	# An upright cylinder has the same silhouette at every yaw on a horizontal leg.
	# Gameplay closures still use the same samples as the other route shapes.
	if allowed.is_valid():
		for i in range(1, count + 1):
			if not allowed.call(from.lerp(to, float(i) / count)):
				return false
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _shape
	query.collision_mask = obstacle_mask
	query.margin = 0.015
	query.transform = Transform3D(Basis.IDENTITY, from)
	if not _space.intersect_shape(query, 1).is_empty():
		return false
	query.motion = to - from
	if _space.cast_motion(query)[0] < 1.0:
		return false
	query.transform.origin = to
	query.motion = Vector3.ZERO
	return _space.intersect_shape(query, 1).is_empty()


func _sample_path(path: PackedVector3Array, role: String) -> PackedVector3Array:
	if role == "mother":
		return path
	var sampled := PackedVector3Array([path[0]])
	for i in range(1,path.size()):
		var count := maxi(1, ceili(path[i-1].distance_to(path[i])/0.25))
		for step in range(1,count+1):
			sampled.append(_surface(path[i-1].lerp(path[i],float(step)/count)))
	return sampled

func _result(ok: bool, reason: String, points := PackedVector3Array()) -> Dictionary:
	last_result = {"ok":ok, "reason":reason, "points":points}
	return last_result
