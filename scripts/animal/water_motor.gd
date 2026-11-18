extends AnimalMotor
## P07 opt-in Motor. Ground path delegates to exact P05 implementation.
var settings: AnimalWaterSettings
var bank = preload("res://scripts/animal/bank_transition.gd").new()

func configure(actor: CharacterBody3D, p: AnimalProfile) -> void:
	super.configure(actor, p)
	# The real body and the virtual planner must agree after bank settling.
	avoidance.collision_margin = p.collision_margin_m

func advance(actor: CharacterBody3D, intent: AnimalIntent, p: AnimalProfile, tick: int, dt: float) -> void:
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	probe.prepare(actor, dt)
	bank.retry_s = maxf(0, bank.retry_s - dt)
	if bank.active:
		var source = instance_from_id(bank.volume_id) if bank.volume_id != 0 else null
		if not is_instance_valid(source) or not source.enabled or not actor.accepts_identity(bank.identity):
			bank.cancel("bank_water_lost")
			probe.transition_to(&"SurfaceSwim" if probe.snapshot.wet else (&"Ground" if probe.snapshot.supported else &"Airborne"))
	var turn := intent.turn
	var forward := intent.forward
	if not intent.legacy:
		var wish := intent.move_world
		if wish.is_zero_approx():
			wish = Vector3(intent.movement.x, 0, intent.movement.y)
		turn = -clampf((-actor.global_basis.z).signed_angle_to(wish.normalized(), Vector3.UP), -1, 1) if not wish.is_zero_approx() else 0.0
		forward = minf(wish.length(), 1) * maxf(0, (-actor.global_basis.z).dot(wish.normalized()))
	if probe.mode in [&"Wade", &"SurfaceSwim"] and probe.snapshot.wet and not is_zero_approx(forward) and not intent.motion_paused and actor.state.life == &"Alive" and "swim" in p.capabilities:
		if bank.request(actor, settings, forward):
			var landing_pose := actor.global_transform
			landing_pose.origin = bank.target
			if not motion_constraint.is_valid() or motion_constraint.call(actor.global_transform, landing_pose):
				probe.transition_to(&"BankTransition")
			else:
				bank.cancel("route_not_permitted")
	var water: bool = probe.mode in [&"SurfaceSwim", &"BankTransition"]
	if not water or not "swim" in p.capabilities:
		if bank.active:
			bank.cancel("bank_water_lost")
		super.advance(actor, intent, p, tick, dt)
		return
	assert(tick > _last_tick, "Duplicate water Motor tick")
	_last_tick = tick
	_action_driven = false
	last_rejection = &""
	var before := actor.global_position
	var yaw := actor.rotation.y
	if intent.motion_paused or actor.state.life != &"Alive":
		stop(actor)
		return
	if not bank.active:
		angular_velocity_radps = move_toward(angular_velocity_radps, -turn * settings.turn_speed_radps, settings.turn_accel_radps2 * dt)
		var next_yaw := yaw + angular_velocity_radps * dt
		avoidance.sync_pose()
		if avoidance._is_clear_from(next_yaw, Vector3.ZERO, Vector3.ZERO):
			actor.rotation.y = next_yaw
		else:
			angular_velocity_radps = 0
		var heading := -actor.global_basis.z
		var horizontal := Vector3(actor.velocity.x, 0, actor.velocity.z)
		var axial := heading * horizontal.dot(heading)
		var lateral := horizontal - axial
		lateral *= exp(-settings.lateral_damping_per_s * dt)
		axial = axial.move_toward(heading * forward * settings.speed_mps, settings.acceleration_mps2 * dt)
		desired_velocity_mps = axial + lateral
		actor.velocity.x = desired_velocity_mps.x
		actor.velocity.z = desired_velocity_mps.z
	var landing := false
	if bank.active:
		probe.mode = &"BankTransition"
		bank.elapsed_s += dt
		var toward: Vector3 = bank.target - actor.global_position
		var heading: Vector3 = -actor.global_basis.z * bank.travel_sign
		var forward_speed := maxf(forward * bank.travel_sign, 0.0) * settings.speed_mps
		var distance_to_landing := toward.dot(heading)
		landing = distance_to_landing <= settings.bank_arrival_m
		if landing:
			# Confirm support while continuing past the validated landing point.
			actor.velocity = heading * forward_speed
			actor.velocity.y = -p.gravity_mps2 * dt
		else:
			actor.velocity = (toward / dt).limit_length(maxf(settings.bank_speed_mps, forward_speed))
	else:
		probe.mode = &"SurfaceSwim"
		var acceleration := -p.gravity_mps2
		if probe.snapshot.surface_m != null:
			# Buoyancy takes over from an ended or interrupted attack trajectory.
			action_airborne = false
			var goal: float = probe.snapshot.surface_m + p.body_size_m.y * (0.5 - settings.float_fraction)
			acceleration = settings.spring_per_s2 * (goal - actor.global_position.y) - settings.vertical_damping_per_s * actor.velocity.y
		actor.velocity.y = clampf(actor.velocity.y + acceleration * dt, -settings.vertical_limit_mps, settings.vertical_limit_mps)
	var next_pose := actor.global_transform
	next_pose.origin += actor.velocity.slide(Vector3.UP) * dt
	if motion_constraint.is_valid() and not motion_constraint.call(actor.global_transform, next_pose):
		actor.velocity.x = 0.0
		actor.velocity.z = 0.0
		last_rejection = &"route_not_permitted"
		if bank.active:
			bank.cancel("route_not_permitted")
			probe.transition_to(&"SurfaceSwim")
			actor.velocity.y = 0.0
	desired_velocity_mps = actor.velocity
	actor.floor_snap_length = p.floor_snap_m if landing else 0.0
	actor.move_and_slide()
	actual_velocity_mps = (actor.global_position - before) / dt
	distance_m = Vector2(actual_velocity_mps.x, actual_velocity_mps.z).length() * dt
	angular_velocity_radps = angle_difference(yaw, actor.rotation.y) / dt
	if bank.active:
		var blocked := false
		for index in range(actor.get_slide_collision_count()):
			if actor.get_slide_collision(index).get_normal().dot(Vector3.UP) < cos(p.max_slope_rad):
				blocked = true
		var supported: bool = actor.is_on_floor()
		bank.stable_s = bank.stable_s + dt if supported and landing else 0.0
		if blocked or bank.elapsed_s > settings.bank_timeout_s:
			bank.cancel("bank_blocked" if blocked else "bank_timeout")
			bank.retry_s = settings.bank_retry_s
			probe.transition_to(&"SurfaceSwim")
			last_rejection = StringName(bank.reason)
		elif bank.stable_s >= settings.bank_stable_s:
			bank.cancel("bank_complete")
			probe.transition_to(&"Ground")
	actor.state.locomotion = probe.mode
	burst_remaining_s = 0

func grounded(actor: CharacterBody3D) -> bool:
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	return super.grounded(actor) and probe.mode not in [&"SurfaceSwim", &"BankTransition"]

func reset_pose(actor: CharacterBody3D, pose: Transform3D) -> void:
	bank.clear()
	actor.get_node("WaterProbe").clear()
	super.reset_pose(actor, pose)

func stop(actor: CharacterBody3D) -> void:
	super.stop(actor)
	if bank.active:
		bank.cancel("bank_interrupted")
		bank.retry_s = settings.bank_retry_s
		actor.get_node("WaterProbe").transition_to(&"SurfaceSwim")
