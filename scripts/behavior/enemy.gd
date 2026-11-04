extends MeshInstance3D
## E02: evidence-driven tegu. S04 plans paths; each actual step sweeps solids.

signal enemy_started_threatening_nest
signal weak_threat_resolved
signal enemy_fled
enum Behavior { WANDER, APPROACH, SUSPICIOUS, FLEE, EXITED, HIT_REACT, PATROL = 0 }

@export var wander_speed := 1.6
@export var approach_speed := 3.0
@export var flee_speed := 4.0
@export var offspring_stop_radius := 3.2
@export var nest_danger_radius := 16.0
@export var resolved_seconds := 3.0
@export var pause_seconds := 0.5
@export var suspicious_seconds := 1.2
@export var fade_seconds := 1.5
@export var waypoint_tolerance := 0.04
@export var hit_react_seconds := 0.18
@export_flags_3d_physics var obstacle_mask: int = 1

var enemy_id := "tegu_01"
var species_id := "tegu"
var faction := "wildlife"
var behavior: Behavior = Behavior.WANDER
var threat_level := 0.0
var threat_to_offspring := false
var active_in_level := true
var resolved := false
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


func _ready() -> void:
	_mother = get_node("../MotherPlaceholder")
	_routes = _mother.routes
	_zones = get_node("../GameplayZones")
	perception.name = "PerceptionComponent"
	add_child(perception)
	var size := mesh.get_aabb().size
	_body.radius = Vector2(size.x, size.z).length() * 0.5
	_body.height = size.y
	var terrain := get_node("../TerrainRoot")
	var line: PackedVector2Array = terrain.get_meta("route_e")
	# Four authored E shoreline points, below the inaccessible raised mud landmark.
	for offset in [1, 6, 12, 18]:
		var point := line[line.size() - offset]
		patrol_points.append(terrain.to_global(Vector3(point.x, position.y, point.y)))
	spawn = patrol_points[0]
	reset_actor()


func reset_actor() -> void:
	global_position = spawn
	rotation = Vector3.ZERO
	behavior = Behavior.WANDER
	threat_level = 0.0
	threat_to_offspring = false
	active_in_level = true
	resolved = false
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
		_path.clear()


func receive_noise(event: Dictionary) -> void:
	if behavior not in [Behavior.HIT_REACT, Behavior.FLEE, Behavior.EXITED]:
		perception.hear_noise(event, global_position, get_instance_id())


func receive_attack(hit_data: Dictionary) -> bool:
	var source_id := int(hit_data.get("attacker_id", 0))
	var id := int(hit_data.get("attack_id", 0))
	if id <= int(_last_attack_ids.get(source_id, 0)) or not active_in_level or behavior in [Behavior.HIT_REACT, Behavior.FLEE, Behavior.EXITED]:
		return false
	_last_attack_ids[source_id] = id
	last_hit = hit_data.duplicate()
	behavior = Behavior.HIT_REACT
	_pause = maxf(0.0, hit_react_seconds)
	_path.clear()
	return true


func debug_flee() -> void:
	if behavior in [Behavior.FLEE, Behavior.EXITED]:
		return
	behavior = Behavior.FLEE
	_path.clear()
	_plan_failed = false
	var exits: Array[Vector3] = [_routes.anchor("E"), _routes.anchor("F"), _routes.anchor("G")]
	if perception.has_last_known:
		var known: Vector3 = perception.last_known_position
		exits.sort_custom(func(a: Vector3, b: Vector3): return a.distance_squared_to(known) > b.distance_squared_to(known))
	for destination in exits:
		destination.y = global_position.y
		if _plan(destination):
			break


func advance(offspring: Vector3, delta: float) -> void:
	if behavior == Behavior.EXITED:
		return
	var context: Dictionary = _zones.get_exposure_at(_mother.global_position)
	perception.observe(self, _mother, delta, context)
	if behavior not in [Behavior.HIT_REACT, Behavior.FLEE]:
		if perception.target_confirmed:
			debug_flee()
		elif perception.suspicion >= perception.suspicious_enter and not _investigated:
			_resume = behavior
			behavior = Behavior.SUSPICIOUS
			_pause = suspicious_seconds
			_investigated = true
		if perception.suspicion < perception.suspicious_exit:
			_investigated = false
	match behavior:
		Behavior.HIT_REACT:
			_pause -= delta
			if _pause <= 0.0:
				debug_flee()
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
		Behavior.APPROACH:
			var destination := Vector3(offspring.x, global_position.y, offspring.z - offspring_stop_radius)
			if _path.is_empty() and not _plan_failed and global_position.distance_to(destination) > waypoint_tolerance:
				_plan(destination)
			_walk(approach_speed, delta)
		Behavior.SUSPICIOUS:
			_pause -= delta
			var evidence: Vector3 = perception.last_known_position
			evidence.y = global_position.y
			if perception.has_last_known and global_position.distance_to(evidence) > 0.01:
				look_at(evidence)
			if _pause <= 0.0:
				behavior = _resume
		Behavior.FLEE:
			_at_exit = _walk(flee_speed, delta) or _at_exit
			var outside := _nest_distance(offspring) > nest_danger_radius
			_outside = _outside + delta if outside else 0.0
			threat_level = move_toward(threat_level, 0.0, delta / maxf(fade_seconds, 0.01)) if outside else 1.0
			if not resolved and _outside >= resolved_seconds:
				resolved = true
				threat_level = 0.0
				weak_threat_resolved.emit()
			if _at_exit and resolved:
				behavior = Behavior.EXITED
				active_in_level = false
				enemy_fled.emit()
	var danger := not resolved and _nest_distance(offspring) <= nest_danger_radius
	if danger and not threat_to_offspring:
		enemy_started_threatening_nest.emit()
	threat_to_offspring = danger
	if behavior not in [Behavior.FLEE, Behavior.EXITED]:
		threat_level = 1.0 if danger else 0.0


func _nest_distance(offspring: Vector3) -> float:
	return Vector2(global_position.x - offspring.x, global_position.z - offspring.z).length()


func _plan(destination: Vector3) -> bool:
	# Reuse S04's conservative horizontal envelope; actual actor sweeps below.
	var result: Dictionary = _routes.request_path(global_position, destination)
	route_reason = result.reason
	_path = result.points
	_index = 0
	_plan_failed = not result.ok
	return result.ok


func _walk(speed: float, delta: float) -> bool:
	if _path.is_empty() or speed <= 0.0:
		return false
	while _index < _path.size() and global_position.distance_to(_path[_index]) <= waypoint_tolerance:
		_index += 1
	if _index == _path.size():
		_path.clear()
		return true
	var next := global_position.move_toward(_path[_index], speed * delta)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body
	query.collision_mask = obstacle_mask
	query.margin = 0.015
	query.transform = Transform3D(Basis.IDENTITY, global_position)
	query.motion = next - global_position
	var space := get_world_3d().direct_space_state
	if not space.intersect_shape(query, 1).is_empty() or space.cast_motion(query)[0] < 1.0:
		route_reason = "path_unreachable: movement blocked; stopped safely"
		return false
	look_at(Vector3(next.x, global_position.y, next.z))
	global_position = next
	return false


func debug_text() -> String:
	return ("tegu: %s | suspicion %.1f | visible %s confirmed %s | %s\n"
		+ "last_known %s valid=%s | danger=%s resolved=%s outside=%.1f/%.1fs | %s\nU / button: early flee (no kill)") % [
		Behavior.keys()[behavior], perception.suspicion, perception.visible_now, perception.target_confirmed,
		perception.reason, perception.last_known_position, perception.has_last_known,
		threat_to_offspring, resolved, _outside, resolved_seconds, route_reason]
