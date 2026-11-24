extends "res://scripts/level01/jaguar_encounter.gd"
## J06/J07 lifecycle with the bay's waterway and opening swim-pounce executor.
signal resumed_bay_routine

class BayMotion extends "res://scripts/level01/jaguar_motion.gd":
	func in_bounds(point: Vector3) -> bool:
		return routes.in_bounds(point)


class BayWaterway extends Node3D:
	var actor
	var water: AnimalWaterVolume
	var jaguar_radius: float
	var obstacle_mask: int
	var zones: Array = []
	var _points: PackedVector3Array
	var _sweep := PhysicsShapeQueryParameters3D.new()

	func bind(body, volume: AnimalWaterVolume, route: PackedVector3Array) -> void:
		actor = body
		water = volume
		_points = route
		jaguar_radius = actor.body_radius
		obstacle_mask = actor.collision_mask
		var body_shape := SphereShape3D.new()
		body_shape.radius = jaguar_radius
		_sweep.shape = body_shape
		_sweep.collision_mask = obstacle_mask
		_sweep.margin = actor.safe_margin

	func anchor(_zone: String, _role: String) -> Vector3:
		return actor.launch

	func ground(point: Vector3) -> Vector3:
		return _surface(point)

	func _surface(point: Vector3) -> Vector3:
		return Vector3(point.x, actor.launch.y, point.z)

	func in_bounds(point: Vector3) -> bool:
		return point.is_finite() and not water.surface_at(point).is_empty()

	func request_path(start: Vector3, target: Vector3, _role := "jaguar", allowed := Callable()) -> Dictionary:
		var destination := ground(target)
		var blocked := {"ok": false, "points": PackedVector3Array(), "reason": "bay_path_blocked"}
		if allowed.is_valid() and not allowed.call(destination):
			return blocked
		if _segment_clear(start, destination):
			return {"ok": true, "points": PackedVector3Array([destination]), "reason": "bay_direct"}
		var first := _connection(start)
		var last := _connection(destination)
		if first < 0 or last < 0:
			return blocked
		var path := PackedVector3Array()
		var step := 1 if last >= first else -1
		var cursor := start
		for index in range(first, last + step, step):
			var point := _points[index]
			if (allowed.is_valid() and not allowed.call(point)) or not _segment_clear(cursor, point):
				return blocked
			path.append(point)
			cursor = point
		path.append(destination)
		return {"ok": true, "points": path, "reason": "bay_waterway"}

	func _connection(point: Vector3) -> int:
		var chosen := -1
		var distance := INF
		for index in _points.size():
			var candidate := point.distance_squared_to(_points[index])
			if candidate < distance and _segment_clear(point, _points[index]):
				chosen = index
				distance = candidate
		return chosen

	func _segment_clear(start: Vector3, target: Vector3) -> bool:
		if not in_bounds(target):
			return false
		_sweep.transform = Transform3D(Basis.IDENTITY, start)
		_sweep.motion = target - start
		var space: PhysicsDirectSpaceState3D = actor.get_world_3d().direct_space_state
		return space.intersect_shape(_sweep, 1).is_empty() and space.cast_motion(_sweep)[0] >= 1.0


var _jaguar
var _mother: Node3D
var _was_confirmed := false


func bind(jaguar, mother: Node3D, water: AnimalWaterVolume, points: PackedVector3Array) -> void:
	_jaguar = jaguar
	_mother = mother
	var waterway := BayWaterway.new()
	add_child(waterway)
	waterway.bind(jaguar, water, points)
	var motion := BayMotion.new()
	add_child(motion)
	motion.setup(jaguar, waterway, Vector3.ZERO)
	routine = jaguar.routine
	routine.actor = jaguar
	routine.motion = motion
	routine.territory = waterway
	_bind_engagement(jaguar.senses, jaguar.attack, jaguar.receiver)


func reset() -> void:
	super.reset()
	_was_confirmed = false


func advance_bay(delta: float, now: float) -> bool:
	var confirmed: bool = perception.target_confirmed
	if confirmed and (not _was_confirmed or not _engaged):
		_impact = false
		_confirmed(perception.last_seen_position, now)
	_was_confirmed = confirmed
	if not _engaged:
		return false
	var before: Vector3 = _jaguar.global_position
	var busy: bool = resolver.stage != resolver.Stage.READY
	_advance_engaged(delta, now)
	if not busy and resolver.stage == resolver.Stage.READY:
		_jaguar.sample_bay_encounter(before, delta)
	return true


func cancel_for_ambush() -> void:
	search.finish("AMBUSH_HIT")
	_stop()
	_engaged = false


func navigation_to(point: Vector3) -> PackedVector3Array:
	return _path_to(point).points


func _resume_routine() -> void:
	super._resume_routine()
	resumed_bay_routine.emit()


func _attack_point() -> Vector3:
	return _jaguar._escort_contact_point()


func _request_attack() -> bool:
	return _jaguar._start_swim_pounce()


func _advance_attack(delta: float, clear: bool) -> void:
	if clear:
		_jaguar.advance_pounce(_mother, delta, true)
	else:
		resolver.advance(delta, _jaguar, [], false)
		_jaguar.float_in_place(delta)
