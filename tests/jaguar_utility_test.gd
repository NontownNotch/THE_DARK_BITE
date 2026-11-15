extends SceneTree
## Decision invariants use a deterministic map double; integration uses real J01 terrain.

const Director = preload("res://scripts/level01/jaguar_territory_director.gd")
const Memory = preload("res://scripts/level01/jaguar_territory_memory.gd")
class MapDouble extends Node3D:
	var zones: Array[Resource] = []
	var blocked: Array[String] = []
	var query_count := 0
	func ground(point: Vector3) -> Vector3:
		return point
	func path_to_zone(from: Vector3, id: String) -> Dictionary:
		query_count += 1
		for zone in zones:
			if zone.zone_id == id and id not in blocked:
				return {"ok": true, "reason": "test_double", "points": PackedVector3Array([from, zone.travel_anchor])}
		return {"ok": false, "reason": "test_closed", "points": PackedVector3Array()}

var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func row_for(director: Node, id: String) -> Dictionary:
	for row in director.candidates:
		if row.id == id:
			return row
	return {}


func run() -> void:
	var memory := Memory.new()
	memory.reset(["F", "E", "C"], "F")
	check(memory.state("F").staleness == 0 and memory.state("E").staleness == 1, "visited resets / unseen starts stale")
	memory.advance(10.0)
	check(is_equal_approx(memory.state("F").staleness, 1.0 / 6.0) and memory.state("F").recent_visit_penalty == 0.5, "memory ages by elapsed time")
	memory.add_interest("C", 2.0)
	check(memory.state("C").current_interest == 1, "interest clamps")
	memory.advance(6.0)
	check(memory.state("C").current_interest == 0.5, "linear interest decay")
	memory.advance(60.0)
	check(memory.state("F").staleness == 1 and memory.state("F").recent_visit_penalty == 0 and memory.state("C").current_interest == 0, "memory clamps endpoints")
	memory.visit("E")
	check(memory.previous_zone == "F" and memory.state("E").last_visited_time == memory.clock and memory.state("E").visit_count == 1, "visit records exact time and predecessor")
	var copy: Dictionary = memory.state("E")
	copy.staleness = 9
	check(memory.state("E").staleness == 0 and not memory.visit("unknown") and not memory.add_interest("C", NAN), "memory snapshots isolate mutation and reject invalid events")
	var source = preload("res://scenes/level01/jaguar_territory.tscn").instantiate()
	var map := MapDouble.new()
	for zone in source.zones:
		map.zones.append(zone.duplicate(true))
	source.free()
	var director := Director.new()
	director.random_seed = 101
	director.setup(map, "F")
	director.advance(0.0, Vector3.ZERO)
	check(row_for(director, "F").reason == "current_zone" and row_for(director, "A").reason == "no_routine_anchor", "current / anchorless exclusions")
	check(row_for(director, "G").reason == "score_below_minimum", "nest penalty keeps G low priority")
	var count: int = director.evaluation_count
	for tick in 10:
		director.advance(0.1, Vector3.ZERO)
	check(director.evaluation_count == count, "not evaluated each frame")
	director.advance(0.6, Vector3.ZERO)
	check(director.evaluation_count == count + 1, "periodic evaluation")
	director.advance(0.0, Vector3.ZERO, true)
	check(director.evaluation_count == count + 2, "behavior completion evaluates immediately")
	# An independent numerical example: .15+.25+.10+.075-.05-.20 = .325.
	var c = map.zones[2]
	c.habitat_suitability = 0.5
	c.observation_value = 0.5
	c.nest_avoidance = 0.2
	c.travel_anchor = Vector3(50, 0, 0)
	director.setup(map, "F")
	director.memory.add_interest("C", 0.5)
	director.evaluate(Vector3.ZERO)
	check(is_equal_approx(row_for(director, "C").score, 0.325) and row_for(director, "C").inputs.path_cost == 0.5, "normalized score numerical example")
	for zone in map.zones:
		zone.habitat_suitability = 0.5
	director.staleness_weight = 0
	director.interest_weight = 0
	director.observation_weight = 0
	director.path_cost_weight = 0
	director.recent_visit_weight = 0
	director.nest_avoidance_weight = 0
	director.minimum_goal_seconds = 0
	director.setup(map, "F")
	var held: String = director.evaluate(Vector3.ZERO).zone_id
	map.zones[1].habitat_suitability += 0.001
	director.memory.advance(10)
	check(director.evaluate(Vector3.ZERO).zone_id == held and director.last_reason == "hysteresis", "tiny score difference preserves target")
	director.minimum_goal_seconds = 3.0
	director.setup(map, "F")
	held = director.evaluate(Vector3.ZERO).zone_id
	for zone in map.zones:
		if zone.zone_id != held:
			zone.habitat_suitability = 1.0
	check(director.evaluate(Vector3.ZERO).zone_id == held and director.last_reason == "minimum_hold", "minimum hold resists a larger score improvement")
	director.memory.advance(3.01)
	director.evaluate(Vector3.ZERO)
	check(director.last_reason != "minimum_hold", "minimum hold expires with elapsed time")
	held = director.goal_id
	map.blocked = [held]
	check(director.evaluate(Vector3.ZERO).zone_id != held and row_for(director, held).reason.begins_with("unreachable"), "unreachable goal overrides hysteresis")
	map.blocked = ["A", "B", "C", "D", "E", "F", "G"]
	var hold := director.evaluate(Vector3.ZERO)
	check(hold.action == "HOLD_OBSERVE" and hold.position == Vector3.ZERO and hold.points.is_empty(), "no target returns stationary readable intent")
	map.blocked.clear()
	# Fresh default directors: three reproducible but distinct logical routes, no pawn movement.
	var sequences: Array[String] = []
	for seed_value in [101, 202, 303, 101]:
		var chooser := Director.new()
		chooser.random_seed = seed_value
		chooser.setup(map, "F")
		var trace: Array[String] = ["F"]
		var position := Vector3.ZERO
		for visit in 12:
			var choice: Dictionary = chooser.advance(3.0, position, true)
			check(not choice.zone_id.is_empty(), "logical route has candidate")
			if choice.zone_id.is_empty():
				break
			check(choice.zone_id != trace[-1] and (trace.size() < 2 or choice.zone_id != trace[-2]), "no immediate return / two-zone loop")
			position = choice.position
			trace.append(choice.zone_id)
			chooser.record_visit(choice.zone_id)
		sequences.append(",".join(trace))
		chooser.free()
	check(sequences[0] != sequences[1] and sequences[1] != sequences[2], "three seeds vary logical routes")
	check(sequences[0] == sequences[3], "same seed reproduces route")
	print("J02_LOGICAL_ROUTES=", sequences.slice(0, 3))
	director.free()
	map.free()
	var fixture = preload("res://scenes/tests/jaguar_utility_test.tscn").instantiate()
	root.add_child(fixture)
	while not fixture.decision_ready:
		await physics_frame
	fixture.set_physics_process(false)
	var real = fixture.director
	check(not real.goal_id.is_empty() and fixture.fixture.territory.path_to_zone(fixture.virtual_position, real.goal_id).ok, "real terrain selection reachable")
	var before: Vector3 = fixture.fixture.probe.global_position
	fixture.simulate_arrival()
	check(fixture.fixture.probe.global_position == before and real.memory.previous_zone == "F", "simulated visit records memory without moving actor")
	fixture.reset_decisions()
	await fixture.fixture._toggle_wall()
	real.evaluate(fixture.virtual_position)
	check(real.goal_id != "C" and row_for(real, "C").reason.begins_with("unreachable"), "real C collider excluded")
	await fixture.fixture._toggle_wall()
	var sample: Dictionary = {}
	for object in [real, real.memory]:
		for property in object.get_property_list():
			if (property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_EDITOR and object.get(property.name) is float) or property.name in ["top_candidate_count", "random_seed"]:
				sample[property.name] = object.get(property.name)
	print("J02_PARAMETER_SAMPLE=", JSON.stringify(sample))
	fixture.free()
	print("JAGUAR_UTILITY_TEST: ", checks, " checks / ", failures, " failures")
	quit(1 if failures else 0)
