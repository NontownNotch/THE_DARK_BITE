extends Node
## Shared ground noise semantic bus. Not water, AudioStream or hardware output.
signal noise_emitted(event: Dictionary)
const NoiseEvent = preload("res://scripts/level01/noise_event.gd")
var available := true
var snapshot: Dictionary = {}
var last_event: Dictionary = {}
var emitted_count: int = 0 # Monotonic across reset; never replay a prior event ID.
var _clock_s: float = 0.0
var _next_event_s: float = 0.0

func sample(actor: AnimalActor, delta: float) -> Dictionary:
	_clock_s += maxf(0, delta)
	var velocity: Vector3 = snapshot.get("actual_velocity_mps", Vector3.ZERO)
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < actor.profile.motion_idle_speed_mps or not snapshot.get("grounded", false) or _clock_s < _next_event_s:
		return {}
	_next_event_s = _clock_s + actor.profile.movement_noise_interval_s
	emitted_count += 1
	var intensity := minf(1, speed / actor.profile.gait_reference_speed_mps)
	last_event = NoiseEvent.create("%s:%s:movement:%s" % [actor.actor_id, actor.spawn_generation, emitted_count],
		"ENVIRONMENT_DISTURBANCE", actor.global_position, actor.profile.movement_noise_radius_m * intensity,
		_clock_s, intensity, actor.get_instance_id())
	last_event.actor_id = actor.actor_id
	last_event.spawn_generation = actor.spawn_generation
	last_event.tick = snapshot.get("tick", -1)
	last_event.kind = "ground_movement"
	noise_emitted.emit(last_event.duplicate(true))
	return last_event.duplicate(true)

func clear() -> void:
	snapshot.clear()
	last_event.clear()
	_next_event_s = _clock_s # Clock/count intentionally retained.
