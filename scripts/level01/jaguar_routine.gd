extends Node
## J03 routine executor. Explicit clue is required for STALK; no perception/combat.

@export var observe_seconds := Vector2(3, 6)
@export var scent_seconds := Vector2(2, 4)
@export var water_seconds := Vector2(4, 7)
@export var rest_seconds := Vector2(6, 12)
@export var travel_speed := 3.0
@export var stalk_speed := 1.2
@export var acceleration := 4.0
@export var turn_speed := 2.0
@export var slowdown_distance := 2.0
@export var minimum_speed_ratio := 0.25
@export var blocked_seconds := 3.0
@export var glance_interval := 2.0
@export var glance_angle := 0.45
@export var random_seed: int = 0
var state := "OBSERVE"
var zone_id := "F"
var remaining := 0.0
var duration := 0.0
var speed := 0.0
var reason := "not_bound"
var completed := 0
var actor: Node3D
var territory: Node3D
var director: Node
var motion: Node
var _rng := RandomNumberGenerator.new()
var _arrival_action := "OBSERVE"
var _clue := false
var _stalled := 0.0
var _base_yaw := 0.0


func setup(body: Node3D, map: Node3D, selector: Node, mover: Node) -> void:
	actor = body
	territory = map
	director = selector
	motion = mover
	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	director.setup(territory, zone_id)
	begin_zone(zone_id)


func begin_zone(id: String) -> bool:
	var zone = territory.get_zone(id)
	if zone == null:
		return false
	var choices: Array[Dictionary] = []
	for anchor in zone.anchors():
		if anchor.kind in ["REST", "OBSERVE", "SCENT_CHECK", "WATER_CHECK"]:
			choices.append(anchor)
	# Zones with only a travel anchor still stop and observe on arrival.
	if choices.is_empty() and zone.has_travel_anchor:
		choices.append({"kind": "OBSERVE", "position": zone.travel_anchor})
	_shuffle(choices)
	for anchor in choices:
		var path: Dictionary = territory.request_path(actor.global_position, territory.ground(anchor.position))
		if path.ok and not path.points.is_empty():
			zone_id = id
			_clue = false
			_start_path(path.points, anchor.kind)
			return true
	_hold("no_reachable_activity_anchor:" + id)
	return false


func _shuffle(items: Array[Dictionary]) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var old := items[i]
		items[i] = items[j]
		items[j] = old


func request_stalk(clue_position: Vector3, request_route := Callable()) -> bool:
	if not clue_position.is_finite():
		return false
	var path: Dictionary = request_route.call(actor.global_position, clue_position) if request_route.is_valid() \
		else territory.request_path(actor.global_position, clue_position)
	if not path.ok or path.points.is_empty():
		return false
	_clue = true
	_start_path(path.points, "OBSERVE")
	state = "STALK"
	return true


func _start_path(points: PackedVector3Array, action: String) -> void:
	motion.points = points.duplicate()
	motion._index = 0
	_arrival_action = action
	state = "TRAVEL"
	speed = 0.0
	_stalled = 0.0
	reason = "activity_anchor"


func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	# Keep memory aging, but never replace a destination halfway through its activity.
	director.memory.advance(delta)
	if state in ["TRAVEL", "STALK"]:
		_travel(delta)
		return
	remaining = maxf(0.0, remaining - delta)
	var elapsed := duration - remaining
	var phase := elapsed / maxf(0.01, glance_interval)
	var offset := sin(phase * PI) * glance_angle
	# REST has brief occasional head lifts, rather than a continuous idle loop.
	if state == "REST":
		offset = sin(fmod(phase, 1.0) * PI) * glance_angle if int(phase) % 3 == 2 else 0.0
	actor.rotation.y = rotate_toward(actor.rotation.y, _base_yaw + offset, maxf(0.01, turn_speed) * delta)
	if remaining <= 0.0:
		completed += 1
		var selected: Dictionary = director.evaluate(actor.global_position)
		if selected.zone_id.is_empty():
			_hold(selected.reason)
		else:
			begin_zone(selected.zone_id)


func _travel(delta: float, speed_override: float = -1.0) -> void:
	var before := actor.global_position
	var yaw := actor.rotation.y
	var distance := 0.0
	var cursor := before
	for i in range(motion._index, motion.points.size()):
		distance += cursor.distance_to(motion.points[i])
		cursor = motion.points[i]
	var desired := stalk_speed if _clue else travel_speed
	if speed_override >= 0:
		desired = speed_override
	var ratio := clampf(distance / maxf(0.01, slowdown_distance), clampf(minimum_speed_ratio, 0.01, 1.0), 1.0)
	for i in range(motion._index, motion.points.size()):
		var direction: Vector3 = motion.points[i] - before
		if Vector2(direction.x, direction.z).length() > motion.waypoint_tolerance:
			ratio *= clampf((cos(angle_difference(yaw, atan2(-direction.x, -direction.z))) + 1.0) * 0.5, clampf(minimum_speed_ratio, 0.01, 1.0), 1.0)
			break
	speed = move_toward(speed, maxf(0.01, desired) * ratio, maxf(0.01, acceleration) * delta)
	var arrived: bool = motion.walk(speed, delta)
	actor.rotation.y = rotate_toward(yaw, actor.rotation.y, maxf(0.01, turn_speed) * delta)
	var progress_sq: float = motion.actual_progress_squared() if motion.has_method("actual_progress_squared") else before.distance_squared_to(actor.global_position)
	_stalled = _stalled + delta if progress_sq < 0.00000001 else 0.0
	if arrived:
		if not _clue:
			director.record_visit(zone_id)
		_start_action(_arrival_action)
	elif motion.points.is_empty() or _stalled >= maxf(0.1, blocked_seconds):
		_hold("blocked:" + motion.reason)


func _hold(why: String) -> void:
	_start_action("OBSERVE")
	reason = why


func _start_action(action: String) -> void:
	state = action
	speed = 0.0
	motion.points.clear()
	_clue = false
	var bounds: Vector2 = {"REST": rest_seconds, "OBSERVE": observe_seconds,
		"SCENT_CHECK": scent_seconds, "WATER_CHECK": water_seconds}[action]
	duration = _rng.randf_range(maxf(0.1, minf(bounds.x, bounds.y)), maxf(0.1, maxf(bounds.x, bounds.y)))
	remaining = duration
	_base_yaw = actor.rotation.y
	reason = "timed_activity:" + action
