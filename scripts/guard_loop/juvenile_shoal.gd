extends RefCounted
## Individual decisions and safe movement around the travelling center.

enum State { FOLLOW, EXPLORE, REST, REGROUP }

const SOFT_LEASH_RATIO := 0.80
const PASSAGE_READY_M := 0.08
const AVOID_TURNS := [0.0, PI / 4.0, -PI / 4.0, PI / 2.0, -PI / 2.0]
const PEER_BUFFER_M := 0.045
const PEER_LOOKAHEAD_DIAMETERS := 2.0

class Member extends RefCounted:
	var body: Node3D
	var shape: CylinderShape3D
	var state := State.FOLLOW
	var remaining := 0.0
	var offset := Vector3.ZERO
	var speed := 0.0
	var passage_slot := -1
	var passing_peer := 0
	var passing_side := 1.0

var members: Array[Member] = []
var compact := false
var _clearance := CylinderShape3D.new()
var _slots: PackedVector3Array
var _map
var _rng: RandomNumberGenerator


func bind(map, juveniles: Array[Node3D], shapes: Array[CylinderShape3D],
		slots: PackedVector3Array, rng: RandomNumberGenerator) -> void:
	_map = map
	_rng = rng
	_slots = slots
	if not shapes.is_empty():
		_clearance.radius = 0.0
		_clearance.height = shapes[0].height
	for index in juveniles.size():
		var member := Member.new()
		member.body = juveniles[index]
		member.shape = shapes[index]
		members.append(member)
		_clearance.radius = maxf(_clearance.radius, _flat(slots[index]).length() + member.shape.radius)
		_clearance.height = maxf(_clearance.height, member.shape.height)


func freeze() -> void:
	for member in members:
		member.speed = 0.0
		member.passing_peer = 0


func prepare_passage(center: Vector3, lookahead: Vector3, radius: float, force_compact: bool) -> void:
	if members.is_empty():
		return
	# A shore can clip the roaming area while leaving enough room to swim independently.
	var required: bool = (
		force_compact
		or not _map.can_swim_step(center, Vector3.ZERO, Basis.IDENTITY, _clearance)
		or not _map.can_swim_step(center, lookahead, Basis.IDENTITY, _clearance))
	if required == compact:
		return
	compact = required
	if compact:
		_assign_passage_slots(center, radius + members[0].shape.radius)
	for member in members:
		member.remaining = 0.0
		member.passing_peer = 0


func allows_travel(center: Vector3, next: Vector3, radius: float) -> bool:
	for member in members:
		if _flat(member.body.global_position - next).length() > radius:
			return false
		if compact and member.body.global_position.distance_to(center + _slots[member.passage_slot]) > PASSAGE_READY_M:
			return false
	return true


func advance(center: Vector3, radius: float, cap: float, acceleration: float, turn: float,
		activity_seconds: Vector2, pause_seconds: Vector2, delta: float) -> void:
	for member in members:
		var at := member.body.global_position
		var relative := _flat(at - center)
		var target := center + relative
		if compact:
			target = center + _slots[member.passage_slot]
			member.state = State.REGROUP if target.distance_to(at) > PASSAGE_READY_M else State.FOLLOW
		else:
			member.remaining -= delta
			if relative.length() > radius * SOFT_LEASH_RATIO:
				member.state = State.REGROUP
				member.offset = relative.limit_length(radius * SOFT_LEASH_RATIO * 0.5)
				member.remaining = 0.0
			elif member.remaining <= 0.0:
				_choose_activity(member, center, relative, radius, activity_seconds, pause_seconds)
			if member.state != State.REST:
				target = center + member.offset
		_move(member, _flat(target - at), center, radius, cap, acceleration, turn, delta)


func _choose_activity(member: Member, center: Vector3, relative: Vector3, radius: float,
		activity_seconds: Vector2, pause_seconds: Vector2) -> void:
	var soft_radius := radius * SOFT_LEASH_RATIO
	member.state = _rng.randi_range(State.FOLLOW, State.REST)
	var timing := pause_seconds if member.state == State.REST else activity_seconds
	member.remaining = maxf(0.0, _rng.randf_range(minf(timing.x, timing.y), maxf(timing.x, timing.y)))
	member.offset = relative.limit_length(soft_radius)
	if member.state == State.EXPLORE:
		var heading := Vector3.FORWARD.rotated(Vector3.UP, _rng.randf_range(0.0, TAU))
		var excursion := heading * sqrt(_rng.randf()) * soft_radius
		var at := member.body.global_position
		for angle in AVOID_TURNS:
			var offset := excursion.rotated(Vector3.UP, angle)
			if _map.can_swim_step(at, center + offset - at, Basis.IDENTITY, member.shape):
				member.offset = offset
				return
		member.state = State.FOLLOW


func _move(member: Member, offset: Vector3, center: Vector3, radius: float, cap: float,
		acceleration: float, turn: float, delta: float) -> void:
	var at := member.body.global_position
	var yaw := member.body.global_rotation.y
	var stopping := member.state == State.REST
	var direction := -Basis(Vector3.UP, yaw).z if stopping else offset.normalized()
	var desired := 0.0 if stopping else minf(cap, sqrt(2.0 * acceleration * offset.length()))
	# Allow a member to match a short moving reference step in a narrow channel.
	if compact and not offset.is_zero_approx():
		desired = cap
	member.speed = move_toward(member.speed, desired, acceleration * delta)
	if direction.is_zero_approx() or is_zero_approx(member.speed):
		return
	var stride := member.speed * delta
	if not stopping:
		stride = minf(stride, offset.length())
	var heading := _choose_heading(member, at, direction, offset.length(), stride, center, radius, stopping)
	if heading.is_zero_approx():
		member.speed = 0.0
		return
	var target_yaw := atan2(-heading.x, -heading.z)
	var next_yaw := rotate_toward(yaw, target_yaw, turn * delta)
	var alignment := maxf(0.0, cos(angle_difference(next_yaw, target_yaw)))
	var motion := heading * stride * (1.0 if compact else alignment)
	member.body.global_basis = Basis(Vector3.UP, next_yaw) * Basis.from_scale(member.body.global_basis.get_scale())
	if _safe_step(member, at, motion, center, radius):
		member.body.global_position = at + motion


func _choose_heading(member: Member, at: Vector3, direction: Vector3, distance: float,
		stride: float, center: Vector3, radius: float, stopping: bool) -> Vector3:
	# Find a physically clear heading before applying turn alignment, which can be zero.
	var blocker := _blocking_peer(member, at, direction, distance) if not stopping else null
	if blocker == null:
		member.passing_peer = 0
	else:
		var gap := member.shape.radius + blocker.shape.radius + PEER_BUFFER_M
		var peer_at := blocker.body.global_position
		var peer_id := blocker.body.get_instance_id()
		var occupied_goal := _flat(at + direction * distance - peer_at).length() < gap
		if not compact and member.state != State.REGROUP and blocker.state == State.REST and occupied_goal:
			member.remaining = 0.0
		var side := member.passing_side
		if member.passing_peer != peer_id:
			side = 1.0
			if blocker.passing_peer == member.body.get_instance_id():
				side = blocker.passing_side
			else:
				var shoulder := direction.rotated(Vector3.UP, PI * 0.5) * gap
				if not _safe_step(member, at, peer_at + shoulder - at, center, radius):
					side = -1.0
		var away := _flat(at - peer_at)
		var spacing := away.length()
		var turn := asin(clampf(gap / maxf(spacing, gap), 0.0, 1.0))
		for choice in [side, -side]:
			var tangent := (-away.normalized()).rotated(Vector3.UP, turn * float(choice))
			var avoid := (tangent + away.normalized() * maxf(0.0, (gap - spacing) / gap)).normalized()
			if _safe_step(member, at, avoid * stride, center, radius):
				member.passing_peer = peer_id
				member.passing_side = choice
				return avoid
	for angle in AVOID_TURNS:
		var heading := direction.rotated(Vector3.UP, angle)
		if _safe_step(member, at, heading * stride, center, radius):
			return heading
	return Vector3.ZERO


func _blocking_peer(member: Member, at: Vector3, course: Vector3, distance: float) -> Member:
	var nearest: Member
	var closest := INF
	for other in members:
		if other == member:
			continue
		var offset := _flat(other.body.global_position - at)
		var along := offset.dot(course)
		if along <= 0.0 or along >= closest:
			continue
		var gap := member.shape.radius + other.shape.radius + PEER_BUFFER_M
		var ahead := minf(distance, gap * PEER_LOOKAHEAD_DIAMETERS)
		if (offset - course * minf(along, ahead)).length_squared() < gap * gap:
			nearest = other
			closest = along
	return nearest


func _safe_step(member: Member, at: Vector3, motion: Vector3, center: Vector3, radius: float) -> bool:
	var target := at + motion
	if _flat(target - center).length() > radius:
		return false
	var next_average := motion
	for other in members:
		next_average += other.body.global_position
	next_average /= members.size()
	for other in members:
		var point := target if other == member else other.body.global_position
		if _flat(point - next_average).length() > radius:
			return false
		if other != member and _flat(point - target).length() < member.shape.radius + other.shape.radius:
			return false
	return _map.can_swim_step(at, motion, Basis.IDENTITY, member.shape)


func _assign_passage_slots(center: Vector3, penalty_radius: float) -> void:
	var count := members.size()
	var costs: Array[PackedFloat32Array] = []
	for member in members:
		var at := member.body.global_position
		var distances := PackedFloat32Array()
		for offset in _slots:
			var motion := center + offset - at
			var cost := motion.length_squared()
			if not _map.can_swim_step(at, motion, Basis.IDENTITY, member.shape):
				cost += _slots.size() * penalty_radius * penalty_radius
			distances.append(cost)
		costs.append(distances)
	# One member per slot. Minimize total approach cost so early assignments
	# cannot leave the last member with a path across the rest of the shoal.
	var all_slots := (1 << count) - 1
	var remaining_cost := PackedFloat32Array()
	var choice := PackedInt32Array()
	remaining_cost.resize(all_slots + 1)
	choice.resize(all_slots + 1)
	for mask in range(all_slots - 1, -1, -1):
		var index := 0
		for slot in count:
			if mask & (1 << slot):
				index += 1
		var best := INF
		for slot in count:
			var bit := 1 << slot
			if mask & bit:
				continue
			var score := costs[index][slot] + remaining_cost[mask | bit]
			if score < best:
				best = score
				choice[mask] = slot
		remaining_cost[mask] = best
	var selected := 0
	for member in members:
		member.passage_slot = choice[selected]
		selected |= 1 << member.passage_slot


func _flat(offset: Vector3) -> Vector3:
	return offset.slide(Vector3.UP)
