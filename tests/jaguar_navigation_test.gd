extends SceneTree
## Equivalence oracle keeps the pre-fix full corridor scan and native Area checks.
class ReferenceMap:
	extends "res://scripts/level01/jaguar_territory_map.gd"
	func _allowed(point: Vector3, _areas_unused: Array[Dictionary]) -> bool:
		if Vector2(point.x-nest.x, point.z-nest.z).length() < nest_exclusion_radius:
			return false
		var mode := LAND if point.y-routes.jaguar_height > land_surface_height else 0
		var configured := 0
		var inside := false
		for zone in zones:
			var area = semantic_zones.get_node_or_null(zone.semantic_zone_path)
			if area != null and area.contains_point(point):
				inside = true
				configured |= zone.allowed_movement_modes
		if mode == LAND and configured & LAND:
			return true
		for corridor in _corridors:
			if corridor.tag in routes.disabled_routes:
				continue
			if inside and not (configured & (corridor.mode if mode == 0 else LAND)):
				continue
			if Vector2(point.x,point.z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(point.x,point.z),corridor.a,corridor.b)) <= corridor.radius:
				return true
		return false
class GraphRoutes:
	extends "res://scripts/level01/waypoint_routes.gd"
	func _ready() -> void: pass
	func _surface(point: Vector3) -> Vector3: return point
	func _clear(_a: Vector3, _b: Vector3, _role: String, _allowed: Callable=Callable()) -> bool: return true
	func _sample_path(path: PackedVector3Array, _role: String) -> PackedVector3Array: return path
var checks := 0
var failures := 0
var game
func _initialize() -> void: call_deferred("run")
func check(ok: bool, text: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(text)
func length_of(points: PackedVector3Array) -> float:
	var total := 0.0
	for i in range(1,points.size()): total += points[i-1].distance_to(points[i])
	return total
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").start_live=false
	game.get_node("InputGateway").pose.port=0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var map = game.jaguar.territory
	var reference := ReferenceMap.new()
	game.add_child(reference)
	reference.zones=map.zones
	reference.setup(map.routes,game.get_node("GameplayZones"),game.offspring)
	var samples := PackedVector3Array()
	for corridor in map._corridors:
		var center: Vector2 = (corridor.a+corridor.b)*.5
		for offset in [Vector2.ZERO, Vector2.RIGHT*float(corridor.radius),Vector2.LEFT*float(corridor.radius)]:
			samples.append(Vector3(center.x+offset.x,map.routes.jaguar_height,center.y+offset.y))
	var rng := RandomNumberGenerator.new()
	rng.seed=719
	for i in 600:
		samples.append(Vector3(rng.randf_range(-48,47),rng.randf_range(0,6),rng.randf_range(-60,15)))
	var equal := true
	for point in samples: equal = equal and map.allowed(point)==reference.allowed(point)
	check(equal,"indexed permission equals original on all corridor centers/boundaries and random world points")
	var batch_ms := []
	var individual_ms := []
	for origin in [map.home,map.ground(Vector3(20,0,-44)),map.ground(Vector3(24,0,-26))]:
		var ordinary := []
		var started := Time.get_ticks_usec()
		for id in ["F","E","D","C","B","G"]: ordinary.append(map.path_to_zone(origin,id))
		individual_ms.append((Time.get_ticks_usec()-started)/1000.0)
		map.begin_path_batch()
		started=Time.get_ticks_usec()
		var index := 0
		for id in ["F","E","D","C","B","G"]:
			var path: Dictionary = map.path_to_zone(origin,id)
			check(path.ok==ordinary[index].ok and path.points==ordinary[index].points,"batch and fresh query return identical path "+id)
			index += 1
		batch_ms.append((Time.get_ticks_usec()-started)/1000.0)
		map.end_path_batch()
		check(not map._batch and map._checked.is_empty() and not map.routes._jaguar_batch and map.routes._edge_cache.is_empty(),"batch discards all shared evidence at synchronous exit")
	var closed: PackedStringArray=map.routes.disabled_routes.duplicate()
	var water: Vector3=map.ground(Vector3(20,0,-44))
	check(map.allowed(water),"water sample starts permitted")
	map.routes.disabled_routes=map.shallow_water_routes+map.swim_routes
	check(not map.allowed(water) and not map.request_path(water,map.home).ok,"next request sees route closure without waiting a frame")
	map.routes.disabled_routes=closed
	check(map.allowed(water) and map.request_path(water,map.home).ok,"next request sees restored route without stale denial")
	check(not map.request_path(map.home,game.offspring).ok,"nest exclusion unchanged")
	var shape = game.get_node("GameplayZones").get_node(map.zones[5].semantic_zone_path).get_node("CollisionShape3D")
	var transform: Transform3D=shape.transform
	shape.rotation.y += .3
	check(map.allowed(water)==reference.allowed(water),"query observes transformed semantic volume using native-equivalent local bounds")
	shape.transform=transform
	# Independent shortest-path oracle: Jaguar A* and unchanged Mother Dijkstra.
	var graph := GraphRoutes.new()
	game.mother.add_child(graph)
	graph.attachment_distance=.1
	graph.disabled_routes=PackedStringArray(["force_graph"])
	graph._points.assign([Vector3(0,0,0),Vector3(1,0,-1),Vector3(2,0,0),Vector3(0,0,2),Vector3(2,0,2),Vector3(4,0,0)])
	graph._links=[[[1,"test"],[3,"test"]],[[0,"test"],[2,"test"]],[[1,"test"],[4,"test"],[5,"test"]],[[0,"test"],[4,"test"]],[[3,"test"],[2,"test"],[5,"test"]],[[2,"test"],[4,"test"]]]
	for endpoint in graph._points.slice(1):
		var dijkstra := graph.request_path(Vector3.ZERO,endpoint,"mother")
		var astar := graph.request_path(Vector3.ZERO,endpoint,"jaguar")
		check(dijkstra.ok and astar.ok and is_equal_approx(length_of(dijkstra.points),length_of(astar.points)),"A* preserves Dijkstra shortest cost to "+str(endpoint))
	var evidence := {"context":"JAGUAR_NAV_INDEX_AND_SYNCHRONOUS_BATCH_REAL_MAIN_NO_HARDWARE","checks":checks,"failures":failures,"permission_samples":samples.size(),"corridors":map._corridors.size(),"ordinary_ms":individual_ms,"batch_ms":batch_ms}
	var file:=FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/jaguar_navigation_runtime.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(evidence,"  ")+"\n")
	file.close()
	print("JAGUAR_NAV_CHECKS ",checks," FAILURES ",failures," SAMPLES ",samples.size())
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
