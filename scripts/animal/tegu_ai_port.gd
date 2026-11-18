extends "res://scripts/behavior/enemy.gd"
## Legacy decisions, bounded waypoint intent, and a mirror of the actual Motor pose.
var body: AnimalActor
var intent: AnimalIntent
var _navigation_height: float
var removal_reason := ""
var _walk_requested := false

func bind(actor: AnimalActor) -> void:
	body = actor
	_navigation_height = spawn.y
	body.motor.motion_constraint = _allows_pose
	sync_pose()
	hide()

func _allows_pose(previous: Transform3D, next: Transform3D) -> bool:
	if behavior != Behavior.APPROACH or approach_planner.is_guarded(self, previous.origin):
		return true
	return not approach_planner.is_guarded(self, previous.origin.lerp(next.origin, 0.5)) and not approach_planner.is_guarded(self, next.origin)

func sync_pose() -> void:
	global_position = Vector3(body.global_position.x, _navigation_height, body.global_position.z)
	global_rotation.y = body.global_rotation.y

func reset_actor() -> void:
	super.reset_actor()
	removal_reason = ""
	if is_instance_valid(body):
		body.reset_actor()
		sync_pose()
		hide()

func drive(offspring: Vector3, dt: float, tick: int) -> void:
	sync_pose()
	intent = AnimalIntent.create(Vector2.ZERO, &"AI")
	intent.legacy = true
	_walk_requested = false
	var prior := behavior
	advance(offspring, dt)
	var driver = body.get_node("AnimationDriver")
	if behavior == Behavior.DEAD:
		body.state.life = &"Dead"
	elif behavior == Behavior.EXITED:
		intent.motion_paused = true
		body.hide()
	elif behavior == Behavior.HIT_REACT:
		if driver.clock.alias not in [&"hurt_L", &"hurt_R"]:
			body.get_node("CombatAdapter").clear()
			driver.request(&"hurt_L", true)
	elif behavior == Behavior.ATTACK_NEST and prior != behavior:
		body.get_node("CombatAdapter").request_lunge()
	elif behavior == Behavior.ATTACK_PREPARE:
		_face(offspring - global_position, dt)
		driver.request(&"alert")
	elif behavior == Behavior.SUSPICIOUS and prior != behavior:
		driver.request(&"freeze")
	elif behavior not in [Behavior.ATTACK_PREPARE, Behavior.SUSPICIOUS, Behavior.ATTACK_NEST] and driver.clock.alias in [&"alert", &"freeze"]:
		driver.cancel_motion(&"ai_interrupt")
	if not _walk_requested and not behavior in [Behavior.ATTACK_PREPARE, Behavior.ATTACK_NEST, Behavior.EXITED, Behavior.DEAD]:
		_turn_to(global_rotation.y, dt)
	body.adapter.submit(intent)
	body.advance(dt, tick)
	if _walk_requested and not body.motor.last_rejection.is_empty() and is_zero_approx(body.motor.distance_m):
		route_reason = "path_unreachable: Motor " + str(body.motor.last_rejection)
		if behavior in [Behavior.EVADE, Behavior.APPROACH]:
			_plan_failed = true
	sync_pose()

func _remove_actor(reason: String) -> void:
	# The experiment retains the AI for reset and the body for death playback.
	# Main's original receiver still consumes the same single removal signal.
	removal_reason = reason
	active_in_level = false
	enemy_removed.emit(reason)

func _walk(speed: float, dt: float) -> bool:
	if _path.is_empty() or speed <= 0:
		return false
	while _index < _path.size():
		var offset := _path[_index] - global_position
		offset.y = 0
		var swimming := body.state.locomotion == &"SurfaceSwim"
		var tolerance := body.profile.body_radius_m if swimming and _index + 1 < _path.size() else waypoint_tolerance
		if offset.length() > tolerance:
			_walk_requested = true
			var steering := _swim_steering(offset) if swimming else offset
			var yaw := atan2(-steering.x, -steering.z)
			_turn_to(yaw, dt)
			var angle := absf(angle_difference(body.global_rotation.y, yaw))
			if angle <= deg_to_rad(movement_alignment_degrees):
				var full_speed: float = body.motor.avoidance.move_speed
				var braking := body.profile.braking_mps2
				var remaining := offset.length()
				if swimming or body.state.locomotion == &"BankTransition":
					full_speed = body.motor.settings.speed_mps
					braking = body.motor.settings.acceleration_mps2
					remaining = steering.length()
				var permitted_speed := sqrt(2 * braking * remaining)
				intent.forward = minf(minf(speed, full_speed), minf(permitted_speed, remaining / dt)) / full_speed
			return false
		_index += 1
	_path.clear()
	return true

func _swim_steering(offset: Vector3) -> Vector3:
	var aim := offset
	var alignment := cos(deg_to_rad(movement_alignment_degrees))
	# Combine nearby samples only while they remain aligned to the current leg.
	# The Motor still sweeps the actual movement and validates route permission.
	for i in range(_index + 1, _path.size()):
		var candidate := (_path[i] - global_position).slide(Vector3.UP)
		if candidate.length() > body.profile.body_length_m or candidate.normalized().dot(offset.normalized()) < alignment:
			break
		aim = candidate
	return aim

func _face(offset: Vector3, dt: float) -> void:
	if Vector2(offset.x, offset.z).length() > waypoint_tolerance:
		_turn_to(atan2(-offset.x, -offset.z), dt)

func _turn_to(yaw: float, dt: float) -> void:
	var angle := angle_difference(body.global_rotation.y, yaw)
	var full_turn: float = body.motor.avoidance.turn_speed
	if body.state.locomotion in [&"SurfaceSwim", &"BankTransition"]:
		full_turn = body.motor.settings.turn_speed_radps
	intent.turn = -clampf(angle / (dt * full_turn), -1.0, 1.0)
	intent.side = signf(intent.turn)
