extends "res://scripts/behavior/mother.gd"
## Execute production Mother/MotherBurst on a virtual pose. No actor pose writes.
## Only the geometry backend changes: all actor convexes, including torso/tail.
var actor: CharacterBody3D
var profile: AnimalProfile
## Enabled only by the fitted collision lab.
var peer_layer: int = 0
var swim_only := false
var rotation_sweep_offset_m := 0.0
var state: StringName:
	get:
		return StringName(Motion.keys()[motion_state])
var release_used_m: float:
	get:
		return _corner_release_used

func _ready() -> void:
	visible = false
	# Do not create production routes or attach a second gameplay controller.
	home = position
	_home_rotation = rotation

func bind(body: CharacterBody3D, settings: AnimalProfile) -> void:
	actor = body
	profile = settings
	top_level = true
	global_transform = actor.global_transform
	home = position
	_home_rotation = rotation
	for key in profile.main_movement_overrides:
		assert(key in self, "Unknown production movement property: %s" % key)
		set(key, profile.main_movement_overrides[key])
	obstacle_mask = actor.collision_mask

func sync_pose() -> void:
	global_transform = actor.global_transform

func clear() -> void:
	clear_motion() # Production interruption preserves the burst cooldown.
	_avoid_heading = NAN
	_avoid_goal = NAN
	_corner_release_used = 0.0
	motion_state = Motion.MANUAL
	set_branch_context(false)

func _pose(yaw: float, offset: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), global_position + offset)

func _motion_contacts(from: Transform3D, motion: Vector3, ignored: Array[RID] = []) -> PhysicsTestMotionResult3D:
	var query := PhysicsTestMotionParameters3D.new()
	query.from = from
	query.motion = motion
	query.margin = collision_margin
	query.recovery_as_collision = true
	query.max_collisions = actor.max_slides
	query.exclude_bodies = ignored
	var contacts := PhysicsTestMotionResult3D.new()
	PhysicsServer3D.body_test_motion(actor.get_rid(), query, contacts)
	return contacts

func _probe(from: Transform3D, motion: Vector3, ignored: Array[RID] = []) -> Dictionary:
	var contact := _motion_contacts(from, motion, ignored)
	# Inspect EVERY contact: a floor contact must not hide a later torso wall hit.
	for index in range(contact.get_collision_count()):
		var normal := contact.get_collision_normal(index)
		if normal.dot(Vector3.UP) < cos(profile.max_slope_rad):
			return {"clear": false, "normal": normal}
		if swim_only:
			var uphill_normal := normal.slide(Vector3.UP)
			var enters_slope := motion.dot(uphill_normal) < 0.0
			var overlaps_slope := motion.is_zero_approx() and not uphill_normal.is_zero_approx() \
				and contact.get_collision_depth(index) > collision_margin
			if enters_slope or overlaps_slope:
				return {"clear": false, "normal": normal}
	return {"clear": true, "normal": Vector3.ZERO}

func _quick_turn_clear(yaw: float) -> bool:
	if peer_layer == 0:
		return true
	var destination := _peer_contacts(_pose(yaw, Vector3.ZERO))
	if destination.is_empty():
		return true
	var current := _peer_contacts(_pose(rotation.y, Vector3.ZERO))
	for rid: RID in destination:
		if not current.has(rid) or destination[rid].depth > current[rid].depth + actor.safe_margin:
			return false
	return true

func _is_clear_from(yaw: float, motion: Vector3, offset: Vector3) -> bool:
	if _path_clear(yaw, motion, offset, {}):
		return true
	if peer_layer == 0:
		return false
	var touching := _peer_contacts(_pose(rotation.y, Vector3.ZERO))
	if touching.is_empty():
		return false
	# An escape path can keep or reduce an existing contact. Any displacement
	# into that body's separating plane still uses the normal blocking query.
	for contact in touching.values():
		for normal: Vector3 in contact.normals:
			if motion.dot(normal) < 0.0 or offset.dot(normal) < 0.0:
				return false
	return _path_clear(yaw, motion, offset, touching)

func _path_clear(yaw: float, motion: Vector3, offset: Vector3, touching: Dictionary) -> bool:
	var ignored: Array[RID] = []
	ignored.assign(touching.keys())
	var candidate := _pose(yaw, offset)
	if not _pose_clear(candidate, touching, ignored) or not _probe(candidate, motion, ignored).clear:
		return false
	candidate.origin += motion
	if not _pose_clear(candidate, touching, ignored):
		return false
	# Mother tests candidate poses for planning. Normal yaw and corner
	# commits additionally prove all intermediate poses, including head/tail.
	if motion.is_zero_approx():
		var angle := angle_difference(rotation.y, yaw)
		var radius := profile.body_length_m / 2 + maxf(profile.tail_length_m, profile.head_extent_m.z) + profile.body_radius_m + rotation_sweep_offset_m
		var steps := maxi(1, ceili(absf(angle) * radius / profile.rotation_sweep_step_m))
		for step in range(1, steps + 1):
			if not _pose_clear(_pose(rotation.y + angle * step / steps, offset), touching, ignored):
				return false
	return true

func _peer_contacts(pose: Transform3D) -> Dictionary:
	var result := _motion_contacts(pose, Vector3.ZERO)
	var contacts := {}
	for index in result.get_collision_count():
		var other := result.get_collider(index) as CollisionObject3D
		var normal := result.get_collision_normal(index)
		if other == null or not (other.collision_layer & peer_layer) or normal.y >= cos(profile.max_slope_rad):
			continue
		var rid := other.get_rid()
		var info: Dictionary = contacts.get(rid, {"depth": 0.0, "normals": []})
		info.depth = maxf(info.depth, result.get_collision_depth(index))
		info.normals.append(normal)
		contacts[rid] = info
	return contacts

func _pose_clear(pose: Transform3D, touching: Dictionary, ignored: Array[RID]) -> bool:
	if not _probe(pose, Vector3.ZERO, ignored).clear:
		return false
	if not touching.is_empty():
		var contacts := _peer_contacts(pose)
		for rid: RID in contacts:
			if not touching.has(rid) or contacts[rid].depth > touching[rid].depth + actor.safe_margin:
				return false
	return true

func _contact_tangent(yaw: float, motion: Vector3) -> Vector3:
	# Mother keeps its original travel intention; compound contact supplies the
	# matching wall normal instead of the first (possibly floor) collision.
	if motion.is_zero_approx():
		return Vector3.ZERO
	var result := _probe(_pose(yaw, Vector3.ZERO), motion)
	var normal: Vector3 = result.normal
	normal.y = 0
	if result.clear or normal.is_zero_approx() or motion.dot(normal) >= 0:
		return Vector3.ZERO
	return motion.slide(normal.normalized())
