extends AnimalMotor
## The authored Main water plane uses the original planar steering policy.
## Only this Motor publishes the executed pose to Main's compatibility facade.
const IntentAdapter = preload("res://scripts/animal/intent_adapter.gd")
const ActorScene = preload("res://scenes/tests/animal_actor.tscn")
const WaterSettings = preload("res://resources/animal/p07_water_settings.tres")
const SWIM_TORSO_CHAMFER_FRACTION := 0.75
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
var _swim_torso: CollisionShape3D
var _water_probe: AnimalWaterProbe
var _water_vertical_speed_mps := 0.0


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
		probe.swim_only = true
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

func use_chamfered_swim_torso() -> void:
	var torso := body.get_node("BodyCollision") as CollisionShape3D
	if _swim_torso == null:
		# Keep the fitted box for water sampling and peer clearance.
		var extent := (torso.shape as BoxShape3D).size * 0.5
		var cut := minf(extent.x, extent.z) * SWIM_TORSO_CHAMFER_FRACTION
		var points := PackedVector3Array()
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				points.append(Vector3(x * extent.x, -extent.y, z * extent.z))
				points.append(Vector3(x * (extent.x - cut), extent.y, z * extent.z))
				points.append(Vector3(x * extent.x, extent.y, z * (extent.z - cut)))
		var hull := ConvexPolygonShape3D.new()
		hull.points = points
		_swim_torso = CollisionShape3D.new()
		_swim_torso.name = "SwimTorsoCollision"
		_swim_torso.shape = hull
		_swim_torso.transform = torso.transform
		_swim_torso.disabled = true
		body.add_child(_swim_torso)
	torso.disabled = true
	_swim_torso.disabled = false
	if _body_debug != null:
		_body_debug.mesh = _swim_torso.shape.get_debug_mesh()

func enable_connected_swim() -> void:
	if _water_probe != null:
		return
	var probe := body.get_node("WaterProbe")
	probe.set_script(preload("res://scripts/animal/water_probe.gd"))
	_water_probe = probe as AnimalWaterProbe
	_water_probe.settings = WaterSettings
	_water_probe.swim_only = true
	_water_probe.commit_during_actor_tick = false
	_water_probe.sample_center_m = body.get_node("BodyCollision").position
	_water_probe.transition_to(&"SurfaceSwim")
	_water_probe.water_weight = 1.0
	_water_probe.ik_weight = 0.0
	var driver = body.get_node("AnimationDriver")
	driver.physical_water = _water_probe
	body.state.locomotion = &"SurfaceSwim"
	avoidance.swim_only = true


func disable_connected_swim() -> void:
	if _water_probe == null:
		return
	var driver = body.get_node("AnimationDriver")
	driver.physical_water = null
	var probe := _water_probe
	_water_probe = null
	probe.set_script(preload("res://scripts/animal/animal_port.gd"))
	_water_vertical_speed_mps = 0.0
	body.velocity.y = 0.0
	avoidance.swim_only = false
	if _swim_torso != null:
		var torso := body.get_node("BodyCollision") as CollisionShape3D
		_swim_torso.disabled = true
		torso.disabled = false
		if _body_debug != null:
			_body_debug.mesh = torso.shape.get_debug_mesh()

func toggle_collision_debug() -> bool:
	if _body_debug == null:
		var torso: CollisionShape3D = body.get_node("BodyCollision")
		var shape := _swim_torso.shape if _swim_torso != null and not _swim_torso.disabled else torso.shape
		_body_debug = _make_collision_preview(&"BodyCollisionPreview", shape, Color.CYAN, torso)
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
	super.reset_pose(actor, pose)
	if _water_probe != null:
		_water_probe.clear()
		body.state.locomotion = _water_probe.mode

func stop(actor: CharacterBody3D) -> void:
	super.stop(actor)
	_water_vertical_speed_mps = 0.0

func grounded(actor: CharacterBody3D) -> bool:
	if _water_probe != null:
		return false
	return super.grounded(actor)

func clear_main() -> void:
	body.release_control()


func restrict_to_water(allows_move: Callable) -> void:
	avoidance.water_route = allows_move
	avoidance.swim_only = _water_probe != null
	motion_constraint = allows_move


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


func update_main_return_center(center: Vector3) -> void:
	avoidance.sync_pose()
	avoidance.update_return_center(_facade.get_parent_node_3d().to_global(center))


func advance_main(sample: Dictionary, delta: float) -> bool:
	var intent := IntentAdapter.from_legacy(sample)
	if use_p06:
		var driver = body.get_node("AnimationDriver")
		if _water_probe == null and driver.clock.alias.is_empty():
			var swimming: bool = avoidance.water_route.is_valid() or (sample_water.is_valid() and sample_water.call())
			driver.simulated_water = &"SurfaceSwim" if swimming else &"Ground"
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
		_water_probe.prepare(body, delta)
	var steering := {"side": intent.side, "turn": intent.turn, "forward": intent.forward,
		"dash_pressed": intent.sprint, "quick_turn_pressed": intent.quick_turn_pressed,
		"attack_pressed": intent.attack_pressed, "attack_strength": _attack_grade,
		"motion_paused": intent.motion_paused}
	avoidance.sync_pose()
	_arrival = avoidance.advance(steering, delta)
	# The virtual planner checks swept travel and the applicable turn contacts.
	body.global_transform = avoidance.global_transform
	var in_place_turn: bool = avoidance.motion_state == avoidance.Motion.QUICK_TURN
	if _water_probe != null:
		if not _release_swim_overlap(delta):
			_advance_physical_vertical(delta, in_place_turn)
	elif use_p06:
		var driver = body.get_node("AnimationDriver")
		if driver.simulated_water == &"SurfaceSwim" and sample_surface_height.is_valid():
			var surface_m: float = sample_surface_height.call()
			var goal := surface_m + _profile.body_size_m.y * (0.5 - WaterSettings.float_fraction)
			var limit := WaterSettings.vertical_limit_mps * delta
			var step := clampf(goal - body.global_position.y, -limit, limit)
			if not is_zero_approx(step):
				_move_swim_vertical(step, in_place_turn)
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
	var blocked := _move_swim_vertical(step, false)
	actual_velocity_mps = (actor.global_position - before) / delta
	distance_m = 0.0
	action_airborne = not blocked and not is_equal_approx(actor.global_position.y, target)

func _advance_physical_vertical(delta: float, in_place_turn := false) -> bool:
	if _water_probe.mode == &"SurfaceSwim" and _water_probe.snapshot.surface_m != null:
		_water_vertical_speed_mps = WaterSettings.buoyant_speed(body.global_position.y,
			_water_probe.snapshot.surface_m, body.profile.body_size_m.y, _water_vertical_speed_mps, delta)
	else:
		var limit: float = WaterSettings.vertical_limit_mps
		_water_vertical_speed_mps = clampf(_water_vertical_speed_mps - body.profile.gravity_mps2 * delta, -limit, limit)
	if is_zero_approx(_water_vertical_speed_mps):
		return false
	var blocked := _move_swim_vertical(_water_vertical_speed_mps * delta, in_place_turn)
	if blocked:
		_water_vertical_speed_mps = 0.0
	body.velocity.y = _water_vertical_speed_mps
	return blocked


func _release_swim_overlap(delta: float) -> bool:
	var guard_swim := _swim_torso != null and not _swim_torso.disabled
	var steering := guard_swim and not is_zero_approx(avoidance._steering_side)
	if avoidance.motion_state != avoidance.Motion.BLOCKED or (avoidance._blocked_travel == 0.0 and not steering):
		return false
	if not sample_surface_height.is_valid() or not motion_constraint.is_valid():
		return false
	var from := body.global_transform
	var contacts: PhysicsTestMotionResult3D = avoidance._motion_contacts(from, Vector3.ZERO)
	var separation := contacts.get_travel()
	var guarded_release := guard_swim and separation.y <= body.safe_margin
	if separation.is_zero_approx() or (not guard_swim and separation.y <= body.safe_margin):
		return false
	var clear_pose := from.translated(separation)
	var surface := float(sample_surface_height.call())
	var half_height := body.profile.body_size_m.y * 0.5
	var wet_height := surface + half_height - body.safe_margin
	if clear_pose.origin.y > wet_height or not motion_constraint.call(from, clear_pose):
		return false
	if not guarded_release and not avoidance._probe(clear_pose, Vector3.ZERO).clear:
		return false
	# An overhang may require a small downward step before a turn or retreat can fit.
	var max_step: float = avoidance.corner_release_speed * delta
	var steps: Array[Vector3] = [separation.limit_length(max_step)]
	if guarded_release and separation.length() < max_step:
		# Clear the contact margin when the solver's first correction lands at the same edge.
		steps.append(separation.normalized() * minf(max_step, separation.length() + body.safe_margin))
	for step in steps:
		if guarded_release and step.y < 0.0:
			step.y = maxf(step.y, minf(0.0, surface - half_height - from.origin.y))
		var next := from.translated(step)
		if next.origin.y > wet_height or not motion_constraint.call(from, next):
			continue
		var remaining: PhysicsTestMotionResult3D = avoidance._motion_contacts(next, Vector3.ZERO)
		if remaining.get_travel().length_squared() >= separation.length_squared():
			continue
		if guarded_release and not _retains_swim_contacts(contacts, remaining):
			continue
		body.global_transform = next
		_water_vertical_speed_mps = 0.0
		body.velocity.y = 0.0
		avoidance.motion_state = avoidance.Motion.AVOID
		return true
	return false


func _retains_swim_contacts(before: PhysicsTestMotionResult3D, after: PhysicsTestMotionResult3D) -> bool:
	# Preserve clearance around other colliders and limit depth changes to the contact margin.
	var depths := {}
	for index in before.get_collision_count():
		var rid := before.get_collider_rid(index)
		depths[rid] = maxf(depths.get(rid, 0.0), before.get_collision_depth(index))
	for index in after.get_collision_count():
		var rid := after.get_collider_rid(index)
		if not depths.has(rid) or after.get_collision_depth(index) > depths[rid] + body.safe_margin:
			return false
	return true


func _move_swim_vertical(step: float, in_place_turn: bool) -> bool:
	var motion := Vector3.UP * step
	var previous := body.global_transform
	var collision := body.move_and_collide(motion, in_place_turn)
	if not in_place_turn:
		if _keep_executed_pose(body, previous):
			return collision != null
		collision = body.move_and_collide(motion, true)
	# Keep vertical travel without applying the solver's sideways recovery.
	var travel := step if collision == null else collision.get_travel().y
	body.global_position.y += clampf(travel, minf(0.0, step), maxf(0.0, step))
	return collision != null


func _keep_executed_pose(actor: CharacterBody3D, previous: Transform3D) -> bool:
	# The solver can add a sideways recovery to a legal vertical or action step.
	var executed := actor.global_transform
	if not motion_constraint.is_valid() or (motion_constraint.call(previous, executed)
			and _has_swim_landing(previous, executed)):
		return true
	actor.global_transform = previous
	return false


func _has_swim_landing(previous: Transform3D, executed: Transform3D) -> bool:
	if _water_probe == null or not sample_surface_height.is_valid():
		return true
	var step := executed.origin - previous.origin
	if step.y <= 0.0 and step.slide(Vector3.UP).is_zero_approx():
		return true
	# Water below a ledge does not make its dry top a valid landing.
	var surface: float = sample_surface_height.call()
	var wet_height := surface + body.profile.body_size_m.y / 2.0 - body.safe_margin
	var float_y := WaterSettings.float_center_y(surface, body.profile.body_size_m.y)
	var landing := executed
	if executed.origin.y > float_y:
		var drop := Vector3.UP * (float_y - executed.origin.y)
		var swept: PhysicsTestMotionResult3D = avoidance._motion_contacts(executed, drop)
		landing.origin.y += clampf(swept.get_travel().y, drop.y, 0.0)
	# A wet landing must also leave the torso clear for the next swim step.
	return landing.origin.y <= wet_height and avoidance._probe(landing, Vector3.ZERO).clear


func _publish_pose() -> void:
	_facade.global_transform = body.global_transform
	_facade.returning = avoidance.returning
	_facade.motion_state = avoidance.motion_state
	_facade.return_path_reason = avoidance.return_path_reason
	_update_head_debug()
