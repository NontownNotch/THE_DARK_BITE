extends RefCounted
## Samples continuous positions throughout the existing water plane.

const LOCAL_DIRECTIONS := 12

var rng := RandomNumberGenerator.new()
var _map
var _routes
var _clearance := SphereShape3D.new()
var _choice: Dictionary
var _searched_cell := Vector3.INF


func bind(map, routes) -> void:
	_map = map
	_routes = routes
	_clearance.radius = routes.jaguar_radius


func preview(center: Vector3, minimum: float) -> Vector3:
	var point: Vector3 = _choice.get("point", Vector3.INF)
	if _outside(point, center, minimum):
		return point
	var cell := Vector3(floorf(center.x), minimum, floorf(center.z))
	if cell != _searched_cell:
		_searched_cell = cell
		_choice = _sample(center, minimum)
		point = _choice.get("point", Vector3.INF)
	return point if _outside(point, center, minimum) else Vector3.INF


func choose(center: Vector3, minimum: float) -> Dictionary:
	var point: Vector3 = _choice.get("point", Vector3.INF)
	if not _outside(point, center, minimum) or not _clear(point, point) or not _clear(point, _choice.patrol):
		_choice = _sample(center, minimum)
	return _choice


func reset() -> void:
	_choice = {}
	_searched_cell = Vector3.INF


func choose_near(center: Vector3, minimum: float, maximum: float, clear: Callable) -> Dictionary:
	return _sample(center, minimum, maximum, clear)


func _sample(center: Vector3, minimum: float, maximum := INF, clear := Callable()) -> Dictionary:
	var water: MeshInstance3D = _map.water_plane
	var size: Vector2 = (water.mesh as PlaneMesh).size
	var span := maxf(_routes.attachment_distance, _clearance.radius * 2.0)
	var grid := Vector2i((size / span).ceil())
	var cell_size := size / Vector2(grid)
	var unvisited := range(grid.x * grid.y)
	for remaining in range(unvisited.size(), 0, -1):
		var slot := rng.randi_range(0, remaining - 1)
		var index: int = unvisited[slot]
		unvisited[slot] = unvisited[remaining - 1]
		var cell := Vector2(float(index % grid.x), floorf(float(index) / grid.x))
		var local := (cell + Vector2(rng.randf(), rng.randf())) * cell_size - size * 0.5
		var point := water.to_global(Vector3(local.x, 0.0, local.y))
		if not _outside(point, center, minimum) \
				or (point - center).slide(Vector3.UP).length() > maximum \
				or (clear.is_valid() and not clear.call(point)) or not _clear(point, point):
			continue
		var patrol := local_patrol(point, center)
		if patrol.is_finite():
			return {"point": _routes._surface(point), "patrol": patrol}
	return {}


func local_patrol(point: Vector3, toward: Vector3, allowed := Callable()) -> Vector3:
	var direction := (toward - point).slide(Vector3.UP).normalized()
	if direction.is_zero_approx():
		direction = Vector3.FORWARD
	for length: float in [_routes.attachment_distance, _clearance.radius * 2.0]:
		for index in LOCAL_DIRECTIONS:
			var step := (index + 1) / 2
			var offset := direction.rotated(Vector3.UP, step * (1 if index % 2 else -1) * TAU / LOCAL_DIRECTIONS)
			var target := point + offset * length
			if _clear(point, target) and (not allowed.is_valid() or allowed.call(target)):
				return _routes._surface(target)
	return Vector3.INF


func _clear(from: Vector3, to: Vector3) -> bool:
	var surface_y: float = _map.water_plane.global_position.y
	from.y = surface_y
	to.y = surface_y
	return _map.can_swim_step(from, to - from, Basis.IDENTITY, _clearance)


func _outside(point: Vector3, center: Vector3, minimum: float) -> bool:
	return point.is_finite() and (point - center).slide(Vector3.UP).length() > minimum
