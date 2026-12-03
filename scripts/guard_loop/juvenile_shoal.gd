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
	var alarm_home := Vector3.ZERO

var members: Array[Member] = []
var compact := false
var recover_initial_spacing := false
var _clearance := CylinderShape3D.new()
var _slots: PackedVector3Array
var _alarm_slots: PackedVector3Array
var _alarm_wander_radius := 0.0
var _mother_center := Vector3.ZERO
var _mother_body_radius := 0.0
var _respite_slots := PackedInt32Array()
var _respite_phase := 0.0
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
	_alarm_slots.resize(shapes.size())
	if shapes.size() > 1:
		var body_radius := 0.0
		for shape in shapes:
			body_radius = maxf(body_radius, shape.radius)
		var gap := 2.0 * body_radius + PEER_BUFFER_M
		var step := TAU / shapes.size()
		var ring_radius := gap / (2.0 * sin(step * 0.5))
		for index in _alarm_slots.size():
			_alarm_slots[index] = Vector3.FORWARD.rotated(Vector3.UP, step * index) * ring_radius


func freeze() -> void:
	for member in members:
		member.speed = 0.0
		member.passing_peer = 0


func begin_alarm_gather(center: Vector3, radius: float, wander_radius: float) -> void:
	compact = false
	_alarm_wander_radius = wander_radius
	var assignment := _match_slots(center, _alarm_slots, radius)
	for index in members.size():
		var member := members[index]
		var target := center + _alarm_slots[assignment[index]]
		member.alarm_home = target if _map.can_swim_step(target, Vector3.ZERO, Basis.IDENTITY, member.shape) \
			else member.body.global_position
		member.state = State.REGROUP
		member.remaining = 0.0


func end_alarm_gather() -> void:
	_alarm_wander_radius = 0.0
	freeze()
	for member in members:
		member.remaining = 0.0


func shift_alarm_center(motion: Vector3) -> void:
	for member in members:
		member.alarm_home += motion


func reset_respite_circle() -> void:
	_mother_body_radius = 0.0
	_respite_slots.clear()
	_respite_phase = 0.0
	compact = false
	freeze()
	for member in members:
		member.remaining = 0.0


func advance_respite_circle(pose: Transform3D, body_radius: float, lookahead: float, period: float, center: Vector3,
		radius: float, cap: float, acceleration: float, turn: float, delta: float) -> void:
	var around := pose.origin
	_mother_center = around
	_mother_body_radius = body_radius
	var sector := PI / members.size()
	if _respite_slots.is_empty():
		_assign_respite_slots(pose)
	if period > 0.0:
		_respite_phase = fposmod(_respite_phase + TAU * delta / period, TAU)
	for index in members.size():
		var member := members[index]
		var offset := _flat(member.body.global_position - around)
		var inner := body_radius + member.shape.radius
		var outer := inner + PEER_BUFFER_M
		var sweep := sin(_respite_phase) * minf(sector * 0.5, lookahead / outer)
		var target := pose.basis.z.rotated(Vector3.UP, _respite_slot_angle(_respite_slots[index], sector) + sweep)
		var heading := offset.normalized() if not offset.is_zero_approx() else target
		if offset.length() >= inner:
			var limit := minf(lookahead / outer, acos(inner / outer))
			var angle := heading.signed_angle_to(target, Vector3.UP)
			heading = heading.rotated(Vector3.UP, clampf(angle, -limit, limit))
		member.state = State.REGROUP
		_move(member, heading * outer - offset, center, radius, cap, acceleration, turn, delta)
		var inward := _flat(around - member.body.global_position)
		if not inward.is_zero_approx():
			var target_yaw := atan2(-inward.x, -inward.z)
			var yaw := rotate_toward(member.body.global_rotation.y, target_yaw, turn * delta)
			member.body.global_basis = Basis(Vector3.UP, yaw) * Basis.from_scale(member.body.global_basis.get_scale())


func _assign_respite_slots(pose: Transform3D) -> void:
	var order: Array[int] = []
	var bearings := PackedFloat32Array()
	for index in members.size():
		var offset := _flat(members[index].body.global_position - pose.origin)
		bearings.append(pose.basis.z.signed_angle_to(offset, Vector3.UP))
		order.append(index)
	# Keep the initial order around the mother so paths to the two sides do not cross.
	order.sort_custom(func(a: int, b: int) -> bool: return bearings[a] < bearings[b] if bearings[a] != bearings[b] else a < b)
	_respite_slots.resize(members.size())
	for slot in order.size():
		_respite_slots[order[slot]] = slot


func _respite_slot_angle(index: int, sector: float) -> float:
	return (index + 0.5) * sector - PI * 0.5


func advance_alarm_gather(center: Vector3, radius: float, cap: float, acceleration: float,
		turn: float, activity_seconds: Vector2, pause_seconds: Vector2, delta: float) -> void:
	for member in members:
		var at := member.body.global_position
		var target := member.alarm_home + member.offset if member.state == State.EXPLORE else member.alarm_home
		var offset := _flat(target - at)
		member.remaining -= delta
		match member.state:
			State.REGROUP:
				if offset.length() <= PASSAGE_READY_M:
					_rest_in_huddle(member, pause_seconds)
					continue
			State.REST:
				if member.remaining <= 0.0 and _alarm_wander_radius > PASSAGE_READY_M:
					_pick_huddle_step(member, at, center, radius, activity_seconds, pause_seconds)
				continue
			State.EXPLORE:
				if offset.length() <= _huddle_arrival_radius() or member.remaining <= 0.0:
					_rest_in_huddle(member, pause_seconds)
					continue
		_move(member, offset, center, radius, cap, acceleration, turn, delta)


func _pick_huddle_step(member: Member, at: Vector3, center: Vector3, radius: float,
		activity_seconds: Vector2, pause_seconds: Vector2) -> void:
	var heading := Vector3.FORWARD.rotated(Vector3.UP, _rng.randf_range(0.0, TAU))
	var headings: Array[Vector3] = [_flat(member.alarm_home - center).normalized()]
	for angle in AVOID_TURNS:
		headings.push_front(heading.rotated(Vector3.UP, angle))
	for direction in headings:
		var offset := direction * (_alarm_wander_radius * SOFT_LEASH_RATIO)
		var motion := _flat(member.alarm_home + offset - at)
		if motion.length() > _huddle_arrival_radius() and _safe_step(member, at, motion, center, radius):
			member.state = State.EXPLORE
			member.offset = offset
			member.remaining = _sample_seconds(activity_seconds)
			return
	_rest_in_huddle(member, pause_seconds)


func _rest_in_huddle(member: Member, pause_seconds: Vector2) -> void:
	member.state = State.REST
	member.speed = 0.0
	member.passing_peer = 0
	member.remaining = _sample_seconds(pause_seconds)


func _sample_seconds(bounds: Vector2) -> float:
	return maxf(0.0, _rng.randf_range(minf(bounds.x, bounds.y), maxf(bounds.x, bounds.y)))


func _huddle_arrival_radius() -> float:
	return minf(PASSAGE_READY_M, _alarm_wander_radius * (1.0 - SOFT_LEASH_RATIO))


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
		var assignment := _match_slots(center, _slots, radius + members[0].shape.radius)
		for index in members.size():
			members[index].passage_slot = assignment[index]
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
		activity_seconds: Vector2, pause_seconds: Vector2, delta: float, stationary_center := false) -> void:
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
			elif member.remaining <= 0.0 or (stationary_center and member.state == State.EXPLORE
					and relative.distance_to(member.offset) <= PASSAGE_READY_M):
				_choose_activity(member, center, relative, radius, activity_seconds, pause_seconds, stationary_center)
			if member.state != State.REST:
				target = center + member.offset
		_move(member, _flat(target - at), center, radius, cap, acceleration, turn, delta)


func _choose_activity(member: Member, center: Vector3, relative: Vector3, radius: float,
		activity_seconds: Vector2, pause_seconds: Vector2, stationary_center: bool) -> void:
	var soft_radius := radius * SOFT_LEASH_RATIO
	var first_state := State.EXPLORE if stationary_center else State.FOLLOW
	member.state = _rng.randi_range(first_state, State.REST)
	if stationary_center and member.state == State.REST and not _can_rest_around_center(member, center):
		member.state = State.EXPLORE
	var timing := pause_seconds if member.state == State.REST else activity_seconds
	member.remaining = _sample_seconds(timing)
	member.offset = relative.limit_length(soft_radius)
	if member.state == State.EXPLORE:
		_choose_exploration(member, center, soft_radius)


func _can_rest_around_center(member: Member, center: Vector3) -> bool:
	var exploring := 0
	for other in members:
		if other != member and other.state == State.EXPLORE and other.remaining > 0.0:
			var relative := _flat(other.body.global_position - center)
			if relative.distance_to(other.offset) > PASSAGE_READY_M:
				exploring += 1
	# Two available swimmers can balance their movement while the others rest.
	return exploring >= 2


func begin_exploring(center: Vector3, radius: float, activity_seconds: Vector2) -> void:
	var soft_radius := radius * SOFT_LEASH_RATIO
	for member in members:
		member.state = State.EXPLORE
		member.remaining = _sample_seconds(activity_seconds)
		member.offset = _flat(member.body.global_position - center).limit_length(soft_radius)
		_choose_exploration(member, center, soft_radius)


func _choose_exploration(member: Member, center: Vector3, soft_radius: float) -> void:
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
	var circling := _mother_body_radius > 0.0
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
	var direct := _alarm_wander_radius > 0.0 or circling
	var heading := direction if direct and _safe_step(member, at, direction * stride, center, radius) \
		else _choose_heading(member, at, direction, offset.length(), stride, center, radius, stopping)
	if heading.is_zero_approx():
		member.speed = 0.0
		return
	var motion := heading * stride
	if not circling:
		var target_yaw := atan2(-heading.x, -heading.z)
		var next_yaw := rotate_toward(yaw, target_yaw, turn * delta)
		if not compact:
			motion *= maxf(0.0, cos(angle_difference(next_yaw, target_yaw)))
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
	if _mother_body_radius > 0.0 and not motion.is_zero_approx():
		var from_mother := _flat(at - _mother_center)
		var closest := Geometry3D.get_closest_point_to_segment(Vector3.ZERO, from_mother, from_mother + motion)
		var minimum := minf(from_mother.length_squared(), (_mother_body_radius + member.shape.radius) ** 2)
		var gap := closest.length_squared()
		if gap < minimum and not is_equal_approx(gap, minimum):
			return false
	if _alarm_wander_radius > 0.0 and member.state != State.REGROUP \
			and _flat(target - member.alarm_home).length_squared() > _alarm_wander_radius ** 2:
		return false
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
		if other != member:
			var minimum := member.shape.radius + other.shape.radius
			if recover_initial_spacing:
				minimum = minf(minimum, _flat(point - at).length())
			var spacing := _flat(point - target).length()
			if spacing < minimum and (not recover_initial_spacing or not is_equal_approx(spacing, minimum)):
				return false
	return _map.can_swim_step(at, motion, Basis.IDENTITY, member.shape)


func _match_slots(center: Vector3, slots: PackedVector3Array, penalty_radius: float) -> PackedInt32Array:
	var count := members.size()
	var costs: Array[PackedFloat32Array] = []
	for member in members:
		var at := member.body.global_position
		var distances := PackedFloat32Array()
		for offset in slots:
			var motion := center + offset - at
			var cost := motion.length_squared()
			if not _map.can_swim_step(at, motion, Basis.IDENTITY, member.shape):
				cost += count * penalty_radius * penalty_radius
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
	var assignment := PackedInt32Array()
	for index in count:
		var slot := choice[selected]
		assignment.append(slot)
		selected |= 1 << slot
	return assignment


func _flat(offset: Vector3) -> Vector3:
	return offset.slide(Vector3.UP)
