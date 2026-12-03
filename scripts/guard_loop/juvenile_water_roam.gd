extends RefCounted
## Formation-clear connections in the guard map's reachable water.

const CELL_SPACING_M := 2.0
const AREA_WIDTH_M := 10.0
const MOTHER_BIAS_RANGE_M := 6.0
const NEIGHBORS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP,
	Vector2i.DOWN, Vector2i(-1, -1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(1, 1)]

var _graph := AStar3D.new()
var _visits: Dictionary[Vector2i, int] = {}
var _last_area := Vector2i.MAX
var _cells: Array[Vector2i] = []
var _ids: Dictionary[Vector2i, int] = {}
var _cursor := 0


func route_from(center: Vector3, mother: Vector3, clear_between: Callable,
		rng: RandomNumberGenerator) -> PackedVector3Array:
	if _cells.is_empty():
		begin_graph(center)
	while is_building():
		build_graph_step(clear_between, _cells.size())
	var attachment := _attach(center, clear_between)
	if attachment < 0:
		return []
	var best_route := PackedVector3Array()
	var best_score := -INF
	for id in _graph.get_point_ids():
		var point := _graph.get_point_position(id)
		var distance := center.distance_to(point)
		if distance < CELL_SPACING_M:
			continue
		var visits: int = _visits.get(_area(point), 0)
		# Keep exploration and visits bounded so they cannot outweigh a distant mother.
		var exploration := distance / (distance + AREA_WIDTH_M)
		var familiarity := float(visits) / (1.0 + visits)
		var maternal_distance := (point - mother).slide(Vector3.UP).length()
		var score := exploration + rng.randf() - familiarity - maternal_distance / MOTHER_BIAS_RANGE_M
		if score <= best_score:
			continue
		var path := _graph.get_point_path(attachment, id)
		if not path.is_empty():
			best_route = path
			best_score = score
	return best_route


func note_position(point: Vector3) -> void:
	var area := _area(point)
	if area != _last_area:
		_visits[area] = _visits.get(area, 0) + 1
		_last_area = area


func _attach(center: Vector3, clear_between: Callable) -> int:
	var best_id := -1
	var best_distance := INF
	for id in _graph.get_point_ids():
		var point := _graph.get_point_position(id)
		point.y = center.y
		var distance := center.distance_squared_to(point)
		if distance < best_distance and clear_between.call(center, point):
			best_id = id
			best_distance = distance
	return best_id


func begin_graph(origin: Vector3) -> void:
	_graph.add_point(0, origin)
	_ids[Vector2i.ZERO] = 0
	_cells.append(Vector2i.ZERO)


func is_building() -> bool:
	return _cursor < _cells.size()


func build_graph_step(clear_between: Callable, cell_budget: int) -> void:
	if _cursor >= _cells.size():
		return
	var origin := _graph.get_point_position(0)
	for index in cell_budget:
		if _cursor >= _cells.size():
			break
		var cell := _cells[_cursor]
		var from := _graph.get_point_position(_cursor)
		for direction in NEIGHBORS:
			var neighbor := cell + direction
			if _ids.has(neighbor) and _graph.are_points_connected(_cursor, _ids[neighbor], false):
				continue
			var to := origin + Vector3(neighbor.x, 0.0, neighbor.y) * CELL_SPACING_M
			if not clear_between.call(from, to):
				continue
			if not _ids.has(neighbor):
				_ids[neighbor] = _cells.size()
				_graph.add_point(_cells.size(), to)
				_cells.append(neighbor)
			_graph.connect_points(_cursor, _ids[neighbor], false)
		_cursor += 1


func _area(point: Vector3) -> Vector2i:
	return Vector2i((Vector2(point.x, point.z) / AREA_WIDTH_M).floor())
