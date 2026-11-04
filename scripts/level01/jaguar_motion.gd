extends Node
## S04's exact sphere and sampled shore path, swept again at every actual step.

@export var territory_radius := 80.0
@export var nest_exclusion_radius := 18.0
@export var waypoint_tolerance := 0.015
@export var search_offset := 2.0
var actor: Node3D
var routes: Node3D
var home := Vector3.ZERO
var nest := Vector3.ZERO
var destination := Vector3.ZERO
var reason := "idle"
var points := PackedVector3Array()
var _index := 0
var _body := SphereShape3D.new()


func setup(owner_actor: Node3D, route_source: Node3D, nest_position: Vector3) -> void:
	actor = owner_actor
	routes = route_source
	nest = nest_position
	home = routes.anchor("F", "jaguar")
	_body.radius = routes.jaguar_radius


func ground(point: Vector3) -> Vector3:
	# Same canonical surface sampling as S04; no second water/land model.
	return routes._surface(point)


func in_bounds(point: Vector3) -> bool:
	return Vector2(point.x-home.x, point.z-home.z).length() <= territory_radius and Vector2(point.x-nest.x, point.z-nest.z).length() >= nest_exclusion_radius


func plan(point: Vector3) -> bool:
	points.clear()
	_index = 0
	destination = ground(point)
	if not in_bounds(destination):
		reason = "activity_boundary"
		return false
	var result: Dictionary = routes.request_path(actor.global_position, destination, "jaguar", in_bounds)
	reason = result.reason
	if not result.ok:
		return false
	for sample: Vector3 in result.points:
		if not in_bounds(sample):
			reason = "path_crosses_activity_boundary"
			return false
	points = result.points
	return true


func walk(speed: float, delta: float) -> bool:
	if points.is_empty():
		return false
	while _index < points.size() and actor.global_position.distance_to(points[_index]) <= waypoint_tolerance:
		_index += 1
	if _index == points.size():
		points.clear()
		return true
	var next := actor.global_position.move_toward(points[_index], speed * delta)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body
	query.collision_mask = routes.obstacle_mask
	query.margin = 0.015
	query.transform = Transform3D(Basis.IDENTITY, actor.global_position)
	query.motion = next - actor.global_position
	var space := actor.get_world_3d().direct_space_state
	if not in_bounds(next) or not space.intersect_shape(query, 1).is_empty() or space.cast_motion(query)[0] < 1.0:
		reason = "path_unreachable: actual step blocked"
		points.clear()
		return false
	var facing := Vector3(next.x, actor.global_position.y, next.z)
	if actor.global_position.distance_squared_to(facing) > 0.000001:
		actor.look_at(facing)
	actor.global_position = next
	return false


func search_points(center: Vector3) -> PackedVector3Array:
	var found := PackedVector3Array()
	var candidates := PackedVector3Array()
	for offset in [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD,
		Vector3(1,0,1), Vector3(-1,0,-1)]:
		candidates.append(ground(center + offset * search_offset))
	for point: Vector3 in routes._points:
		if Vector2(point.x-center.x, point.z-center.z).length() <= search_offset * 3.0:
			candidates.append(ground(point))
	var previous := ground(center)
	for point in candidates:
		if point.distance_to(center) < search_offset * 0.5 or not in_bounds(point):
			continue
		var duplicate := false
		for chosen in found:
			duplicate = duplicate or chosen.distance_to(point) < search_offset * 0.5
		if duplicate:
			continue
		var result: Dictionary = routes.request_path(previous, point, "jaguar", in_bounds)
		if not result.ok:
			continue
		var bounded := true
		for sample: Vector3 in result.points:
			bounded = bounded and in_bounds(sample)
		if bounded:
			found.append(point)
			previous = point
		if found.size() == 3:
			break
	return found
