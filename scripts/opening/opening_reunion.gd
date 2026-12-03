extends RefCounted
## The final stretch supplies a live care target to the production return controller.

const Flow = preload("res://scripts/opening/opening_flow.gd")


class BayReturnRoutes extends "res://scripts/level01/waypoint_routes.gd":
	var wet_at: Callable

	func bind(mother: MeshInstance3D, routes: Node3D, water_check: Callable) -> void:
		_terrain = mother.get_parent_node_3d()
		obstacle_mask = mother.obstacle_mask
		wet_at = water_check
		var coast := _line(routes.get_node("Coast"))
		var bypass := _line(routes.get_node("MudBypass"))
		var cave := _line(routes.get_node("CaveReturn"))
		var downstream := _line(routes.get_node("Downstream"))
		_add_route(coast, "coast")
		_add_route(PackedVector2Array([coast[-1], bypass[0], downstream[1]]), "refuge_junction")
		_add_route(bypass, "mud_bypass")
		_add_route(cave, "return_cave")
		_join_closest(coast, cave[-1], "cave_west")
		_join_closest(bypass, cave[0], "cave_east")

	func _ready() -> void:
		# Main's initializer loads TerrainRoot metadata and its level debug overlay.
		pass

	func configure_guard_graph(terrain: Node3D) -> void:
		wet_at = Callable()
		super.configure_guard_graph(terrain)

	func _line(path: Path3D) -> PackedVector2Array:
		var line := PackedVector2Array()
		for index in path.curve.point_count:
			var point := _terrain.to_local(path.to_global(path.curve.get_point_position(index)))
			line.append(Vector2(point.x, point.z))
		return line

	func _join_closest(line: PackedVector2Array, end: Vector2, tag: String) -> void:
		var nearest := line[0]
		for point in line:
			if point.distance_squared_to(end) < nearest.distance_squared_to(end):
				nearest = point
		_add_route(PackedVector2Array([nearest, end]), tag)

	func request_path(from: Vector3, to: Vector3, role := "mother", allowed := Callable()) -> Dictionary:
		return super.request_path(from, to, role, wet_at if wet_at.is_valid() else allowed)


var _opening
var _requested := false
var _pursuit_elapsed := 0.0
var _care_received := false
var met_juveniles := false


func bind(opening) -> void:
	_opening = opening
	var mother: MeshInstance3D = opening.mother
	var routes := BayReturnRoutes.new()
	routes.name = "BayReturnRoutes"
	routes.bind(mother, opening.get_node("Bay/Routes"), opening.escort.wet_at)
	mother.add_child(routes, false, Node.INTERNAL_MODE_BACK)
	opening.mother.routes = routes
	opening.mother._motor.avoidance.routes = routes


func reset() -> void:
	_requested = false
	_pursuit_elapsed = 0.0
	_care_received = false
	met_juveniles = false


func is_refuge_reunion_beat() -> bool:
	return _opening.flow.beat in [Flow.Beat.AMBUSH, Flow.Beat.REUNION]


func guard_reunion_center() -> Vector3:
	var beat: int = _opening.flow.beat
	if not is_refuge_reunion_beat() and beat != Flow.Beat.COMPLETE:
		return Vector3.INF
	if (beat == Flow.Beat.REUNION and _opening.counter.jaguar.active_in_level) \
			or _opening.rescue.tegu.active_in_level or not _opening.escort._in_refuge(_opening.mother.global_position):
		return Vector3.INF
	var group := _ready_group()
	if group.is_empty():
		return Vector3.INF
	var center := Vector3.ZERO
	for juvenile in group:
		center += juvenile.global_position
	return center / group.size()


func _ready_group() -> Array[MeshInstance3D]:
	var group: Array[MeshInstance3D] = _opening.rescue.regrouped_juveniles()
	for juvenile in group:
		if not is_instance_valid(juvenile) or not juvenile.is_visible_in_tree() \
				or not _opening.escort._in_refuge(juvenile.global_position):
			return []
	return group


func record_guard_reunion() -> void:
	_care_received = true
	met_juveniles = true


func advance(intent: Dictionary, previous_position: Vector3, delta: float) -> void:
	var flow = _opening.flow
	var withdrawing: bool = _opening.ambush.is_withdrawing()
	var exited: bool = flow.beat == Flow.Beat.REUNION and not _opening.counter.jaguar.active_in_level
	if not withdrawing and not exited:
		return
	if _opening.downstream.departure_open():
		if exited:
			flow.report(flow.ticket(), &"mother_reunited", &"reunion/physical_arrival")
		return
	if intent.get("motion_paused", false) or intent.source == "unfocused" or _opening.rescue.tegu.active_in_level:
		_pursuit_elapsed = 0.0
		return
	var group := _ready_group()
	if group.is_empty():
		_pursuit_elapsed = 0.0
		return
	var mother = _opening.mother
	var center: Vector3 = _opening.rescue.dropout.global_position.lerp(_opening.rescue.companion.global_position, 0.5)
	var radius: float = _opening.reunion_radius_m
	var local_center: Vector3 = mother.get_parent_node_3d().to_local(center)
	_opening.care_position = center
	var distance: float = mother.distance_to_offspring(local_center)
	var guard = _opening.downstream.guard
	if guard.alarm.species != &"":
		_care_received = false
	if mother.returning:
		return
	var heading_downstream: bool = mother.global_position.z > previous_position.z
	if _care_received and (guard.alarm.respite_remaining() <= 0.0 \
			or (heading_downstream and not guard.is_opening_reuniting())):
		_opening.begin_downstream_departure()
		if exited:
			flow.report(flow.ticket(), &"mother_reunited", &"reunion/physical_arrival")
		return
	if distance > radius:
		var needs_return := exited and not met_juveniles
		var chasing := withdrawing and _advance_pursuit(intent, previous_position, center, distance, delta)
		if not _requested and (needs_return or chasing):
			_requested = true
			_pursuit_elapsed = 0.0
			mother.begin_return(local_center, radius)
			_opening.feedback.emit_event("return_home")
		return
	_pursuit_elapsed = 0.0
	if not _opening.escort._in_refuge(mother.global_position):
		return
	if _requested:
		_requested = false
		if not exited:
			_opening.gateway.require_fresh_opening_intent()
	met_juveniles = true
	if exited:
		flow.report(flow.ticket(), &"mother_reunited", &"reunion/physical_arrival")


func _advance_pursuit(intent: Dictionary, previous_position: Vector3, center: Vector3, distance: float, delta: float) -> bool:
	var position: Vector3 = _opening.mother.global_position
	var motion := (position - previous_position).slide(Vector3.UP)
	var to_jaguar: Vector3 = (_opening.counter.jaguar.global_position - position).slide(Vector3.UP)
	var from_care := (position - center).slide(Vector3.UP)
	var pursuing: bool = distance > _opening.withdrawal_pursuit_distance_m and intent.forward > 0.0 \
		and not motion.is_zero_approx() and _opening.mother_attack_finished() and motion.dot(from_care) > 0.0 \
		and motion.normalized().dot(to_jaguar.normalized()) >= _opening.withdrawal_pursuit_alignment
	_pursuit_elapsed = _pursuit_elapsed + delta if pursuing else 0.0
	return pursuing and _pursuit_elapsed >= _opening.withdrawal_pursuit_seconds
