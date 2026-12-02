extends RefCounted
## Remember a stationary location sample and infer a sortie while away from the juveniles.

signal sense_result(candidate: Node3D)

var query_patrol: Callable
var sensing_disabled := false
var target: Node3D
var candidate: Node3D
var _guard
var _still := false
var _before := Vector3.ZERO
var _moving := false
var _remembered: Node3D
var _location := Vector3.INF


func bind(round_root) -> void:
	_guard = round_root
	query_patrol = _guard.jaguar.sense_patrol


func observe_motion(before: Vector3, yaw_before: float, interrupted: bool) -> void:
	var moved: Vector3 = (_guard.mother.global_position - before).slide(Vector3.UP)
	var turned := angle_difference(yaw_before, _guard.mother.global_rotation.y)
	_before = before
	_moving = not interrupted and not moved.is_zero_approx()
	_still = not interrupted and not _moving and is_zero_approx(turned)


func is_still() -> bool:
	return _still


func resolve() -> void:
	if has_target():
		if not _guard.jaguar.has_live_actor(target):
			finish_excursion()
		return
	if not _allows_sensing() or not _guard.jaguar.is_patrol_candidate(_remembered):
		_forget_location()
	if not _still or not _allows_sensing() or not query_patrol.is_valid():
		_publish_result(null)
		return
	var reported := query_patrol.call() as Node3D
	if not _guard.jaguar.is_patrol_candidate(reported):
		_forget_location()
		return
	if candidate != reported:
		_remembered = reported
		_location = reported.global_position
		_publish_result(reported)


func consider_sortie(center: Vector3, half_angle_degrees: float, crossing_boundary: bool) -> void:
	if _moving and _allows_sensing() and _guard.jaguar.is_patrol_candidate(_remembered):
		var current: Vector3 = _guard.mother.global_position
		var step := (current - _before).slide(Vector3.UP)
		var toward_patrol := (_location - _before).slide(Vector3.UP)
		var outward := not crossing_boundary or _distance_squared(current, center) > _distance_squared(_before, center)
		if outward and step.angle_to(toward_patrol) <= deg_to_rad(half_angle_degrees):
			target = _remembered
	if crossing_boundary or has_target():
		_forget_location()


func finish_excursion() -> void:
	target = null
	_forget_location()


func stepped_outside(center: Vector3, radius: float) -> bool:
	var radius_squared := radius * radius
	return _moving and _distance_squared(_before, center) <= radius_squared \
		and _distance_squared(_guard.mother.global_position, center) > radius_squared


func has_target() -> bool:
	return is_instance_valid(target)


func playtest_status() -> String:
	if not _location.is_finite():
		return ""
	var local: Vector3 = _guard.mother.to_local(_location)
	var side := "右" if local.x >= 0.0 else "左"
	var bearing := absf(rad_to_deg(atan2(local.x, -local.z)))
	return "上次感知到巡逻豹 · 从正前方往%s %.0f° · 约 %.0f 米" % [side, bearing, Vector2(local.x, local.z).length()]


func _allows_sensing() -> bool:
	return _guard.can_spawn() and not sensing_disabled and _guard.alarm.species == &"" \
		and not _guard.jaguar.threatens_juveniles() and not _guard.pursuit.is_locked() \
		and not _guard.pursuit.over_limit \
		and not _guard.mother.returning


func _forget_location() -> void:
	_remembered = null
	_location = Vector3.INF
	_publish_result(null)


func _publish_result(result: Node3D) -> void:
	if candidate != result:
		candidate = result
		sense_result.emit(candidate)


func _distance_squared(first: Vector3, second: Vector3) -> float:
	return (first - second).slide(Vector3.UP).length_squared()
