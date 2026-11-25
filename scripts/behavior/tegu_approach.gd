extends RefCounted
## Nest approach selection only. Actor owns states; S04 owns reachability.

var candidates: Array[Dictionary] = []
var failures: Dictionary = {}
var revision := 0


func reset() -> void:
	candidates.clear()
	failures.clear()
	revision = 0


func advance(actor: Node3D, delta: float) -> void:
	for corridor: String in failures.keys():
		var entry: Dictionary = failures[corridor]
		entry.remaining -= delta
		if actor.perception.visible_now:
			if entry.position.distance_to(actor.perception.last_seen_position) >= actor.approach_failure_reset_distance:
				failures.erase(corridor)
				revision += 1
				continue
			entry.remaining = actor.approach_failure_memory_seconds
		if entry.remaining <= 0.0:
			failures.erase(corridor)
			revision += 1


func remember_blocked(actor: Node3D) -> void:
	if actor.nest_route == "none":
		return
	var guards := _guards(actor)
	if guards.is_empty():
		return
	var corridor := "east" if actor.nest_route == "C_east" else "west"
	failures[corridor] = {"position": guards[0], "remaining": actor.approach_failure_memory_seconds}
	revision += 1


func _guards(actor: Node3D) -> Array[Vector3]:
	var result: Array[Vector3] = []
	if has_visual_memory(actor):
		result.append(actor.perception.last_seen_position)
	for entry: Dictionary in failures.values():
		result.append(entry.position)
	return result


func is_guarded(actor: Node3D, point: Vector3) -> bool:
	for guard: Vector3 in _guards(actor):
		if Vector2(point.x - guard.x, point.z - guard.z).length() <= clearance(actor):
			return true
	return false


func clearance(actor: Node3D) -> float:
	return maxf(actor.approach_block_radius, actor.effective_block_distance + actor.approach_safety_margin)


func has_visual_memory(actor: Node3D) -> bool:
	return actor.perception.has_last_known and actor.perception.time_since_seen <= actor.perception.memory_seconds


func choose(actor: Node3D, offspring: Vector3) -> Dictionary:
	candidates.clear()
	var terrain: Node3D = actor.get_node("../TerrainRoot")
	var guards := _guards(actor)
	var known := Vector3.ZERO if guards.is_empty() else guards[0]
	var evidence := not guards.is_empty()
	var radius := clearance(actor)
	var allowed := func(point: Vector3) -> bool:
		for guard: Vector3 in guards:
			if Vector2(point.x - guard.x, point.z - guard.z).length() <= radius:
				return false
		return true
	var best := {"ok": false, "points": PackedVector3Array(), "route": "none", "reason": "guard_covers_approaches" if evidence else "path_unreachable: nest approaches blocked", "score": INF}
	var probe: Dictionary = best.duplicate()
	for entry in [["B_west", "route_b", 0], ["C_east", "route_c", 0], ["G_shallow", "route_g", -1]]:
		var line: PackedVector2Array = terrain.get_meta(entry[1])
		var local: Vector2 = line[entry[2]]
		var gate := terrain.to_global(Vector3(local.x, 0, local.y))
		gate.y = actor.global_position.y
		var center := Vector3(offspring.x, gate.y, offspring.z)
		var goal: Vector3 = center + (gate - center).normalized() * actor.offspring_stop_radius
		var attack_ray := PhysicsRayQueryParameters3D.create(goal + actor.perception.eye_offset,
			center + actor.perception.eye_offset, actor.obstacle_mask)
		var destinations := [goal] if actor.global_position.distance_to(goal) <= gate.distance_to(goal) else [gate, goal]
		var points := PackedVector3Array()
		if actor.get_world_3d().direct_space_state.intersect_ray(attack_ray).is_empty():
			points = _path(actor, destinations, allowed)
		var corridor := "east" if entry[0] == "C_east" else "west"
		var penalty: float = actor.approach_failure_penalty if failures.has(corridor) else 0.0
		if actor.nest_route != "none" and actor.nest_route != entry[0]:
			penalty += actor.approach_switch_cost
		var score := _score(actor, points, known, evidence) + penalty
		candidates.append({"route": entry[0], "ok": not points.is_empty(), "score": score})
		if not points.is_empty() and score < best.score:
			best = {"ok": true, "points": points, "route": entry[0], "reason": "nest_route: " + entry[0], "score": score, "staging": false}
		# A defended goal can still be inspected from another safe, authored
		# entrance. B/G share the west bottleneck and do not count as new flanks.
		if not evidence or failures.has(corridor):
			continue
		for offset in line.size():
			var index: int = line.size() - 1 - offset if entry[2] == -1 else offset
			var sample := terrain.to_global(Vector3(line[index].x, 0, line[index].y))
			sample.y = actor.global_position.y
			if guards.any(func(guard: Vector3): return Vector2(sample.x - guard.x, sample.z - guard.z).length() <= radius + actor.approach_sample_distance):
				continue
			points = _path(actor, [sample], allowed)
			if not points.is_empty():
				score = _score(actor, points, known, evidence) + penalty
				if score < probe.score:
					probe = {"ok": true, "points": points, "route": entry[0], "reason": "inspect_entrance: " + entry[0], "score": score, "staging": true}
			break
	return best if best.ok else probe


func choose_local(actor: Node3D, offspring: Vector3, directions: PackedVector3Array,
		guarded: Callable, previous: String) -> Dictionary:
	var best := {"ok": false, "points": PackedVector3Array(), "route": "none",
		"reason": "path_unreachable: local approaches blocked", "score": INF}
	var center := Vector3(offspring.x, actor.global_position.y, offspring.z)
	var allowed := Callable()
	if guarded.is_valid():
		allowed = func(point: Vector3) -> bool: return not guarded.call(point)
	for index in directions.size():
		var route := "local_%d" % index
		var goal: Vector3 = center + directions[index] * actor.offspring_stop_radius
		if actor.get_parent().map.sight_blocked(goal + actor.perception.eye_offset,
				center + actor.perception.eye_offset) or (allowed.is_valid() and not allowed.call(goal)):
			continue
		var minimum: float = actor.global_position.distance_to(goal) + (actor.approach_switch_cost if route == previous else 0.0)
		if minimum >= best.score:
			continue
		var points := _path(actor, [goal], allowed)
		if points.is_empty():
			continue
		var score: float = _score(actor, points, Vector3.ZERO, false) + (actor.approach_switch_cost if route == previous else 0.0)
		if score < best.score:
			best = {"ok": true, "points": points, "route": route, "reason": route, "score": score}
	return best


func _path(actor: Node3D, destinations: Array, allowed: Callable) -> PackedVector3Array:
	var points := PackedVector3Array([actor.global_position])
	for destination: Vector3 in destinations:
		var path: Dictionary = actor._route_to(points[-1], destination, allowed)
		if not path.ok:
			return PackedVector3Array()
		for i in range(1, path.points.size()):
			points.append(path.points[i])
	return points


func _score(actor: Node3D, points: PackedVector3Array, known: Vector3, evidence: bool) -> float:
	var score := 0.0
	var space := actor.get_world_3d().direct_space_state
	for i in range(1, points.size()):
		var length := points[i - 1].distance_to(points[i])
		score += length
		if not evidence:
			continue
		var count := maxi(1, ceili(length / actor.approach_sample_distance))
		for step in range(1, count + 1):
			var point := points[i - 1].lerp(points[i], float(step) / count)
			var distance := Vector2(point.x - known.x, point.z - known.z).length()
			var proximity: float = maxf(0.0, 1.0 - distance / actor.approach_caution_distance)
			var ray := PhysicsRayQueryParameters3D.create(point + actor.perception.eye_offset,
				known + actor.perception.eye_offset, actor.perception.occluder_mask)
			var exposed := space.intersect_ray(ray).is_empty()
			score += length / count * (proximity * actor.approach_risk_weight + (actor.approach_exposure_weight if exposed else 0.0))
	return score
