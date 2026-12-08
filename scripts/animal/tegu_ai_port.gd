extends "res://scripts/behavior/enemy.gd"
## Legacy decisions, bounded waypoint intent, and a mirror of the actual Motor pose.
const ActorScene = preload("res://scenes/tests/animal_actor.tscn")
const Setup = preload("res://scripts/animal/tegu_actor_setup.gd")
const LabProfile = preload("res://resources/animal/lab_config.tres")
const Water = preload("res://resources/animal/p07_water_settings.tres")
var body: AnimalActor
var intent: AnimalIntent
var _navigation_height: float
var removal_reason := ""
var _walk_requested := false
var _main_mode := false
var _main_tick := 0
var _escape_stall_s := 0.0

func install_main(visual_scale: float, pace_scale: float, mother_speed_mps: float) -> void:
	var pace := maxf(1.0, pace_scale)
	wander_speed = minf(wander_speed * pace, mother_speed_mps)
	approach_speed = minf(approach_speed * pace, mother_speed_mps)
	flee_speed = minf(flee_speed * pace, mother_speed_mps)
	pause_seconds /= pace
	reposition_seconds /= pace
	abandon_pressure_seconds /= pace
	var heading := patrol_points[1] - spawn
	install_body(visual_scale, pace, mother_speed_mps, atan2(-heading.x, -heading.z))

func install_body(visual_scale: float, pace: float, speed_limit_mps: float, yaw: float,
		prepared_clips: AnimationLibrary = null) -> void:
	_main_mode = true
	var profile: AnimalProfile = LabProfile.profiles[2]
	var attack: AnimalAttackProfile = Setup.animation_set.attack_profile
	if attack == null or not attack.valid() or (not profile.capabilities.is_empty() and "swim" not in profile.capabilities):
		push_warning("Main Tegu: invalid P10 short lunge or missing swim capability. Using legacy motion.")
		return
	var actor: AnimalActor = ActorScene.instantiate()
	var water: AnimalWaterSettings = Water.duplicate()
	water.speed_mps = maxf(wander_speed, maxf(flee_speed, approach_speed))
	water.acceleration_mps2 *= pace
	water.turn_speed_radps *= pace
	water.turn_accel_radps2 *= pace
	var motor_speed := maxf(0.001, maxf(wander_speed, maxf(approach_speed, flee_speed)))
	Setup.configure(actor, profile, water, motor_speed, deg_to_rad(movement_turn_degrees_per_second))
	actor.get_node("AnimalMotor").horizontal_speed_limit_mps = speed_limit_mps
	actor.name = "TeguBody"
	actor.top_level = true
	actor.collision_layer = 0
	actor.collision_mask = obstacle_mask
	actor.position = spawn
	actor.rotation.y = yaw
	add_child(actor)
	var driver = actor.get_node("AnimationDriver")
	driver.visual_scale = visual_scale
	driver.prepared_clips = prepared_clips
	driver.build(actor)
	if not driver.available:
		actor.queue_free()
		return
	var combat := actor.get_node("CombatAdapter")
	combat.set_script(preload("res://scripts/animal/tegu_combat.gd"))
	combat.settings = preload("res://resources/animal/p10_bite_settings.tres")
	combat.configure(actor)
	bind(actor)
	_show_main_body()

func advance_main(offspring: Vector3, dt: float) -> void:
	if body == null:
		advance(offspring, dt)
		return
	_main_tick += 1
	drive(offspring, dt, _main_tick)
	_retry_escape(dt)
	if removal_reason == "killed":
		var driver = body.get_node("AnimationDriver")
		var death: Dictionary = driver.animation_set.gait_metadata.native_clips.get("death", {})
		if driver._death_time_s < float(death.get("duration_s", 0.0)):
			return
	if not removal_reason.is_empty():
		enemy_removed.emit(removal_reason)

func interrupt_main() -> void:
	if body != null:
		body.release_control()

func _retry_escape(dt: float) -> void:
	if behavior != Behavior.FLEE or _at_exit or flee_speed <= 0.0:
		_escape_stall_s = 0.0
		return
	if not _path.is_empty() and (body.motor.distance_m > 0.0 or not is_zero_approx(body.motor.angular_velocity_radps)):
		_escape_stall_s = 0.0
		return
	_escape_stall_s += dt
	if _escape_stall_s >= approach_replan_seconds:
		_escape_stall_s = 0.0
		var last := _path[-1] if not _path.is_empty() else Vector3.INF
		_path.clear()
		_plan_escape(last)

func _show_main_body() -> void:
	show()
	layers = 0
	get_node("VisualRoot").hide()
	body.show()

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
	_escape_stall_s = 0.0
	if is_instance_valid(body):
		body.reset_actor()
		sync_pose()
		if _main_mode:
			_show_main_body()
		else:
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
		_request_nest_lunge()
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

func _request_nest_lunge() -> bool:
	return body.get_node("CombatAdapter").request_lunge()

func _remove_actor(reason: String) -> void:
	if _main_mode and body == null:
		super._remove_actor(reason)
		return
	removal_reason = reason
	active_in_level = false
	if not _main_mode:
		enemy_removed.emit(reason)

func _walk(speed: float, dt: float) -> bool:
	if body == null:
		return super._walk(speed, dt)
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
			var forward_scale := _route_forward_scale(angle)
			if not is_zero_approx(forward_scale):
				var full_speed: float = body.motor.avoidance.move_speed
				var braking := body.profile.braking_mps2
				var remaining := offset.length()
				if swimming or body.state.locomotion == &"BankTransition":
					full_speed = body.motor.settings.speed_mps
					braking = body.motor.settings.acceleration_mps2
					remaining = steering.length()
				if full_speed > 0.0:
					var permitted_speed := sqrt(2 * braking * remaining)
					intent.forward = forward_scale * minf(minf(speed, full_speed), minf(permitted_speed, remaining / dt)) / full_speed
			return false
		_index += 1
	_path.clear()
	return true

func _route_forward_scale(angle: float) -> float:
	return 1.0 if angle <= deg_to_rad(movement_alignment_degrees) else 0.0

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
