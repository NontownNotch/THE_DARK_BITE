extends "res://scripts/animal/bite_damage_lab.gd"

const TerrainPose = preload("res://scripts/animal/terrain_pose.gd")
const DeathPose = preload("res://scripts/animal/death_pose.gd")
const SplashEscape = preload("res://scripts/level01/splash_escape.gd")
@export var pose_settings: Resource
var compare_enabled := true
var terrain_actor := -1
var water_death_demo := false
var _water_death_requested := false
var _tracking := false
var _pending_deaths: Dictionary = {}
var splash_preview: Node
var _splash_pressed := false

func _ready() -> void:
	setup_version_check()
	super._ready()
	splash_preview = SplashEscape.new()
	splash_preview.name = "SplashPreview"
	add_child(splash_preview)
	splash_preview.setup(actors[0], null, level.noise, [level.jaguar], _splash_water_allowed)
	_bind_splash(actors[0])
	setup_terrain(0)

func setup_version_check() -> void:
	assert(ClassDB.class_get_method_list(&"SkeletonModifier3D", true).any(
		func(method): return method.name == &"_process_modification_with_delta"))

func spawn_actor(index: int) -> void:
	super.spawn_actor(index)
	var actor := actors[index]
	var participant = pairs.participants[str(actor.actor_id)]
	var layer := TerrainPose.new()
	layer.name = "TerrainPose"
	layer.configure(participant, pose_settings, config.world_layer)
	participant.skeleton.add_child(layer)
	participant.skeleton.move_child(layer, participant.limp.get_index())
	participant.terrain_pose = layer
	var death := DeathPose.new()
	death.name = "DeathPose"
	death.configure(participant, pose_settings, config.world_layer, volume)
	participant.add_child(death)
	actor.resetting.connect(death.clear)
	actor.resetting.connect(participant.skeleton.reset_bone_poses)
	participant.driver.context.look_allowed = _allow_look.bind(participant)
	_set_legacy_ik(actor)
	if index == 0 and is_instance_valid(splash_preview):
		splash_preview.reset()
		_bind_splash(actor)

func _bind_splash(actor: AnimalActor) -> void:
	var participant = pairs.participants[str(actor.actor_id)]
	splash_preview.mother = actor
	splash_preview.pose.bind_skeleton(actor, participant.skeleton, actor.profile.rig_map)

func _splash_water_allowed() -> bool:
	var actor: AnimalActor = splash_preview.mother
	return actor.state.locomotion in [&"SurfaceSwim", &"Wade"] and not volume.surface_at(actor.global_position).is_empty()

func _advance_splash(delta: float) -> void:
	var actor: AnimalActor = splash_preview.mother
	var enabled := selected == 0 and actor.state.life == &"Alive"
	splash_preview.water_height = volume.global_position.y
	splash_preview.advance({"splash_escape": _splash_pressed}, delta, enabled)
	_splash_pressed = false
	var participant = pairs.participants[str(actor.actor_id)]
	if _in_contact(participant) or participant.driver.clock.alias != &"":
		splash_preview.pose.sample(-1.0)

func _allow_look(participant: Node) -> bool:
	return (not compare_enabled or pose_settings.look_enabled) and not _in_contact(participant)

func _in_contact(participant: Node) -> bool:
	return pairs.pending.get("victim") == participant or pairs.pending.get("source") == participant \
		or pairs.active.get("victim") == participant or pairs.active.get("source") == participant

func _set_legacy_ik(actor: AnimalActor) -> void:
	if actor.profile.species_id == &"caiman":
		actor.get_node("GroundingSolver").external_foot_ik = compare_enabled

func setup_match(index: int) -> void:
	terrain_actor = -1
	water_death_demo = false
	_water_death_requested = false
	_pending_deaths.clear()
	_splash_pressed = false
	if is_instance_valid(splash_preview):
		splash_preview.reset()
	super.setup_match(index)

func mark_victim_dead(victim: AnimalActor) -> void:
	if victim.state.life == &"Alive":
		_pending_deaths[victim.actor_id] = victim.spawn_generation

func setup_terrain(index: int) -> void:
	setup_match(0)
	terrain_actor = index
	select_actor(index)
	var ramp: Vector3 = layout.fixture_positions_m[1]
	var extent: Vector3 = layout.fixture_sizes_m[1]
	var actor := actors[index]
	var hull: AABB = collision_fit.hull_bounds(actor.profile.species_id)
	var z := -extent.z / 3.0
	var top := extent.y * 0.5 / cos(layout.ramp_angle_rad) - z * tan(layout.ramp_angle_rad)
	actor.spawn_pose = Transform3D(Basis.IDENTITY,
		ramp + Vector3(extent.x / 4.0, top - hull.position.y + actor.safe_margin, z))
	actor.reset_actor()
	actor.force_update_transform()
	_track_camera(actor.global_position)

func setup_water_death(index: int) -> void:
	setup_match(0)
	terrain_actor = index
	water_death_demo = true
	select_actor(index)
	volume.enabled = true
	_water_mesh.visible = true
	var pool_size: Vector2 = layout.surface_size_m
	var actor := actors[index]
	var start: Vector3 = layout.surface_position_m + Vector3(pool_size.x, 0.0, pool_size.y) / 4.0
	start.y += actor.profile.body_size_m.y * (0.5 - water_settings.float_fraction)
	actor.spawn_pose = Transform3D(Basis.IDENTITY, start)
	actor.reset_actor()
	actor.force_update_transform()
	_track_camera(actor.global_position)

func _water_demo_floating(actor: AnimalActor) -> bool:
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	return probe.mode == &"SurfaceSwim" and probe.water_weight >= 1.0 and probe.snapshot.get("surface_m") != null

func _track_camera(point: Vector3) -> void:
	var camera: Camera3D = gateway.camera
	camera.position += point - config.camera_target_m
	config.camera_target_m = point

func read_actor_intent(actor: AnimalActor, locked: bool) -> AnimalIntent:
	var intent := super.read_actor_intent(actor, locked)
	if terrain_actor >= 0 and actor == actors[terrain_actor] and actor.profile.species_id == &"caiman" \
			and actor.state.locomotion not in [&"SurfaceSwim", &"BankTransition"]:
		var driver = actor.get_node("AnimationDriver")
		var strategy = actor.motor.avoidance
		intent.limit_walk_speed(driver.settings.walk_speed_mps, strategy.move_speed, strategy.forward_speed_multiplier)
	return intent

func post_pose(delta: float) -> void:
	_advance_splash(delta)
	if terrain_actor >= 0:
		_track_camera(actors[terrain_actor].global_position)
	if _water_death_requested:
		var subject := actors[selected]
		if volume.surface_at(subject.global_position).is_empty() or subject.state.life != &"Alive":
			_water_death_requested = false
		elif _water_demo_floating(subject):
			_water_death_requested = false
			subject.state.life = &"Dead"
	for participant in pairs.participants.values():
		if not is_instance_valid(participant) or participant.actor.is_queued_for_deletion():
			continue
		var actor: AnimalActor = participant.actor
		if _pending_deaths.has(actor.actor_id) and not _in_contact(participant):
			if _pending_deaths[actor.actor_id] == actor.spawn_generation:
				super.mark_victim_dead(actor)
			_pending_deaths.erase(actor.actor_id)
		var pose = participant.terrain_pose
		if compare_enabled:
			var near_camera: bool = gateway.camera.global_position.distance_to(actor.global_position) <= pose_settings.distant_tail_m
			pose.sample(actor, delta, _in_contact(participant), near_camera)
		else:
			pose.clear()
		participant.get_node("DeathPose").sample()

func _physics_process(delta: float) -> void:
	if _tracking and not paused:
		# Supplied through the lab gateway just like other local animation intent.
		gateway.look_override = Vector2(
			float(Input.is_physical_key_pressed(KEY_L)) - float(Input.is_physical_key_pressed(KEY_J)),
			float(Input.is_physical_key_pressed(KEY_I)) - float(Input.is_physical_key_pressed(KEY_K)))
	super._physics_process(delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_7, KEY_8, KEY_9:
				var index: int = (event.physical_keycode - KEY_7) * 2
				if water_death_demo:
					setup_water_death(index)
				else:
					setup_terrain(index)
				return
			KEY_N:
				if water_death_demo:
					setup_terrain(selected)
				else:
					setup_water_death(selected)
				return
			KEY_G:
				_splash_pressed = selected == 0
				return
			KEY_B:
				compare_enabled = not compare_enabled
				for actor in actors:
					_set_legacy_ik(actor)
				return
			KEY_Y:
				if water_death_demo and volume.enabled:
					_water_death_requested = actors[selected].state.life == &"Alive"
				else:
					actors[selected].state.life = &"Dead"
				return
			KEY_U:
				_tracking = not _tracking
				gateway.look_override = Vector2.ZERO
				return
			KEY_R:
				if terrain_actor >= 0:
					if water_death_demo:
						setup_water_death(terrain_actor)
					else:
						setup_terrain(terrain_actor)
					return
	super._unhandled_input(event)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_splash_pressed = false
		if is_instance_valid(splash_preview):
			splash_preview.cancel_windup()

func update_panel() -> void:
	super.update_panel()
	panel.text += "\nP13 | 7 caiman / 8 jaguar / 9 tegu | N slope/water | G splash (caiman) | Y death | B compare | U + IJKL look | %s" % (
		"terrain layers" if compare_enabled else "baseline")
	if water_death_demo:
		var actor := actors[selected]
		var status := "death" if actor.state.life != &"Alive" else ("floating" if _water_demo_floating(actor) else "settling")
		panel.text += "\nWater death demo | %s%s" % [status, " | Y queued" if _water_death_requested else ""]
