extends MeshInstance3D
## E02: evidence-driven tegu. S04 plans paths; each actual step sweeps solids.

signal enemy_started_threatening_nest
signal weak_threat_resolved
signal enemy_fled
signal enemy_attack_preparing
signal enemy_attacked_offspring
signal enemy_evaded
signal enemy_repositioned
signal enemy_repelled
signal enemy_exited_threat_zone
signal enemy_removed(reason: String)
enum Behavior { WANDER, APPROACH, SUSPICIOUS, FLEE, EXITED, HIT_REACT, EVADE, REPOSITION, DEAD, ATTACK_PREPARE, ATTACK_NEST, PATROL = 0 }
enum Risk { LOW, MEDIUM, HIGH }

@export var wander_speed := 1.6
@export var approach_speed := 3.0
@export var flee_speed := 4.0
@export_range(1.0, 360.0) var movement_turn_degrees_per_second := 180.0
@export_range(1.0, 45.0) var movement_alignment_degrees := 15.0
@export var offspring_stop_radius := 3.2
@export var nest_danger_radius := 16.0
@export var resolved_seconds := 3.0
@export var pause_seconds := 0.5
@export var suspicious_seconds := 1.2
@export var fade_seconds := 1.5
@export var waypoint_tolerance := 0.04
@export var hit_react_seconds := 0.18
@export_group("Avoidance / abandonment (task A)")
@export var evade_distance := 8.0
@export var evade_sample_distance := 1.0
@export_range(0.1, 10.0) var evade_replan_seconds := 1.0
@export_range(0.1, 10.0) var evade_threat_move_distance := 1.0
@export_range(1.0, 360.0) var vigilance_degrees_per_second := 90.0
@export var reposition_seconds := 1.5
@export var risk_memory_seconds := 2.0
@export var effective_block_distance := 5.0
@export var pressure_motion_distance := 0.15
@export var pressure_memory_seconds := 1.0
@export var abandon_pressure_seconds := 3.0
@export_range(1, 10) var max_blocked_attempts := 3
@export_group("Nest objective / routes (task B)")
@export_range(0.1, 10.0) var approach_replan_seconds := 1.0
@export_range(0.1, 10.0) var approach_block_radius := 3.0
@export_range(1.0, 30.0) var approach_caution_distance := 12.0
@export_range(0.1, 5.0) var approach_sample_distance := 1.0
@export_range(0.0, 10.0) var approach_risk_weight := 2.0
@export_range(0.0, 10.0) var approach_exposure_weight := 0.4
@export_range(0.0, 10.0) var approach_switch_cost := 2.0
@export_range(0.1, 5.0) var approach_safety_margin := 0.5
@export_range(5.0, 180.0) var approach_failure_memory_seconds := 90.0
@export_range(0.5, 10.0) var approach_failure_reset_distance := 3.0
@export_range(0.0, 100.0) var approach_failure_penalty := 20.0
@export_range(0.5, 10.0) var attack_prepare_seconds := 2.0
@export_group("Encounter completion (task C)")
@export_range(1, 10) var max_approach_attempts := 3
@export_flags_3d_physics var obstacle_mask: int = 1

var enemy_id := "tegu_01"
var species_id := "tegu"
var faction := "wildlife"
var behavior: Behavior = Behavior.WANDER
var threat_level := 0.0
var threat_to_offspring := false
var active_in_level := true
var resolved := false
var exit_confirmed := false
var resolution_reason := ""
var abandon_reason := ""
var risk_level: Risk = Risk.LOW
var approach_route := "existing_nest_route"
var attempt_count := 0
var has_abandoned_target := false
var nest_route := "none"
var attack_prepare_remaining := 0.0
var offspring_attack_count := 0
var approach_planner = preload("res://scripts/behavior/tegu_approach.gd").new()
var _approach_replan_remaining := 0.0
var _approach_had_memory := false
var _approach_known_position := Vector3.ZERO
var _approach_goal := Vector3.ZERO
var _approach_revision := 0
var approach_staging := false
var current_goal: String:
	get:
		match behavior:
			Behavior.WANDER: return "patrol_shoreline"
			Behavior.APPROACH: return "approach_offspring"
			Behavior.SUSPICIOUS: return "assess_evidence"
			Behavior.EVADE: return "reach_refuge"
			Behavior.REPOSITION: return "reconsider_nest_approach"
			Behavior.FLEE: return "leave_threat_zone"
			Behavior.ATTACK_PREPARE: return "prepare_offspring_attack"
			Behavior.ATTACK_NEST: return "threaten_offspring"
		return "none"
var spawn: Vector3
var last_known_target_position: Vector3:
	get: return perception.last_known_position
var perception = preload("res://scripts/level01/perception_component.gd").new()
var route_reason := "idle"
var patrol_points := PackedVector3Array()
var _path := PackedVector3Array()
var _index := 0
var _patrol_index := 0
var _approach_requested := false
var _pause := 0.0
var _outside := 0.0
var _investigated := false
var _at_exit := false
var _plan_failed := false
var _resume: Behavior = Behavior.WANDER
var _body := CylinderShape3D.new()
var _mother: Node3D
var _routes: Node3D
var _zones: Node3D
var last_hit: Dictionary = {}
var _last_attack_ids: Dictionary = {}
var _pressure := 0.0
var _pressure_memory := 0.0
var _blocked_attempts := 0
var _previous_seen := Vector3.ZERO
var _has_seen := false
var _evade_arrived := false
var _evade_replan_remaining := 0.0
var _evade_threat_position := Vector3.ZERO
var _vigilance_angle := 0.0


func _ready() -> void:
	_mother = get_node("../MotherPlaceholder")
	_routes = _mother.routes
	_zones = get_node("../GameplayZones")
	_initialize_body()
	var terrain := get_node("../TerrainRoot")
	var line: PackedVector2Array = terrain.get_meta("route_e")
	# Four authored E shoreline points, below the inaccessible raised mud landmark.
	for offset in [1, 6, 12, 18]:
		var point := line[line.size() - offset]
		patrol_points.append(terrain.to_global(Vector3(point.x, position.y, point.y)))
	spawn = patrol_points[0]
	reset_actor()


func _initialize_body() -> void:
	perception.name = "PerceptionComponent"
	add_child(perception)
	var size := mesh.get_aabb().size
	_body.radius = Vector2(size.x, size.z).length() * 0.5
	_body.height = size.y


func reset_actor() -> void:
	global_position = spawn
	rotation = Vector3.ZERO
	behavior = Behavior.WANDER
	threat_level = 0.0
	threat_to_offspring = false
	active_in_level = true
	resolved = false
	exit_confirmed = false
	resolution_reason = ""
	abandon_reason = ""
	risk_level = Risk.LOW
	approach_route = "existing_nest_route"
	attempt_count = 0
	has_abandoned_target = false
	nest_route = "none"
	attack_prepare_remaining = 0.0
	offspring_attack_count = 0
	_approach_replan_remaining = 0.0
	_approach_had_memory = false
	_approach_known_position = Vector3.ZERO
	_approach_goal = Vector3.ZERO
	_approach_revision = 0
	approach_staging = false
	approach_planner.reset()
	_pressure = 0.0
	_pressure_memory = 0.0
	_blocked_attempts = 0
	_has_seen = false
	_evade_arrived = false
	_evade_replan_remaining = 0.0
	_evade_threat_position = Vector3.ZERO
	_vigilance_angle = 0.0
	visible = true
	_path.clear()
	_index = 0
	_patrol_index = 0
	_pause = pause_seconds
	_outside = 0.0
	_approach_requested = false
	_investigated = false
	_at_exit = false
	_plan_failed = false
	route_reason = "idle"
	perception.reset()
	last_hit = {}


func start_approach(skip_patrol: bool = false) -> void:
	_approach_requested = true
	if skip_patrol and behavior == Behavior.WANDER:
		behavior = Behavior.APPROACH
		attempt_count = 1
		_path.clear()


func receive_noise(event: Dictionary) -> void:
	if behavior not in [Behavior.HIT_REACT, Behavior.FLEE, Behavior.EXITED, Behavior.DEAD]:
		if perception.hear_noise(event, global_position, get_instance_id()):
			if event.get("kind") == "attack_impact" and global_position.distance_to(event.world_position) <= effective_block_distance:
				_pressure_memory = pressure_memory_seconds


func receive_attack(hit_data: Dictionary) -> bool:
	var source_id := int(hit_data.get("attacker_id", 0))
	var id := int(hit_data.get("attack_id", 0))
	if id <= int(_last_attack_ids.get(source_id, 0)) or not active_in_level or behavior in [Behavior.HIT_REACT, Behavior.EXITED, Behavior.DEAD]:
		return false
	_last_attack_ids[source_id] = id
	last_hit = hit_data.duplicate()
	behavior = Behavior.HIT_REACT
	attack_prepare_remaining = 0.0
	threat_level = 0.0
	threat_to_offspring = false
	_pause = maxf(0.0, hit_react_seconds)
	_path.clear()
	return true


func debug_flee() -> void:
	_abandon_target("debug")


func _abandon_target(reason: String) -> void:
	if behavior in [Behavior.HIT_REACT, Behavior.FLEE, Behavior.EXITED, Behavior.DEAD]:
		return
	has_abandoned_target = true
	abandon_reason = reason
	attack_prepare_remaining = 0.0
	behavior = Behavior.FLEE
	threat_level = 1.0
	approach_route = "abandoned_exit"
	_path.clear()
	_plan_failed = false
	enemy_repelled.emit()
	_plan_escape()

func _plan_escape(last := Vector3.INF) -> void:
	var exits: Array[Vector3] = [_routes.anchor("E"), _routes.anchor("F"), _routes.anchor("G")]
	if perception.has_last_known:
		var known: Vector3 = perception.last_known_position
		exits.sort_custom(func(a: Vector3, b: Vector3): return a.distance_squared_to(known) > b.distance_squared_to(known))
	if last.is_finite():
		for destination in exits:
			if Vector2(destination.x, destination.z).is_equal_approx(Vector2(last.x, last.z)):
				exits.erase(destination)
				exits.append(destination)
				break
	for destination in exits:
		destination.y = global_position.y
		if _plan(destination):
			break


func advance(offspring: Vector3, delta: float) -> void:
	if behavior in [Behavior.EXITED, Behavior.DEAD]:
		return
	_evade_replan_remaining = maxf(0.0, _evade_replan_remaining - delta)
	_approach_replan_remaining = maxf(0.0, _approach_replan_remaining - delta)
	if behavior in [Behavior.EVADE, Behavior.REPOSITION]:
		_watch_evidence(delta)
	var context: Dictionary = _zones.get_exposure_at(_mother.global_position)
	perception.observe(self, _mother, delta, context)
	approach_planner.advance(self, delta)
	_assess_risk(delta)
	if behavior in [Behavior.WANDER, Behavior.APPROACH, Behavior.SUSPICIOUS, Behavior.ATTACK_PREPARE, Behavior.ATTACK_NEST]:
		if perception.target_confirmed:
			if risk_level == Risk.HIGH or behavior == Behavior.WANDER:
				_begin_evade()
			elif behavior == Behavior.SUSPICIOUS:
				behavior = Behavior.APPROACH
		elif _reacts_to_suspicion() and perception.suspicion >= perception.suspicious_enter and not _investigated:
			_resume = behavior
			behavior = Behavior.SUSPICIOUS
			attack_prepare_remaining = 0.0
			_pause = suspicious_seconds
			_investigated = true
		if perception.suspicion < perception.suspicious_exit:
			_investigated = false
	elif (behavior == Behavior.EVADE and perception.visible_now and perception.target_confirmed
			and _evade_replan_remaining <= 0.0 and _should_retry_evasion()):
		if _evade_arrived or _plan_failed or perception.last_seen_position.distance_to(_evade_threat_position) >= evade_threat_move_distance:
			_begin_evade()
	if behavior in [Behavior.EVADE, Behavior.REPOSITION] and (_pressure >= abandon_pressure_seconds or _blocked_attempts >= max_blocked_attempts):
		_abandon_target("sustained_pressure" if _pressure >= abandon_pressure_seconds else "effective_blocks")
	match behavior:
		Behavior.HIT_REACT:
			_pause -= delta
			if _pause <= 0.0:
				behavior = Behavior.DEAD
				active_in_level = false
				resolved = true
				resolution_reason = "killed"
				weak_threat_resolved.emit()
				_remove_actor("killed")
				return
		Behavior.WANDER:
			_pause = maxf(0.0, _pause - delta)
			if _pause > 0.0:
				rotation.y += delta * 0.7
			elif _path.is_empty() and not _plan_failed:
				_plan(patrol_points[_patrol_index])
			elif _walk(wander_speed, delta):
				_patrol_index += 1
				_pause = pause_seconds
				if _patrol_index == patrol_points.size():
					_patrol_index = 0
					if _approach_requested:
						behavior = Behavior.APPROACH
						attempt_count = 1
		Behavior.APPROACH:
			if _can_prepare_attack(offspring):
				behavior = Behavior.ATTACK_PREPARE
				attack_prepare_remaining = attack_prepare_seconds
				_path.clear()
				enemy_attack_preparing.emit()
			elif _approach_replan_remaining <= 0.0 and _needs_approach_plan(offspring) and not _select_approach(offspring):
				if perception.target_confirmed and risk_level == Risk.HIGH:
					_begin_evade()
				else:
					_enter_reposition()
			else:
				if _walk(approach_speed, delta) and approach_staging:
					approach_planner.remember_blocked(self)
					_enter_reposition()
		Behavior.SUSPICIOUS:
			_pause -= delta
			var evidence: Vector3 = perception.last_known_position
			evidence.y = global_position.y
			if perception.has_last_known and global_position.distance_to(evidence) > 0.01:
				look_at(evidence)
			if _pause <= 0.0:
				behavior = Behavior.APPROACH if _resume in [Behavior.ATTACK_PREPARE, Behavior.ATTACK_NEST] else _resume
		Behavior.EVADE:
			_evade_arrived = _walk(flee_speed, delta) or _evade_arrived
			_watch_evidence()
			if _evade_arrived or _plan_failed:
				if risk_level == Risk.LOW or (risk_level == Risk.MEDIUM and _approach_replan_remaining <= 0.0 and _select_approach(offspring)):
					_enter_reposition()
					approach_route = "reconsider_existing_route"
		Behavior.REPOSITION:
			_watch_evidence()
			_pause = maxf(0.0, _pause - delta)
			if perception.visible_now and perception.target_confirmed and risk_level == Risk.HIGH:
				_begin_evade()
			elif _pause <= 0.0 and risk_level != Risk.HIGH:
				if attempt_count >= max_approach_attempts:
					_abandon_target("attempt_limit")
				elif _select_approach(offspring):
					behavior = Behavior.APPROACH
					attempt_count += 1
				else:
					_pause = reposition_seconds
		Behavior.ATTACK_PREPARE:
			if not _can_prepare_attack(offspring):
				_enter_reposition()
				attack_prepare_remaining = 0.0
			else:
				attack_prepare_remaining = maxf(0.0, attack_prepare_remaining - delta)
				if attack_prepare_remaining <= 0.0 and _can_commit_prepared_attack():
					behavior = Behavior.ATTACK_NEST
					offspring_attack_count += 1
					enemy_attacked_offspring.emit()
		Behavior.ATTACK_NEST:
			pass # Semantic attack only; offspring health/failure is a later task.
		Behavior.FLEE:
			_at_exit = _walk(flee_speed, delta) or _at_exit
			var outside := _nest_distance(offspring) > nest_danger_radius
			_outside = _outside + delta if outside else 0.0
			# Local evasion, outside dwell alone, and a blocked exit are insufficient.
			threat_level = 1.0
			if not resolved and has_abandoned_target and _at_exit and _outside >= resolved_seconds:
				resolved = true
				exit_confirmed = true
				resolution_reason = "repelled"
				behavior = Behavior.EXITED
				active_in_level = false
				threat_level = 0.0
				enemy_exited_threat_zone.emit()
				weak_threat_resolved.emit()
				enemy_fled.emit()
				_remove_actor("exited")
				return
	var danger := behavior != Behavior.HIT_REACT and not resolved and _nest_distance(offspring) <= nest_danger_radius
	if danger and not threat_to_offspring:
		enemy_started_threatening_nest.emit()
	threat_to_offspring = danger
	if behavior not in [Behavior.HIT_REACT, Behavior.FLEE, Behavior.EXITED, Behavior.DEAD]:
		threat_level = 1.0 if danger or behavior in [Behavior.EVADE, Behavior.REPOSITION] else 0.0


func _assess_risk(delta: float) -> void:
	_pressure_memory = maxf(0.0, _pressure_memory - delta)
	risk_level = Risk.LOW
	if perception.has_last_known and perception.time_since_seen <= risk_memory_seconds:
		var distance := global_position.distance_to(perception.last_seen_position)
		risk_level = Risk.HIGH if distance <= effective_block_distance else Risk.MEDIUM
	if perception.visible_now:
		var seen: Vector3 = perception.last_seen_position
		# Only observed advancing motion / a heard close intimidation counts as
		# pressure. A stationary mother or remembered position cannot run a timer.
		if _has_seen and _previous_seen.distance_to(seen) >= pressure_motion_distance:
			if seen.distance_to(global_position) < _previous_seen.distance_to(global_position):
				_pressure_memory = pressure_memory_seconds
			_previous_seen = seen
		elif not _has_seen:
			_previous_seen = seen
			_has_seen = true
	else:
		_has_seen = false # Hidden movement is not observed advancing pressure.
	var effective: bool = risk_level == Risk.HIGH and perception.visible_now and _pressure_memory > 0.0
	_pressure = _pressure + delta if effective else maxf(0.0, _pressure - delta)


func _enter_reposition() -> void:
	var changed := behavior != Behavior.REPOSITION
	behavior = Behavior.REPOSITION
	_pause = reposition_seconds
	if changed:
		enemy_repositioned.emit()


func _remove_actor(reason: String) -> void:
	visible = false
	active_in_level = false
	enemy_removed.emit(reason)
	queue_free()


func _select_approach(offspring: Vector3) -> bool:
	_approach_replan_remaining = approach_replan_seconds
	_approach_had_memory = approach_planner.has_visual_memory(self)
	_approach_known_position = perception.last_seen_position
	_approach_goal = offspring
	var result: Dictionary = approach_planner.choose(self, offspring)
	_approach_revision = approach_planner.revision
	approach_staging = result.get("staging", false)
	route_reason = result.reason
	_path = result.points
	_index = 0
	_plan_failed = not result.ok
	if result.ok:
		nest_route = result.route
		approach_route = nest_route
	else:
		approach_route = "blocked_nest_routes"
	return result.ok


func _needs_approach_plan(offspring: Vector3) -> bool:
	return (_path.is_empty() or _plan_failed or offspring.distance_to(_approach_goal) > waypoint_tolerance
		or approach_planner.revision != _approach_revision
		or approach_planner.has_visual_memory(self) != _approach_had_memory
		or (_approach_had_memory and perception.last_seen_position.distance_to(_approach_known_position) >= evade_threat_move_distance))


func _can_prepare_attack(offspring: Vector3) -> bool:
	if _nest_distance(offspring) > offspring_stop_radius + waypoint_tolerance:
		return false
	if _is_attack_position_guarded():
		return false
	var ray := PhysicsRayQueryParameters3D.create(global_position + perception.eye_offset,
		Vector3(offspring.x, global_position.y, offspring.z) + perception.eye_offset, obstacle_mask)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _can_commit_prepared_attack() -> bool:
	return true


func _reacts_to_suspicion() -> bool:
	return true


func _is_attack_position_guarded() -> bool:
	return approach_planner.is_guarded(self, global_position)


func _should_retry_evasion() -> bool:
	return true


func _watch_evidence(delta: float = 0.0) -> void:
	var settled := behavior == Behavior.REPOSITION or _evade_arrived or _plan_failed
	# Moving evasion owns its heading; vigilance must not turn it backwards.
	if not settled:
		_vigilance_angle = 0.0
		return
	if settled and not perception.target_confirmed:
		_vigilance_angle = fposmod(_vigilance_angle + deg_to_rad(vigilance_degrees_per_second) * delta, TAU)
	else:
		_vigilance_angle = 0.0
	if perception.has_last_known:
		var point: Vector3 = perception.last_known_position
		point.y = global_position.y
		if global_position.distance_to(point) > waypoint_tolerance:
			look_at(point)
			rotate_y(_vigilance_angle)
	elif settled:
		rotation.y += deg_to_rad(vigilance_degrees_per_second) * delta


func _begin_evade() -> void:
	var changed := behavior != Behavior.EVADE
	var approaching := behavior in [Behavior.APPROACH, Behavior.REPOSITION] or (behavior == Behavior.SUSPICIOUS and _resume == Behavior.APPROACH)
	if approaching and risk_level == Risk.HIGH:
		approach_planner.remember_blocked(self)
	if approaching and _pressure_memory > 0.0 and risk_level == Risk.HIGH:
		_blocked_attempts += 1
	behavior = Behavior.EVADE
	if changed:
		enemy_evaded.emit()
	_evade_arrived = false
	_evade_replan_remaining = evade_replan_seconds
	_evade_threat_position = perception.last_seen_position
	_vigilance_angle = 0.0
	_outside = 0.0
	attack_prepare_remaining = 0.0
	_approach_replan_remaining = 0.0
	# Retreat along existing reachable paths, preferring a solid sight blocker.
	# Task B will choose nest approach routes; this only chooses a local refuge.
	var known: Vector3 = perception.last_seen_position
	var best_score := -INF
	var best := PackedVector3Array()
	var covered := false
	for refuge in patrol_points:
		var result := _route_to(global_position, refuge)
		if not result.ok:
			continue
		var prefix := PackedVector3Array([global_position])
		var traveled := 0.0
		for endpoint: Vector3 in result.points:
			var start := prefix[prefix.size() - 1]
			var steps := maxi(1, ceili(start.distance_to(endpoint) / maxf(evade_sample_distance, 0.1)))
			for step in range(1, steps + 1):
				var point := start.lerp(endpoint, float(step) / steps)
				traveled += prefix[prefix.size() - 1].distance_to(point)
				if traveled > evade_distance:
					break
				prefix.append(point)
				if point.distance_to(known) <= global_position.distance_to(known) + waypoint_tolerance:
					continue
				var ray := PhysicsRayQueryParameters3D.create(known + perception.eye_offset,
					point + perception.eye_offset, perception.occluder_mask)
				var has_cover := not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
				var score := (evade_distance * 2.0 if has_cover else 0.0) + point.distance_to(known) - traveled * 0.1
				if score > best_score:
					best_score = score
					best = prefix.duplicate()
					covered = has_cover
			if traveled > evade_distance:
				break
	_path = best
	_index = 0
	_plan_failed = best.is_empty()
	approach_route = "evade_cover" if covered else "evade_distance_fallback"
	route_reason = "path_unreachable: no safe retreat" if _plan_failed else approach_route


func _nest_distance(offspring: Vector3) -> float:
	return Vector2(global_position.x - offspring.x, global_position.z - offspring.z).length()


func _plan(destination: Vector3) -> bool:
	# Reuse S04's conservative horizontal envelope; actual actor sweeps below.
	var result := _route_to(global_position, destination)
	route_reason = result.reason
	_path = result.points
	_index = 0
	_plan_failed = not result.ok
	return result.ok


func _route_to(from: Vector3, to: Vector3, allowed := Callable()) -> Dictionary:
	return _routes.request_path(from, to, "mother", allowed)


func _permits_step(_next: Vector3) -> bool:
	return true


func _walk(speed: float, delta: float) -> bool:
	if _path.is_empty() or speed <= 0.0:
		return false
	while _index < _path.size() and global_position.distance_to(_path[_index]) <= waypoint_tolerance:
		_index += 1
	if _index == _path.size():
		_path.clear()
		return true
	var direction := _path[_index] - global_position
	var target_yaw := atan2(-direction.x, -direction.z)
	global_rotation.y = rotate_toward(global_rotation.y, target_yaw, deg_to_rad(movement_turn_degrees_per_second) * delta)
	if absf(angle_difference(global_rotation.y, target_yaw)) > deg_to_rad(movement_alignment_degrees):
		return false
	var next := global_position.move_toward(_path[_index], speed * delta)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body
	query.collision_mask = obstacle_mask
	query.margin = 0.015
	query.transform = Transform3D(Basis.IDENTITY, global_position)
	query.motion = next - global_position
	var space := get_world_3d().direct_space_state
	if not _permits_step(next) or not space.intersect_shape(query, 1).is_empty() or space.cast_motion(query)[0] < 1.0:
		route_reason = "path_unreachable: movement blocked; stopped safely"
		if behavior in [Behavior.EVADE, Behavior.APPROACH]:
			_plan_failed = true
		return false
	global_position = next
	return false


func debug_text() -> String:
	return ("tegu: %s | suspicion %.1f | visible %s confirmed %s | %s\n"
		+ "last_known %s valid=%s | danger=%s resolved=%s outside=%.1f/%.1fs | %s\n"
		+ "current_goal=%s | risk_level=%s\napproach_route=%s | attempt_count=%d/%d | has_abandoned_target=%s\n"
		+ "nest_route=%s probe=%s learned=%s\nattack_prepare=%.1f/%.1fs | offspring_attack_events=%d\n"
		+ "pressure=%.1f/%.1fs blocked=%d/%d | abandon=%s exit=%s\nU: force abandon (DEBUG)") % [
		Behavior.keys()[behavior], perception.suspicion, perception.visible_now, perception.target_confirmed,
		perception.reason, perception.last_known_position, perception.has_last_known,
		threat_to_offspring, resolved, _outside, resolved_seconds, route_reason,
		current_goal, Risk.keys()[risk_level], approach_route, attempt_count, max_approach_attempts, has_abandoned_target,
		nest_route, approach_staging, str(approach_planner.failures.keys()), attack_prepare_remaining, attack_prepare_seconds, offspring_attack_count,
		_pressure, abandon_pressure_seconds, _blocked_attempts, max_blocked_attempts, abandon_reason, exit_confirmed]
