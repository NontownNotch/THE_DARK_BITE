extends "res://scripts/animal/bite_adapter.gd"
## Maps legacy targets to the production Resolver without installing another clock.
var _game
var _splash
var _driver
var _target_stamp: Array = []
var _terrain_pose
var _water_request := false


func bind_main(game, motor) -> bool:
	_game = game
	return bind_actor(game.mother, motor, game.combat, game.splash,
		game.get_node("TerrainRoot/Water/FloodWater_NoCollision"), game.mother_p06_visual_scale)


func bind_actor(mother: Node3D, motor, combat: Node, splash, surface: Node3D, display_scale: float) -> bool:
	_prepare_actor(motor, splash, display_scale)
	_driver.build(motor.body)
	return _bind_driver(mother, motor, combat, surface)


func bind_actor_staged(mother: Node3D, motor, combat: Node, splash, surface: Node3D, display_scale: float) -> bool:
	_prepare_actor(motor, splash, display_scale)
	await _driver.build_staged(motor.body)
	return _bind_driver(mother, motor, combat, surface)


func _prepare_actor(motor, splash, display_scale: float) -> void:
	_splash = splash
	_driver = motor.body.get_node("AnimationDriver")
	_driver.visual_scale = display_scale
	motor.sample_surface_height = splash.surface_height_m
	motor.body.get_node("GroundingSolver").sample_surface_height = motor.sample_surface_height


func _bind_driver(mother: Node3D, motor, combat: Node, surface: Node3D) -> bool:
	if not _driver.available:
		resolver.free()
		motor.use_p06 = false
		motor.body.get_node("VisualRoot").hide()
		return false
	configure(motor.body, combat)
	actor.resetting.connect(clear_water_request)
	legacy_attacker = mother
	_splash.surface_plane = surface
	motor.sample_water = _splash.water_allowed
	motor.bind_head_guard(_driver.visual_scale)
	_splash.pose.bind_skeleton(actor, _driver.loader.skeleton, actor.profile.rig_map)
	var fallback := mother.get_node_or_null("VisualRoot") as Node3D
	if fallback != null:
		fallback.hide()
	return true

func bind_terrain_pose(settings: Resource) -> void:
	var skeleton: Skeleton3D = _driver.loader.skeleton
	_terrain_pose = preload("res://scripts/animal/terrain_pose.gd").new()
	_terrain_pose.name = "TerrainPose"
	_terrain_pose.configure_actor(actor, _driver, skeleton, settings, actor.collision_mask)
	skeleton.add_child(_terrain_pose)
	actor.resetting.connect(_terrain_pose.clear)
	actor.get_node("GroundingSolver").external_foot_ik = settings.feet_enabled

func sample_terrain(delta: float, interrupted := false) -> void:
	if _terrain_pose != null:
		var camera := get_viewport().get_camera_3d()
		var nearby: bool = camera != null and camera.global_position.distance_to(actor.global_position) <= _terrain_pose.settings.distant_tail_m
		_terrain_pose.sample(actor, delta, interrupted or _splash.visual_phase >= 0.0
			or actor.state.interaction_peer != null, nearby)
	# Main resolves contacts outside AnimalActor, so it commits the edge here.
	if _driver.physical_water != null:
		_driver.physical_water.commit_edge(actor, true)

func clear_terrain() -> void:
	if _terrain_pose != null:
		_terrain_pose.clear()

func show_jaguar_contact(source: Vector3, over_action := false) -> void:
	var side := actor.global_basis.x.dot(source - actor.global_position)
	_driver.local_hurt("R" if side > 0.0 else "L", over_action)

func clear_water_request() -> void:
	_water_request = false

func take_water_request() -> bool:
	if not _water_request:
		return false
	var probe: AnimalWaterProbe = _driver.physical_water
	if not probe.snapshot.get("wet", false):
		clear_water_request()
		return false
	if actor.state.locomotion != &"SurfaceSwim" or probe.water_weight < 1.0 or actor.motor.action_airborne:
		return false
	clear_water_request()
	return true

func request_main() -> bool:
	var profile := attack_profile
	var medium: StringName = actor.state.locomotion if _driver.physical_water != null else _driver.simulated_water
	var alias := profile.water_action_id if medium == &"SurfaceSwim" else profile.action_id
	if _driver.clock.alias != &"" or _splash.pending or actor.state.interaction_peer != null or resolver.stage != resolver.Stage.READY:
		return false
	var probe: AnimalWaterProbe = _driver.physical_water
	if probe != null and probe.snapshot.get("wet", false) and (medium == &"Airborne" or (medium == &"SurfaceSwim" and probe.water_weight < 1.0)):
		_water_request = true
		return false
	if actor.motor.action_airborne or (medium != &"SurfaceSwim" and (probe != null or medium != &"Ground")):
		return false
	if not request(actor.identity()):
		return false
	if not _driver.request(alias):
		clear()
		return false
	actor.state.attack_id = resolver.attack_id
	_driver.clock.identity["attack_id"] = resolver.attack_id
	_driver.motion.identity["attack_id"] = resolver.attack_id
	return true


func advance_main(delta: float) -> void:
	if identity.is_empty():
		return
	if _game != null:
		_sync_targets()
	sample(actor, delta)
	if resolver.stage == resolver.Stage.READY:
		identity.clear()

func _contacts() -> Array:
	var contacts := super._contacts()
	var motor: AnimalMotor = actor.motor
	if not actor.accepts_identity(identity) or motor.action_path_tick != actor.last_tick:
		return contacts
	var peer := motor.action_peer_contact
	if peer.is_empty():
		return contacts
	for binding in sweep.bindings:
		if binding.peer != peer.rid or not binding.valid.call():
			continue
		var pose: Transform3D = motor.action_path.back()
		var previous_pose: Transform3D = motor.action_path.front()
		var candidate: Dictionary = binding.duplicate()
		candidate.merge({"path_fraction": 1.0, "root_pose": pose, "hit_position": peer.point,
			"mouth_position": pose * settings.mouth_offset_m,
			"previous_position": previous_pose * settings.mouth_offset_m})
		contacts.append(candidate)
		break
	return contacts


func _sync_targets() -> void:
	var enemy: Node3D = _game.enemy if _game._has_enemy() else null
	var stamp := [actor.spawn_generation, enemy.get_instance_id() if enemy != null else 0, _game.jaguar.get_instance_id()]
	if stamp == _target_stamp:
		return
	_target_stamp = stamp
	sweep.bindings.clear()
	if enemy != null:
		var geometry_owner: Node3D = enemy.body if _game._main_tegu_requested and enemy.body != null else enemy
		_register_legacy(enemy, geometry_owner, enemy._body)
	var jaguar = _game.jaguar
	var jaguar_geometry: Node3D = jaguar.main_motor.body if jaguar.main_motor != null else jaguar
	_register_legacy(jaguar, jaguar_geometry, jaguar.motion._body)


func add_guard_target(target: Node3D, geometry_owner: Node3D, shape: Shape3D,
		offset := Vector3.ZERO, hurt_shape: Shape3D = null) -> void:
	_register_legacy(target, geometry_owner, hurt_shape if hurt_shape != null else shape, offset)
	var half_bounds: Vector3 = Vector3.ONE * shape.radius
	if shape is CylinderShape3D:
		half_bounds.y = shape.height * 0.5
	resolver.attack_radius = maxf(resolver.attack_radius,
		settings.mouth_bound_radius_m() + half_bounds.length() + offset.length())


func fit_guard_mouth(display_scale: float) -> void:
	var head: AABB = preload("res://resources/animal/p11_collision_fit.tres").hulls[&"caiman"][1]
	settings = settings.duplicate()
	settings.mouth_offset_m.z = head.position.z * display_scale
	sweep.settings = settings


func remove_guard_target(target: Node3D) -> void:
	var id := target.get_instance_id()
	for index in range(sweep.bindings.size() - 1, -1, -1):
		if sweep.bindings[index].actor_id == id:
			sweep.bindings.remove_at(index)


func _register_legacy(target: Node3D, geometry_owner: Node3D, shape: Shape3D, offset := Vector3.ZERO) -> void:
	var area := geometry_owner.get_node_or_null("MotherBiteTarget") as Area3D
	if area == null:
		area = Area3D.new()
		area.name = "MotherBiteTarget"
		area.collision_layer = settings.hurtbox_mask
		area.collision_mask = 0
		area.monitoring = false
		area.monitorable = false
		area.position = offset
		var collider := CollisionShape3D.new()
		collider.shape = shape
		area.add_child(collider)
		geometry_owner.add_child(area)
	var target_ref: WeakRef = weakref(target)
	var generation: int = actor.spawn_generation
	var valid := func():
		var current = target_ref.get_ref()
		if not is_instance_valid(current) or current.is_queued_for_deletion():
			return false
		if _game == null:
			# The Guard target belongs to the round. BiteAdapter separately validates the attacker generation.
			return current.active_in_level
		return actor.spawn_generation == generation and (current == _game.enemy or current == _game.jaguar)
	var core := geometry_owner.get_node_or_null("PeerCore") as StaticBody3D
	sweep.bindings.append({"target": target_ref, "areas": [weakref(area)], "actor_id": target.get_instance_id(),
		"peer": core.get_rid() if core != null else RID(),
		"spawn_generation": generation, "valid": valid})
