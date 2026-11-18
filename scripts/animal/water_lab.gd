extends "res://scripts/animal/animal_lab.gd"
## P07 explicit physics water; P05/P06 scene resources stay unchanged.
@export var water_settings: AnimalWaterSettings
@export var layout: Resource
var volume: AnimalWaterVolume
var water_events: int = 0
var _water_mesh: MeshInstance3D

func _ready() -> void:
	config = load("res://resources/animal/lab_config.tres").duplicate(true)
	config.spawn_points_m.assign(layout.spawn_points_m)
	super._ready()

func spawn_actor(index: int) -> void:
	var actor: AnimalActor = ActorScene.instantiate()
	actor.get_node("AnimalMotor").set_script(preload("res://scripts/animal/water_motor.gd"))
	actor.get_node("AnimalMotor").settings = water_settings
	actor.get_node("WaterProbe").set_script(preload("res://scripts/animal/water_probe.gd"))
	actor.get_node("WaterProbe").settings = water_settings
	actor.get_node("WaterProbe").water_edge.connect(func(_event): water_events += 1)
	actor.get_node("AnimationDriver").set_script(preload("res://scripts/animal/water_animation_driver.gd"))
	actor.profile = config.profiles[index / 2]
	if actor.profile.species_id == &"caiman":
		actor.profile = actor.profile.duplicate()
		actor.profile.body_size_m = layout.caiman_body_size_m
		actor.profile.head_extent_m = layout.caiman_head_extent_m
		actor.profile.tail_length_m = layout.caiman_tail_length_m
		actor.profile.animation_set = (load("res://resources/animal/mother_p06_v1.tres") as AnimalAnimationSet).resolved()
		actor.profile.rig_map = load("res://assets/models/animals/rigged/caiman_tripo_v2.rig.tres")
		actor.get_node("AnimationDriver").set_script(preload("res://scripts/animal/skeletal_animation_driver.gd"))
		actor.get_node("GroundingSolver").set_script(preload("res://scripts/animal/adaptive_gait.gd"))
	elif actor.profile.species_id == &"jaguar":
		actor.profile = actor.profile.duplicate()
		actor.profile.animation_set = load("res://resources/animal/jaguar_p09_v1.tres")
		actor.profile.attack_profile = actor.profile.animation_set.attack_profile
		actor.profile.rig_map = load("res://assets/models/animals/jaguar/p09/jaguar_native_review_v3.rig.tres")
		actor.profile.capabilities = actor.profile.capabilities.duplicate()
		actor.profile.capabilities.append("crawl")
		actor.get_node("AnimationDriver").set_script(preload("res://scripts/animal/skeletal_animation_driver.gd"))
		actor.get_node("GroundingSolver").set_script(preload("res://scripts/animal/native_gait_support.gd"))
	elif actor.profile.species_id == &"tegu":
		preload("res://scripts/animal/tegu_actor_setup.gd").configure(actor, actor.profile, water_settings,
			actor.profile.requested_speed_mps, actor.profile.turn_speed_radps)
	actor.name = "WaterAnimal_%s" % index
	actor.position = config.spawn_points_m[index]
	actor.collision_layer = config.actor_layer
	actor.collision_mask = config.world_layer | config.actor_layer
	add_child(actor)
	actor.get_node("AnimationDriver").build(actor)
	for shape in actor.get_children():
		if shape is CollisionShape3D:
			var preview: MeshInstance3D = actor.get_node("VisualRoot").box("CollisionPreview", shape.shape.size, Vector3.ZERO, Color(0.2, 1, 0.8, 0.25))
			preview.reparent(shape, false)
			preview.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			preview.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			preview.visible = collision_debug
	actor.get_node("EventBridge").noise_emitted.connect(_on_motion_noise)
	if index == actors.size():
		actors.append(actor)
	else:
		actors[index] = actor

func toggle_debug() -> void:
	collision_debug = not collision_debug
	for actor in actors:
		for shape in actor.get_children():
			if shape is CollisionShape3D:
				shape.get_node("CollisionPreview").visible = collision_debug

func build_fixtures() -> void:
	for index in range(layout.fixture_sizes_m.size()):
		var body := StaticBody3D.new()
		body.collision_layer = config.world_layer
		add_child(body)
		body.position = layout.fixture_positions_m[index]
		if index == 1:
			body.rotation.x = layout.ramp_angle_rad
		add_box(body, layout.fixture_sizes_m[index], Color(0.12, 0.2, 0.22), true)
	volume = AnimalWaterVolume.new()
	volume.settings = water_settings
	volume.size_m = layout.surface_size_m
	volume.bottom_mask = config.world_layer
	volume.position = layout.surface_position_m
	add_child(volume)
	var mesh := MeshInstance3D.new()
	mesh.mesh = PlaneMesh.new()
	mesh.mesh.size = volume.size_m
	mesh.material_override = StandardMaterial3D.new()
	mesh.material_override.albedo_color = Color(0.02, 0.38, 0.48, 0.45)
	mesh.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	volume.add_child(mesh)
	_water_mesh = mesh

func _unhandled_input(event: InputEvent) -> void:
	super._unhandled_input(event)
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R:
			reset_selected()
		if event.physical_keycode == KEY_V:
			volume.enabled = not volume.enabled
			_water_mesh.visible = volume.enabled

func update_panel() -> void:
	var lines := PackedStringArray(["P07 PHYSICS WATER | W/S move A/D turn | TAB species | R reset | V remove/restore water",
		"Caiman / Jaguar / Tegu skeletal animation | Water edges=%s" % water_events])
	for index in range(actors.size()):
		var a := actors[index]
		var probe: AnimalWaterProbe = a.get_node("WaterProbe")
		lines.append("%s %s %s %s y=%.3f v=%s | %s | water=%.2f IK=%.2f | %s" % [">" if index == selected else " ", index, a.profile.species_id, a.state.locomotion, a.position.y, a.motor.actual_velocity_mps, probe.snapshot.get("reason", "reset"), probe.water_weight, probe.ik_weight, a.motor.bank.reason])
		for sample in probe.samples:
			lines.append("  chest/belly/pelvis %s immersed=%.2f support=%s depth=%s" % [sample.point, sample.immersion, sample.support, sample.water.get("depth_m", "UNKNOWN")])
	panel.text = "\n".join(lines)
