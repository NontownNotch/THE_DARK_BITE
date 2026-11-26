extends Node3D
## J01 data/path adapter only. No target choice, memory, actor movement or hardware.

const Zone = preload("res://scripts/level01/jaguar_territory_zone.gd")
const LAND := 1
const SHALLOW_WATER := 2
const SWIM := 4
@export var zones: Array[Resource] = []
## These are permission tags on the existing graph, not new routes or depth facts.
@export var shallow_water_routes := PackedStringArray(["g", "g_join"])
@export var swim_routes := PackedStringArray(["b", "c", "e", "f", "ef", "b_branch", "c_branch", "b_cross", "d_join", "f_join", "jaguar_shore", "jaguar_b_detour"])
@export var connector_half_width := 1.0
@export var land_surface_height := 0.05
@export var nest_exclusion_radius := 18.0
var routes: Node3D
var path_projection: Callable
var guard_permission: Callable
var guard_swim_route: Callable
var semantic_zones: Node3D
var terrain: Node3D
var home := Vector3.ZERO
var nest := Vector3.ZERO
var report: Dictionary = {}
var connections: Array[Dictionary] = []
var _corridors: Array[Dictionary] = []
var _corridor_grid: Dictionary = {}
var _cell_size := 0.0
var _batch := false
var _batch_areas: Array[Dictionary] = []
var _checked: Dictionary = {}


func setup(route_source: Node3D, area_source: Node3D, nest_position: Vector3) -> void:
	routes = route_source
	semantic_zones = area_source
	terrain = routes.get_node("../../TerrainRoot")
	home = routes.anchor("F", "jaguar")
	nest = nest_position
	_corridors.clear()
	_corridor_grid.clear()
	# Resolution affects lookup work only, never movement permission or radius.
	_cell_size = maxf(connector_half_width, routes.jaguar_radius)
	for i in routes._points.size():
		for edge in routes._links[i]:
			var tag: String = edge[1]
			if edge[0] <= i or (tag not in shallow_water_routes and tag not in swim_routes):
				continue
			var a: Vector3 = routes._points[i]
			var b: Vector3 = routes._points[edge[0]]
			var width: float = terrain.get_meta("width_" + tag, connector_half_width * 2.0)
			var corridor := {"a": Vector2(a.x, a.z), "b": Vector2(b.x, b.z),
				"radius": maxf(0.0, width * 0.5 - routes.jaguar_radius),
				"mode": SHALLOW_WATER if tag in shallow_water_routes else SWIM, "tag": tag}
			_corridors.append(corridor)
			_index_corridor(corridor)


func _cell(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / _cell_size), floori(point.y / _cell_size))


func _index_corridor(corridor: Dictionary) -> void:
	if _cell_size <= 0:
		return
	var radius: Vector2 = Vector2.ONE * float(corridor.radius)
	var first := _cell(corridor.a.min(corridor.b) - radius)
	var last := _cell(corridor.a.max(corridor.b) + radius)
	for x in range(first.x, last.x + 1):
		for y in range(first.y, last.y + 1):
			var key := Vector2i(x, y)
			if not _corridor_grid.has(key):
				_corridor_grid[key] = []
			_corridor_grid[key].append(corridor)


func get_zone(id: String) -> Resource:
	for zone in zones:
		if zone is Zone and zone.zone_id == id:
			return zone
	return null


func ground(local_position: Vector3) -> Vector3:
	return routes._surface(terrain.to_global(local_position))


func allowed(point: Vector3) -> bool:
	if guard_permission.is_valid():
		return guard_permission.call(point)
	return _allowed(point, _areas())


func _areas() -> Array[Dictionary]:
	var areas: Array[Dictionary] = []
	for zone in zones:
		var area = semantic_zones.get_node_or_null(zone.semantic_zone_path)
		if area == null:
			continue
		var collision = area.get_node("CollisionShape3D")
		if not collision.disabled and collision.shape != null:
			areas.append({"inverse": collision.global_transform.affine_inverse(),
				"half": collision.shape.size * 0.5, "modes": zone.allowed_movement_modes})
	return areas


func _allowed(point: Vector3, areas: Array[Dictionary]) -> bool:
	if Vector2(point.x - nest.x, point.z - nest.z).length() < nest_exclusion_radius:
		return false
	var mode := LAND if point.y - routes.jaguar_height > land_surface_height else 0
	var configured := 0
	var inside_area := false
	for area in areas:
		var local: Vector3 = (area.inverse * point).abs()
		if local.x <= area.half.x and local.y <= area.half.y and local.z <= area.half.z:
			inside_area = true
			configured |= int(area.modes)
	if mode == LAND and configured & LAND:
		return true
	var p := Vector2(point.x, point.z)
	var nearby: Array = _corridor_grid.get(_cell(p), []) if _cell_size > 0 else _corridors
	for corridor in nearby:
		if corridor.tag in routes.disabled_routes:
			continue
		# Explicit corridors bridge the small gaps between semantic Areas.
		var permitted: int = corridor.mode if mode == 0 else LAND
		if inside_area and not (configured & permitted):
			continue
		var closest := Geometry2D.get_closest_point_to_segment(p, corridor.a, corridor.b)
		if p.distance_to(closest) <= corridor.radius:
			return true
	return false


func request_path(from: Vector3, to: Vector3) -> Dictionary:
	if not is_instance_valid(routes):
		return _failure("navigation_not_bound")
	if guard_swim_route.is_valid():
		var swim: Dictionary = guard_swim_route.call(from, to)
		if swim.get("ok", false):
			return swim
	if path_projection.is_valid():
		from = path_projection.call(from)
		to = path_projection.call(to)
	if guard_permission.is_valid():
		return routes.request_path(from, to, "jaguar", guard_permission)
	var areas := _batch_areas if _batch else _areas()
	if not _allowed(from, areas) or not _allowed(to, areas):
		return _failure("outside_configured_movement_or_nest_exclusion")
	# This request is synchronous: identical points have identical permissions.
	# Discard after returning so state/route edits are visible on the next request.
	var checked: Dictionary = _checked if _batch else {}
	var permitted := func(point: Vector3) -> bool:
		if not checked.has(point):
			checked[point] = _allowed(point, areas)
		return checked[point]
	var result: Dictionary = routes.request_path(from, to, "jaguar", permitted)
	if result.ok:
		for point in result.points:
			if not permitted.call(point):
				return _failure("path_outside_configured_movement")
	return result


func begin_path_batch() -> void:
	_batch = true
	_batch_areas = _areas()
	_checked.clear()
	routes.begin_jaguar_batch()


func end_path_batch() -> void:
	_batch = false
	_batch_areas.clear()
	_checked.clear()
	routes.end_jaguar_batch()


func path_to_zone(from: Vector3, id: String) -> Dictionary:
	var zone = get_zone(id)
	if zone == null:
		return _failure("unknown_zone:" + id)
	if not zone.has_travel_anchor:
		return _failure("no_routine_anchor:" + id)
	return request_path(from, ground(zone.travel_anchor))


func validate() -> bool:
	report.clear()
	connections.clear()
	for zone in zones:
		var result := path_to_zone(home, zone.zone_id)
		var checked: Array[Dictionary] = []
		for anchor in zone.anchors():
			var point := ground(anchor.position)
			var area = semantic_zones.get_node_or_null(zone.semantic_zone_path)
			var valid: bool = area != null and area.contains_point(point)
			var path := request_path(ground(zone.travel_anchor), point) if valid and result.ok else _failure("zone_unreachable_or_anchor_outside_area")
			checked.append({"kind": anchor.kind, "position": point, "ok": path.ok, "reason": path.reason})
		var reason: String = result.reason
		for anchor in checked:
			if not anchor.ok:
				reason = anchor.kind + ":" + anchor.reason
				break
		report[zone.zone_id] = {"ok": result.ok and not checked.is_empty() and checked.all(func(a): return a.ok),
			"reason": reason, "anchors": checked}
	for pair in [["F", "E"], ["E", "D"], ["D", "C"], ["D", "B"], ["B", "G"]]:
		var a = get_zone(pair[0])
		var b = get_zone(pair[1])
		var path := request_path(ground(a.travel_anchor), ground(b.travel_anchor))
		connections.append({"from": pair[0], "to": pair[1], "ok": path.ok, "reason": path.reason, "points": path.points})
	return ["F", "E", "D", "C"].all(func(id): return report[id].ok) and connections.slice(0, 3).all(func(c): return c.ok)


func _failure(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason, "points": PackedVector3Array()}
