extends "res://scripts/animal/water_motor.gd"
## Land acceleration controls the requested speed. The compound sweep still owns the pose.
var _land_speed := 0.0

func advance(actor: CharacterBody3D, intent: AnimalIntent, profile: AnimalProfile, tick: int, dt: float) -> void:
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	intent.sprint = false
	intent.quick_turn_pressed = false
	if probe.mode in [&"SurfaceSwim", &"BankTransition"]:
		_land_speed = 0.0
		super.advance(actor, intent, profile, tick, dt)
		return
	var full_speed: float = avoidance.move_speed * avoidance.forward_speed_multiplier
	var wish := intent.move_world if not intent.move_world.is_zero_approx() else Vector3(intent.movement.x, 0, intent.movement.y)
	var forward := intent.forward
	if not intent.legacy and not wish.is_zero_approx():
		var heading := -actor.global_basis.z
		var angle := heading.signed_angle_to(wish.normalized(), Vector3.UP)
		intent.turn = -clampf(angle, -1.0, 1.0)
		intent.side = signf(intent.turn)
		forward = minf(wish.length(), 1.0) * maxf(0.0, heading.dot(wish.normalized()))
	intent.legacy = true
	var goal := forward * full_speed
	var accelerating := goal * _land_speed >= 0 and absf(goal) > absf(_land_speed)
	var rate := profile.acceleration_mps2 if accelerating else profile.braking_mps2
	_land_speed = move_toward(_land_speed, goal, rate * dt)
	intent.forward = _land_speed / full_speed
	super.advance(actor, intent, profile, tick, dt)
	if not last_rejection.is_empty():
		_land_speed = 0.0

func stop(actor: CharacterBody3D) -> void:
	_land_speed = 0.0
	super.stop(actor)

func advance_action(actor: CharacterBody3D, motion, profile: AnimalProfile, tick: int, dt: float) -> bool:
	_land_speed = 0.0
	if is_finite(horizontal_speed_limit_mps):
		var remaining := horizontal_speed_limit_mps * dt
		for index in motion.segments.size():
			var segment: Vector3 = motion.segments[index]
			var horizontal := segment.slide(Vector3.UP)
			var bounded := horizontal.limit_length(maxf(0.0, remaining))
			motion.segments[index] = Vector3.UP * segment.y + bounded
			remaining -= bounded.length()
	return super.advance_action(actor, motion, profile, tick, dt)
