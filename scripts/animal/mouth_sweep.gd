extends RefCounted
## Logic trajectory, never previous-render-frame bones. All targets queried before commit.
var settings: Resource
var bindings: Array[Dictionary] = []
var last_rejection := ""

func collect(actor: Node3D, previous: Transform3D, current: Transform3D) -> Array:
	var contacts: Array = []
	last_rejection = ""
	if settings.mouth_radius_m <= 0 or settings.rotation_step_rad <= 0:
		last_rejection = "invalid_sweep_settings"
		return contacts
	var angle := previous.basis.get_rotation_quaternion().angle_to(current.basis.get_rotation_quaternion())
	var steps := maxi(1, maxi(ceili(angle / settings.rotation_step_rad), ceili(previous.origin.distance_to(current.origin) / settings.mouth_radius_m)))
	if steps > settings.max_rotation_steps:
		last_rejection = "rotation_budget_exceeded"
		return contacts # Reject rather than silently skip untested rotation.
	var shape := _mouth_shape()
	var volume_shift := Vector3.ZERO
	if shape is BoxShape3D:
		volume_shift.z = (settings.mouth_rear_tolerance_m - settings.mouth_radius_m) * 0.5
	var own: Array[RID] = []
	_exclude_tree(actor, own)
	for binding in bindings:
		var target = binding.target.get_ref()
		if not is_instance_valid(target) or target.is_queued_for_deletion() or not binding.valid.call():
			continue
		# Query each mapped Area explicitly; other targets cannot hide a nearer candidate.
		for weak_area in binding.areas:
			var area = weak_area.get_ref()
			if not is_instance_valid(area) or area.is_queued_for_deletion() or own.has(area.get_rid()) or not _area_enabled(area):
				continue
			var collider := area.get_child(0) as CollisionShape3D if area.get_child_count() > 0 else null
			var box := collider.shape as BoxShape3D if collider != null else null
			for index in range(steps + 1):
				if box != null:
					break # A solid torso must overlap the swept mouth.
				var fraction := float(index) / steps
				var pose := previous.interpolate_with(current, fraction)
				var mouth: Vector3 = pose * settings.mouth_offset_m
				if not _within_rear_limit(area.global_position, pose):
					continue
				var offset: Vector3 = area.global_position - pose.origin
				var flat := Vector3(offset.x, 0, offset.z)
				var forward := -pose.basis.z
				forward.y = 0
				if absf(area.global_position.y - mouth.y) > settings.mouth_radius_m or flat.length() > settings.assist_range_m:
					continue
				if not flat.is_zero_approx() and forward.normalized().dot(flat.normalized()) < cos(deg_to_rad(settings.assist_arc_degrees / 2)):
					continue
				var contact := binding.duplicate()
				contact.merge({"path_fraction": fraction, "root_pose": pose,
					"hit_position": area.global_position, "mouth_position": mouth,
					"previous_position": previous * settings.mouth_offset_m})
				contacts.append(contact)
				break
			var excluded: Array[RID] = own.duplicate()
			for other in bindings:
				for other_ref in other.areas:
					var other_area = other_ref.get_ref()
					if is_instance_valid(other_area) and other_area != area:
						excluded.append(other_area.get_rid())
			for index in range(steps):
				var a := previous.interpolate_with(current, float(index) / steps)
				var b := previous.interpolate_with(current, float(index + 1) / steps)
				var start: Vector3 = a * settings.mouth_offset_m
				var end: Vector3 = b * settings.mouth_offset_m
				var query := PhysicsShapeQueryParameters3D.new()
				query.shape = shape
				var volume_start := start + a.basis * volume_shift
				var volume_end := end + b.basis * volume_shift
				query.transform = Transform3D(a.basis.orthonormalized(), volume_start)
				query.collision_mask = settings.hurtbox_mask
				query.collide_with_areas = true
				query.collide_with_bodies = false
				query.exclude = excluded
				var space := actor.get_world_3d().direct_space_state
				var overlapping := false
				for hit in space.intersect_shape(query):
					if hit.collider == area:
						overlapping = true
				query.motion = volume_end - volume_start
				var fraction := 0.0 if overlapping else _cast_target(space, query, area)
				if fraction < 1.0:
					var pose := a.interpolate_with(b, fraction)
					var point := start.lerp(end, fraction)
					var hit_point: Vector3 = area.global_position
					if box != null:
						var half_size: Vector3 = box.size * 0.5
						hit_point = collider.to_global(collider.to_local(point).clamp(-half_size, half_size))
					if not _within_rear_limit(hit_point, pose):
						continue
					var contact := binding.duplicate()
					contact.merge({"path_fraction": (index + fraction) / steps,
						"hit_position": hit_point, "mouth_position": point, "previous_position": start,
						"root_pose": pose})
					contacts.append(contact)
					break
	return contacts

func _mouth_shape() -> Shape3D:
	if settings.mouth_half_width_m > 0.0:
		var shape := BoxShape3D.new()
		shape.size = Vector3(settings.mouth_half_width_m * 2.0, settings.mouth_radius_m * 2.0,
			settings.mouth_radius_m + settings.mouth_rear_tolerance_m)
		return shape
	var shape := SphereShape3D.new()
	shape.radius = settings.mouth_radius_m
	return shape

func _within_rear_limit(point: Vector3, pose: Transform3D) -> bool:
	var mouth: Vector3 = pose * settings.mouth_offset_m
	var forward := -pose.basis.z
	forward.y = 0
	return (point - mouth).dot(forward.normalized()) >= -settings.mouth_rear_tolerance_m

func _area_enabled(area: Area3D) -> bool:
	if area.collision_layer & settings.hurtbox_mask == 0:
		return false
	for owner_id in area.get_shape_owners():
		if not area.is_shape_owner_disabled(owner_id) and area.shape_owner_get_shape_count(owner_id) > 0:
			return true
	return false

func _cast_target(space: PhysicsDirectSpaceState3D, query: PhysicsShapeQueryParameters3D, area: Area3D) -> float:
	var origin := query.transform
	# Other unregistered Areas must not be mistaken for this mapped hurtbox.
	while true:
		query.transform = origin
		var cast := space.cast_motion(query)
		if cast[0] >= 1.0:
			return 1.0
		query.transform.origin += query.motion * cast[1]
		var hits := space.intersect_shape(query)
		var excluded := query.exclude
		var added := false
		for hit in hits:
			if hit.collider == area:
				return cast[1]
			if not excluded.has(hit.rid):
				excluded.append(hit.rid)
				added = true
		if not added:
			return 1.0 # Fail closed on an imprecise physics boundary.
		query.exclude = excluded
	return 1.0

func _exclude_tree(node: Node, excluded: Array[RID]) -> void:
	if node is CollisionObject3D:
		excluded.append(node.get_rid())
	for child in node.get_children():
		_exclude_tree(child, excluded)
