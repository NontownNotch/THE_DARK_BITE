extends Node
## P06 support correction after Tree sampling. Never writes actor root or physics.
var available := false
var stride_m: float = 0.0
var cadence_hz: float = 0.0
var max_stride_m: float = INF
var phase_total: float = 0.0
var contact: Dictionary = {}
var last_rejection := ""
var _actor: AnimalActor
var _model: Node3D
var _sk: Skeleton3D
var _settings: AnimalAnimationSettings
var _feet: Dictionary = {}
var _land_basis := Basis.IDENTITY
var _land_height: float = 0.0
var _neutral_basis := Basis.IDENTITY
var _swim_basis := Basis.IDENTITY
var _swim_axis_height: float = 0.0
var water_weight: float = 0.0
var head_alignment = preload("res://scripts/animal/surface_head_alignment.gd").new()
var _attack_surface_pose := Transform3D.IDENTITY
var _surface_recovery: float = 0.0
var _moving := false
var external_foot_ik := false
var sample_surface_height: Callable
var _display_scale := 1.0
var _direction: float = 1.0
const EPS := 0.000001

func configure(actor: AnimalActor, model: Node3D, skeleton: Skeleton3D, settings: AnimalAnimationSettings) -> void:
	_actor = actor
	_model = model
	_sk = skeleton
	_settings = settings
	_display_scale = actor.get_node("AnimationDriver").visual_scale
	if settings.gait_preferred_cadence_hz <= 0 or settings.gait_support_fraction <= 0 or settings.gait_support_fraction >= 1 or settings.gait_reach_ratio <= 0 or settings.gait_reach_ratio >= 1 or settings.foot_probe_distance_m <= 0:
		last_rejection = "invalid_adaptive_gait_settings"
		push_error(last_rejection)
		return
	_neutral_basis = model.basis
	var points: Dictionary = {}
	for name in ["hand.L", "hand.R", "foot.L", "foot.R"]:
		points[name] = model.global_transform.affine_inverse() * skeleton.global_transform * skeleton.get_bone_global_rest(skeleton.find_bone(name)).origin
	# Level the limb attachments, not the mismatched raw wrist/ankle heights.
	var attachments: Dictionary = {}
	for name in ["upperarm.L", "upperarm.R", "thigh.L", "thigh.R"]:
		attachments[name] = model.global_transform.affine_inverse() * skeleton.global_transform * skeleton.get_bone_global_rest(skeleton.find_bone(name)).origin
	var across: Vector3 = (attachments["upperarm.R"] + attachments["thigh.R"] - attachments["upperarm.L"] - attachments["thigh.L"]) / 2
	var forward: Vector3 = (attachments["upperarm.L"] + attachments["upperarm.R"] - attachments["thigh.L"] - attachments["thigh.R"]) / 2
	var normal := across.cross(forward).normalized()
	if normal.y < 0:
		normal = -normal
	_land_basis = Basis(Quaternion(normal, Vector3.UP)) * model.basis
	var head: Vector3 = model.global_transform.affine_inverse() * skeleton.global_transform * skeleton.get_bone_global_rest(skeleton.find_bone("head")).origin
	var tail: Vector3 = model.global_transform.affine_inverse() * skeleton.global_transform * skeleton.get_bone_global_rest(skeleton.find_bone("tail_12")).origin
	var swim_normal := Vector3.RIGHT.cross(head - tail).normalized()
	if swim_normal.y < 0:
		swim_normal = -swim_normal
	_swim_basis = Basis(Quaternion(swim_normal, Vector3.UP)) * _neutral_basis
	_swim_axis_height = (_swim_basis * head).y
	model.basis = _land_basis
	var height := 0.0
	for name in points:
		height += (_land_basis * points[name]).y / points.size()
	_land_height = -actor.profile.body_size_m.y / 2 - height + settings.foot_sole_clearance_m
	model.position.y = _land_height
	var offsets: Dictionary = actor.profile.animation_set.gait_metadata.clips.low_walk.foot_phase
	for name: String in points:
		var upper_name := ("upperarm." if name.begins_with("hand") else "thigh.") + name.get_slice(".", 1)
		var lower_name := ("forearm." if name.begins_with("hand") else "shin.") + name.get_slice(".", 1)
		var upper := skeleton.find_bone(upper_name)
		var lower := skeleton.find_bone(lower_name)
		var paw := skeleton.find_bone(name)
		var a := skeleton.get_bone_global_rest(upper).origin
		var b := skeleton.get_bone_global_rest(lower).origin
		var c := skeleton.get_bone_global_rest(paw).origin
		var rest_actor := actor.global_transform.affine_inverse() * skeleton.global_transform * skeleton.get_bone_global_rest(paw)
		rest_actor.origin.y = -actor.profile.body_size_m.y / 2 + settings.foot_sole_clearance_m
		var shoulder_actor: Vector3 = actor.global_transform.affine_inverse() * skeleton.global_transform * a
		var offset := rest_actor.origin - shoulder_actor
		# Reserve the same reach fraction again for animated shoulder/body excursion.
		var reach := (a.distance_to(b) + b.distance_to(c)) * _display_scale * settings.gait_reach_ratio * settings.gait_reach_ratio
		var half_stroke := sqrt(maxf(EPS, reach * reach - offset.x * offset.x - offset.y * offset.y)) - absf(offset.z)
		max_stride_m = minf(max_stride_m, maxf(EPS, 2 * half_stroke / settings.gait_support_fraction))
		var flat_forward := rest_actor.basis.y
		flat_forward.y = 0
		rest_actor.basis = Basis(Quaternion(rest_actor.basis.y.normalized(), flat_forward.normalized())) * rest_actor.basis
		_feet[name] = {"upper": upper, "lower": lower, "paw": paw, "l1": a.distance_to(b), "l2": b.distance_to(c), "rest": rest_actor, "offset": float(offsets[name]), "cycle": -1, "anchor": Vector3.ZERO, "planted": false}
	available = max_stride_m > EPS
	head_alignment.configure(actor, model, skeleton, settings)

func capture_surface_pose() -> void:
	_attack_surface_pose = _model.transform
	_surface_recovery = 1.0

func advance_motion(speed: float, signed_speed: float, angular_speed: float, dt: float) -> void:
	if not available:
		return
	var effective_speed := speed
	for foot: Dictionary in _feet.values():
		effective_speed = maxf(effective_speed, absf(angular_speed) * (foot.rest as Transform3D).origin.length())
	_moving = effective_speed >= _actor.profile.motion_idle_speed_mps
	_direction = -1.0 if signed_speed < 0 else 1.0
	if not _moving:
		cadence_hz = 0.0
		stride_m = 0.0
		return
	var within_walk: bool = speed <= _settings.walk_speed_mps or is_equal_approx(speed, _settings.walk_speed_mps)
	var driver = _actor.get_node("AnimationDriver")
	var locomotion: StringName = _actor.state.locomotion if driver.physical_water != null else driver.simulated_water
	var capped_walk: bool = driver.context.walk_speed_limited and not _actor.motor.avoidance.is_dashing()
	var walking: bool = locomotion in [&"Ground", &"Wade"] and (within_walk or capped_walk)
	var preferred := _settings.walk_cadence_hz if walking else _settings.gait_preferred_cadence_hz
	cadence_hz = maxf(preferred, effective_speed / max_stride_m)
	stride_m = effective_speed / cadence_hz
	phase_total += dt * cadence_hz

func sample(actor: AnimalActor, dt: float) -> Dictionary:
	if _feet.is_empty():
		return contact
	var driver = actor.get_node("AnimationDriver")
	var probe: AnimalWaterProbe = driver.physical_water
	var locomotion: StringName = actor.state.locomotion if probe != null else driver.simulated_water
	var land: bool = locomotion in [&"Ground", &"Wade"]
	var surface: bool = locomotion == &"SurfaceSwim"
	var transition: bool = driver._base_name in ["Dive", "BankTransition"]
	water_weight = move_toward(water_weight, driver.context.surface_fraction(driver), dt / _settings.swim_blend_s)
	var surface_m: float = sample_surface_height.call() if sample_surface_height.is_valid() else _settings.swim_water_level_m
	var surface_root_m := actor.global_position.y
	if probe != null:
		water_weight = probe.water_weight
		if probe.snapshot.get("surface_m") != null:
			surface_m = probe.snapshot.surface_m
			surface_root_m = surface_m + actor.profile.body_size_m.y * (0.5 - probe.settings.float_fraction)
		else:
			surface_m = surface_root_m
	if surface and driver.motion.water and (driver.motion.active or actor.motor.action_airborne):
		_model.transform = _attack_surface_pose
		clear()
		return contact
	var head: Vector3 = _model.global_transform.affine_inverse() * _sk.global_transform * _sk.get_bone_global_pose(_sk.find_bone("head")).origin
	var tail: Vector3 = _model.global_transform.affine_inverse() * _sk.global_transform * _sk.get_bone_global_pose(_sk.find_bone("tail_12")).origin
	var swim_normal := Vector3.RIGHT.cross(head - tail).normalized()
	if swim_normal.y < 0:
		swim_normal = -swim_normal
	_swim_basis = Basis(Quaternion(swim_normal, Vector3.UP)) * _neutral_basis
	_swim_axis_height = (_swim_basis * head).y
	_model.basis = _blend_model_basis(_land_basis, _swim_basis, water_weight) if land or surface or transition else _neutral_basis
	var axis_depth := _settings.swim_axis_depth_m * _display_scale
	var surface_height := surface_m - surface_root_m - _swim_axis_height - axis_depth
	_model.position.y = lerpf(_land_height, surface_height, water_weight) if land or surface or transition else -actor.profile.body_size_m.y / 2
	_surface_recovery = move_toward(_surface_recovery, 0.0, dt / _settings.swim_blend_s)
	if surface and _surface_recovery > 0:
		_model.basis = _blend_model_basis(_model.basis, _attack_surface_pose.basis, _surface_recovery)
		_model.position.y = lerpf(_model.position.y, _attack_surface_pose.origin.y, _surface_recovery)
	if surface and not transition and driver.clock.alias == &"" and actor.state.life == &"Alive":
		head_alignment.sample(surface_m, water_weight * (1 - _surface_recovery))
	if external_foot_ik:
		clear()
		return contact
	if not available or not land or actor.state.life != &"Alive" or driver.motion.active or driver.clock.alias in [&"hurt_L", &"hurt_R", &"roll"] or not actor.motor.grounded(actor):
		clear()
		return contact
	last_rejection = ""
	contact.clear()
	for name: String in _feet:
		var foot: Dictionary = _feet[name]
		var time := phase_total + float(foot.offset)
		var phase := fposmod(time, 1.0)
		var duty := _settings.gait_support_fraction
		var planted: bool = not _moving or phase < duty
		var travel := (phase / duty - 0.5) if planted else lerpf(0.5, -0.5, smoothstep(0, 1, (phase - duty) / (1 - duty)))
		var target: Vector3 = (foot.rest as Transform3D).origin
		target.z += travel * stride_m * duty * _direction if _moving else 0.0
		var world := actor.global_transform * target
		var query := PhysicsRayQueryParameters3D.create(world + Vector3.UP * _settings.foot_probe_distance_m, world - Vector3.UP * _settings.foot_probe_distance_m, actor.collision_mask & ~actor.collision_layer, [actor.get_rid()])
		var hit := actor.get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty():
			foot.planted = false
			continue
		world.y = (hit.position as Vector3).y + _settings.foot_sole_clearance_m
		if planted:
			if not foot.planted or int(foot.cycle) != floori(time):
				foot.anchor = world
			world = foot.anchor
		else:
			world.y += _settings.gait_foot_lift_m * sin(PI * (phase - duty) / (1 - duty))
		foot.planted = planted
		foot.cycle = floori(time)
		var weight := probe.ik_weight if probe != null else 1.0
		var error := solve(foot, world, weight)
		contact[name] = {"planted": planted, "target": world, "error_m": error, "phase": phase}
	return contact

func _blend_model_basis(from: Basis, to: Basis, weight: float) -> Basis:
	var rotation := from.get_rotation_quaternion().slerp(to.get_rotation_quaternion(), weight)
	var scale := from.get_scale().lerp(to.get_scale(), weight)
	return Basis(rotation) * Basis.from_scale(scale)

func solve(foot: Dictionary, world: Vector3, weight: float = 1.0) -> float:
	var upper := _sk.get_bone_global_pose(foot.upper)
	var lower := _sk.get_bone_global_pose(foot.lower)
	var paw := _sk.get_bone_global_pose(foot.paw)
	var target := paw.origin.lerp(_sk.global_transform.affine_inverse() * world, weight)
	var a := upper.origin
	var axis := (target - a).normalized()
	var distance := clampf(a.distance_to(target), absf(foot.l1 - foot.l2) + EPS, (foot.l1 + foot.l2) * _settings.gait_reach_ratio)
	var along: float = (foot.l1 * foot.l1 - foot.l2 * foot.l2 + distance * distance) / (2 * distance)
	var bend := lower.origin - a
	bend = (bend - axis * bend.dot(axis)).normalized()
	if bend.is_zero_approx():
		bend = axis.cross(Vector3.RIGHT).normalized()
	var elbow := a + axis * along + bend * sqrt(maxf(0, foot.l1 * foot.l1 - along * along))
	var end := a + axis * distance
	upper.basis = Basis(Quaternion((lower.origin - a).normalized(), (elbow - a).normalized())) * upper.basis
	_sk.set_bone_global_pose(foot.upper, upper)
	lower = _sk.get_bone_global_pose(foot.lower)
	paw = _sk.get_bone_global_pose(foot.paw)
	lower.basis = Basis(Quaternion((paw.origin - lower.origin).normalized(), (end - lower.origin).normalized())) * lower.basis
	_sk.set_bone_global_pose(foot.lower, lower)
	paw = _sk.get_bone_global_pose(foot.paw)
	paw.origin = end
	paw.basis = paw.basis.slerp(_sk.global_basis.inverse() * _actor.global_basis * (foot.rest as Transform3D).basis, weight)
	_sk.set_bone_global_pose(foot.paw, paw)
	var error := (_sk.global_transform * end).distance_to(world)
	if error > _actor.profile.collision_margin_m:
		last_rejection = "support_target_out_of_reach"
	return error

func clear() -> void:
	contact.clear()
	for foot: Dictionary in _feet.values():
		foot.planted = false
