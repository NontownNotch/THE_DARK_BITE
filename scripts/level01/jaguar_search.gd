extends Node
## Frozen visual evidence only; no mother reference or hardware API.
@export_range(10, 18) var search_seconds := 14.0
@export var check_seconds := 1.0
var active := false
var phase := ""
var elapsed := 0.0
var last_known_position := Vector3.ZERO
var last_seen_time := 0.0
var search_end_reason := ""
var checked_positions := PackedVector3Array()
var routine: Node
var _pending := PackedVector3Array()
var _pause := 0.0
var _yaw := 0.0

func begin(executor: Node, position: Vector3, seen_time: float) -> void:
	routine = executor
	last_known_position = position
	last_seen_time = seen_time
	elapsed = 0.0
	active = true
	search_end_reason = ""
	checked_positions.clear()
	_pending.clear()
	phase = "MOVE_TO_LAST_KNOWN"
	if not routine.request_stalk(position):
		_observe()

func finish(why: String) -> void:
	if not active:
		return
	active = false
	search_end_reason = why
	_pending.clear()
	routine.motion.points.clear()
	routine.speed = 0.0

func _observe() -> void:
	phase = "OBSERVE"
	_pause = maxf(0.1, check_seconds)
	_yaw = routine.actor.rotation.y
	routine.speed = 0.0

func _candidates() -> void:
	var candidates := PackedVector3Array()
	# Authored observation/search anchors first, then bounded nearby exits from J03.
	for zone in routine.territory.zones:
		for anchor in zone.anchors():
			if anchor.kind in ["SEARCH", "OBSERVE"]:
				var point: Vector3 = routine.territory.ground(anchor.position)
				if point.distance_to(last_known_position) <= routine.motion.search_offset * 3.0:
					candidates.append(point)
	candidates.append_array(routine.motion.search_points(last_known_position))
	var previous: Vector3 = routine.actor.global_position
	for point in candidates:
		if point.distance_to(last_known_position) < routine.motion.search_offset * 0.5:
			continue
		var duplicate := false
		for selected in _pending:
			duplicate = duplicate or point.distance_to(selected) < routine.motion.search_offset * 0.5
		if duplicate or not routine.territory.request_path(previous, point).ok:
			continue
		_pending.append(point)
		previous = point
		if _pending.size() == 3:
			break

func advance(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	if elapsed >= clampf(search_seconds, 10, 18):
		finish("TIMEOUT")
		return
	if phase in ["MOVE_TO_LAST_KNOWN", "SEARCH_POINT"]:
		routine._travel(delta, routine.travel_speed)
		if routine.state == "STALK":
			return
		if not routine.reason.begins_with("blocked:"):
			if phase == "MOVE_TO_LAST_KNOWN":
				_candidates()
			else:
				checked_positions.append(routine.actor.global_position)
		_observe()
		return
	_pause = maxf(0, _pause - delta)
	var offset: float = sin((maxf(0.1, check_seconds) - _pause) / maxf(0.01, routine.glance_interval) * PI) * routine.glance_angle
	routine.actor.rotation.y = rotate_toward(routine.actor.rotation.y, _yaw + offset, routine.turn_speed * delta)
	if _pause > 0:
		return
	while not _pending.is_empty():
		var point := _pending[0]
		_pending.remove_at(0)
		if routine.request_stalk(point):
			phase = "SEARCH_POINT"
			return
	# Finite points exhausted: observe until the overall deadline, never loop them.
	_observe()
