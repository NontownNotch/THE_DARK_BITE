extends Node
## J02: pure goal intent. Does not move actors or own routine/combat states.

@export var memory: Resource = preload("res://scripts/level01/jaguar_territory_memory.gd").new()
@export_range(0.0, 1.0) var habitat_weight := 0.30
@export_range(0.0, 1.0) var staleness_weight := 0.25
@export_range(0.0, 1.0) var interest_weight := 0.20
@export_range(0.0, 1.0) var observation_weight := 0.15
@export_range(0.0, 1.0) var path_cost_weight := 0.10
@export_range(0.0, 1.0) var recent_visit_weight := 0.25
@export_range(0.0, 1.0) var nest_avoidance_weight := 1.0
@export_range(0.001, 500.0) var path_cost_distance := 100.0
@export_range(2, 3) var top_candidate_count := 3
@export_range(1.0, 2.0) var reevaluation_seconds := 1.5
@export_range(0.0, 1.0) var hysteresis_margin := 0.08
@export_range(0.0, 30.0) var minimum_goal_seconds := 3.0
@export_range(0.0, 1.0) var minimum_score := 0.0
## Zero randomizes each setup; nonzero enables reproducible tests.
@export var random_seed: int = 0
var goal_id := ""
var last_reason := "not_bound"
var evaluation_count := 0
var candidates: Array[Dictionary] = []
var _map: Node3D
var _rng := RandomNumberGenerator.new()
var _elapsed := 0.0
var _selected_at := 0.0
var _goal_path := PackedVector3Array()
var _position := Vector3.ZERO


func setup(territory: Node3D, initial_zone: String) -> void:
	_map = territory
	memory = memory.duplicate(true)
	var ids: Array[String] = []
	for zone in _map.zones:
		ids.append(zone.zone_id)
	memory.reset(ids, initial_zone)
	if random_seed == 0:
		_rng.randomize()
	else:
		_rng.seed = random_seed
	goal_id = ""
	_goal_path.clear()
	candidates.clear()
	evaluation_count = 0
	_elapsed = clampf(reevaluation_seconds, 1.0, 2.0)
	last_reason = "ready"


func advance(delta: float, from: Vector3, behavior_finished: bool = false) -> Dictionary:
	if not is_finite(delta) or delta < 0.0:
		return selection()
	memory.advance(delta)
	_elapsed += delta
	if behavior_finished or _elapsed >= clampf(reevaluation_seconds, 1.0, 2.0):
		return evaluate(from)
	return selection()


func record_visit(id: String) -> bool:
	if not memory.visit(id):
		return false
	goal_id = ""
	_goal_path.clear()
	_elapsed = clampf(reevaluation_seconds, 1.0, 2.0)
	return true


func evaluate(from: Vector3) -> Dictionary:
	# One synchronous decision, one physics snapshot; never retain across frames.
	var batched: bool = is_instance_valid(_map) and _map.has_method("begin_path_batch")
	if batched:
		_map.begin_path_batch()
	var selected := _evaluate(from)
	if batched:
		_map.end_path_batch()
	return selected


func _evaluate(from: Vector3) -> Dictionary:
	_elapsed = 0.0
	evaluation_count += 1
	_position = from
	candidates.clear()
	var eligible: Array[Dictionary] = []
	if is_instance_valid(_map):
		for zone in _map.zones:
			var row := _candidate(zone, from)
			candidates.append(row)
			if row.reason.is_empty():
				eligible.append(row)
	eligible.sort_custom(func(a, b): return a.score > b.score if a.score != b.score else a.id < b.id)
	if eligible.is_empty():
		goal_id = ""
		_goal_path.clear()
		last_reason = "no_suitable_goal:HOLD_OBSERVE"
		return selection()
	for row in eligible:
		if row.id == goal_id:
			var hold: bool = memory.clock - _selected_at < maxf(0.0, minimum_goal_seconds)
			if hold or eligible[0].score <= row.score + clampf(hysteresis_margin, 0.0, 1.0):
				_goal_path = row.points
				_position = row.position
				last_reason = "minimum_hold" if hold else "hysteresis"
				return selection()
	var pool := eligible.slice(0, clampi(top_candidate_count, 2, 3))
	var total := 0.0
	for row in pool:
		total += row.score
	var roll := _rng.randf() * total
	var chosen: Dictionary = pool[-1]
	for row in pool:
		roll -= row.score
		if roll < 0.0:
			chosen = row
			break
	if goal_id != chosen.id:
		_selected_at = memory.clock
	goal_id = chosen.id
	_goal_path = chosen.points
	_position = chosen.position
	last_reason = "weighted_top_candidates"
	return selection()


func _candidate(zone: Resource, from: Vector3) -> Dictionary:
	var state: Dictionary = memory.state(zone.zone_id)
	var inputs := {"habitat": clampf(zone.habitat_suitability, 0.0, 1.0),
		"staleness": state.staleness, "interest": state.current_interest,
		"observation": clampf(zone.observation_value, 0.0, 1.0), "path_cost": 0.0,
		"recent": state.recent_visit_penalty, "nest": clampf(zone.nest_avoidance, 0.0, 1.0)}
	var row := {"id": zone.zone_id, "reason": "", "score": 0.0, "inputs": inputs,
		"parts": {}, "points": PackedVector3Array(), "position": from}
	if zone.zone_id == memory.current_zone:
		row.reason = "current_zone"
	elif zone.zone_id == memory.previous_zone:
		row.reason = "just_left_zone"
	elif not zone.has_travel_anchor:
		row.reason = "no_routine_anchor"
	if not row.reason.is_empty():
		return row
	var path: Dictionary = _map.path_to_zone(from, zone.zone_id)
	if not path.ok or path.points.is_empty():
		row.reason = "unreachable:" + path.reason
		return row
	var length := 0.0
	for i in range(1, path.points.size()):
		length += path.points[i - 1].distance_to(path.points[i])
	inputs.path_cost = clampf(length / maxf(0.001, path_cost_distance), 0.0, 1.0)
	var weights := {"habitat": habitat_weight, "staleness": staleness_weight,
		"interest": interest_weight, "observation": observation_weight, "path_cost": path_cost_weight,
		"recent": recent_visit_weight, "nest": nest_avoidance_weight}
	for key in inputs:
		row.parts[key] = inputs[key] * clampf(weights[key], 0.0, 1.0) * (-1.0 if key in ["path_cost", "recent", "nest"] else 1.0)
		row.score += row.parts[key]
	row.points = path.points
	row.position = _map.ground(zone.travel_anchor)
	if row.score <= clampf(minimum_score, 0.0, 1.0):
		row.reason = "score_below_minimum"
	return row


func selection() -> Dictionary:
	return {"zone_id": goal_id, "action": "HOLD_OBSERVE" if goal_id.is_empty() else "TRAVEL_INTENT",
		"position": _position, "points": _goal_path.duplicate(), "reason": last_reason}
