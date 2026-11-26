extends Node
## Owns only heard snapshots. DETECT hands off; SEARCH/combat belong to later tasks.
signal detect_requested(position: Vector3)
@export var investigation_seconds := 60.0
@export var check_seconds := 2.0
@export var minimum_interest := 0.02
@export var loudness_scale := 12.0
var state := "ROUTINE"
var phase := ""
var reason := "idle"
var now := 0.0
var elapsed := 0.0
var interest := 0.0
var target := Vector3.ZERO
var clue: Dictionary = {}
var checked_positions := PackedVector3Array()
var routine: Node
var perception: Node
var _confidence := 0.0
var _remaining := 0.0
var _nearby := PackedVector3Array()
var _visited: Dictionary = {}

func setup(executor: Node, senses: Node, clock: float = 0.0) -> void:
	routine = executor
	perception = senses
	now = clock
	perception.noise_event_received.connect(_heard)
	perception.mother_confirmed.connect(_confirmed)

func _heard(event: Dictionary) -> void:
	accept_clue(event, float(perception.last_sound.confidence))

func reset(clock: float = 0.0) -> void:
	now = clock
	state = "ROUTINE"
	phase = ""
	reason = "reset"
	elapsed = 0.0
	interest = 0.0
	target = Vector3.ZERO
	clue.clear()
	checked_positions.clear()
	_nearby.clear()
	_visited.clear()
	_confidence = 0.0
	_remaining = 0.0

func score(event: Dictionary, confidence: float, at_time: float) -> float:
	var age := at_time - float(event.get("timestamp", -INF))
	var loudness := float(event.get("loudness", 0))
	if not is_finite(age) or age < 0 or not is_finite(loudness) or loudness <= 0 or not is_finite(confidence):
		return 0.0
	return clampf(confidence, 0, 1) * loudness / (loudness + maxf(0.01, loudness_scale)) * clampf(1 - age / maxf(0.01, perception.noise_lifetime), 0, 1)

func accept_clue(event: Dictionary, heard_confidence: float) -> bool:
	# Internal trusted boundary: caller must first validate audibility with Perception.
	if state == "DETECT" or perception.target_confirmed:
		return false
	if not event.get("position") is Vector3 or not event.position.is_finite():
		return false
	var id := str(event.get("event_id", ""))
	var candidate := score(event, heard_confidence, now)
	interest = score(clue, _confidence, now) if not clue.is_empty() else 0.0
	if id.is_empty() or _visited.has(id) or candidate <= maxf(0, minimum_interest) or (state == "INVESTIGATE" and candidate < interest):
		return false
	var point: Vector3 = routine.territory.ground(event.position)
	var path: Dictionary = routine.territory.request_path(routine.actor.global_position, point)
	if not path.ok or path.points.is_empty():
		reason = "unreachable_clue"
		return false
	_visited[id] = float(event.timestamp)
	clue = event.duplicate(true)
	target = event.position
	_confidence = heard_confidence
	interest = candidate
	elapsed = 0.0
	checked_positions.clear()
	_nearby.clear()
	state = "INVESTIGATE"
	_start_path(point)
	return true

func _start_path(point: Vector3, request_route := Callable()) -> bool:
	if not routine.request_stalk(point, request_route):
		return false
	phase = "APPROACH"
	reason = "heard_snapshot"
	return true

func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0:
		return
	now += delta
	for id in _visited.keys():
		if now - float(_visited[id]) > perception.noise_lifetime:
			_visited.erase(id)
	if state == "ROUTINE":
		routine.advance(delta)
		return
	if state == "DETECT":
		return
	routine.director.memory.advance(delta)
	elapsed += delta
	interest = score(clue, _confidence, now)
	if elapsed >= maxf(0.1, investigation_seconds):
		_resume("investigation_timeout")
		return
	if phase in ["APPROACH", "LOCAL_CHECK"]:
		var moving_checks: bool = routine.motion.guard_permission.is_valid()
		var arrived := moving_checks and _at_guard_check()
		if not arrived:
			routine._travel(delta)
			if routine.state == "STALK":
				return
			arrived = not routine.reason.begins_with("blocked:")
		if moving_checks:
			if arrived:
				checked_positions.append(routine.actor.global_position)
			if phase == "APPROACH":
				_nearby = routine.motion.search_points(target, _request_local_path)
			_start_next_check(_request_local_path)
			return
		if routine.reason.begins_with("blocked:"):
			_resume("investigation_blocked")
			return
		checked_positions.append(routine.actor.global_position)
		if checked_positions.size() == 1:
			# Existing bounded, collision-aware neighboring point sampler, rechecked by Map.
			for point in routine.motion.search_points(routine.actor.global_position):
				if routine.territory.request_path(routine.actor.global_position, point).ok:
					_nearby.append(point)
		phase = ["OBSERVE", "SCENT_CHECK", "WATER_CHECK"][(checked_positions.size() - 1) % 3]
		_remaining = maxf(0.1, check_seconds)
		routine.speed = 0.0
		reason = "checking_snapshot"
		return
	_remaining = maxf(0, _remaining - delta)
	if _remaining > 0:
		return
	_start_next_check()

func _at_guard_check() -> bool:
	var motion = routine.motion
	if motion.points.is_empty() or motion._index < motion.points.size() - 1:
		return false
	# The final check uses actual horizontal progress and the existing patrol reach.
	var offset: Vector3 = motion.points[-1] - routine.actor.global_position
	return offset.slide(Vector3.UP).length() <= maxf(motion.waypoint_tolerance, motion._body.radius)

func _request_local_path(from: Vector3, to: Vector3) -> Dictionary:
	var path: Dictionary = routine.territory.request_path(from, to)
	if path.ok:
		var radius: float = routine.motion.search_offset * 3.0
		for point: Vector3 in path.points:
			if (point - target).slide(Vector3.UP).length() > radius:
				return {"ok": false, "reason": "outside_clue_neighborhood", "points": PackedVector3Array()}
	return path

func _start_next_check(request_route := Callable()) -> void:
	while not _nearby.is_empty():
		var point := _nearby[0]
		_nearby.remove_at(0)
		if _start_path(point, request_route):
			if request_route.is_valid():
				phase = "LOCAL_CHECK"
				reason = "checking_neighborhood"
			return
	_resume("checks_complete")

func _confirmed(position: Vector3) -> void:
	state = "DETECT"
	phase = "VISUAL_CONFIRMED"
	reason = "handoff_to_J06"
	routine.motion.points.clear()
	routine.speed = 0.0
	_nearby.clear()
	detect_requested.emit(position)

func _resume(why: String) -> void:
	state = "ROUTINE"
	phase = ""
	reason = why
	clue.clear()
	interest = 0.0
	routine.motion.points.clear()
	var selected: Dictionary = routine.director.evaluate(routine.actor.global_position)
	if selected.zone_id.is_empty():
		routine._hold(selected.reason)
	else:
		routine.begin_zone(selected.zone_id)
