extends AnimalMotor
## The authored Main water plane uses the original planar steering policy.
## Only this Motor publishes the executed pose to Main's compatibility facade.
const IntentAdapter = preload("res://scripts/animal/intent_adapter.gd")
const ActorScene = preload("res://scenes/tests/animal_actor.tscn")
const WaterSettings = preload("res://resources/animal/p07_water_settings.tres")
var body: AnimalActor
var _facade
var _spawn_transform: Transform3D
var advance_count := 0
var _arrival := false
var _attack_grade := "weak"
var use_p06 := false
var sample_water: Callable
var sample_surface_height: Callable
var _body_debug: MeshInstance3D
var _head_debug: MeshInstance3D
var _water_probe: AnimalWaterProbe
var _water_vertical_speed_mps := 0.0
var bank = preload("res://scripts/animal/bank_transition.gd").new()


static func install(facade: MeshInstance3D, p06: bool, width_scale: float, depth_bounds_m: Vector2, physical_water := false):
	var actor: AnimalActor = ActorScene.instantiate()
	var motor = actor.get_node("AnimalMotor")
	motor.avoidance.free() # This scene's original Motor has not entered the tree.
	motor.set_script(load("res://scripts/animal/main_mother_motor.gd"))
	motor.use_p06 = p06
	if physical_water:
		var probe := actor.get_node("WaterProbe")
		probe.set_script(preload("res://scripts/animal/water_probe.gd"))
		probe.settings = WaterSettings
		probe.commit_during_actor_tick = false
		motor._water_probe = probe
	motor.bind_main(facade, actor, width_scale, depth_bounds_m)
	facade.add_child(actor, false, Node.INTERNAL_MODE_BACK)
	actor.adapter.set_control_owner(&"Player")
	return motor


func bind_main(facade: MeshInstance3D, actor: AnimalActor, width_scale: float, depth_bounds_m: Vector2) -> void:
	_facade = facade
	_spawn_transform = facade.transform
	body = actor
	body.name = "MotorBody"
	body.top_level = true
	body.transform = facade.global_transform
	body.collision_layer = 0
	body.collision_mask = _facade.obstacle_mask
	body.safe_margin = _facade.collision_margin
	body.motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var profile := AnimalProfile.new()
	profile.body_size_m = _facade._body_shape.size
	if use_p06:
		profile.body_size_m.x *= width_scale
		var depth := absf(depth_bounds_m.y - depth_bounds_m.x)
		if depth > 0.0:
			profile.body_size_m.z = depth
			_facade._body_shape_offset.z = (depth_bounds_m.x + depth_bounds_m.y) / 2.0
	profile.head_extent_m = Vector3.ZERO
	profile.tail_length_m = 0.0
	# Copy authored exports, including scene overrides, into the virtual planner.
	for property in facade.get_script().get_script_property_list():
		if property.usage & PROPERTY_USAGE_EDITOR and property.usage & PROPERTY_USAGE_STORAGE:
			profile.main_movement_overrides[property.name] = facade.get(property.name)
	actor.profile = profile
	if use_p06:
		avoidance.free()
		avoidance = preload("res://scripts/animal/main_mother_avoidance.gd").new()
		profile.animation_set = (preload("res://resources/animal/mother_p06_v1.tres") as AnimalAnimationSet).resolved()
		profile.attack_profile = profile.animation_set.attack_profile
		profile.rig_map = preload("res://assets/models/animals/rigged/caiman_tripo_v2.rig.tres")
		profile.capabilities = PackedStringArray(["walk", "swim", "bite"])
		actor.get_node("AnimationDriver").set_script(preload("res://scripts/animal/skeletal_animation_driver.gd"))
		actor.get_node("GroundingSolver").set_script(preload("res://scripts/animal/adaptive_gait.gd"))
	else:
		actor.get_node("VisualRoot").hide()


func configure(actor: CharacterBody3D, profile: AnimalProfile) -> void:
	# Mother and Waypoints already share this instance-owned shape.
	_facade._body_shape.size = profile.body_size_m
	var torso: CollisionShape3D = actor.get_node("BodyCollision")
	torso.shape = _facade._body_shape
	torso.position = _facade._body_shape_offset
	if _water_probe != null:
		_water_probe.sample_center_m = torso.position
	add_child(avoidance)
	avoidance.bind(body, profile)
	avoidance.rotation_sweep_offset_m = torso.position.length()
	avoidance.routes = _facade.routes
	avoidance.return_points_in_world_space = true


func bind_head_guard(display_scale: float) -> void:
	avoidance.bind_head(display_scale)

func toggle_collision_debug() -> bool:
	if _body_debug == null:
		var torso: CollisionShape3D = body.get_node("BodyCollision")
		_body_debug = _make_collision_preview(&"BodyCollisionPreview", torso.shape, Color.CYAN, torso)
		_body_debug.hide()
		if use_p06 and avoidance._head_body != null:
			var head: CollisionShape3D = avoidance._head_body.get_child(0)
			_head_debug = _make_collision_preview(&"HeadProbePreview", head.shape, Color.ORANGE, body)
			_head_debug.position = avoidance._head_offset
	_body_debug.visible = not _body_debug.visible
	_update_head_debug()
	return _body_debug.visible


func _make_collision_preview(label: StringName, shape: Shape3D, color: Color, parent: Node3D) -> MeshInstance3D:
	var preview := MeshInstance3D.new()
	preview.name = label
	preview.mesh = shape.get_debug_mesh()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.albedo_color = color
	preview.material_override = material
	preview.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(preview)
	return preview


func _update_head_debug() -> void:
	if _head_debug != null:
		_head_debug.visible = _body_debug.visible and avoidance._head_guard_enabled()


func reset_main() -> void:
	reset_main_at(_facade.get_parent_node_3d().global_transform * _spawn_transform)

func reset_main_at(pose: Transform3D) -> void:
	body.spawn_pose = pose
	body.reset_actor()
	_publish_pose()

func reset_pose(actor: CharacterBody3D, pose: Transform3D) -> void:
	bank.clear()
	super.reset_pose(actor, pose)
	if _water_probe != null:
		_water_probe.clear()

func stop(actor: CharacterBody3D) -> void:
	super.stop(actor)
	_water_vertical_speed_mps = 0.0
	if bank.active:
		_cancel_bank("bank_interrupted")

func grounded(actor: CharacterBody3D) -> bool:
	if _water_probe != null:
		return _water_probe.mode in [&"Ground", &"Wade"] and _water_probe.snapshot.get("supported", false)
	return super.grounded(actor)

func clear_main() -> void:
	body.release_control()


func advance_recoil(displacement: Vector3, delta: float) -> Vector3:
	var before := body.global_position
	avoidance.sync_pose()
	var fraction: float = avoidance._safe_fraction(body.global_rotation.y, displacement)
	body.global_position += displacement * fraction
	_record_motion(before, body.global_rotation.y, delta)
	_publish_pose()
	return body.global_position - before


func begin_main_return(center: Vector3, radius: float) -> void:
	avoidance.sync_pose()
	var world_center: Vector3 = _facade.get_parent_node_3d().to_global(center)
	avoidance.begin_return(world_center, radius)
	_facade.return_path_reason = avoidance.return_path_reason


func advance_main(sample: Dictionary, delta: float) -> bool:
	var intent := IntentAdapter.from_legacy(sample)
	if use_p06:
		var driver = body.get_node("AnimationDriver")
		if _water_probe == null and driver.clock.alias.is_empty():
			driver.simulated_water = &"SurfaceSwim" if sample_water.is_valid() and sample_water.call() else &"Ground"
		intent.attack_pressed = false
		intent.attack_released = false
	_attack_grade = sample.get("attack_strength", "weak")
	advance_count += 1
	_arrival = false
	body.adapter.submit(intent)
	body.advance(delta, advance_count)
	_publish_pose()
	return _arrival


func advance(_actor: CharacterBody3D, intent: AnimalIntent, _profile: AnimalProfile, tick: int, delta: float) -> void:
	if action_airborne and not intent.motion_paused:
		advance_fall(body, _profile, tick, delta)
		return
	assert(tick > _last_tick)
	_last_tick = tick
	if intent.motion_paused:
		return
	var before := body.global_position
	var yaw := body.global_rotation.y
	if _water_probe != null:
		_prepare_bank(intent, delta)
		if bank.active:
			_advance_bank(intent.forward, delta)
			_record_motion(before, yaw, delta)
			return
	var steering := {"side": intent.side, "turn": intent.turn, "forward": intent.forward,
		"dash_pressed": intent.sprint, "quick_turn_pressed": intent.quick_turn_pressed,
		"attack_pressed": intent.attack_pressed, "attack_strength": _attack_grade,
		"motion_paused": intent.motion_paused}
	avoidance.sync_pose()
	_arrival = avoidance.advance(steering, delta)
	# The virtual planner has swept every displacement using this body's shape
	# and checked intermediate orientations before publishing its final pose.
	body.global_transform = avoidance.global_transform
	if _water_probe != null:
		_advance_physical_vertical(delta)
	elif use_p06:
		var driver = body.get_node("AnimationDriver")
		if driver.simulated_water == &"SurfaceSwim" and sample_surface_height.is_valid():
			var surface_m: float = sample_surface_height.call()
			var goal := surface_m + _profile.body_size_m.y * (0.5 - WaterSettings.float_fraction)
			var limit := WaterSettings.vertical_limit_mps * delta
			var step := clampf(goal - body.global_position.y, -limit, limit)
			if not is_zero_approx(step):
				body.move_and_collide(Vector3.UP * step)
	_record_motion(before, yaw, delta)
	last_rejection = &"main_blocked" if avoidance.motion_state == avoidance.Motion.BLOCKED else &""
	if _water_probe == null:
		body.state.locomotion = body.get_node("AnimationDriver").simulated_water if use_p06 else &"Ground"

func _record_motion(before: Vector3, yaw: float, delta: float) -> void:
	actual_velocity_mps = (body.global_position - before) / delta
	desired_velocity_mps = actual_velocity_mps
	angular_velocity_radps = angle_difference(yaw, body.global_rotation.y) / delta
	distance_m = (body.global_position - before).slide(Vector3.UP).length()

func advance_action(actor: CharacterBody3D, motion, profile: AnimalProfile, tick: int, delta: float) -> bool:
	var blocked := super.advance_action(actor, motion, profile, tick, delta)
	if _water_probe != null:
		_water_vertical_speed_mps = actual_velocity_mps.y
	return blocked


func advance_fall(actor: CharacterBody3D, _profile: AnimalProfile, tick: int, delta: float) -> void:
	assert(tick > _last_tick)
	_last_tick = tick
	if _water_probe != null:
		var start := actor.global_position
		_water_probe.prepare(body, delta)
		var stopped := _advance_physical_vertical(delta)
		actual_velocity_mps = (actor.global_position - start) / delta
		distance_m = 0.0
		action_airborne = not stopped and _water_probe.mode != &"SurfaceSwim"
		return
	var target: float = actor.get_node("AnimationDriver").motion.origin_y
	var step := clampf(target - actor.global_position.y, -WaterSettings.vertical_limit_mps * delta, WaterSettings.vertical_limit_mps * delta)
	var before := actor.global_position
	var collision := actor.move_and_collide(Vector3.UP * step)
	actual_velocity_mps = (actor.global_position - before) / delta
	distance_m = 0.0
	action_airborne = collision == null and not is_equal_approx(actor.global_position.y, target)

func _advance_physical_vertical(delta: float) -> bool:
	if _water_probe.mode == &"SurfaceSwim" and _water_probe.snapshot.surface_m != null:
		_water_vertical_speed_mps = WaterSettings.buoyant_speed(body.global_position.y,
			_water_probe.snapshot.surface_m, body.profile.body_size_m.y, _water_vertical_speed_mps, delta)
	else:
		var limit: float = WaterSettings.vertical_limit_mps
		_water_vertical_speed_mps = clampf(_water_vertical_speed_mps - body.profile.gravity_mps2 * delta, -limit, limit)
	if is_zero_approx(_water_vertical_speed_mps):
		return false
	var collision := body.move_and_collide(Vector3.UP * _water_vertical_speed_mps * delta)
	if collision != null:
		_water_vertical_speed_mps = 0.0
	body.velocity.y = _water_vertical_speed_mps
	return collision != null

func _prepare_bank(intent: AnimalIntent, delta: float) -> void:
	_water_probe.prepare(body, delta)
	bank.retry_s = maxf(0, bank.retry_s - delta)
	if bank.active:
		var volume := instance_from_id(bank.volume_id) as AnimalWaterVolume
		if not is_instance_valid(volume) or not volume.enabled or not body.accepts_identity(bank.identity):
			_cancel_bank("bank_water_lost")
		elif intent.forward * bank.travel_sign <= 0.0:
			_cancel_bank("bank_interrupted")
	if bank.active or avoidance.returning or is_zero_approx(intent.forward):
		return
	if _water_probe.mode not in [&"Wade", &"SurfaceSwim"] or not _water_probe.snapshot.wet:
		return
	if bank.request(body, WaterSettings, intent.forward):
		if avoidance.bank_head_clear(body.global_transform, bank.target - body.global_position):
			_water_probe.transition_to(&"BankTransition")
		else:
			_cancel_bank("bank_head_blocked")

func _advance_bank(forward: float, delta: float) -> void:
	bank.elapsed_s += delta
	last_rejection = &""
	var landing: bool = bank.landing(body, WaterSettings)
	var motion: Vector3 = bank.motion_velocity(body, body.profile, WaterSettings, forward, delta) * delta
	if not avoidance.bank_head_clear(body.global_transform, motion):
		_cancel_bank("bank_head_blocked")
		return
	var hit := body.move_and_collide(motion)
	if hit != null and hit.get_normal().dot(Vector3.UP) < cos(body.profile.max_slope_rad):
		_cancel_bank("bank_blocked")
		return
	if hit != null:
		var remainder := hit.get_remainder().slide(hit.get_normal())
		if not remainder.is_zero_approx():
			if not avoidance.bank_head_clear(body.global_transform, remainder):
				_cancel_bank("bank_head_blocked")
				return
			var next_hit := body.move_and_collide(remainder)
			if next_hit != null and next_hit.get_normal().dot(Vector3.UP) < cos(body.profile.max_slope_rad):
				_cancel_bank("bank_blocked")
				return
	var footing := _water_probe.measure(body)
	bank.stable_s = bank.stable_s + delta if landing and footing.supported and not footing.wet else 0.0
	if bank.stable_s >= WaterSettings.bank_stable_s:
		bank.cancel("bank_complete")
		_water_vertical_speed_mps = 0.0
		_water_probe.transition_to(&"Ground")
	elif bank.elapsed_s > WaterSettings.bank_timeout_s:
		_cancel_bank("bank_timeout")

func _cancel_bank(reason: String) -> void:
	bank.cancel(reason)
	bank.retry_s = WaterSettings.bank_retry_s
	_water_vertical_speed_mps = 0.0
	var fallback := &"Airborne"
	if _water_probe.snapshot.get("wet", false):
		fallback = &"SurfaceSwim"
	elif _water_probe.snapshot.get("supported", false):
		fallback = &"Ground"
	_water_probe.transition_to(fallback)
	last_rejection = StringName(reason)

func _publish_pose() -> void:
	_facade.global_transform = body.global_transform
	_facade.returning = avoidance.returning
	_facade.motion_state = avoidance.motion_state
	_facade.return_path_reason = avoidance.return_path_reason
	_update_head_debug()
