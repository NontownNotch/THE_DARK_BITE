extends "res://scripts/level01/perception_component.gd"
## Reuses shared body rays; Jaguar confirmation is continuous, never hearing-driven.
signal mother_confirmed(position: Vector3)
signal mother_lost(position: Vector3)
signal noise_event_received(event: Dictionary)
const NoiseEvent = preload("res://scripts/level01/noise_event.gd")
const Memory = preload("res://scripts/level01/jaguar_event_memory.gd")
@export var confirmation_seconds := 0.7
@export var confidence_decay := 0.15
@export var noise_lifetime := 6.0
@export_range(0, 1) var sound_occlusion := 0.35
@export var splash_range := 4.0
@export var splash_angle := 100.0
var memory = Memory.new()
var continuous_visible := 0.0
var visual_interference := 0.0
var last_sound: Dictionary = {}

func _init() -> void:
	sight_distance = 18.0
	fov_degrees = 120.0
	occluder_mask = 5

func reset() -> void:
	super.reset()
	memory = Memory.new()
	continuous_visible = 0.0
	visual_interference = 0.0
	last_sound.clear()

func observe(observer: Node3D, target: Node3D, delta: float, context: Dictionary = {}) -> void:
	var dt := maxf(0, delta)
	var was_confirmed := target_confirmed
	memory.advance(dt, confidence_decay, float(context.get("now", 0)), noise_lifetime)
	var interrupted := visual_interference > 0
	visual_interference = maxf(0, visual_interference - dt)
	if not interrupted and is_instance_valid(target):
		super.observe(observer, target, dt, context)
	else:
		visible_now = false
		rays.clear()
		reason = "visual_interference" if interrupted else "no_target"
	continuous_visible = continuous_visible + dt if visible_now else 0.0
	target_confirmed = visible_now and continuous_visible >= maxf(0, confirmation_seconds)
	_update_state()
	if visible_now:
		memory.see(target.global_position)
	last_seen_position = memory.last_seen_position
	last_heard_position = memory.last_heard_position
	has_last_known = memory.last_known_confidence > 0
	if visible_now:
		last_known_position = memory.last_seen_position
	if target_confirmed and not was_confirmed:
		mother_confirmed.emit(last_seen_position)
	elif was_confirmed and not target_confirmed:
		mother_lost.emit(last_seen_position)

func receive_noise(event: Dictionary, observer: Node3D, now: float,
		context: Dictionary = {}, own_id: int = -1) -> bool:
	var e := NoiseEvent.normalize(event)
	if not e.position is Vector3 or not is_finite(e.timestamp) or e.type not in NoiseEvent.TYPES:
		return false
	var age: float = now - e.timestamp
	if age < 0 or age > noise_lifetime or (own_id >= 0 and e.source_id == own_id):
		return false
	var radius: float = e.loudness * maxf(0, float(context.get("noise_multiplier", 1)))
	var origin := observer.to_global(eye_offset)
	var distance := origin.distance_to(e.position)
	if radius <= 0 or distance >= radius:
		return false
	var excluded: Array[RID] = []
	_exclude_tree(observer, excluded)
	var query := PhysicsRayQueryParameters3D.create(origin, e.position, occluder_mask, excluded)
	query.hit_from_inside = true
	var hit := observer.get_world_3d().direct_space_state.intersect_ray(query)
	var attenuation := clampf(sound_occlusion, 0, 1) if not hit.is_empty() else 1.0
	var confidence: float = maxf(0, e.confidence * (1 - distance / radius) * attenuation - age * maxf(0, confidence_decay))
	if not memory.hear(e, confidence):
		return false
	last_sound = {"event": e.duplicate(true), "radius": radius, "blocked": not hit.is_empty(), "confidence": confidence}
	last_heard_position = memory.last_heard_position
	noise_event_received.emit(e.duplicate(true))
	return true

func apply_visual_interference(observer: Node3D, origin: Vector3, forward: Vector3, duration: float) -> bool:
	var point := observer.to_global(eye_offset)
	var direction := point - origin
	if direction.length() > maxf(0, splash_range) or forward.is_zero_approx():
		return false
	if not direction.is_zero_approx() and forward.normalized().dot(direction.normalized()) < cos(deg_to_rad(splash_angle * 0.5)):
		return false
	var excluded: Array[RID] = []
	_exclude_tree(observer, excluded)
	var query := PhysicsRayQueryParameters3D.create(origin, point, occluder_mask, excluded)
	query.hit_from_inside = true
	if not observer.get_world_3d().direct_space_state.intersect_ray(query).is_empty():
		return false
	visual_interference = maxf(visual_interference, maxf(0, duration))
	continuous_visible = 0.0
	target_confirmed = false
	visible_now = false
	return true
