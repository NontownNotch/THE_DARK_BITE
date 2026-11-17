extends Node3D
## P06.1 continuous two-instance lab, no production migration.
const ActorScene = preload("res://scenes/tests/animal_actor.tscn")
const Driver = preload("res://scripts/animal/skeletal_animation_driver.gd")
var actors: Array[AnimalActor] = []
var selected := 0
var tick := 0
var paused := false
var label := Label.new()
var gateway = preload("res://scripts/animal/lab_input_gateway.gd").new()
var _bite := false
var _released := false
var camera: Camera3D
var _camera_subject_position := Vector3.ZERO
var water_surface: MeshInstance3D

func _ready() -> void:
	var config: AnimalLabConfig = load("res://resources/animal/lab_config.tres")
	var profile: AnimalProfile = config.profiles[0].duplicate()
	profile.animation_set = (load("res://resources/animal/mother_p06_v1.tres") as AnimalAnimationSet).resolved()
	profile.attack_profile = profile.animation_set.attack_profile
	profile.rig_map = load("res://assets/models/animals/rigged/caiman_tripo_v2.rig.tres")
	for index in range(2):
		var actor: AnimalActor = ActorScene.instantiate()
		actor.get_node("AnimationDriver").set_script(Driver)
		actor.get_node("GroundingSolver").set_script(preload("res://scripts/animal/adaptive_gait.gd"))
		actor.profile = profile
		actor.position = config.spawn_points_m[index]
		actor.collision_layer = config.actor_layer
		actor.collision_mask = config.world_layer | config.actor_layer
		add_child(actor)
		actor.adapter.set_control_owner(&"Player" if index == 0 else &"AI")
		actor.get_node("AnimationDriver").build(actor)
		actors.append(actor)
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = config.world_layer
	add_child(floor_body)
	var floor_shape := CollisionShape3D.new()
	floor_shape.shape = BoxShape3D.new()
	floor_shape.shape.size = config.fixture_sizes_m[0]
	floor_shape.position = config.fixture_positions_m[0]
	floor_body.add_child(floor_shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = floor_shape.shape.size
	mesh.position = floor_shape.position
	floor_body.add_child(mesh)
	water_surface = MeshInstance3D.new()
	water_surface.mesh = PlaneMesh.new()
	water_surface.mesh.size = Vector2(config.water_sizes_m[0].x, config.water_sizes_m[0].z)
	var water_material := StandardMaterial3D.new()
	water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	water_surface.material_override = water_material
	water_surface.visible = false
	add_child(water_surface)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = driver().settings.preview_sun_degrees
	add_child(sun)
	camera = Camera3D.new()
	camera.set_script(preload("res://scripts/animal/perspective_preview_camera.gd"))
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = config.camera_fov_degrees
	add_child(camera)
	frame_selected()
	camera.current = true
	add_child(gateway)
	gateway.camera = camera
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var stack := VBoxContainer.new()
	canvas.add_child(stack)
	var row := HBoxContainer.new()
	stack.add_child(row)
	for caption in ["Ground", "Wade", "SurfaceSwim", "Dive", "Airborne", "BankTransition"]:
		var button := Button.new()
		button.text = caption + " (SIM)"
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func(): driver().simulated_water = StringName(caption))
		row.add_child(button)
	for destination in [false, true]:
		var button := Button.new()
		button.text = "Bank to water (SIM)" if destination else "Bank to land (SIM)"
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(func(): driver().simulate_bank(destination))
		row.add_child(button)
	stack.add_child(label)

func driver():
	return actors[selected].get_node("AnimationDriver")

func frame_selected() -> void:
	var skeleton: Skeleton3D = driver().loader.skeleton
	var bounds := AABB(skeleton.global_transform * skeleton.get_bone_global_rest(0).origin, Vector3.ZERO)
	for bone in range(skeleton.get_bone_count()):
		bounds = bounds.expand(skeleton.global_transform * skeleton.get_bone_global_rest(bone).origin)
	var span := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	# Anatomical rest bounds plus existing body thickness provide frame clearance.
	camera.frame_subject(bounds.get_center(), span + actors[selected].profile.body_size_m.y)
	var offset: Vector3 = driver().settings.preview_camera_position_m
	camera.azimuth = atan2(offset.z, offset.x)
	camera.elevation = atan2(offset.y, Vector2(offset.x, offset.z).length())
	camera._update_view()
	_camera_subject_position = actors[selected].global_position

func follow_selected() -> void:
	var position_now := actors[selected].global_position
	var shift := position_now - _camera_subject_position
	camera.focus += shift
	camera.home_focus += shift
	_camera_subject_position = position_now
	camera._update_view()

func apply_walk_policy(actor: AnimalActor, intent: AnimalIntent) -> void:
	var animation = actor.get_node("AnimationDriver")
	if animation.simulated_water != &"Ground" or intent.sprint or intent.quick_turn_pressed:
		return
	var strategy = actor.motor.avoidance
	var full_speed: float = strategy.move_speed * (strategy.forward_speed_multiplier if intent.forward >= 0 else 1.0)
	var scale := minf(1.0, animation.settings.walk_speed_mps / full_speed)
	if intent.legacy:
		intent.forward *= scale
	else:
		intent.move_world *= scale
		intent.movement *= scale

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if event.physical_keycode == KEY_SPACE:
		_bite = event.pressed
		_released = not event.pressed
	if not event.pressed:
		return
	match event.physical_keycode:
		KEY_TAB:
			actors[selected].release_control()
			actors[selected].adapter.set_control_owner(&"AI")
			selected = 1 - selected
			actors[selected].adapter.set_control_owner(&"Player")
			gateway.release_input()
			frame_selected()
		KEY_H: driver().request(&"hurt_L", true)
		KEY_J: driver().local_hurt("R" if event.shift_pressed else "L")
		KEY_K: actors[selected].state.life = &"Dead"
		KEY_R: actors[selected].reset_actor()
		KEY_P: paused = not paused
		KEY_X:
			driver().cancel_bank()
			actors[selected].release_control()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		gateway.release_input()
		_bite = false
		_released = false
		for actor in actors:
			actor.release_control()

func _physics_process(delta: float) -> void:
	if not paused:
		tick += 1
		for index in range(actors.size()):
			var actor := actors[index]
			var intent: AnimalIntent = gateway.read_intent() if index == selected else AnimalIntent.create(Vector2.ZERO, &"AI")
			intent.attack_pressed = _bite if index == selected else false
			intent.attack_released = _released if index == selected else false
			if index == selected:
				intent.crouch = Input.is_physical_key_pressed(KEY_CTRL)
				intent.dive = Input.is_physical_key_pressed(KEY_C)
				intent.surface = Input.is_physical_key_pressed(KEY_E)
				intent.look_delta = Vector2(float(Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_DOWN)))
				intent.jaw_open = float(Input.is_physical_key_pressed(KEY_O))
			apply_walk_policy(actor, intent)
			actor.adapter.submit(intent)
			actor.advance(delta, tick)
		_bite = false
		_released = false
	follow_selected()
	var d = driver()
	label.text = "P06.1 Mother %s | TAB switch + frame | WASD Legacy | Shift burst | SPACE charge + lunge\nRMB orbit / MMB or Shift+RMB pan / wheel zoom / F side + recenter\nH heavy hurt / J local hurt / K death / R reset / X force cancel / P freeze\nWater buttons SIMULATE only; P07 NOT VERIFIED. Surface attack leaps. No damage/haptics.\nbase=%s ground=%s clip=%s rate=%.2f phase=%.3f cycle=%s\naction=%s time=%.3f query=%s markers=%s valid=%s\n%s" % [selected, d._base_name, d._ground_name, d.clip, d.playback_rate, d.gait_phase, d.gait_cycle_id, d.clock.alias, d.clock.time_s, d.clock.query_open, d.clock.events.size(), d.available, d.errors]
	var support = actors[selected].get_node("GroundingSolver")
	label.text += "\nPerspective | stride=%.3fm cadence=%.2fHz support=%s" % [support.stride_m, support.cadence_hz, support.last_rejection]
	label.text += "\nCtrl crawl / arrows look / O jaw / J or Shift+J local L/R / C dive / E surface (SIM) | stage=" + d.context.stage
	water_surface.position = Vector3(actors[selected].global_position.x, d.settings.swim_water_level_m, actors[selected].global_position.z)
	water_surface.visible = support.water_weight > 0
	var water_color: Color = d.settings.swim_surface_color
	water_color.a *= support.water_weight
	water_surface.material_override.albedo_color = water_color
