extends SkeletonModifier3D
## Physics samples support and clearance. The modifier edits only display bones.
const Leg = preload("res://scripts/animal/terrain_leg.gd")

var settings: Resource
var driver
var legs: Array = []
var tail: PackedInt32Array = []
var weight := 0.0
var body_angles := Vector2.ZERO
var tail_angle := 0.0
var tail_target := 0.0
var tail_elapsed := INF
var tail_queries := 0
var pelvis: int
var chest: int
var world_layer: int
var _support_clip := ""

func configure(participant: Node, config: Resource, layer: int) -> void:
	configure_actor(participant.actor, participant.driver, participant.skeleton, config, layer)

func configure_actor(actor: AnimalActor, animation_driver: Node, sk: Skeleton3D, config: Resource, layer: int) -> void:
	settings = config
	driver = animation_driver
	world_layer = layer
	var rig := actor.profile.rig_map
	pelvis = sk.find_bone(rig.bones.get(&"pelvis", &""))
	chest = sk.find_bone(rig.bones.get(&"chest", &""))
	for front in [true, false]:
		for left in [true, false]:
			var leg := Leg.new()
			if leg.configure(sk, rig, front, left):
				legs.append(leg)
	for semantic in rig.bones.keys():
		if str(semantic).begins_with("tail_"):
			var bone := sk.find_bone(rig.bones[semantic])
			if bone >= 0:
				tail.append(bone)
	tail.sort()

func sample(actor: AnimalActor, delta: float, occupied: bool, near_camera: bool) -> void:
	if occupied or actor.state.life != &"Alive":
		clear()
		return
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	var land := actor.state.locomotion in [&"Ground", &"Wade"] and actor.motor.grounded(actor)
	var free: bool = land and driver.clock.alias == &"" and not driver.motion.active
	var target_weight := probe.ik_weight if free and (settings.feet_enabled or settings.body_enabled) else 0.0
	var rate: float = delta / driver.settings.swim_blend_s
	weight = move_toward(weight, target_weight, rate)
	if free and target_weight > 0.0:
		_sample_ground(actor, rate)
	else:
		for leg in legs:
			leg.planted = false
			# Fade the residual correction at the sampled pad instead of planting
			# into the old floor while an airborne/water clip carries the leg away.
			if leg.has_target:
				leg.target = leg.pad_world() + leg.correction
		body_angles = body_angles.lerp(Vector2.ZERO, minf(1.0, rate))
	_sample_tail(actor, delta, near_camera, driver.clock.alias != &"")

func _sample_ground(actor: AnimalActor, blend: float) -> void:
	var distance: float = driver.settings.foot_probe_distance_m
	var clips: Dictionary = driver.animation_set.gait_metadata.clips
	var turns := {&"TurnL": "turn_L", &"TurnR": "turn_R", &"ArcL": "turn_walk_L", &"ArcR": "turn_walk_R"}
	var alias: String = turns.get(driver.clip, {&"Starting": "start", &"Stop": "stop", &"Low": "crawl", &"Wade": "wade"}.get(driver.clip, str(driver.clip)))
	var clip: Dictionary = clips.get(alias, clips.low_walk)
	var phase: float = driver.turn_phase if turns.has(driver.clip) else driver.gait_phase
	if driver.clip in [&"Starting", &"Stop"]:
		phase = clampf(driver._ground_time_s / float(clip.duration_s), 0.0, 1.0)
	var native: bool = driver.animation_set.gait_metadata.has("native_clips")
	var cycle_rate: float = 1.0 / float(clip.duration_s)
	if driver._ground_name == "Move":
		cycle_rate = actor.get_node("GroundingSolver").cadence_hz
	var stopped: bool = driver.clip == &"Idle"
	var reset_anchors := alias != _support_clip
	_support_clip = alias
	var normal_sum := Vector3.ZERO
	for leg in legs:
		var window := _contact_window(clip, phase, leg.name)
		# A mixed native gait must agree that this foot is supporting weight.
		if native and driver._ground_name == "Move" and actor.state.locomotion == &"Ground":
			var gait := ["reverse", "low_walk", "high_walk", "burst"]
			var move_blend: float = clampf(driver._move_blend, -1.0, 2.0)
			window = _contact_window(clips[gait[floori(move_blend) + 1]], phase, leg.name).min(
				_contact_window(clips[gait[ceili(move_blend) + 1]], phase, leg.name))
		var stance := stopped or window.x >= 0.0
		if not stance:
			leg.planted = false
			leg.has_target = false
			leg.support_weight = 0.0
			leg.correction = Vector3.ZERO
			continue
		var pad: Vector3 = leg.pad_world()
		var point: Vector3 = leg.anchor if leg.planted and not reset_anchors else pad
		var hit := _ray(actor, point + Vector3.UP * distance, point - Vector3.UP * distance)
		leg.has_target = not hit.is_empty()
		leg.planted = leg.has_target
		if not leg.has_target:
			continue
		leg.normal = hit.normal
		leg.target = hit.position
		leg.anchor = leg.target
		normal_sum += leg.normal
		# Short contacts stay partial rather than snapping to full IK before lift-off.
		var fade_phase: float = driver.settings.gait_blend_s * cycle_rate
		leg.support_weight = 1.0 if stopped or fade_phase <= 0.0 else smoothstep(0.0, fade_phase, minf(window.x, window.y))
		leg.correction = (leg.target - pad).limit_length(distance)
	var normal := actor.global_basis.inverse() * normal_sum.normalized()
	var cap: float = settings.max_body_tilt_rad
	var next := Vector2(atan2(normal.z, normal.y), -atan2(normal.x, normal.y)).limit_length(cap)
	body_angles = body_angles.lerp(next, minf(blend, 1.0))

func _contact_window(clip: Dictionary, phase: float, foot: StringName) -> Vector2:
	var windows: Dictionary = clip.get("foot_contact_phase", {})
	if not windows.has(str(foot)):
		var offset: float = clip.get("foot_phase", {}).get(str(foot), 0.0)
		var t := fposmod(phase + offset, 1.0)
		var remaining: float = driver.settings.gait_support_fraction - t
		return Vector2(t, remaining) if remaining > 0.0 else -Vector2.ONE
	var intervals: Array = windows[str(foot)]
	for interval in intervals:
		var start := float(interval[0])
		var end := float(interval[1])
		if phase < start or phase >= end:
			continue
		var window := Vector2(phase - start, end - phase)
		if clip.get("loop", false):
			if start == 0.0 and end == 1.0:
				return Vector2.ONE
			for extra in intervals:
				if start == 0.0 and float(extra[1]) == 1.0:
					window.x += 1.0 - float(extra[0])
				if end == 1.0 and float(extra[0]) == 0.0:
					window.y += float(extra[1])
		return window
	return -Vector2.ONE

func _ray(actor: AnimalActor, start: Vector3, end: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(start, end, world_layer, [actor.get_rid()])
	return actor.get_world_3d().direct_space_state.intersect_ray(query)

func _sample_tail(actor: AnimalActor, delta: float, near_camera: bool, attacking: bool) -> void:
	if not settings.tail_enabled or tail.size() < 2 or attacking:
		tail_angle = 0.0
		tail_target = 0.0
		tail_elapsed = INF
		return
	tail_elapsed += delta
	if near_camera or tail_elapsed >= settings.distant_tail_period_s:
		tail_elapsed = 0.0
		tail_queries += 1
		var sk := get_skeleton()
		var pivot := sk.to_global(sk.get_bone_global_pose(tail[0]).origin)
		var lag := clampf(-actor.motor.angular_velocity_radps * driver.settings.turn_blend_s,
			-settings.max_tail_bend_rad, settings.max_tail_bend_rad)
		tail_target = lag
		if not _tail_clear(actor, sk, pivot, lag):
			var escape: float = signf(lag) * -settings.max_tail_bend_rad if lag != 0.0 else settings.max_tail_bend_rad
			tail_target = escape if _tail_clear(actor, sk, pivot, escape) else 0.0
			if tail_target == 0.0 and not _tail_clear(actor, sk, pivot, 0.0) and _tail_clear(actor, sk, pivot, -escape):
				tail_target = -escape
	tail_angle = move_toward(tail_angle, tail_target, settings.tail_rate_radps * delta)

func _tail_clear(actor: AnimalActor, sk: Skeleton3D, pivot: Vector3, angle: float) -> bool:
	var start := pivot
	for i in range(1, tail.size()):
		var end := pivot + (sk.to_global(sk.get_bone_global_pose(tail[i]).origin) - pivot).rotated(Vector3.UP, angle)
		if not _ray(actor, start, end).is_empty():
			return false
		start = end
	return true

func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if weight > 0.0 and settings.body_enabled and pelvis >= 0 and chest >= 0:
		var local: Basis = sk.global_basis.orthonormalized().inverse() * driver._actor.global_basis.orthonormalized()
		var tilt := Basis(local.x, body_angles.x * weight) * Basis(local.z, body_angles.y * weight)
		var torso := sk.get_bone_global_pose(pelvis)
		var chest_basis := sk.get_bone_global_pose(chest).basis
		torso.basis = tilt * torso.basis
		sk.set_bone_global_pose(pelvis, torso)
		var front := sk.get_bone_global_pose(chest)
		front.basis = tilt * chest_basis
		sk.set_bone_global_pose(chest, front)
	if weight > 0.0 and settings.feet_enabled:
		for leg in legs:
			if leg.has_target:
				leg.solve(weight * leg.support_weight, driver.settings.gait_reach_ratio)
	if not is_zero_approx(tail_angle) and not tail.is_empty():
		var root := sk.get_bone_global_pose(tail[0])
		var up := (sk.global_basis.orthonormalized().inverse() * Vector3.UP).normalized()
		root.basis = Basis(up, tail_angle) * root.basis
		sk.set_bone_global_pose(tail[0], root)

func clear() -> void:
	weight = 0.0
	body_angles = Vector2.ZERO
	tail_angle = 0.0
	tail_target = 0.0
	tail_elapsed = INF
	_support_clip = ""
	for leg in legs:
		leg.planted = false
		leg.has_target = false
		leg.support_weight = 0.0
		leg.correction = Vector3.ZERO
