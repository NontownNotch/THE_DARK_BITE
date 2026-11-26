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
@export var root_above_water_m := 0.42
@export_range(6, 24) var direction_samples := 12
@export var body_size_m := Vector3(1.0, 0.65, 1.2)

var guard
var flank_directions := PackedVector3Array()
var _extra_spawn_directions := PackedVector3Array()
var members: Array[Tegu] = []
var group_id := 0
var prepared_clips: AnimationLibrary
var _next_group_id := 0
var _withdrawing := false
var _spawn_pending := false
var _prepared_members: Array[Tegu] = []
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
	var spawn_samples := direction_samples * SPAWN_DIRECTION_SUBDIVISIONS
	for index in spawn_samples:
		if index % SPAWN_DIRECTION_SUBDIVISIONS != 0:
			_extra_spawn_directions.append(Vector3.FORWARD.rotated(Vector3.UP, TAU * index / spawn_samples))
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


func danger_radius() -> float:
	if not members.is_empty():
		return members[0].nest_danger_radius
	if not _prepared_members.is_empty():
		return _prepared_members[0].nest_danger_radius
	return 0.0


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
	var origin := center()
	origin.y = member.global_position.y
	var exits := PackedVector3Array()
	var preferred := member.global_position - origin
	for reduction in [0.0, EXIT_RING_INSET_M, 2.0 * EXIT_RING_INSET_M]:
		var distance: float = member.evade_distance - reduction
		if distance > 0.0:
			exits.append_array(_ring(origin, member.nest_danger_radius + distance, preferred))
	for zone in ["E", "F", "G"]:
		var exit: Vector3 = member._routes.anchor(zone)
		exit.y = origin.y
		if exit.distance_to(origin) > member.nest_danger_radius:
			exits.append(exit)
	return exits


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
	var starts := PackedVector3Array()
	var reachable_points: Dictionary[Vector3, bool] = {}
	var first := direction_index(-guard.mother.global_basis.z)
	for slot in group_size:
		var preferred := flank_directions[(first + roundi(float(slot * direction_samples) / group_size)) % direction_samples]
		var candidate := _pick_spawn_point(origin, preferred, starts, reachable_points)
		if not candidate.is_finite():
			return
		starts.append(candidate)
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


func _pick_spawn_point(origin: Vector3, preferred: Vector3, starts: PackedVector3Array,
		reachable_points: Dictionary[Vector3, bool]) -> Vector3:
	var max_dot := cos(TAU / flank_directions.size())
	var has_room := func(point: Vector3) -> bool:
		var direction := (point - origin).normalized()
		for start in starts:
			var alignment := (start - origin).normalized().dot(direction)
			if alignment > max_dot and not is_equal_approx(alignment, max_dot):
				return false
		return true
	for ring in range(SPAWN_RING_COUNT, 0, -1):
		# Sample strictly between the boundaries, even on the first and last rings.
		var radius := lerpf(spawn_min_radius_m, spawn_radius_m, float(ring) / (SPAWN_RING_COUNT + 1))
		for point in _ring(origin, radius, preferred):
			if ((ring == SPAWN_RING_COUNT or has_room.call(point))
					and _can_use_spawn_point(point, starts, reachable_points)):
				return point
		for point in _ordered_ring(origin, radius, preferred, _extra_spawn_directions):
			if has_room.call(point) and _can_use_spawn_point(point, starts, reachable_points):
				return point
	return Vector3.INF


func _can_use_spawn_point(point: Vector3, starts: PackedVector3Array,
		reachable_points: Dictionary[Vector3, bool]) -> bool:
	for other in starts:
		if not _separated(point, other):
			return false
	if not reachable_points.has(point):
		reachable_points[point] = _spawn_point_reachable(point)
	return reachable_points[point]


func _spawn_point_reachable(point: Vector3) -> bool:
	var mother: Node3D = guard.mother
	var local := mother.to_local(point)
	var clearance: AABB = guard._mother_swim_clearance()
	clearance = clearance.grow(_probe.radius)
	if clearance.has_point(local):
		return false
	var target := nearest_juvenile(point)
	if target == null or not _separated(point, target.global_position) or guard.map.surface_at(point).is_empty():
		return false
	var goal := Vector3(target.global_position.x, point.y, target.global_position.z)
	goal = goal.move_toward(point, _probe.radius)
	return mother.routes.request_path_with_shape(point, goal, _probe).ok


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
	if guard.bite_reactions != null:
		guard.bite_reactions.unbind_guard_target(member)
	guard.alarm.report_disposition(member, Alarm.Disposition.DEAD)
	var first := not _withdrawing
	_withdrawing = true
	if first:
		for peer in members:
			if peer != member:
				peer.withdraw()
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
		group_id = 0
