extends "res://scripts/behavior/mother.gd"
## Execute production Mother/MotherBurst on a virtual pose. No actor pose writes.
## Only the geometry backend changes: all actor convexes, including torso/tail.
var actor: CharacterBody3D
var profile: AnimalProfile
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

func _probe(from: Transform3D, motion: Vector3) -> Dictionary:
	var contact := KinematicCollision3D.new()
	if not actor.test_move(from, motion, contact, collision_margin, true, actor.max_slides):
		return {"clear": true, "normal": Vector3.ZERO}
	# Inspect EVERY contact: a floor contact must not hide a later torso wall hit.
	for index in range(contact.get_collision_count()):
		var normal := contact.get_normal(index)
		if normal.dot(Vector3.UP) < cos(profile.max_slope_rad):
			return {"clear": false, "normal": normal}
	return {"clear": true, "normal": Vector3.ZERO}

func _is_clear_from(yaw: float, motion: Vector3, offset: Vector3) -> bool:
	var candidate := _pose(yaw, offset)
	if not _probe(candidate, Vector3.ZERO).clear or not _probe(candidate, motion).clear:
		return false
	candidate.origin += motion
	if not _probe(candidate, Vector3.ZERO).clear:
		return false
	# Mother tests candidate poses for planning. Actual yaw/quick-turn/corner
	# commits additionally prove all intermediate poses, including head/tail.
	if motion.is_zero_approx():
		var angle := angle_difference(rotation.y, yaw)
		var radius := profile.body_length_m / 2 + maxf(profile.tail_length_m, profile.head_extent_m.z) + profile.body_radius_m
		var steps := maxi(1, ceili(absf(angle) * radius / profile.rotation_sweep_step_m))
		for step in range(1, steps + 1):
			if not _probe(_pose(rotation.y + angle * step / steps, offset), Vector3.ZERO).clear:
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
