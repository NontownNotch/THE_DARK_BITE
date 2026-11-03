extends MeshInstance3D
## Open water uses heading-based steering. Local safety overrides movement intent.

enum Motion { MANUAL, BRANCH, AVOID, BLOCKED, RETURN }

@export var move_speed: float = 3.0
@export var return_speed: float = 3.6
@export var turn_speed: float = 1.4
@export var steering_response: float = 4.0
@export var look_ahead: float = 1.5
@export var avoidance_angle: float = 0.8
@export_flags_3d_physics var obstacle_mask: int = 1

var motion_state: Motion = Motion.MANUAL
var returning: bool = false
var home: Vector3
var _home_rotation: Vector3
var _yaw_rate: float = 0.0
var _return_center: Vector3
var _return_radius: float = 0.0
var _at_branch: bool = false
var _branch_headings := Vector2.ZERO
var _branch_choice: float = NAN
var _body_shape := BoxShape3D.new()


func _ready() -> void:
	home = position
	_home_rotation = rotation
	if mesh != null:
		_body_shape.size = mesh.get_aabb().size


func reset_actor() -> void:
	position = home
	rotation = _home_rotation
	_yaw_rate = 0.0
	returning = false
	motion_state = Motion.MANUAL
	set_branch_context(false)


func distance_to_offspring(offspring: Vector3) -> float:
	return Vector2(position.x, position.z).distance_to(Vector2(offspring.x, offspring.z))


func set_branch_context(narrow_junction: bool, left_yaw: float = 0.0, right_yaw: float = 0.0) -> void:
	# Only a confirmed narrow junction may supply routes; open water never does.
	_at_branch = narrow_junction
	_branch_headings = Vector2(left_yaw, right_yaw)
	_branch_choice = NAN


func begin_return(center: Vector3, radius: float) -> void:
	returning = true
	_return_center = center
	_return_radius = radius
	_yaw_rate = 0.0


func advance(intent: Dictionary, delta: float) -> bool:
	motion_state = Motion.MANUAL
	if returning:
		motion_state = Motion.RETURN
		var distance := distance_to_offspring(_return_center)
		if distance <= _return_radius:
			returning = false
			motion_state = Motion.MANUAL
			return true
		var direction := _return_center - position
		direction.y = 0.0
		var yaw := atan2(-direction.x, -direction.z)
		# Turn toward the nest before advancing, and stop at its reasonable radius.
		var alignment := maxf(0.0, _heading(rotation.y).dot(direction.normalized()))
		var speed := minf(return_speed * alignment, distance / delta)
		_navigate(yaw, speed, delta)
		return false
	var turn := clampf(float(intent.get("turn", intent.side)), -1.0, 1.0)
	_yaw_rate = move_toward(_yaw_rate, -turn * turn_speed, steering_response * delta)
	var desired_yaw := rotation.y + _yaw_rate * delta
	if _at_branch:
		if intent.side != 0:
			_branch_choice = _branch_headings.x if intent.side < 0 else _branch_headings.y
		if not is_nan(_branch_choice):
			motion_state = Motion.BRANCH
			desired_yaw = _branch_choice
			_yaw_rate = 0.0
	_navigate(desired_yaw, float(intent.forward) * move_speed, delta)
	return false


func _navigate(desired_yaw: float, speed: float, delta: float) -> void:
	var probe_distance := maxf(look_ahead, absf(speed) * delta)
	if not is_zero_approx(speed):
		var travel := _heading(desired_yaw) * signf(speed) * probe_distance
		if not _is_clear(desired_yaw, travel):
			var found := false
			# Local alternatives only; concave/dead-end geometry is allowed to refuse.
			for offset in [avoidance_angle, -avoidance_angle, 2.0 * avoidance_angle, -2.0 * avoidance_angle]:
				var candidate: float = desired_yaw + offset
				if _is_clear(candidate, _heading(candidate) * signf(speed) * probe_distance):
					desired_yaw = candidate
					found = true
					break
			if not found:
				motion_state = Motion.BLOCKED
				_yaw_rate = 0.0
				return
			motion_state = Motion.AVOID
			_yaw_rate = 0.0
	var next_yaw := rotate_toward(rotation.y, desired_yaw, turn_speed * delta)
	if not _is_clear(next_yaw, Vector3.ZERO):
		motion_state = Motion.BLOCKED
		_yaw_rate = 0.0
		return
	rotation.y = next_yaw
	var motion := _heading(rotation.y) * speed * delta
	if _is_clear(rotation.y, motion):
		position += motion
	else:
		motion_state = Motion.BLOCKED


func _heading(yaw: float) -> Vector3:
	return Vector3(-sin(yaw), 0.0, -cos(yaw))


func _is_clear(yaw: float, motion: Vector3) -> bool:
	# Shape sweeps use existing collision bodies only; no scene content is created.
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body_shape
	query.collision_mask = obstacle_mask
	query.transform = global_transform * Transform3D(Basis(Vector3.UP, yaw - rotation.y), Vector3.ZERO)
	query.motion = get_parent_node_3d().global_basis * motion if get_parent_node_3d() != null else motion
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(query, 1).is_empty():
		return false
	return space.cast_motion(query)[0] >= 0.999
