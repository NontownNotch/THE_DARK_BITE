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

func advance(actor: CharacterBody3D, intent: AnimalIntent, p: AnimalProfile, tick: int, dt: float) -> void:
	assert(tick > _last_tick, "Actor advanced twice in one physical tick")
	_last_tick = tick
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
	desired_velocity_mps = proposed / dt
	# Corner release may only make a yaw legal AFTER its swept shift.
	# Never install that yaw at the old position and rely on penetration recovery.
	avoidance.sync_pose()
	var turn_first: bool = avoidance._is_clear_from(proposed_yaw, Vector3.ZERO, Vector3.ZERO)
	if turn_first:
		actor.global_basis = proposed_basis
	actor.velocity.x = desired_velocity_mps.x
	actor.velocity.z = desired_velocity_mps.z
	actor.velocity.y = minf(actor.velocity.y, 0) if actor.is_on_floor() else actor.velocity.y - p.gravity_mps2 * dt
	var ray := PhysicsRayQueryParameters3D.create(before + proposed, before + proposed - Vector3.UP * (p.body_size_m.y / 2 + p.floor_snap_m), actor.collision_mask, [actor.get_rid()])
	actor.floor_snap_length = p.floor_snap_m if not actor.get_world_3d().direct_space_state.intersect_ray(ray).is_empty() else 0.0
	actor.move_and_slide()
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

func set_branch_context(confirmed: bool, left_yaw: float = 0, right_yaw: float = 0) -> void:
	avoidance.set_branch_context(confirmed, left_yaw, right_yaw)

func stop(actor: CharacterBody3D) -> void:
	actor.velocity = Vector3.ZERO
	desired_velocity_mps = Vector3.ZERO
	actual_velocity_mps = Vector3.ZERO
	angular_velocity_radps = 0.0
	distance_m = 0.0
	burst_remaining_s = 0.0
	_dash_held = false
	if avoidance.is_inside_tree():
		avoidance.clear()

func reset_pose(actor: CharacterBody3D, spawn_pose: Transform3D) -> void:
	actor.transform = spawn_pose
	stop(actor)
	if avoidance.is_inside_tree():
		avoidance.reset_actor()
	last_rejection = &""
