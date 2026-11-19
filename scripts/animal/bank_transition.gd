extends RefCounted
## Proposal only. Compound-body downcast finds a landing without root writes.
var target := Vector3.ZERO
var elapsed_s: float = 0.0
var stable_s: float = 0.0
var retry_s: float = 0.0
var active := false
var volume_id: int = 0
var identity: Dictionary = {}
var start_distance_m: float = 0.0
var travel_sign: float = 1.0
var reason := ""

func request(actor: AnimalActor, s: AnimalWaterSettings, direction: float = 1.0) -> bool:
	if retry_s > 0 or active:
		return false
	retry_s = s.bank_retry_s
	var p := actor.profile
	var collision := KinematicCollision3D.new()
	# A roof is not an accessible bank just because its top faces upward.
	if actor.test_move(actor.global_transform, Vector3.UP * s.bank_rise_m, collision):
		reason = "bank_headroom"
		return false
	var pose := actor.global_transform
	var leading_extent := p.tail_length_m if direction < 0 else p.head_extent_m.z
	var sample_center: Vector3 = actor.get_node("WaterProbe").sample_center_m
	var footprint_reach := p.body_size_m.z / 2 - sample_center.z * signf(direction)
	pose.origin += -actor.global_basis.z * signf(direction) * (footprint_reach + leading_extent + s.bank_reach_m)
	pose.origin.y += s.bank_rise_m
	if not clear_pose(actor, pose):
		reason = "bank_body_space"
		return false
	if not actor.test_move(pose, Vector3.DOWN * (s.bank_rise_m * 2 + p.body_size_m.y), collision):
		reason = "bank_no_footing"
		return false
	for index in range(collision.get_collision_count()):
		if collision.get_normal(index).dot(Vector3.UP) < cos(p.max_slope_rad):
			reason = "bank_slope"
			return false
	target = pose.origin + collision.get_travel() + Vector3.UP * p.collision_margin_m
	if target.y - actor.global_position.y > s.bank_rise_m:
		reason = "bank_too_high"
		return false
	var support_center := target + actor.global_basis * sample_center
	var ray := PhysicsRayQueryParameters3D.create(support_center, support_center - Vector3.UP * (p.body_size_m.y / 2 + s.bank_rise_m), actor.motor.world_mask(actor), [actor.get_rid()])
	var space := actor.get_world_3d().direct_space_state
	var floor_hit := space.intersect_ray(ray)
	if floor_hit.is_empty() or floor_hit.normal.dot(Vector3.UP) < cos(p.max_slope_rad):
		reason = "bank_unstable_footing"
		return false
	for volume in actor.get_tree().get_nodes_in_group(&"animal_water_volumes"):
		var water: Dictionary = volume.surface_at(support_center)
		if not water.is_empty() and float(water.height_m) > floor_hit.position.y:
			reason = "bank_still_underwater"
			return false
	for z in [-p.body_size_m.z / 3, p.body_size_m.z / 3]:
		var point: Vector3 = support_center + actor.global_basis * Vector3(0, 0, z)
		ray.from = point
		ray.to = point - Vector3.UP * (p.body_size_m.y / 2 + s.bank_rise_m)
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or hit.normal.dot(Vector3.UP) < cos(p.max_slope_rad):
			reason = "bank_unstable_footing"
			return false
	pose.origin = target
	if not clear_pose(actor, pose) or not actor.motor.avoidance._probe(actor.global_transform, target - actor.global_position).clear:
		reason = "bank_path_blocked"
		return false
	volume_id = 0
	for sample in actor.get_node("WaterProbe").samples:
		if not sample.water.is_empty() and sample.immersion > 0:
			volume_id = sample.water.volume_id
			break
	if volume_id == 0:
		reason = "bank_no_water"
		return false
	identity = actor.identity()
	start_distance_m = actor.global_position.distance_to(target)
	travel_sign = signf(direction)
	active = true
	elapsed_s = 0
	stable_s = 0
	reason = "bank_validated"
	return true

func landing(actor: CharacterBody3D, settings: AnimalWaterSettings) -> bool:
	var heading := -actor.global_basis.z * travel_sign
	return (target - actor.global_position).dot(heading) <= settings.bank_arrival_m

func motion_velocity(actor: CharacterBody3D, profile: AnimalProfile, settings: AnimalWaterSettings, forward: float, delta: float) -> Vector3:
	var speed := maxf(forward * travel_sign, 0.0) * settings.speed_mps
	if landing(actor, settings):
		return -actor.global_basis.z * travel_sign * speed - Vector3.UP * profile.gravity_mps2 * delta
	return ((target - actor.global_position) / delta).limit_length(maxf(settings.bank_speed_mps, speed))

func clear_pose(actor: AnimalActor, pose: Transform3D) -> bool:
	for child in actor.get_children():
		if child is CollisionShape3D and not child.disabled:
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = child.shape
			q.transform = pose * child.transform
			q.collision_mask = actor.collision_mask
			q.exclude = [actor.get_rid()]
			if not actor.get_world_3d().direct_space_state.intersect_shape(q).is_empty():
				return false
	return true

func cancel(why: String) -> void:
	active = false
	elapsed_s = 0
	stable_s = 0
	identity.clear()
	start_distance_m = 0.0
	travel_sign = 1.0
	volume_id = 0
	reason = why

func clear() -> void:
	cancel("")
	retry_s = 0
	target = Vector3.ZERO
