extends Resource
## Per-animal memory. Explicit visits/events only; never reads a target transform.

@export_range(0.001, 300.0) var staleness_seconds := 60.0
@export_range(0.001, 120.0) var recent_visit_seconds := 20.0
@export_range(0.001, 120.0) var interest_decay_seconds := 12.0
var clock := 0.0
var current_zone := ""
var previous_zone := ""
var _zones: Dictionary = {}


func reset(ids: Array[String], initial_zone: String = "") -> void:
	clock = 0.0
	current_zone = ""
	previous_zone = ""
	_zones.clear()
	for id in ids:
		_zones[id] = {"last_visited_time": -1.0, "staleness": 1.0,
			"recent_visit_penalty": 0.0, "visit_count": 0, "current_interest": 0.0}
	if not initial_zone.is_empty():
		visit(initial_zone)


func advance(delta: float) -> void:
	if not is_finite(delta) or delta < 0.0:
		return
	clock += delta
	for state in _zones.values():
		state.current_interest = clampf(state.current_interest - delta / maxf(0.001, interest_decay_seconds), 0.0, 1.0)
		if state.visit_count > 0:
			var age: float = maxf(0.0, clock - state.last_visited_time)
			state.staleness = clampf(age / maxf(0.001, staleness_seconds), 0.0, 1.0)
			state.recent_visit_penalty = clampf(1.0 - age / maxf(0.001, recent_visit_seconds), 0.0, 1.0)


func visit(id: String) -> bool:
	if not _zones.has(id):
		return false
	if id != current_zone:
		previous_zone = current_zone
		current_zone = id
	var state: Dictionary = _zones[id]
	state.last_visited_time = clock
	state.staleness = 0.0
	state.recent_visit_penalty = 1.0
	state.visit_count += 1
	return true


func add_interest(id: String, strength: float) -> bool:
	if not _zones.has(id) or not is_finite(strength) or strength <= 0.0:
		return false
	_zones[id].current_interest = clampf(_zones[id].current_interest + strength, 0.0, 1.0)
	return true


func state(id: String) -> Dictionary:
	return _zones.get(id, {}).duplicate(true)
