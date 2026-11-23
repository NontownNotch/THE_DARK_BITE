extends Node
## Feed measured world speed and normalized attack events; no Input/hardware APIs.

signal noise_emitted(event: Dictionary)
@export var slow_radius := 3.0
@export var normal_radius := 8.0
@export var fast_radius := 15.0
@export var attack_radius := 12.0
@export var minimum_speed := 0.1
@export var slow_speed := 1.5
@export var fast_speed := 4.0
@export var swim_interval := 0.4
@export var attack_interval := 0.8

var last_event: Dictionary = {}
var emitted_count := 0
var movement_muted := false # Debug-only switch; attacks and splash keep their original rules.
var _clock := 0.0
var _next_swim := 0.0
var _next_attack := 0.0

func current_time() -> float:
	return _clock

func emit_splash(position: Vector3, radius: float, source_id: int) -> Dictionary:
	return _emit_point("SPLASH_ESCAPE", position, radius, source_id)


func emit_offspring_warning(position: Vector3, radius: float, source_id: int,
		ticket: Vector3i, event_id: StringName) -> Dictionary:
	return _emit_point("OFFSPRING_WARNING", position, radius, source_id,
		{"opening_ticket": ticket, "danger_event_id": event_id},
		"%s/opening/%d/%s" % [get_instance_id(), ticket.x, event_id])


func _emit_point(kind: String, position: Vector3, radius: float, source_id: int,
		context: Dictionary = {}, event_id := "") -> Dictionary:
	emitted_count += 1
	if event_id.is_empty():
		event_id = "%s:%s:%s" % [get_instance_id(), _clock, emitted_count]
	last_event = preload("res://scripts/level01/noise_event.gd").create(
		event_id, kind, position, radius, _clock, 1.0, source_id)
	last_event.merge(context)
	noise_emitted.emit(last_event.duplicate(true))
	return last_event.duplicate(true)


func reset() -> void:
	# Keep timestamps monotonic across actor resets (listeners may persist).
	movement_muted = false
	last_event = {}
	emitted_count = 0
	_next_swim = _clock
	_next_attack = _clock


func sample(position: Vector3, measured_speed: float, attack: bool, delta: float,
		noise_multiplier: float = 1.0, emitter_id: int = 0) -> Dictionary:
	_clock += maxf(0.0, delta)
	var kind := ""
	var radius := 0.0
	var intensity := 0.0
	if attack and _clock >= _next_attack:
		kind = "attack_impact"
		radius = attack_radius
		intensity = 1.0
		_next_attack = _clock + maxf(0.01, attack_interval)
		_next_swim = _clock + maxf(0.01, swim_interval)
	elif not movement_muted and measured_speed >= minimum_speed and _clock >= _next_swim:
		kind = "slow_swim" if measured_speed <= slow_speed else ("fast_swim" if measured_speed >= fast_speed else "normal_swim")
		radius = slow_radius if kind == "slow_swim" else (fast_radius if kind == "fast_swim" else normal_radius)
		intensity = 0.25 if kind == "slow_swim" else (1.0 if kind == "fast_swim" else 0.6)
		_next_swim = _clock + maxf(0.01, swim_interval)
	if kind.is_empty():
		return {}
	last_event = {"world_position": position, "radius": maxf(0.0, radius * noise_multiplier),
		"intensity": intensity, "kind": kind, "emitter_id": emitter_id, "timestamp": _clock}
	emitted_count += 1
	# Add the common snapshot schema without changing legacy consumers or levels.
	last_event = preload("res://scripts/level01/noise_event.gd").normalize(last_event)
	last_event.event_id = "%s:%s:%s" % [get_instance_id(), _clock, emitted_count]
	noise_emitted.emit(last_event.duplicate())
	return last_event.duplicate()
