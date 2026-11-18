extends RefCounted
## Same logical shapes and World mask as Motor; no target snapping or damage.
var reason: StringName = &""

func check_space(actor: AnimalActor, profile: AnimalAttackProfile) -> bool:
	reason = &""
	if actor.state.life != &"Alive" or actor.motor.action_airborne or actor.state.locomotion != &"Ground":
		reason = &"pounce_requires_ground"
		return false
	var pose := actor.global_transform
	var origin := pose.origin
	# Eligible victims can stop the live Motor. The hypothetical path still
	# checks terrain, other bodies and ground support with their RIDs excluded.
	var candidates := actor.motor.get_attack_contact_bodies()
	var query := PhysicsTestMotionParameters3D.new()
	query.margin = actor.safe_margin
	query.max_collisions = actor.max_slides
	query.recovery_as_collision = true
	query.exclude_bodies = candidates
	var contact := PhysicsTestMotionResult3D.new()
	for i in range(profile.trajectory_meters.size() - 1):
		pose.origin = origin + pose.basis * profile.trajectory_meters[i]
		var motion := pose.basis * (profile.trajectory_meters[i + 1] - profile.trajectory_meters[i])
		var next := pose
		next.origin += motion
		if actor.motor.motion_constraint.is_valid() and not actor.motor.motion_constraint.call(pose, next):
			reason = &"pounce_route_not_permitted"
			return false
		query.from = pose
		query.motion = motion
		if PhysicsServer3D.body_test_motion(actor.get_rid(), query, contact):
			for n in contact.get_collision_count():
				if contact.get_collision_normal(n).dot(Vector3.UP) < cos(actor.profile.max_slope_rad):
					reason = &"pounce_trajectory_blocked"
					return false
	pose.origin = origin + pose.basis * profile.trajectory_meters[-1]
	var space := actor.get_world_3d().direct_space_state
	candidates.append(actor.get_rid())
	for node in actor.get_children():
		if not node is CollisionShape3D or not node.shape is BoxShape3D or node.disabled:
			continue
		var half: Vector3 = node.shape.size / 2
		for point in [Vector3.ZERO, Vector3(-half.x, 0, -half.z), Vector3(half.x, 0, -half.z), Vector3(-half.x, 0, half.z), Vector3(half.x, 0, half.z)]:
			var center: Vector3 = pose * (node.position + point)
			var reach := actor.profile.body_size_m.y + actor.profile.floor_snap_m
			var ray := PhysicsRayQueryParameters3D.create(center + Vector3.UP * actor.profile.floor_snap_m, center - Vector3.UP * reach, actor.collision_mask, candidates)
			var result := space.intersect_ray(ray)
			if result.is_empty() or result.normal.dot(Vector3.UP) < cos(actor.profile.max_slope_rad):
				reason = &"pounce_no_landing_support"
				return false
	return true
