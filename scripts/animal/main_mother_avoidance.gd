extends "res://scripts/animal/local_avoidance.gd"
## Advisory snout sweep for the enlarged Main visual. The torso stays authoritative.
const Fit = preload("res://resources/animal/p11_collision_fit.tres")
@export_range(0.05, 0.5, 0.01) var shore_stall_seconds := 0.2
var water_route: Callable
var _head_body: CharacterBody3D
var _head_offset := Vector3.ZERO
var _head_reach := 0.0
var _contact_blocked_yaw := NAN
var _contact_detour_yaw := NAN
var _contact_search_position := Vector3.INF
var _contact_search_yaw := 0.0
var _watch_shore_progress := false
var _shore_stall_time := 0.0
var _shore_progress_position := Vector3.ZERO
var _shore_turn_side := 0.0


func bind_head(display_scale: float) -> void:
	var bounds: AABB = Fit.hulls[&"caiman"][1]
	_head_offset = bounds.get_center() * display_scale
	# The fitted resource is a standing pose. Center the height on the Main
	# body so the same probe covers the floating head at the lowered waterline.
	_head_offset.y = 0.0
	_head_reach = maxf(absf(bounds.position.z), absf(bounds.end.z)) * display_scale
	_head_body = CharacterBody3D.new()
	_head_body.name = "HeadProbe"
	_head_body.collision_layer = 0
	_head_body.collision_mask = actor.collision_mask
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = bounds.size * display_scale
	_head_body.add_child(collider)
	add_child(_head_body)


func _head_pose(pose: Transform3D) -> Transform3D:
	return pose.translated_local(_head_offset)

func bind_head_to_peers(own_core: StaticBody3D) -> void:
	_head_body.collision_mask = own_core.collision_layer
	_head_body.add_collision_exception_with(own_core)


func _head_guard_enabled() -> bool:
	# A mandatory route can contain bends laid out for the original torso.
	# Use the existing stall/replan gate before falling back to that safe body.
	return _head_body != null and not (returning and _path_retried)

func _head_contacts(pose: Transform3D, motion: Vector3, ignored: Array[RID] = []) -> Dictionary:
	var query := PhysicsTestMotionParameters3D.new()
	query.from = pose
	query.motion = motion
	query.margin = collision_margin
	query.recovery_as_collision = true
	query.max_collisions = actor.max_slides
	query.exclude_bodies = ignored
	var result := PhysicsTestMotionResult3D.new()
	PhysicsServer3D.body_test_motion(_head_body.get_rid(), query, result)
	var walls := {}
	for index in result.get_collision_count():
		var normal := result.get_collision_normal(index)
		if normal.dot(Vector3.UP) >= cos(profile.max_slope_rad):
			continue
		var rid := result.get_collider_rid(index)
		var hit: Dictionary = walls.get(rid, {"depth": 0.0, "normals": []})
		hit.depth = maxf(hit.depth, result.get_collision_depth(index))
		normal.y = 0.0
		hit.normals.append(normal)
		walls[rid] = hit
	return walls


func _head_step_clear(from: Transform3D, to: Transform3D) -> bool:
	var motion := to.origin - from.origin
	var current := _head_contacts(from, Vector3.ZERO)
	var permitted: Array[RID] = []
	for rid: RID in current:
		for normal: Vector3 in current[rid].normals:
			if motion.dot(normal) < 0.0:
				return false
		permitted.append(rid)
	if not motion.is_zero_approx() and not _head_contacts(from, motion, permitted).is_empty():
		return false
	var destination := _head_contacts(to, Vector3.ZERO)
	for rid: RID in destination:
		if not current.has(rid) or destination[rid].depth > current[rid].depth + collision_margin:
			return false
	return true


func _quick_turn_clear(yaw: float) -> bool:
	return super._quick_turn_clear(yaw) and (
		_head_body == null or _head_body.collision_mask != peer_layer or
		_head_step_clear(_head_pose(_pose(rotation.y, Vector3.ZERO)), _head_pose(_pose(yaw, Vector3.ZERO))))


func _release_advisory_contact(yaw: float, shift: Vector3) -> bool:
	# Only the terrain snout guide may yield during contact recovery.
	if not _head_guard_enabled() or not (_head_body.collision_mask & obstacle_mask):
		return false
	var pose := _pose(yaw, Vector3.ZERO)
	if water_route.is_valid() and not water_route.call(pose, pose.translated(shift)):
		return false
	return super._path_clear(yaw, shift, Vector3.ZERO, {})


func clear_motion() -> void:
	super.clear_motion()
	_reset_shore_progress()


func _navigate(desired_yaw: float, speed: float, delta: float, turn_side: float = 0.0) -> void:
	_watch_shore_progress = swim_only and water_route.is_valid() and speed > 0.0 and not returning and not _at_branch
	if not _watch_shore_progress or turn_side != _shore_turn_side:
		_reset_shore_progress()
	_shore_turn_side = turn_side
	# Once contact recovery starts, its own retreat does not restart the waiting period.
	var recovering := _blocked_travel > 0.0 and _shore_stall_time >= shore_stall_seconds
	if not recovering and (_shore_stall_time == 0.0 or _made_shore_progress()):
		_reset_shore_progress()
	super._navigate(desired_yaw, speed, delta, turn_side)
	if not _watch_shore_progress or (recovering and _blocked_travel > 0.0):
		return
	if recovering or motion_state == Motion.MANUAL or _made_shore_progress():
		_reset_shore_progress()
	else:
		_shore_stall_time += delta
	if motion_state == Motion.BLOCKED and not _can_start_contact_recovery():
		motion_state = Motion.AVOID


func _made_shore_progress() -> bool:
	var travel := (position - _shore_progress_position).slide(Vector3.UP).length()
	return travel >= collision_margin


func _reset_shore_progress() -> void:
	_shore_stall_time = 0.0
	_shore_progress_position = position


func _can_start_contact_recovery() -> bool:
	return not _watch_shore_progress or _shore_stall_time >= shore_stall_seconds


func _clear_contact_recovery() -> void:
	super._clear_contact_recovery()
	_contact_blocked_yaw = NAN
	_contact_detour_yaw = NAN
	_contact_search_position = Vector3.INF


func _can_resume_at_contact(yaw: float, heading: Vector3, turn_side: float) -> bool:
	if swim_only and water_route.is_valid() and _blocked_travel > 0.0 \
			and is_zero_approx(turn_side) and _corner_release_used > 0.0:
		return false
	return super._can_resume_at_contact(yaw, heading, turn_side)


func _recover_at_contact(delta: float, turn_side: float, speed: float) -> bool:
	if not swim_only or not water_route.is_valid() or speed <= 0.0 or not is_zero_approx(turn_side):
		return super._recover_at_contact(delta, turn_side, speed)
	var yaw := rotation.y
	if is_nan(_contact_blocked_yaw):
		_contact_blocked_yaw = yaw
	if is_nan(_contact_detour_yaw) and (position.distance_to(_contact_search_position) >= collision_margin \
			or absf(angle_difference(_contact_search_yaw, yaw)) >= avoidance_angle * 0.25):
		_contact_search_position = position
		_contact_search_yaw = yaw
		var step := absf(speed) * delta
		var distance := maxf(look_ahead, absf(speed) * maxf(anticipation_seconds, delta))
		_contact_detour_yaw = _find_contact_detour(yaw, step, distance)
		if not is_nan(_contact_detour_yaw):
			_avoid_side = signf(angle_difference(yaw, _contact_detour_yaw))
	if not is_nan(_contact_detour_yaw):
		var next_yaw := rotate_toward(yaw, _contact_detour_yaw, turn_speed * delta)
		if _is_clear(next_yaw, Vector3.ZERO):
			rotation.y = next_yaw
			if not is_zero_approx(angle_difference(next_yaw, _contact_detour_yaw)):
				motion_state = Motion.AVOID
				return true
			_avoid_goal = NAN
			_avoid_heading = NAN
			_finishing_detour = false
			_corner_release_used = 0.0
			return false
		_contact_detour_yaw = NAN
	return super._recover_at_contact(delta, turn_side, speed)


func _find_contact_detour(yaw: float, step: float, distance: float) -> float:
	for index in range(1, 9):
		var angle := minf(avoidance_angle * index * 0.5, PI) if index < 8 else PI
		for side: float in [_avoid_side, -_avoid_side]:
			var candidate := yaw + side * angle
			if absf(angle_difference(_contact_blocked_yaw, candidate)) < avoidance_angle * 0.5:
				continue
			var heading := _heading(candidate) * _blocked_travel
			if _is_clear(candidate, heading * step) and _is_clear(candidate, heading * look_ahead) \
					and (is_equal_approx(distance, look_ahead) or _is_clear(candidate, heading * distance)) \
					and _is_clear(candidate, Vector3.ZERO):
				return candidate
	return NAN


func _path_clear(yaw: float, motion: Vector3, offset: Vector3, touching: Dictionary) -> bool:
	if water_route.is_valid():
		var start := _pose(yaw, offset)
		if not water_route.call(_pose(rotation.y, Vector3.ZERO), start) or not water_route.call(start, start.translated(motion)):
			return false
	if not super._path_clear(yaw, motion, offset, touching):
		return false
	if not _head_guard_enabled():
		return true
	var from := _head_pose(_pose(rotation.y, Vector3.ZERO))
	if not motion.is_zero_approx():
		var candidate := _head_pose(_pose(yaw, offset))
		if not _head_contacts(candidate, Vector3.ZERO).is_empty() and not _head_step_clear(from, candidate):
			return false
		return _head_step_clear(candidate, candidate.translated(motion))
	var turn := angle_difference(rotation.y, yaw)
	var steps := maxi(1, ceili(absf(turn) * _head_reach / profile.rotation_sweep_step_m))
	for index in range(1, steps + 1):
		var t := float(index) / steps
		var next := _head_pose(_pose(rotation.y + turn * t, offset * t))
		if not _head_step_clear(from, next):
			return false
		from = next
	return true


func _contact_tangent(yaw: float, motion: Vector3) -> Vector3:
	if _head_guard_enabled() and not motion.is_zero_approx():
		var walls := _head_contacts(_head_pose(_pose(yaw, Vector3.ZERO)), motion)
		for hit in walls.values():
			for normal: Vector3 in hit.normals:
				if motion.dot(normal) < 0.0:
					return motion.slide(normal.normalized())
	return super._contact_tangent(yaw, motion)
