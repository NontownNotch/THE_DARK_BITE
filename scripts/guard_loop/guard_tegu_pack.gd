extends Node
## One live group, held until every admitted member has finished.

signal member_killed(group_id: int, enemy_id: String, is_first: bool)

const Tegu = preload("res://scripts/guard_loop/guard_tegu.gd")
const TeguScene = preload("res://scenes/guard_loop/guard_tegu.tscn")
const TeguSetup = preload("res://scripts/animal/tegu_actor_setup.gd")
const ClipLoader = preload("res://scripts/animal/animation_clip_loader.gd")
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const EXIT_RING_INSET_M := 3.0
const SPAWN_RING_COUNT := 4
const SPAWN_DIRECTION_SUBDIVISIONS := 4

@export_range(2, 6) var group_size := 3
@export var spawn_radius_m := 30.0
@export var spawn_min_radius_m := 24.0
@export var withdrawal_distance_m := 42.0
@export var root_above_water_m := 0.42
@export_range(6, 24) var direction_samples := 12
@export var body_size_m := Vector3(1.0, 0.65, 1.2)

var guard
var flank_directions := PackedVector3Array()
var _spawn_rng := RandomNumberGenerator.new()
var members: Array[Tegu] = []
var group_id := 0
var prepared_clips: AnimationLibrary
var _next_group_id := 0
var _withdrawing := false
var _spawn_pending := false
var _prepared_members: Array[Tegu] = []
var _cached_danger_radius := 0.0
var _last_approach_plan_frame := -1
var _last_exit_plan_frame := -1
var _mesh := BoxMesh.new()
var _probe := CylinderShape3D.new()


func bind(round_root) -> void:
	guard = round_root
	_mesh.size = body_size_m
	_mesh.material = StandardMaterial3D.new()
	_probe.radius = Vector2(body_size_m.x, body_size_m.z).length() * 0.5
	_probe.height = body_size_m.y
	for index in direction_samples:
		flank_directions.append(Vector3.FORWARD.rotated(Vector3.UP, TAU * index / direction_samples))
	_spawn_rng.randomize()
	if prepared_clips == null:
		_prepare_clips()
	for slot in group_size:
		_prepare_member()


func _prepare_clips() -> void:
	var loader := ClipLoader.new()
	var animation_set := loader.compatible_set(TeguSetup.animation_set)
	if not loader.errors.is_empty():
		return
	var visual := Node3D.new()
	visual.hide()
	add_child(visual)
	if loader.build(visual, animation_set, TeguSetup.rig_map) and loader.missing.is_empty():
		prepared_clips = loader.player.get_animation_library(&"")
	visual.free()


func _prepare_member() -> void:
	var actor := TeguScene.instantiate() as Tegu
	actor.pack = self
	actor.mesh = _mesh
	actor.hide()
	guard.add_child(actor)
	_prepared_members.append(actor)
	_cached_danger_radius = actor.nest_danger_radius


func occupied() -> bool:
	return _spawn_pending or group_id != 0


func request_spawn() -> bool:
	if not can_request_spawn():
		return false
	_spawn_pending = true
	return true


func can_request_spawn() -> bool:
	return not occupied() and _may_spawn()


func try_spawn_now() -> bool:
	if not can_request_spawn() or _prepared_members.size() < group_size:
		return false
	_spawn()
	return group_id != 0


func center() -> Vector3:
	return guard.juvenile_group._center()


func pursuit_targets() -> Array[Node3D]:
	var targets: Array[Node3D] = []
	if _withdrawing:
		for member in members:
			if member.active_in_level and member.behavior == member.Behavior.FLEE:
				targets.append(member)
	return targets


func danger_radius() -> float:
	if not members.is_empty():
		return members[0].nest_danger_radius
	if not _prepared_members.is_empty():
		return _prepared_members[0].nest_danger_radius
	return _cached_danger_radius


func allows_warning_entry() -> bool:
	return guard.alarm.allows_entry(Alarm.TEGU)


func advance(delta: float) -> void:
	var batch := members.duplicate()
	if group_id == 0 and _prepared_members.size() < group_size:
		_prepare_member()
	if _spawn_pending and _prepared_members.size() >= group_size:
		_spawn_pending = false
		if _may_spawn():
			_spawn()
	# Confirm finishing hits before any surviving member steps this frame.
	batch.sort_custom(func(a: Tegu, b: Tegu) -> bool: return a.behavior == a.Behavior.HIT_REACT and b.behavior != b.Behavior.HIT_REACT)
	var origin := center()
	for member: Tegu in batch:
		if not guard.can_spawn():
			break
		member.step(delta)
		_update_warning(member, origin)


func _update_warning(member: Tegu, origin: Vector3) -> void:
	if not member.active_in_level or member.behavior == Tegu.Behavior.HIT_REACT:
		return
	var inside := _inside_danger_ring(member, member.global_position, origin)
	var has_warning: bool = guard.alarm.has_source(member)
	if member.behavior == Tegu.Behavior.FLEE:
		if has_warning and not inside and member.has_abandoned_target and member._outside >= member.resolved_seconds:
			guard.alarm.report_disposition(member, Alarm.Disposition.SAFE_RETREAT)
		return
	if inside and not has_warning and allows_warning_entry():
		guard.alarm.request_entry(member, Alarm.TEGU)


func claim_approach_plan() -> bool:
	var frame := Engine.get_physics_frames()
	if frame == _last_approach_plan_frame:
		return false
	_last_approach_plan_frame = frame
	return true


func claim_exit_plan() -> bool:
	var frame := Engine.get_physics_frames()
	if frame == _last_exit_plan_frame:
		return false
	_last_exit_plan_frame = frame
	return true


func nearest_juvenile(point: Vector3) -> Node3D:
	var nearest: Node3D
	var best := INF
	for juvenile: Node3D in guard.map.juvenile_anchors():
		var distance := point.distance_squared_to(juvenile.global_position)
		if distance < best:
			best = distance
			nearest = juvenile
	return nearest


func direction_index(offset: Vector3) -> int:
	var best := 0
	for index in flank_directions.size():
		if flank_directions[index].dot(offset) > flank_directions[best].dot(offset):
			best = index
	return best


func refuge_points(member: Tegu, distance: float) -> PackedVector3Array:
	return _ring(member.global_position, distance,
		member.global_position - member.perception.last_seen_position)


func exit_points(member: Tegu) -> PackedVector3Array:
	var origin: Vector3 = guard.mother.global_position
	origin.y = member.global_position.y
	var exits := PackedVector3Array()
	var preferred := member.global_position - origin
	for extra in [0.0, EXIT_RING_INSET_M, 2.0 * EXIT_RING_INSET_M]:
		var radius := withdrawal_distance_m + member._body.radius + float(extra)
		for point in _ring(origin, radius, preferred):
			if can_finish_withdrawal(member, point) and guard.map.surface_at(point).get("medium") == &"water":
				exits.append(point)
	for zone in ["E", "F", "G"]:
		var exit: Vector3 = member._routes.anchor(zone)
		exit.y = origin.y
		if can_finish_withdrawal(member, exit) and guard.map.surface_at(exit).get("medium") == &"water":
			exits.append(exit)
	var ordered := Array(exits)
	ordered.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return (a - origin).normalized().dot(preferred) > (b - origin).normalized().dot(preferred))
	return PackedVector3Array(ordered)


func can_finish_withdrawal(member: Tegu, point: Vector3) -> bool:
	var from_mother: Vector3 = (point - guard.mother.global_position).slide(Vector3.UP)
	return from_mother.length() >= withdrawal_distance_m and not _inside_danger_ring(member, point, center())


func withdrawal_step(member: Tegu, initial_step := false) -> Vector3:
	var start := member.global_position
	var mother_position: Vector3 = guard.mother.global_position
	var away := (start - mother_position).slide(Vector3.UP)
	var distances := [EXIT_RING_INSET_M] if initial_step else [member.evade_distance, EXIT_RING_INSET_M]
	for distance in distances:
		for point in _ring(start, distance, away):
			if (point - start).dot(away) < 0.0:
				continue
			if guard.map.can_swim_step(start, point - start, Basis.IDENTITY, member._body):
				return point
	return Vector3.INF


func step_clear(member: Tegu, next: Vector3) -> bool:
	if member.behavior != Tegu.Behavior.FLEE and not allows_warning_entry():
		var origin := center()
		if (_inside_danger_ring(member, next, origin)
				and (next - origin).slide(Vector3.UP).length_squared()
				< (member.global_position - origin).slide(Vector3.UP).length_squared()):
			return false
	for peer: Tegu in members:
		if peer != member and peer.active_in_level and not _separated(next, peer.global_position):
			if next.distance_squared_to(peer.global_position) <= member.global_position.distance_squared_to(peer.global_position):
				return false
	return true


func _inside_danger_ring(member: Tegu, point: Vector3, origin: Vector3) -> bool:
	return (point - origin).slide(Vector3.UP).length_squared() <= member.nest_danger_radius * member.nest_danger_radius


func _may_spawn() -> bool:
	return guard.can_spawn() and guard.alarm.species == &"" and guard.alarm.can_spawn_tegu()


func _spawn() -> void:
	if spawn_min_radius_m < 0.0 or spawn_radius_m <= spawn_min_radius_m:
		return
	var origin := center()
	origin.y = guard.map.water_plane.global_position.y + root_above_water_m
	var candidates := _sample_spawn_water(origin)
	var starts := PackedVector3Array()
	var reachable_points: Dictionary[Vector3, bool] = {}
	var first := direction_index(-guard.mother.global_basis.z)
	var routes = guard.mother.routes
	routes.begin_cylinder_batch(_probe)
	for slot in group_size:
		var preferred := flank_directions[(first + roundi(float(slot * direction_samples) / group_size)) % direction_samples]
		var candidate := _pick_spawn_point(origin, preferred, starts, candidates, reachable_points)
		if not candidate.is_finite():
			break
		starts.append(candidate)
	routes.end_cylinder_batch()
	if starts.size() != group_size:
		return
	_next_group_id += 1
	group_id = _next_group_id
	_withdrawing = false
	for point in starts:
		var actor: Tegu = _prepared_members.pop_back()
		actor.group_id = group_id
		actor.enemy_id = "guard_tegu_%d_%d" % [group_id, members.size() + 1]
		actor.name = actor.enemy_id
		actor.enemy_removed.connect(_removed.bind(actor))
		members.append(actor)
		actor.prepare_entry(point)
		_admit(actor)


func _sample_spawn_water(origin: Vector3) -> Array[Vector3]:
	var points: Array[Vector3] = []
	var sectors := direction_samples * SPAWN_DIRECTION_SUBDIVISIONS
	var inner_square := spawn_min_radius_m * spawn_min_radius_m
	var outer_square := spawn_radius_m * spawn_radius_m
	var clearance: AABB = guard._mother_swim_clearance().grow(_probe.radius)
	for ring in SPAWN_RING_COUNT:
		for sector in sectors:
			var radial_sample := (ring + _spawn_rng.randf()) / SPAWN_RING_COUNT
			var radius := sqrt(lerpf(inner_square, outer_square, radial_sample))
			var angle := TAU * (sector + _spawn_rng.randf()) / sectors
			var point := origin + Vector3.FORWARD.rotated(Vector3.UP, angle) * radius
			var distance_squared := point.distance_squared_to(origin)
			if distance_squared <= inner_square or distance_squared >= outer_square:
				continue
			if clearance.has_point(guard.mother.to_local(point)):
				continue
			var juvenile := nearest_juvenile(point)
			if juvenile != null and _separated(point, juvenile.global_position) \
					and guard.map.can_swim_step(point, Vector3.ZERO, Basis.IDENTITY, _probe):
				points.append(point)
	return points


func _pick_spawn_point(origin: Vector3, preferred: Vector3, starts: PackedVector3Array,
		candidates: Array[Vector3], reachable_points: Dictionary[Vector3, bool]) -> Vector3:
	var spread: Array[Vector3] = []
	var nearby: Array[Vector3] = []
	var max_dot := cos(TAU / direction_samples)
	candidates.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return (a - origin).normalized().dot(preferred) > (b - origin).normalized().dot(preferred))
	for point in candidates:
		var direction := (point - origin).normalized()
		var separated := true
		var different_angle := true
		for start in starts:
			separated = separated and _separated(point, start)
			different_angle = different_angle and (start - origin).normalized().dot(direction) <= max_dot
		if separated:
			(spread if different_angle else nearby).append(point)
	var fallback := Vector3.INF
	for point in spread + nearby:
		if not reachable_points.has(point):
			reachable_points[point] = _spawn_point_reachable(point)
		if reachable_points[point]:
			return point
		if not fallback.is_finite() and _has_local_swim_exit(point):
			fallback = point
	return fallback


func _spawn_point_reachable(point: Vector3) -> bool:
	var target := nearest_juvenile(point)
	var goal := Vector3(target.global_position.x, point.y, target.global_position.z)
	goal = goal.move_toward(point, _probe.radius)
	return guard.mother.routes.request_path_with_shape(point, goal, _probe).ok


func _has_local_swim_exit(point: Vector3) -> bool:
	for direction in flank_directions:
		if guard.map.can_swim_step(point, direction * _probe.radius, Basis.IDENTITY, _probe):
			return true
	return false


func _separated(a: Vector3, b: Vector3) -> bool:
	return Vector2(a.x - b.x, a.z - b.z).length_squared() >= pow(_probe.radius * 2.0, 2.0)


func _ring(center: Vector3, radius: float, preferred: Vector3) -> PackedVector3Array:
	return _ordered_ring(center, radius, preferred, flank_directions)


func _ordered_ring(center: Vector3, radius: float, preferred: Vector3,
		spokes: PackedVector3Array) -> PackedVector3Array:
	var directions := Array(spokes)
	directions.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.dot(preferred) > b.dot(preferred))
	var points := PackedVector3Array()
	for direction: Vector3 in directions:
		points.append(center + direction * radius)
	return points


func _admit(source: Tegu) -> void:
	source.admitted = true
	guard.life.register_attacker(source, source._attack, Alarm.TEGU)
	source.show()
	if guard._bite_available:
		if source.body != null:
			guard.bite_reactions.bind_guard_target(source, source.body)
			guard.bite.add_guard_target(source, source.body, source._body)
		else:
			guard.bite.add_guard_target(source, source, source._body, Vector3.UP * source.bite_target_height_offset_m)


func confirm_death(member: Tegu) -> void:
	if member.death_confirmed or not members.has(member):
		return
	member.death_confirmed = true
	if guard.bite_reactions != null:
		guard.bite_reactions.unbind_guard_target(member)
	guard.alarm.report_disposition(member, Alarm.Disposition.DEAD)
	var first := not _withdrawing
	_withdrawing = true
	if first:
		for peer in members:
			if peer != member:
				peer.withdraw()
	elif member.bitten_while_withdrawing and guard.can_spawn():
		guard.pursuit.confirm_tegu_kill()
	member_killed.emit(member.group_id, member.enemy_id, first)


func _removed(reason: String, member: Tegu) -> void:
	if reason != "killed":
		guard.alarm.report_disposition(member, Alarm.Disposition.LEFT_MAP)
	elif member.body == null:
		confirm_death(member)
	_remove(member)


func _remove(member: Tegu) -> void:
	if guard._bite_available:
		guard.bite_reactions.unbind_guard_target(member)
		guard.bite.remove_guard_target(member)
	members.erase(member)
	member.queue_free()
	if members.is_empty():
		_cached_danger_radius = member.nest_danger_radius
		group_id = 0
