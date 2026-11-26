class_name JaguarMotionAdapter
extends "res://scripts/level01/jaguar_motion.gd"
## Opt-in AI port: original plan/territory/search helpers, normalized intent only.
var body: AnimalActor
var _before := Vector3.ZERO
var _progress_sq := 0.0
var _height_offset := 0.0
var _generation := -1
var permission: Callable
var crouch_requested := false
var _submitted := false

func bind(real_actor: AnimalActor, ai_proxy: Node3D, route_source: Node3D = null, nest_position := Vector3.ZERO, allowed: Callable = Callable()) -> void:
	body = real_actor
	actor = ai_proxy
	permission = allowed
	if route_source != null:
		super.setup(ai_proxy, route_source, nest_position)
		_height_offset = route_source.jaguar_height - body.profile.body_size_m.y / 2
	_before = body.global_position
	_generation = body.spawn_generation
	body.motor.motion_constraint = allows_pose
	sync_proxy()

func allows_pose(from: Transform3D, to: Transform3D) -> bool:
	if routes == null:
		return true # Explicit flat fixture; never used as a production permission.
	if not permission.is_valid():
		return false # Fail closed: bind actual Territory.allowed before real routes.
	# AI already chose a route. Preserve its surface permission on the actual
	# Motor step, without applying the old sphere's collision a second time.
	if from.origin.is_equal_approx(to.origin):
		return true
	if guard_step_permission.is_valid() and not guard_step_permission.call(from.origin, to.origin):
		return false
	for point in [from.origin.lerp(to.origin, 0.5), to.origin]:
		var projected: Vector3 = routes._surface(point)
		if not in_bounds(projected) or not permission.call(projected):
			return false
	return true

func sync_proxy() -> void:
	actor.global_transform = body.global_transform
	actor.global_position.y += _height_offset

func navigation_point(point: Vector3) -> Vector3:
	if routes != null and body.state.locomotion in [&"SurfaceSwim", &"BankTransition"]:
		# Planner elevations come from the route surface, not from buoyancy.
		# Keep the actual pose for sight, attack distance and physical movement.
		return routes._surface(point)
	return point

func begin_ai_tick() -> void:
	_submitted = false
	sync_proxy()

func finish_ai_tick(delta: float) -> void:
	if _submitted:
		return
	var yaw_error := angle_difference(body.global_rotation.y, actor.global_rotation.y)
	if is_zero_approx(yaw_error):
		return
	var intent := AnimalIntent.create(Vector2.ZERO, &"AI")
	intent.legacy = true
	var turn_rate: float = body.motor.avoidance.turn_speed * body.motor.avoidance.stationary_turn_scale
	intent.turn = -clampf(yaw_error / maxf(turn_rate * delta, 0.000001), -1.0, 1.0)
	body.adapter.submit(intent)

func actual_progress_squared() -> float:
	return _progress_sq

func record_feedback() -> void:
	_progress_sq = (body.global_position - _before).slide(Vector3.UP).length_squared()
	_before = body.global_position
	var still := is_zero_approx(_progress_sq) and is_zero_approx(body.motor.angular_velocity_radps)
	if _submitted and body.motor.last_rejection != &"" and still:
		reason = "path_unreachable: Motor " + str(body.motor.last_rejection)
		points.clear()
	sync_proxy()

func walk(speed: float, delta: float) -> bool:
	if body == null or delta <= 0 or not is_finite(delta) or points.is_empty():
		return false
	if _generation != body.spawn_generation or body.state.life != &"Alive":
		clear_request()
		reason = "inactive_or_reset"
		return false
	var position := body.global_position + Vector3.UP * _height_offset
	# Authored route heights come from a centre ray. The compound body can stand
	# higher on a slope, so progress follows X/Z while Motor owns floor contact.
	while _index < points.size() and _passed_waypoint(position):
		_index += 1
	if _index == points.size():
		points.clear()
		reason = "arrived: actual Motor position"
		return true
	var offset := points[_index] - position
	offset.y = 0
	var full_speed: float = body.motor.avoidance.move_speed * body.motor.avoidance.forward_speed_multiplier
	if body.state.locomotion in [&"SurfaceSwim", &"BankTransition"] and body.motor.get("settings") != null:
		full_speed = body.motor.settings.speed_mps
	var intent := AnimalIntent.create(Vector2.ZERO, &"AI")
	intent.crouch = crouch_requested
	# Slow the last step using the caller's physical dt; arrival never predicted.
	intent.move_world = offset.normalized() * minf(speed, offset.length() / delta) / full_speed
	intent.move_world = intent.move_world.limit_length()
	return _submit(intent)

func _passed_waypoint(position: Vector3) -> bool:
	var offset := position - points[_index]
	offset.y = 0
	if offset.length() <= waypoint_tolerance:
		return true
	if _index + 1 >= points.size() or offset.length() > body.profile.body_radius_m:
		return false
	var onward := points[_index + 1] - points[_index]
	onward.y = 0
	# Recovery can push the compound body just past a sampled waypoint.
	# Motor still checks the direct step toward the next one.
	return offset.dot(onward) > 0

func _submit(intent: AnimalIntent) -> bool:
	_submitted = body.adapter.submit(intent)
	if not _submitted:
		reason = str(body.adapter.last_rejection)
	return false

func clear_request() -> void:
	points.clear()
	body.adapter.clear()
	_progress_sq = 0
	_before = body.global_position
	_generation = body.spawn_generation
