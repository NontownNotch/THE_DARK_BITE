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
var semantic_zones: Node3D
var terrain: Node3D
var home := Vector3.ZERO
var nest := Vector3.ZERO
var report: Dictionary = {}
var connections: Array[Dictionary] = []
var _corridors: Array[Dictionary] = []


func setup(route_source: Node3D, area_source: Node3D, nest_position: Vector3) -> void:
	routes = route_source
	semantic_zones = area_source
	terrain = routes.get_node("../../TerrainRoot")
	home = routes.anchor("F", "jaguar")
	nest = nest_position
	_corridors.clear()
	for i in routes._points.size():
		for edge in routes._links[i]:
			var tag: String = edge[1]
			if edge[0] <= i or (tag not in shallow_water_routes and tag not in swim_routes):
				continue
			var a: Vector3 = routes._points[i]
			var b: Vector3 = routes._points[edge[0]]
			var width: float = terrain.get_meta("width_" + tag, connector_half_width * 2.0)
			_corridors.append({"a": Vector2(a.x, a.z), "b": Vector2(b.x, b.z),
				"radius": maxf(0.0, width * 0.5 - routes.jaguar_radius),
				"mode": SHALLOW_WATER if tag in shallow_water_routes else SWIM, "tag": tag})


func get_zone(id: String) -> Resource:
	for zone in zones:
		if zone is Zone and zone.zone_id == id:
			return zone
	return null


func ground(local_position: Vector3) -> Vector3:
	return routes._surface(terrain.to_global(local_position))


func allowed(point: Vector3) -> bool:
	if Vector2(point.x - nest.x, point.z - nest.z).length() < nest_exclusion_radius:
		return false
	var mode := LAND if point.y - routes.jaguar_height > land_surface_height else 0
	var configured := 0
	var inside_area := false
	for zone in zones:
		var area = semantic_zones.get_node_or_null(zone.semantic_zone_path)
		if area != null and area.contains_point(point):
			inside_area = true
			configured |= zone.allowed_movement_modes
	if mode == LAND and configured & LAND:
		return true
	var p := Vector2(point.x, point.z)
	for corridor in _corridors:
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
	if not allowed(from) or not allowed(to):
		return _failure("outside_configured_movement_or_nest_exclusion")
	var result: Dictionary = routes.request_path(from, to, "jaguar", allowed)
	if result.ok:
		for point in result.points:
			if not allowed(point):
				return _failure("path_outside_configured_movement")
	return result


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
