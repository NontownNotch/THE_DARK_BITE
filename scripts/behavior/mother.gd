extends MeshInstance3D
## Open water uses heading-based steering. Local safety overrides movement intent.

enum Motion { MANUAL, BRANCH, AVOID, BLOCKED, RETURN, DASH, QUICK_TURN }

@export var move_speed: float = 3.0
@export var forward_speed_multiplier: float = 1.5
@export var return_speed: float = 3.6
@export var turn_speed: float = 1.0
@export var steering_response: float = 1.2
@export var steering_brake: float = 1.8
@export_range(0.1, 1.0, 0.05) var stationary_turn_scale: float = 0.8
@export_range(0.1, 1.0, 0.05) var moving_turn_scale: float = 1.0
@export_range(0.0, 0.5, 0.05) var turn_slowdown: float = 0.2
@export var look_ahead: float = 1.5
@export var avoidance_angle: float = 0.8
@export_range(0.1, 2.0, 0.1) var anticipation_seconds: float = 0.9
@export_range(0.1, 1.0, 0.05) var avoidance_min_speed: float = 0.4
@export_range(0.1, 1.5, 0.05) var avoidance_turn_limit: float = 0.8
@export_range(0.01, 0.5, 0.01) var turn_intent_threshold: float = 0.1
@export_range(0.05, 0.5, 0.01) var corner_release_distance: float = 0.25
@export_range(0.1, 1.5, 0.1) var corner_release_speed: float = 0.8
@export_range(0.001, 0.1, 0.001) var collision_margin: float = 0.01
@export_flags_3d_physics var obstacle_mask: int = 1
@export var waypoint_tolerance: float = 0.3
@export var path_stall_seconds: float = 5.0
@export var dash_distance: float = 5.0
@export var dash_seconds: float = 0.35
@export var quick_turn_seconds: float = 0.45
@export var burst_cooldown: float = 1.0
@export_range(0.01, 0.05) var burst_turn_step: float = 0.05

var motion_state: Motion = Motion.MANUAL
var returning: bool = false
var home: Vector3
var _home_rotation: Vector3
var _yaw_rate: float = 0.0
var _return_center: Vector3
var _return_path_center: Vector3
var _return_radius: float = 0.0
var _at_branch: bool = false
var _branch_headings := Vector2.ZERO
var _branch_choice: float = NAN
var _body_shape := BoxShape3D.new()
var _body_shape_offset := Vector3.ZERO
var _avoid_heading: float = NAN
var _avoid_goal: float = NAN
var _avoid_side: float = 1.0
var _steering_side := 0.0
var _finishing_detour := false
var _corner_release_used: float = 0.0
var _blocked_travel := 0.0
var _recovery_side := 0.0
var _recovery_turn := 0.0
var _recovery_shift := Vector3.ZERO
var routes: Node3D
var return_path_reason: String = "idle"
var _return_points := PackedVector3Array()
var _return_index: int = 0
var _path_stall: float = 0.0
var _path_best: float = INF
var _path_retried: bool = false
var _burst = preload("res://scripts/behavior/mother_burst.gd").new()
var _motor
var spawn_generation := 0
## The Motor's virtual planner operates in world space.
var return_points_in_world_space := false


func _ready() -> void:
	home = position
	_home_rotation = rotation
	if mesh != null:
		_body_shape.size = mesh.get_aabb().size
	if get_parent().has_node("TerrainRoot"):
		routes = preload("res://scripts/level01/waypoint_routes.gd").new()
		routes.name = "Waypoints"
		add_child(routes, false, Node.INTERNAL_MODE_BACK)


func reset_actor() -> void:
	spawn_generation += 1
	_burst.clear(true)
	if _motor == null:
		position = home
		rotation = _home_rotation
	else:
		_motor.reset_main()
	_yaw_rate = 0.0
	_avoid_heading = NAN
	_avoid_goal = NAN
	_avoid_side = 1.0
	_steering_side = 0.0
	_finishing_detour = false
	_corner_release_used = 0.0
	_clear_contact_recovery()
	returning = false
	_return_points.clear()
	return_path_reason = "idle"
	motion_state = Motion.MANUAL
	set_branch_context(false)


func continuous_speed_limit_mps() -> float:
	var movement = _motor.avoidance if _motor != null else self
	return maxf(0.0, movement.move_speed * maxf(1.0, movement.forward_speed_multiplier))

func clear_motion() -> void:
	# Linear travel is computed per advance, never stored in the speed settings.
	_yaw_rate = 0.0
	_steering_side = 0.0
	_finishing_detour = false
	_clear_contact_recovery()
	_burst.clear()
	if _motor != null:
		_motor.clear_main()


func is_dashing() -> bool:
	if _motor != null:
		return _motor.avoidance.is_dashing()
	return _burst.active == "dash"


func take_chained_attack() -> String:
	if _motor != null:
		return _motor.avoidance.take_chained_attack()
	return _burst.take_attack()


func distance_to_offspring(offspring: Vector3) -> float:
	return Vector2(position.x, position.z).distance_to(Vector2(offspring.x, offspring.z))


func set_branch_context(narrow_junction: bool, left_yaw: float = 0.0, right_yaw: float = 0.0) -> void:
	# Only a confirmed narrow junction may supply routes; open water never does.
	_at_branch = narrow_junction
	_branch_headings = Vector2(left_yaw, right_yaw)
	_branch_choice = NAN
	if _motor != null:
		_motor.set_branch_context(narrow_junction, left_yaw, right_yaw)


func begin_return(center: Vector3, radius: float) -> void:
	clear_motion()
	returning = true
	_return_center = center
	_return_radius = radius
	_yaw_rate = 0.0
	_path_retried = false
	if _motor != null:
		_motor.begin_main_return(center, radius)
		return
	_request_return_path()


func update_return_center(center: Vector3) -> void:
	_return_center = center
	if _motor != null:
		_motor.update_main_return_center(center)
	elif returning and is_instance_valid(routes):
		var drift := (center - _return_path_center).slide(Vector3.UP).length()
		if drift > maxf(waypoint_tolerance, _return_radius - waypoint_tolerance):
			_request_return_path()


func cancel_return() -> void:
	returning = false
	motion_state = Motion.MANUAL
	if _motor != null:
		_motor.avoidance.cancel_return()


func _request_return_path() -> void:
	_return_path_center = _return_center
	_return_points.clear()
	_return_index = 0
	_path_stall = 0.0
	_path_best = INF
	return_path_reason = "local_only"
	if is_instance_valid(routes):
		var target := _return_center if return_points_in_world_space else get_parent_node_3d().to_global(_return_center)
		target.y = global_position.y
		var result: Dictionary = routes.request_path(global_position, target, "mother")
		return_path_reason = result.reason
		_return_points = result.points


func advance(intent: Dictionary, delta: float) -> bool:
	if _motor != null:
		return _motor.advance_main(intent, delta)
	if intent.get("motion_paused", false):
		clear_motion()
		return false
	motion_state = Motion.MANUAL
	if returning:
		_burst.clear()
		motion_state = Motion.RETURN
		var distance := distance_to_offspring(_return_center)
		if distance <= _return_radius:
			returning = false
			motion_state = Motion.MANUAL
			return true
		var target := _return_center
		if is_instance_valid(routes):
			if _return_points.is_empty():
				motion_state = Motion.BLOCKED
				return false
			while _return_index < _return_points.size()-1 and global_position.distance_to(_return_points[_return_index]) <= waypoint_tolerance:
				_return_index += 1
				_path_best = INF
				_path_stall = 0.0
			target = _return_points[_return_index] if return_points_in_world_space else get_parent_node_3d().to_local(_return_points[_return_index])
			distance = position.distance_to(target)
			if distance < _path_best-0.03:
				_path_stall = 0.0
				_path_best = distance
			else:
				_path_stall += delta
			if _path_stall >= path_stall_seconds:
				if not _path_retried:
					_path_retried = true
					_request_return_path()
				else:
					_return_points.clear()
					return_path_reason = "path_unreachable: movement stalled after one replan"
					routes._result(false, return_path_reason)
					motion_state = Motion.BLOCKED
				return false
		var direction := target - position
		direction.y = 0.0
		var yaw := atan2(-direction.x, -direction.z)
		# Turn toward the nest before advancing, and stop at its reasonable radius.
		var alignment := maxf(0.0, _heading(rotation.y).dot(direction.normalized()))
		var speed := minf(return_speed * alignment, distance / delta)
		if is_instance_valid(routes) and absf(angle_difference(rotation.y, yaw)) > 0.2:
			speed = 0.0
		_navigate(yaw, speed, delta)
		return false
	if _burst.advance(self, intent, delta):
		return false
	var turn := clampf(float(intent.get("turn", intent.side)), -1.0, 1.0)
	var forward := clampf(float(intent.forward), -1.0, 1.0)
	var turn_side := -signf(turn) if absf(turn) > turn_intent_threshold else 0.0
	if not is_zero_approx(turn_side) and turn_side != _steering_side:
		# A fresh directional intention cancels the previous detour's ownership.
		_avoid_goal = NAN
		_avoid_heading = NAN
		_avoid_side = turn_side
		_finishing_detour = false
		_clear_contact_recovery()
	elif is_zero_approx(turn_side) and not is_zero_approx(_steering_side) and not is_nan(_avoid_heading):
		# Finish the accepted detour instead of steering back to its old anchor.
		_avoid_goal = _avoid_heading
		_finishing_detour = true
	_steering_side = turn_side
	_steer(turn, forward, delta)
	var desired_yaw := rotation.y + _yaw_rate * delta
	if _at_branch:
		if intent.side != 0:
			var choice: float = _branch_headings.x if intent.side < 0 else _branch_headings.y
			if choice != _branch_choice:
				_avoid_heading = NAN
				_avoid_goal = NAN
			_branch_choice = choice
		if not is_nan(_branch_choice):
			motion_state = Motion.BRANCH
			desired_yaw = _branch_choice
			_yaw_rate = 0.0
	# Bend with the body's actual turn, including its short release tail.
	var speed_scale := 1.0 - turn_slowdown * clampf(absf(_yaw_rate) / maxf(turn_speed, 0.001), 0.0, 1.0)
	if forward > 0.0:
		speed_scale *= forward_speed_multiplier
	_navigate(desired_yaw, forward * move_speed * speed_scale, delta, turn_side)
	return false


func _steer(turn: float, forward: float, delta: float) -> void:
	# Reins request a turn; the body builds angular momentum instead of snapping.
	var rate_limit := turn_speed * lerpf(stationary_turn_scale, moving_turn_scale, absf(forward))
	var target := -turn * rate_limit
	var reversing := _yaw_rate * target < 0.0
	var braking := reversing or absf(target) < absf(_yaw_rate)
	var response := steering_brake if braking else steering_response
	# A reversal must pass through rest before building momentum on the new side.
	_yaw_rate = move_toward(_yaw_rate, 0.0 if reversing else target, response * delta)


func _navigate(desired_yaw: float, speed: float, delta: float, turn_side: float = 0.0) -> void:
	var travel_sign := signf(speed)
	if _blocked_travel != 0.0:
		if _blocked_travel == travel_sign and not returning and not _at_branch and _can_start_contact_recovery():
			if _recover_at_contact(delta, turn_side, speed):
				return
			desired_yaw = rotation.y
		_clear_contact_recovery()
	if _finishing_detour:
		var remaining := angle_difference(rotation.y, _avoid_goal) if not is_nan(_avoid_goal) else 0.0
		_finishing_detour = not is_zero_approx(speed) and absf(remaining) > turn_speed * delta
		if _finishing_detour:
			desired_yaw = _avoid_goal
			turn_side = signf(remaining)
	var anticipation := anticipation_seconds if is_zero_approx(turn_side) else 0.0
	var probe_distance := maxf(look_ahead, absf(speed) * maxf(anticipation, delta))
	if not is_zero_approx(speed):
		if not is_nan(_avoid_goal):
			_avoid_goal = desired_yaw if returning or _at_branch or _finishing_detour else _avoid_goal + angle_difference(rotation.y, desired_yaw)
			desired_yaw = _avoid_goal
		var travel := _heading(desired_yaw) * signf(speed) * probe_distance
		if not _is_clear(desired_yaw, travel):
			_avoid_goal = desired_yaw
			_avoid_heading = _find_bypass(desired_yaw, probe_distance, signf(speed), false, turn_side)
			if is_nan(_avoid_heading):
				_finishing_detour = false
				motion_state = Motion.BLOCKED
			else:
				motion_state = Motion.AVOID
				desired_yaw = _avoid_heading
				# Carry a completed local turn into the next bend. Keep fixed route
				# goals for RETURN/BRANCH; never advance the anchor in a dead end.
				var completed := angle_difference(_avoid_goal, rotation.y)
				var remaining := angle_difference(rotation.y, desired_yaw)
				if not returning and not _at_branch and is_zero_approx(turn_side) and completed*remaining > 0.0 and absf(completed) >= avoidance_turn_limit - turn_speed*delta:
					_avoid_goal = rotation.y
		elif not is_nan(_avoid_goal):
			motion_state = Motion.AVOID
			_avoid_heading = NAN
			if absf(angle_difference(rotation.y, desired_yaw)) <= turn_speed * delta:
				_avoid_goal = NAN
	else:
		_avoid_goal = NAN
		_avoid_heading = NAN
	var body_yaw := desired_yaw
	if not is_nan(_avoid_goal):
		body_yaw = _avoid_goal + clampf(angle_difference(_avoid_goal, desired_yaw), -avoidance_turn_limit, avoidance_turn_limit)
	var next_yaw := rotate_toward(rotation.y, body_yaw, turn_speed * delta)
	var turn_blocked := not _is_clear(next_yaw, Vector3.ZERO)
	if turn_blocked:
		if (not is_zero_approx(speed) or returning or not is_zero_approx(turn_side)) \
				and _release_corner(next_yaw, delta, -1.0 if speed < 0.0 else 1.0):
			motion_state = Motion.AVOID
			return
		motion_state = Motion.AVOID if not is_nan(_avoid_heading) and not is_zero_approx(speed) else Motion.BLOCKED
		if motion_state == Motion.AVOID:
			_avoid_heading = _find_bypass(_avoid_goal, probe_distance, signf(speed), true, turn_side)
			if not is_nan(_avoid_heading):
				desired_yaw = _avoid_heading
		_yaw_rate = 0.0
		# A refused turn must not prevent backing away along the current heading.
		next_yaw = rotation.y
	rotation.y = next_yaw
	var direction := _heading(rotation.y) * signf(speed)
	if motion_state == Motion.AVOID:
		var bypass := _heading(desired_yaw) * signf(speed)
		# A long body may need a swept lateral stroke while its rear clears a root.
		if (turn_blocked or not _is_clear(rotation.y, direction * absf(speed) * delta)) and _is_clear(rotation.y, bypass * probe_distance):
			direction = bypass
		var bend := minf(absf(angle_difference(rotation.y, desired_yaw)) / (PI * 0.5), 1.0)
		speed *= lerpf(1.0, avoidance_min_speed, bend)
	var motion := direction * absf(speed) * delta
	var fraction := _safe_fraction(rotation.y, motion)
	# Project the retained travel intention, not a safety heading that may have
	# rotated to face the wall normal and lost all tangent component.
	var contact_motion := _heading(_avoid_goal) * speed * delta if not is_nan(_avoid_goal) else motion
	var tangent := _contact_tangent(rotation.y, contact_motion) * (1.0 - fraction) if fraction < 1.0 else Vector3.ZERO
	# Every displacement is swept, including the shortened final contact step.
	position += motion * fraction
	var slide := tangent * _safe_fraction(rotation.y, tangent) if not tangent.is_zero_approx() else Vector3.ZERO
	position += slide
	if fraction < 1.0:
		motion_state = Motion.AVOID if fraction > 0.0 or not slide.is_zero_approx() else Motion.BLOCKED
		if motion_state == Motion.BLOCKED and not returning and not _at_branch:
			_blocked_travel = travel_sign
			_corner_release_used = 0.0
	elif not motion.is_zero_approx() and motion_state == Motion.BLOCKED:
		motion_state = Motion.AVOID
	if not motion.is_zero_approx() and fraction >= 1.0 and _is_clear(rotation.y, direction * probe_distance):
		_corner_release_used = 0.0


func _clear_contact_recovery() -> void:
	_blocked_travel = 0.0
	_recovery_side = 0.0
	_recovery_turn = 0.0
	_recovery_shift = Vector3.ZERO


func _can_start_contact_recovery() -> bool:
	return true


func _recover_at_contact(delta: float, turn_side: float, _speed: float) -> bool:
	var yaw := rotation.y
	var heading := _heading(yaw) * _blocked_travel
	if _can_resume_at_contact(yaw, heading, turn_side):
		_avoid_goal = NAN
		_avoid_heading = NAN
		_finishing_detour = false
		_corner_release_used = 0.0
		return false
	# Continue an accepted release stroke before trying to turn again.
	var release_limit := maxf(look_ahead, corner_release_distance)
	var step := minf(corner_release_speed * delta, release_limit - _corner_release_used)
	if step > 0.0 and not _recovery_shift.is_zero_approx():
		var shift := _recovery_shift * step
		if _is_clear(yaw, shift) or _release_advisory_contact(yaw, shift):
			_apply_contact_shift(_recovery_shift, step)
			return true
		_recovery_shift = Vector3.ZERO
	# A distant candidate can be clear while the first turn at the wall is impossible.
	# Check the next rotation directly, and keep the side once a turn starts.
	var preferred := turn_side if not is_zero_approx(turn_side) else _avoid_side
	var sides := [_recovery_side] if _recovery_side != 0.0 else [preferred, -preferred]
	var turn_step := minf(turn_speed * delta, PI - _recovery_turn)
	if turn_step > 0.0:
		for side: float in sides:
			if (is_zero_approx(turn_side) or side == turn_side) and _is_clear(yaw + turn_step * side, Vector3.ZERO):
				rotation.y += turn_step * side
				_recovery_side = side
				_recovery_turn += turn_step
				motion_state = Motion.AVOID
				return true
	if step > 0.0:
		var diagonal := heading.cross(Vector3.UP) * preferred
		var retreats := [-heading, (-heading + diagonal).normalized(), (-heading - diagonal).normalized(), diagonal, -diagonal]
		for direction: Vector3 in retreats:
			if _is_clear(yaw, direction * step):
				_apply_contact_shift(direction, step)
				return true
		# The concrete motor can release an advisory shape while keeping the torso swept.
		for direction: Vector3 in retreats:
			if _release_advisory_contact(yaw, direction * step):
				_apply_contact_shift(direction, step)
				return true
	if turn_step > 0.0:
		for side: float in sides:
			var next_yaw := yaw + turn_step * side
			if (is_zero_approx(turn_side) or side == turn_side) and _release_advisory_contact(next_yaw, Vector3.ZERO):
				rotation.y = next_yaw
				_recovery_side = side
				_recovery_turn += turn_step
				motion_state = Motion.AVOID
				return true
	motion_state = Motion.BLOCKED
	return true


func _can_resume_at_contact(yaw: float, heading: Vector3, _turn_side: float) -> bool:
	return _is_clear(yaw, heading * look_ahead)


func _apply_contact_shift(direction: Vector3, step: float) -> void:
	position += direction * step
	_corner_release_used += step
	_recovery_shift = direction
	_recovery_side = 0.0
	_recovery_turn = 0.0
	motion_state = Motion.AVOID


func _release_advisory_contact(_yaw: float, _shift: Vector3) -> bool:
	return false


func _release_corner(yaw: float, delta: float, travel_sign: float) -> bool:
	# A short swept shift must make this frame's intended turn fit immediately.
	var step := minf(corner_release_speed * delta, corner_release_distance - _corner_release_used)
	if step <= 0.0:
		return false
	var directions := [_heading(rotation.y + _avoid_side * PI * 0.5), _heading(rotation.y - _avoid_side * PI * 0.5)]
	if _can_start_contact_recovery():
		directions.push_front(-_heading(rotation.y) * travel_sign)
	for direction: Vector3 in directions:
		var shift: Vector3 = direction * step
		if _is_clear(rotation.y, shift) and _is_clear_from(yaw, Vector3.ZERO, shift):
			position += shift
			rotation.y = yaw
			_corner_release_used += step
			return true
	return false


func _contact_tangent(yaw: float, motion: Vector3) -> Vector3:
	if motion.is_zero_approx():
		return Vector3.ZERO
	var query := _shape_query(yaw, motion, Vector3.ZERO)
	var space := get_world_3d().direct_space_state
	var unsafe := space.cast_motion(query)[1]
	var world_motion := query.motion
	query.transform.origin += world_motion * unsafe + world_motion.normalized() * collision_margin * 2.0
	query.motion = Vector3.ZERO # get_rest_info ignores motion; probe the contact pose.
	query.margin += collision_margin
	var contact := space.get_rest_info(query)
	if contact.is_empty():
		return Vector3.ZERO
	var normal: Vector3 = contact.normal
	normal.y = 0.0
	if normal.is_zero_approx() or world_motion.dot(normal) >= 0.0:
		return Vector3.ZERO
	var slide := world_motion.slide(normal.normalized())
	return get_parent_node_3d().global_basis.inverse() * slide if get_parent_node_3d() != null else slide


func _find_bypass(yaw: float, distance: float, travel_sign: float, prefer_current: bool = false, turn_side: float = 0.0) -> float:
	var candidates: Array[float] = []
	if not is_nan(_avoid_heading) and absf(angle_difference(yaw, _avoid_heading)) <= PI*0.5:
		candidates.append(_avoid_heading)
	# Fine angles fit narrow bends; keep the chosen side until it becomes unsafe.
	for step in range(1, 9):
		for side in [_avoid_side, -_avoid_side]:
			candidates.append(yaw + side * minf(avoidance_angle * step / 4.0, PI * 0.5))
	# When turning is refused, first seek travel with the current body orientation.
	for current_shape in [prefer_current, not prefer_current]:
		for candidate in candidates:
			# A held steering intent rules out the opposite detour for both shapes.
			if not is_zero_approx(turn_side) and angle_difference(rotation.y, candidate) * turn_side <= 0.0:
				continue
			var travel := _heading(candidate) * travel_sign * distance
			if _is_clear(rotation.y if current_shape else candidate, travel):
				_avoid_side = 1.0 if angle_difference(yaw, candidate) >= 0.0 else -1.0
				return candidate
	return NAN


func _safe_fraction(yaw: float, motion: Vector3) -> float:
	if _is_clear(yaw, motion):
		return 1.0
	if not _is_clear(yaw, Vector3.ZERO):
		return 0.0
	var low := 0.0
	var high := 1.0
	for step in 10:
		var mid := (low + high) * 0.5
		if _is_clear(yaw, motion * mid):
			low = mid
		else:
			high = mid
	# Reserve a gap so local/world rounding cannot turn contact into overlap.
	return maxf(0.0, low - collision_margin / maxf(motion.length(), collision_margin))


func _heading(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


func _quick_turn_clear(_yaw: float) -> bool:
	return true # This geometry backend has terrain only.


func _is_clear(yaw: float, motion: Vector3) -> bool:
	return _is_clear_from(yaw, motion, Vector3.ZERO)


func _is_clear_from(yaw: float, motion: Vector3, offset: Vector3) -> bool:
	var query := _shape_query(yaw, motion, offset)
	if not offset.is_zero_approx():
		query.margin += collision_margin # The completed turn also needs reserve.
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(query, 1).is_empty():
		return false
	if space.cast_motion(query)[0] < 1.0:
		return false
	# Convex sweep tolerances can report clear while the destination overlaps.
	query.transform.origin += query.motion
	query.motion = Vector3.ZERO
	return space.intersect_shape(query, 1).is_empty()


func _shape_query(yaw: float, motion: Vector3, offset: Vector3) -> PhysicsShapeQueryParameters3D:
	# Shape sweeps use existing collision bodies only; no scene content is created.
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body_shape
	query.collision_mask = obstacle_mask
	query.margin = collision_margin
	query.transform = (global_transform * Transform3D(Basis(Vector3.UP, yaw - rotation.y), Vector3.ZERO)).translated_local(_body_shape_offset)
	query.transform.origin += get_parent_node_3d().global_basis * offset if get_parent_node_3d() != null else offset
	query.motion = get_parent_node_3d().global_basis * motion if get_parent_node_3d() != null else motion
	return query
