class_name AnimalMotor
extends Node
## Sole real actor root writer. Production strategy operates on a virtual pose.
var desired_velocity_mps := Vector3.ZERO
var actual_velocity_mps := Vector3.ZERO
var angular_velocity_radps: float = 0.0
var last_rejection: StringName = &""
var distance_m: float = 0.0
var burst_remaining_s: float = 0.0
var _last_tick: int = -1
var _dash_held := false
var action_airborne := false
var _action_driven := false
var _action_vertical_speed: float = 0.0
## Read-only executed path for same-tick combat sweeps, including water arc knots.
var action_path: Array[Transform3D] = []
var action_path_tick := -1
var action_peer_contact: Dictionary = {}
## Optional local AI permission policy; no target/perception information.
var motion_constraint: Callable
## Opt-in experimental policy. Eligible bodies can stop travel without cancelling the attack clock.
var attack_contact_bodies: Callable
var avoidance = preload("res://scripts/animal/local_avoidance.gd").new()

func configure(actor: CharacterBody3D, p: AnimalProfile) -> void:
	actor.safe_margin = p.collision_margin_m
	actor.floor_max_angle = p.max_slope_rad
	actor.floor_stop_on_slope = true
	var torso: CollisionShape3D = actor.get_node("BodyCollision")
	torso.shape = BoxShape3D.new()
	torso.shape.size = p.body_size_m
	for part in ["Head", "Tail"]:
		var shape := CollisionShape3D.new()
		shape.name = part + "Collision"
		shape.shape = BoxShape3D.new()
		shape.shape.size = p.head_extent_m if part == "Head" else Vector3(p.body_size_m.x / 3, p.body_size_m.y / 2, p.tail_length_m)
		shape.position.z = -(p.body_size_m.z + p.head_extent_m.z) / 2 if part == "Head" else (p.body_size_m.z + p.tail_length_m) / 2
		actor.add_child(shape)
	add_child(avoidance)
	avoidance.bind(actor, p)

func world_mask(actor: CharacterBody3D) -> int:
	return actor.collision_mask & ~avoidance.peer_layer

func advance(actor: CharacterBody3D, intent: AnimalIntent, p: AnimalProfile, tick: int, dt: float) -> void:
	assert(tick > _last_tick, "Actor advanced twice in one physical tick")
	_last_tick = tick
	_action_driven = false
	last_rejection = &""
	if intent.motion_paused or actor.state.life != &"Alive":
		actor.release_control()
		return
	avoidance.sync_pose()
	var turn := intent.turn
	var forward := intent.forward
	if not intent.legacy:
		var wish := intent.move_world
		if wish.is_zero_approx():
			wish = Vector3(intent.movement.x, 0, intent.movement.y)
		var heading := -actor.global_basis.z
		turn = -clampf(heading.signed_angle_to(wish.normalized(), Vector3.UP), -1, 1) if not wish.is_zero_approx() else 0.0
		forward = minf(wish.length(), 1) * maxf(0, heading.dot(wish.normalized()))
	var sample := {"side": intent.side if intent.legacy else signf(turn), "turn": turn, "forward": forward,
		"dash_pressed": intent.sprint and not _dash_held,
		"quick_turn_pressed": intent.quick_turn_pressed, "attack_pressed": intent.attack_pressed}
	_dash_held = intent.sprint
	var before := actor.global_position
	var previous_yaw := actor.rotation.y
	# Exact production methods: _steer, _navigate, _find_bypass,
	# _release_corner, _safe_fraction and MotherBurst are NOT duplicated here.
	avoidance.advance(sample, dt)
	var proposed: Vector3 = avoidance.global_position - before
	var proposed_basis: Basis = avoidance.global_basis
	var proposed_yaw: float = avoidance.rotation.y
	if motion_constraint.is_valid() and not motion_constraint.call(actor.global_transform, Transform3D(proposed_basis, before + proposed)):
		stop(actor)
		last_rejection = &"route_not_permitted"
		return
	desired_velocity_mps = proposed / dt
	# Corner release may only make a yaw legal AFTER its swept shift.
	# Never install that yaw at the old position and rely on penetration recovery.
	avoidance.sync_pose()
	var turn_first: bool = avoidance._is_clear_from(proposed_yaw, Vector3.ZERO, Vector3.ZERO)
	if turn_first:
		actor.global_basis = proposed_basis
	actor.velocity.x = desired_velocity_mps.x
	actor.velocity.z = desired_velocity_mps.z
	actor.velocity.y = minf(actor.velocity.y, 0) if actor.is_on_floor() and not action_airborne else actor.velocity.y - p.gravity_mps2 * dt
	var torso: CollisionShape3D = actor.get_node("BodyCollision")
	var torso_center := before + proposed + actor.global_basis * torso.position
	var torso_half_height := (torso.shape as BoxShape3D).size.y / 2.0
	var ray := PhysicsRayQueryParameters3D.create(torso_center,
		torso_center - Vector3.UP * (torso_half_height + p.floor_snap_m), world_mask(actor), [actor.get_rid()])
	actor.floor_snap_length = p.floor_snap_m if not actor.get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else 0.0
	actor.move_and_slide()
	action_airborne = action_airborne and not actor.is_on_floor()
	if not turn_first:
		avoidance.sync_pose()
		if avoidance._is_clear_from(proposed_yaw, Vector3.ZERO, Vector3.ZERO):
			actor.global_basis = proposed_basis
		else:
			avoidance._yaw_rate = 0.0
	actual_velocity_mps = (actor.global_position - before) / dt
	distance_m = Vector2(actual_velocity_mps.x, actual_velocity_mps.z).length() * dt
	angular_velocity_radps = angle_difference(previous_yaw, actor.rotation.y) / dt
	actor.state.locomotion = &"Ground" if actor.is_on_floor() else &"Airborne"
	last_rejection = &"main_blocked" if avoidance.motion_state == avoidance.Motion.BLOCKED else &""
	burst_remaining_s = avoidance._burst._remaining / (avoidance.dash_distance / avoidance.dash_seconds) if avoidance.is_dashing() else 0.0

func advance_action(actor: CharacterBody3D, motion, p: AnimalProfile, tick: int, dt: float) -> bool:
	assert(tick > _last_tick, "Duplicate Motor action tick")
	_last_tick = tick
	action_path = [actor.global_transform]
	action_path_tick = tick
	action_peer_contact.clear()
	if not actor.accepts_identity(motion.identity) or motion.identity.attack_id != actor.state.attack_id:
		stop(actor)
		last_rejection = &"stale_action"
		return true
	if not _action_driven:
		avoidance.clear()
		_action_vertical_speed = 0.0
		_dash_held = false
	_action_driven = true
	burst_remaining_s = 0.0
	var before := actor.global_position
	var blocked := false
	var floor_hit := false
	var prescribed_height: bool = motion.profile.hit_rules.get("trajectory_owns_height", false)
	for index in range(motion.segments.size()):
		var segment: Vector3 = motion.segments[index]
		var peer_fraction := 1.0
		if motion.contact_stopped:
			segment = Vector3.UP * (segment.y if motion.water else 0.0)
		elif prescribed_height and attack_contact_bodies.is_valid():
			# Curved lunges may clear a short target before coming down on top
			# of it. Stop across the takeoff plane and let gravity finish the arc.
			var horizontal := segment.slide(Vector3.UP)
			peer_fraction = _attack_peer_fraction(actor, float(motion.origin_y), horizontal)
			segment -= horizontal * (1.0 - peer_fraction)
		var segment_start := actor.global_transform
		var next_pose := segment_start
		next_pose.origin += segment
		if motion_constraint.is_valid() and not motion_constraint.call(segment_start, next_pose):
			blocked = true
			break
		if not motion.water and (not prescribed_height or motion.contact_stopped) and index == motion.segments.size() - 1:
			_action_vertical_speed -= p.gravity_mps2 * dt
			segment.y += _action_vertical_speed * dt
		var collision := actor.move_and_collide(segment)
		if not _keep_executed_pose(actor, segment_start):
			blocked = true
			break
		if collision:
			floor_hit = collision.get_normal().dot(Vector3.UP) >= cos(p.max_slope_rad)
			if not floor_hit:
				blocked = _blocks_attack(actor, motion, collision)
				action_path.append(actor.global_transform)
				break
			_action_vertical_speed = 0.0
			var remainder := collision.get_remainder().slide(collision.get_normal())
			if not remainder.is_zero_approx():
				var slide_start := actor.global_transform
				var second := actor.move_and_collide(remainder)
				if not _keep_executed_pose(actor, slide_start):
					blocked = true
					action_path.append(actor.global_transform)
					break
				if second and second.get_normal().dot(Vector3.UP) < cos(p.max_slope_rad):
					blocked = _blocks_attack(actor, motion, second)
					action_path.append(actor.global_transform)
					break
		action_path.append(actor.global_transform)
		if peer_fraction < 1.0:
			motion.contact_stopped = true
			break
	action_airborne = actor.global_position.y > motion.origin_y + p.collision_margin_m * 2 if motion.water else not floor_hit
	if prescribed_height and not motion.water:
		action_airborne = not floor_hit and actor.global_position.y > motion.origin_y + p.collision_margin_m * 2
	actual_velocity_mps = (actor.global_position - before) / dt
	desired_velocity_mps = actual_velocity_mps
	actor.velocity = actual_velocity_mps
	distance_m = Vector2(actual_velocity_mps.x, actual_velocity_mps.z).length() * dt
	angular_velocity_radps = 0.0
	actor.state.locomotion = &"Airborne" if action_airborne else &"Ground"
	last_rejection = &"action_blocked" if blocked else &""
	return blocked

func _keep_executed_pose(_actor: CharacterBody3D, _previous: Transform3D) -> bool:
	return true

func get_attack_contact_bodies() -> Array[RID]:
	if attack_contact_bodies.is_valid():
		return attack_contact_bodies.call()
	var bodies: Array[RID] = []
	return bodies

func _attack_peer_fraction(actor: CharacterBody3D, height: float, horizontal: Vector3) -> float:
	if horizontal.is_zero_approx():
		return 1.0
	var candidates := get_attack_contact_bodies()
	if candidates.is_empty():
		return 1.0
	var query := PhysicsTestMotionParameters3D.new()
	var pose := actor.global_transform
	pose.origin.y = height
	query.from = pose
	query.motion = horizontal
	query.margin = actor.safe_margin
	var result := PhysicsTestMotionResult3D.new()
	if PhysicsServer3D.body_test_motion(actor.get_rid(), query, result) and candidates.has(result.get_collider_rid()):
		return result.get_collision_safe_fraction()
	return 1.0

func _blocks_attack(actor: CharacterBody3D, motion, collision: KinematicCollision3D) -> bool:
	var candidates := get_attack_contact_bodies()
	var contact := {}
	for index in collision.get_collision_count():
		if collision.get_normal(index).dot(Vector3.UP) >= cos(actor.floor_max_angle):
			continue
		if not candidates.has(collision.get_collider_rid(index)):
			return true
		if contact.is_empty():
			contact = {"rid": collision.get_collider_rid(index), "point": collision.get_position(index)}
	action_peer_contact = contact
	motion.contact_stopped = true
	return false

func advance_fall(actor: CharacterBody3D, p: AnimalProfile, tick: int, dt: float) -> void:
	assert(tick > _last_tick, "Duplicate Motor fall tick")
	_last_tick = tick
	_action_driven = true
	var before := actor.global_position
	_action_vertical_speed = minf(_action_vertical_speed, 0.0) - p.gravity_mps2 * dt
	var collision := actor.move_and_collide(Vector3.UP * _action_vertical_speed * dt)
	if collision and collision.get_normal().dot(Vector3.UP) >= cos(p.max_slope_rad):
		action_airborne = false
		_action_vertical_speed = 0.0
	actual_velocity_mps = (actor.global_position - before) / dt
	actor.velocity = actual_velocity_mps
	desired_velocity_mps = Vector3.ZERO
	distance_m = 0.0
	actor.state.locomotion = &"Airborne" if action_airborne else &"Ground"

func grounded(actor: CharacterBody3D) -> bool:
	return not action_airborne if _action_driven else actor.is_on_floor()

## Preview-only clearance check for P11. Neither body changes pose or mask.
func bite_offset_is_clear(actor: CharacterBody3D, attacker: CharacterBody3D, offset: Vector3) -> bool:
	var query := PhysicsTestMotionParameters3D.new()
	query.from = actor.global_transform
	query.motion = offset
	query.margin = actor.safe_margin
	query.exclude_bodies = [attacker.get_rid()]
	var peer := attacker.get_node_or_null("PeerCore") as StaticBody3D
	if peer != null:
		query.exclude_bodies = [attacker.get_rid(), peer.get_rid()]
	return not PhysicsServer3D.body_test_motion(actor.get_rid(), query)

func set_branch_context(confirmed: bool, left_yaw: float = 0, right_yaw: float = 0) -> void:
	avoidance.set_branch_context(confirmed, left_yaw, right_yaw)

func stop(actor: CharacterBody3D) -> void:
	var fall_speed := minf(actor.velocity.y, 0.0) if action_airborne else 0.0
	actor.velocity = Vector3.ZERO
	actor.velocity.y = fall_speed
	desired_velocity_mps = Vector3.ZERO
	actual_velocity_mps = Vector3.ZERO
	angular_velocity_radps = 0.0
	distance_m = 0.0
	burst_remaining_s = 0.0
	_dash_held = false
	if avoidance.is_inside_tree():
		avoidance.clear()

func reset_pose(actor: CharacterBody3D, spawn_pose: Transform3D) -> void:
	action_path.clear()
	action_path_tick = -1
	action_peer_contact.clear()
	action_airborne = false
	_action_driven = false
	_action_vertical_speed = 0.0
	actor.transform = spawn_pose
	stop(actor)
	if avoidance.is_inside_tree():
		avoidance.reset_actor()
	last_rejection = &""
