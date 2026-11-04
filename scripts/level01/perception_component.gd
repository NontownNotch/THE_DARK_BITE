extends Node
## Evidence only: no enemy movement, target pursuit, hardware or phase ownership.

enum Awareness { CALM, SUSPICIOUS, INVESTIGATE, DETECTED }
@export var sight_distance := 12.0
@export_range(1, 179) var fov_degrees := 110.0
@export_flags_3d_physics var occluder_mask: int = 4
@export var eye_offset := Vector3(0, 0.3, 0)
@export var body_samples := PackedVector3Array([Vector3(0, 0.15, 0), Vector3(0, 0.15, -1.1)])
@export var sight_gain := 120.0
@export var near_distance := 2.0
@export var near_gain := 400.0
@export var decay_delay := 0.8
@export var decay_rate := 18.0
@export var memory_seconds := 6.0
@export var confirmation_grace := 0.4
@export var suspicious_enter := 20.0
@export var suspicious_exit := 12.0
@export var investigate_enter := 50.0
@export var investigate_exit := 38.0
@export var confirm_enter := 80.0
@export var confirm_exit := 60.0
@export var hearing_gain := 28.0

var visible_now := false
var target_confirmed := false
var suspicion := 0.0
var state: Awareness = Awareness.CALM
var last_seen_position := Vector3.ZERO
var last_heard_position := Vector3.ZERO
var last_known_position := Vector3.ZERO
var has_last_known := false
var time_since_seen := INF
var time_since_heard := INF
var reason := "no_sample"
var heard_noise_kind := "none"
var rays: Array[Dictionary] = []
var _noise_stamps: Dictionary = {}


func reset() -> void:
	visible_now = false
	target_confirmed = false
	suspicion = 0.0
	state = Awareness.CALM
	last_seen_position = Vector3.ZERO
	last_heard_position = Vector3.ZERO
	last_known_position = Vector3.ZERO
	has_last_known = false
	time_since_seen = INF
	time_since_heard = INF
	reason = "no_sample"
	heard_noise_kind = "none"
	rays.clear()
	_noise_stamps.clear()


func observe(observer: Node3D, target: Node3D, delta: float, cover_context: Dictionary = {}) -> void:
	delta = maxf(0.0, delta)
	time_since_seen += delta
	time_since_heard += delta
	visible_now = false
	rays.clear()
	var origin := observer.to_global(eye_offset)
	var excluded: Array[RID] = []
	_exclude_tree(observer, excluded)
	_exclude_tree(target, excluded)
	reason = "out_of_range"
	for offset: Vector3 in body_samples:
		var point := target.to_global(offset)
		var direction := point - origin
		if direction.length() > sight_distance:
			continue
		reason = "outside_fov"
		var forward := -observer.global_basis.z.normalized()
		if not direction.is_zero_approx() and forward.dot(direction.normalized()) < cos(deg_to_rad(fov_degrees * 0.5)):
			continue
		var query := PhysicsRayQueryParameters3D.create(origin, point, occluder_mask, excluded)
		query.collide_with_areas = false
		query.hit_from_inside = true
		var hit := observer.get_world_3d().direct_space_state.intersect_ray(query)
		rays.append({"from": origin, "to": point, "hit": hit.get("position", point),
			"blocked": not hit.is_empty(), "collider": str(hit.get("collider", "none"))})
		if hit.is_empty():
			visible_now = true
	# One clear body sample suffices; a later blocked sample cannot undo it.
	if visible_now:
		reason = "clear_body_sample"
		last_seen_position = target.global_position
		last_known_position = last_seen_position
		has_last_known = true
		time_since_seen = 0.0
		var gain := near_gain if origin.distance_to(target.global_position) <= near_distance else sight_gain
		suspicion = minf(100.0, suspicion + gain * clampf(float(cover_context.get("cover_multiplier", 1.0)), 0.05, 2.0) * delta)
		if suspicion >= confirm_enter:
			target_confirmed = true
	else:
		if not rays.is_empty():
			reason = "occluded"
		if minf(time_since_seen, time_since_heard) > decay_delay:
			suspicion = maxf(0.0, suspicion - decay_rate * delta)
	if time_since_seen > confirmation_grace or suspicion < confirm_exit:
		target_confirmed = false
	if minf(time_since_seen, time_since_heard) > memory_seconds:
		has_last_known = false
	_update_state()


func hear_noise(event: Dictionary, listener_position: Vector3, own_id: int = -1) -> bool:
	var id := int(event.get("emitter_id", -1))
	var stamp := float(event.get("timestamp", -INF))
	var radius := float(event.get("radius", 0.0))
	var intensity := clampf(float(event.get("intensity", 0.0)), 0.0, 1.0)
	if id == own_id or stamp <= float(_noise_stamps.get(id, -INF)) or radius <= 0.0 or intensity <= 0.0:
		return false
	if not event.get("world_position") is Vector3:
		return false
	var point: Vector3 = event.world_position
	var distance := listener_position.distance_to(point)
	if distance > radius:
		return false
	_noise_stamps[id] = stamp
	last_heard_position = point
	heard_noise_kind = str(event.get("kind", "unknown"))
	time_since_heard = 0.0
	# Hearing records the event snapshot, never the live emitter transform.
	if not visible_now:
		last_known_position = point
		has_last_known = true
	suspicion = maxf(suspicion, minf(confirm_enter - 1.0,
		suspicion + hearing_gain * intensity * lerpf(1.0, 0.4, distance / radius)))
	_update_state()
	return true


func _update_state() -> void:
	if target_confirmed:
		state = Awareness.DETECTED
	elif suspicion >= investigate_enter or (state >= Awareness.INVESTIGATE and suspicion >= investigate_exit):
		state = Awareness.INVESTIGATE
	elif suspicion >= suspicious_enter or (state >= Awareness.SUSPICIOUS and suspicion >= suspicious_exit):
		state = Awareness.SUSPICIOUS
	else:
		state = Awareness.CALM


func _exclude_tree(node: Node, excluded: Array[RID]) -> void:
	if node is CollisionObject3D:
		excluded.append(node.get_rid())
	for child in node.get_children():
		_exclude_tree(child, excluded)
