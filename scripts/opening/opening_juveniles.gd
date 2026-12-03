extends Node
## The opening supplies the center and passage; the guard shoal moves its members.

const Flow = preload("res://scripts/opening/opening_flow.gd")
const Shoal = preload("res://scripts/guard_loop/juvenile_shoal.gd")
const Group = preload("res://scripts/guard_loop/juvenile_group.gd")

enum Station { NONE, SHALLOWS, REGROUPED, REFUGE, ESCORT, CHANNEL }

var _opening
var _settings
var _all: Array[MeshInstance3D]
var _shoal: Shoal
var _rng := RandomNumberGenerator.new()
var _station := Station.NONE
var _center := Vector3.ZERO
var _radius := 0.0
var _clusters: Array[PackedInt32Array] = []
var _cluster_centers := PackedVector3Array()
var _guides := PackedVector3Array()
var _alarmed := false
var _circling := false


func bind(opening) -> void:
	_opening = opening
	_settings = opening.downstream.guard.juvenile_group
	_all = opening.rescue.regrouped_juveniles()
	_rng.randomize()
	reset()


func reset() -> void:
	_station = Station.NONE
	_shoal = null
	_guides.clear()
	_alarmed = false
	_circling = false
	_opening.downstream.guard.reset_juvenile_samples()


func advance(delta: float) -> void:
	var beat: int = _opening.flow.beat
	if beat == Flow.Beat.ESCORT:
		return
	var station := Station.NONE
	if beat <= Flow.Beat.RESCUE:
		station = Station.SHALLOWS
	elif beat <= Flow.Beat.SPLASH:
		station = Station.REGROUPED
	elif beat in [Flow.Beat.AMBUSH, Flow.Beat.REUNION]:
		station = Station.REFUGE
	if station == Station.REFUGE and advance_reunion(delta):
		return
	if station != _station or _circling:
		_enter_station(station)
	if _shoal != null:
		_advance_centered(delta)


func advance_reunion(delta: float) -> bool:
	var guard = _opening.downstream.guard
	if not guard.is_opening_reuniting():
		return false
	if _station != Station.REFUGE or _alarmed:
		_enter_station(Station.REFUGE)
	var center: Vector3 = _opening.reunion.guard_reunion_center()
	if not center.is_finite() or (_opening.mother.global_position - center).slide(Vector3.UP).length() > guard.reunion_radius_m:
		return false
	_circling = true
	_settings.advance_reunion_circle(_shoal, _opening.mother, guard._mother_swim_clearance(), center, _radius, delta)
	return true


func advance_guided(group: Array[MeshInstance3D], guides: PackedVector3Array,
		step: float, delta: float, channel := false) -> void:
	var station := Station.CHANNEL if channel else Station.ESCORT
	if _station != station:
		_enter_station(station, group)
		_guides.clear()
		for juvenile in group:
			_guides.append(juvenile.global_position)
	var previous := PackedVector3Array()
	var yaw := PackedFloat32Array()
	for juvenile in group:
		previous.append(juvenile.global_position)
		yaw.append(juvenile.global_rotation.y)
	var slack: float = _opening.escort.follow_gap_m
	for index in group.size():
		var at := previous[index]
		var clearance := minf(slack, _shoal.members[index].shape.radius)
		var offset := (at - _guides[index]).slide(Vector3.UP).limit_length(clearance)
		var motion := (guides[index] + offset - at).limit_length(step)
		if not _can_follow_guide(index, at, motion):
			motion = _recover_guide(index, at, (guides[index] - at).limit_length(step))
		group[index].global_position += motion
	_guides = guides.duplicate()
	var center := Vector3.ZERO
	for juvenile in group:
		center += juvenile.global_position
	center /= group.size()
	if _alarmed:
		_shoal.shift_alarm_center(center - _center)
	_center = center
	_cluster_centers[0] = center
	_radius = _settings.member_radius_m
	for juvenile in group:
		var spread := (juvenile.global_position - center).slide(Vector3.UP).length()
		_radius = maxf(_radius, spread + Shoal.PASSAGE_READY_M)
	_advance_centered(delta)
	var turn := deg_to_rad(float(_settings.turn_speed_degrees_per_sec)) * delta
	for index in group.size():
		var offset := (group[index].global_position - previous[index]).slide(Vector3.UP)
		if not offset.is_zero_approx():
			group[index].global_rotation.y = rotate_toward(yaw[index], atan2(-offset.x, -offset.z), turn)


func _can_follow_guide(index: int, at: Vector3, motion: Vector3) -> bool:
	if motion.is_zero_approx():
		return true
	var shape := _shoal.members[index].shape
	return can_swim_step(at, motion, Basis.IDENTITY, shape) and _clear_peers(index, at, motion)


func _recover_guide(index: int, at: Vector3, preferred: Vector3) -> Vector3:
	for angle in Shoal.AVOID_TURNS:
		var motion := preferred.rotated(Vector3.UP, angle)
		if _can_follow_guide(index, at, motion):
			return motion
	return Vector3.ZERO


func is_shoal_alarm_member(juvenile: Node3D) -> bool:
	return _alarmed and juvenile in _all


func is_escorting() -> bool:
	return _station == Station.ESCORT


func _enter_station(station: Station, group: Array[MeshInstance3D] = []) -> void:
	_station = station
	_shoal = null
	_alarmed = false
	_circling = false
	if station == Station.NONE:
		return
	var juveniles: Array[Node3D] = []
	if group.is_empty():
		group = _all.slice(0, -1) if station == Station.SHALLOWS else _all
	juveniles.assign(group)
	_center = Vector3.ZERO
	for juvenile in juveniles:
		_center += juvenile.global_position
	_center /= juveniles.size()
	_radius = _settings.member_radius_m
	var offsets := PackedVector3Array()
	var shapes: Array[CylinderShape3D] = []
	for juvenile in juveniles:
		var offset := juvenile.global_position - _center
		offsets.append(offset)
		_radius = maxf(_radius, offset.length())
		var bounds := (juvenile as MeshInstance3D).get_aabb().size * juvenile.global_basis.get_scale()
		var shape := CylinderShape3D.new()
		shape.radius = Vector2(bounds.x, bounds.z).length() * 0.5
		shape.height = bounds.y
		shapes.append(shape)
	_shoal = Shoal.new()
	_shoal.recover_initial_spacing = true
	_shoal.bind(self, juveniles, shapes, offsets, _rng)
	if station == Station.SHALLOWS:
		_shoal.begin_exploring(_center, _radius, _settings.member_activity_seconds)
	var indices := PackedInt32Array(range(juveniles.size()))
	_clusters = [indices]
	if station == Station.REFUGE:
		# The reunion uses the companion and returned straggler as its care reference.
		_clusters = [PackedInt32Array([0, juveniles.size() - 1]), indices.slice(1, -1)]
	_cluster_centers.clear()
	for cluster in _clusters:
		var sum := Vector3.ZERO
		for index in cluster:
			sum += juveniles[index].global_position
		_cluster_centers.append(sum / cluster.size())


func _advance_centered(delta: float) -> void:
	var alerted: bool = _station != Station.SHALLOWS and _opening.downstream.guard.alarm.species != &""
	if _alarmed != alerted:
		_alarmed = alerted
		if alerted:
			_shoal.begin_alarm_gather(_center, _radius, _settings.alarm_wander_radius_m)
		else:
			_shoal.end_alarm_gather()
	var before := PackedVector3Array()
	var yaw := PackedFloat32Array()
	for member in _shoal.members:
		before.append(member.body.global_position)
		yaw.append(member.body.global_rotation.y)
	var turn := deg_to_rad(float(_settings.turn_speed_degrees_per_sec))
	var speed := _swim_speed()
	if _alarmed:
		_shoal.advance_alarm_gather(_center, _radius, speed, _settings.swim_accel_mps2, turn,
			_settings.member_activity_seconds, _settings.pause_seconds, delta)
	else:
		var initial_shoal: bool = _station == Station.SHALLOWS and _opening.flow.beat == Flow.Beat.STRAGGLER
		_shoal.advance(_center, _radius, speed, _settings.swim_accel_mps2, turn,
			_settings.member_activity_seconds, _settings.pause_seconds, delta, initial_shoal)
	var proposed := PackedVector3Array()
	for index in before.size():
		var body := _shoal.members[index].body
		proposed.append(body.global_position)
		body.global_position = before[index]
	var individual := proposed.duplicate()
	for cluster_index in _clusters.size():
		_balance_cluster(_clusters[cluster_index], _cluster_centers[cluster_index], before, proposed)
	var fraction := 1.0
	var has_balanced_motion := false
	for index in before.size():
		var stride := proposed[index].distance_to(before[index])
		has_balanced_motion = has_balanced_motion or not is_zero_approx(stride)
		if stride > speed * delta:
			fraction = minf(fraction, speed * delta / stride)
	if has_balanced_motion:
		for attempt: float in [fraction, fraction * 0.5]:
			if _clear_formation(before, proposed, attempt):
				_apply_centered(before, proposed, yaw, turn * delta, attempt)
				return
	# A single active swimmer loses its entire step on balancing. An opposing
	# pair also works when spreading the correction would clip a bank or a peer.
	for cluster in _clusters:
		for index in cluster:
			var move := individual[index] - before[index]
			if move.is_zero_approx():
				continue
			for peer in cluster:
				if peer == index:
					continue
				var paired := before.duplicate()
				paired[index] += move
				paired[peer] -= move
				if _clear_formation(before, paired, 1.0):
					_apply_centered(before, paired, yaw, turn * delta, 1.0)
					return


func _apply_centered(before: PackedVector3Array, proposed: PackedVector3Array,
		yaw: PackedFloat32Array, turn: float, fraction: float) -> void:
	for index in before.size():
		var body := _shoal.members[index].body
		var motion := (proposed[index] - before[index]) * fraction
		body.global_position = before[index] + motion
		if not motion.is_zero_approx():
			body.global_rotation.y = rotate_toward(yaw[index], atan2(-motion.x, -motion.z), turn)


func _balance_cluster(cluster: PackedInt32Array, center: Vector3,
		before: PackedVector3Array, proposed: PackedVector3Array) -> void:
	var sum := Vector3.ZERO
	var active := PackedInt32Array()
	for index in cluster:
		if not _alarmed and _shoal.members[index].state == Shoal.State.REST:
			proposed[index] = before[index]
		else:
			active.append(index)
		sum += proposed[index]
	if active.is_empty():
		return
	var correction := (sum - center * cluster.size()).slide(Vector3.UP) / active.size()
	for index in active:
		proposed[index] -= correction


func _clear_formation(before: PackedVector3Array, proposed: PackedVector3Array, fraction: float) -> bool:
	for index in before.size():
		var at := before[index]
		var move := (proposed[index] - at) * fraction
		var shape := _shoal.members[index].shape
		if not move.is_zero_approx() and (not can_swim_step(at, move, Basis.IDENTITY, shape)
				or (at + move - _center).slide(Vector3.UP).length() > _radius):
			return false
		for peer in range(index):
			var from_peer := (at - before[peer]).slide(Vector3.UP)
			var peer_move := (proposed[peer] - before[peer]) * fraction
			var gap := shape.radius + _shoal.members[peer].shape.radius
			if not _pair_path_clear(from_peer, move - peer_move, gap):
				return false
	return true


func _swim_speed() -> float:
	return clampf(_settings.swim_speed_mps, 0.0, Group.SWIM_SPEED_LIMIT_MPS)


func _clear_peers(index: int, at: Vector3, motion: Vector3) -> bool:
	var member := _shoal.members[index]
	for peer in _shoal.members:
		if peer == member:
			continue
		var gap := member.shape.radius + peer.shape.radius
		var offset := (at - peer.body.global_position).slide(Vector3.UP)
		if not _pair_path_clear(offset, motion.slide(Vector3.UP), gap):
			return false
	return true


func _pair_path_clear(offset: Vector3, motion: Vector3, gap: float) -> bool:
	var closest := Geometry3D.get_closest_point_to_segment(Vector3.ZERO, offset, offset + motion)
	var minimum := minf(gap * gap, offset.length_squared())
	var distance := closest.length_squared()
	return distance >= minimum or is_equal_approx(distance, minimum)


func can_swim_step(from: Vector3, motion: Vector3, facing: Basis, shape: Shape3D) -> bool:
	var target := from + motion
	if _station == Station.CHANNEL and _opening.downstream.beyond_opening(target):
		return _opening.downstream.guard.map.can_swim_step(from, motion, facing, shape)
	if not (_opening.escort._in_refuge(target) if _station == Station.REFUGE else _opening.escort.wet_at(target)):
		return false
	var space: PhysicsDirectSpaceState3D = _opening.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = _opening.mother.obstacle_mask
	query.transform = Transform3D(facing, from)
	query.motion = motion
	if space.cast_motion(query)[0] < 1.0:
		return false
	query.transform.origin = target
	query.motion = Vector3.ZERO
	return space.intersect_shape(query, 1).is_empty()
