extends Node3D
const ActorScene = preload("res://scenes/tests/animal_actor.tscn")
@export var config: AnimalLabConfig
var actors: Array[AnimalActor] = []
var selected: int = 0
var paused := false
var tick: int = 0
var collision_debug := false
var panel := Label.new()
@onready var gateway = $LabInputGateway

func _ready() -> void:
	build_ui()
	if not config.enabled:
		panel.text = "AnimalLab feature OFF; production unchanged."
		set_physics_process(false)
		return
	assert(config.profiles.size() == 3 and config.spawn_points_m.size() == 6)
	build_fixtures()
	for index in range(config.spawn_points_m.size()):
		spawn_actor(index)
	actors[0].adapter.set_control_owner(&"Player")
	var camera := Camera3D.new()
	add_child(camera)
	camera.position = config.camera_position_m
	camera.look_at(config.camera_target_m)
	camera.fov = config.camera_fov_degrees
	camera.current = true
	update_panel()

func spawn_actor(index: int) -> void:
	var actor: AnimalActor = ActorScene.instantiate()
	actor.name = "Animal_%s" % index
	actor.profile = config.profiles[index / 2]
	actor.position = config.spawn_points_m[index]
	actor.collision_layer = config.actor_layer
	actor.collision_mask = config.world_layer | config.actor_layer
	add_child(actor)
	if index == actors.size():
		actors.append(actor)
	else:
		actors[index] = actor
	actor.get_node("VisualRoot").collision_preview.visible = collision_debug
	var marker := Marker3D.new()
	marker.name = "Spawn_%s" % index
	marker.position = config.spawn_points_m[index]
	if not has_node(NodePath(marker.name)):
		add_child(marker)
	else:
		marker.free()

func select_actor(index: int) -> void:
	if actors.is_empty():
		return
	gateway.release_input()
	actors[selected].release_control()
	actors[selected].adapter.set_control_owner(&"AI")
	selected = wrapi(index, 0, actors.size())
	actors[selected].release_control()
	actors[selected].adapter.set_control_owner(&"Player")

func toggle_owner() -> void:
	if actors.is_empty():
		return
	gateway.release_input()
	var actor := actors[selected]
	actor.release_control()
	actor.adapter.set_control_owner(&"AI" if actor.adapter.owner_mode == &"Player" else &"Player")

func reset_selected() -> void:
	if not actors.is_empty():
		gateway.release_input()
		actors[selected].reset_actor()

func respawn_selected() -> void:
	if actors.is_empty():
		return
	gateway.release_input()
	var old := actors[selected]
	var mode: StringName = old.adapter.owner_mode
	old.release_control()
	remove_child(old)
	old.queue_free()
	spawn_actor(selected)
	actors[selected].adapter.set_control_owner(mode)

func toggle_pause() -> void:
	gateway.release_input()
	paused = not paused

func toggle_debug() -> void:
	collision_debug = not collision_debug
	for actor in actors:
		actor.get_node("VisualRoot").collision_preview.visible = collision_debug

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(gateway):
		gateway.release_input()
		for actor in actors:
			actor.release_control()

func _physics_process(delta: float) -> void:
	if not paused:
		tick += 1
		for actor in actors:
			var intent: AnimalIntent = gateway.read_intent() if actor.adapter.owner_mode == &"Player" else AnimalIntent.create(Vector2.ZERO, &"AI")
			actor.adapter.submit(intent)
			actor.advance(delta, tick)
	update_panel()

func build_fixtures() -> void:
	assert(config.fixture_names.size() == config.fixture_sizes_m.size())
	assert(config.fixture_names.size() == config.fixture_positions_m.size())
	for index in range(config.fixture_names.size()):
		var body := StaticBody3D.new()
		body.name = config.fixture_names[index]
		body.collision_layer = config.world_layer
		body.collision_mask = config.actor_layer
		add_child(body)
		body.position = config.fixture_positions_m[index]
		if body.name == &"Ramp":
			body.rotation.z = config.ramp_angle_rad
		add_box(body, config.fixture_sizes_m[index], Color(0.12, 0.2, 0.22), true)
	for index in range(config.water_sizes_m.size()):
		var water := Node3D.new()
		water.name = "ShallowWater" if index == 0 else "DeepWater"
		add_child(water)
		water.position = config.water_positions_m[index]
		add_box(water, config.water_sizes_m[index], Color(0.02, 0.38, 0.48), false)
	for index in range(config.target_positions_m.size()):
		var target := StaticBody3D.new()
		target.name = "VisibleTarget" if index == 0 else "OccludedTarget"
		target.collision_layer = config.target_layer
		target.collision_mask = 0
		add_child(target)
		target.position = config.target_positions_m[index]
		add_box(target, config.target_size_m, Color(1, 0.2, 0.05), true)

func add_box(parent: Node3D, size_m: Vector3, tint: Color, solid: bool) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	mesh.mesh.size = size_m
	mesh.material_override = StandardMaterial3D.new()
	mesh.material_override.albedo_color = tint
	parent.add_child(mesh)
	if solid:
		var collision := CollisionShape3D.new()
		collision.shape = BoxShape3D.new()
		collision.shape.size = size_m
		parent.add_child(collision)

func build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var stack := VBoxContainer.new()
	canvas.add_child(stack)
	var controls := HBoxContainer.new()
	stack.add_child(controls)
	var buttons := {"Next actor/species": func(): select_actor(selected + 1), "Player / AI": toggle_owner,
		"Reset selected": reset_selected, "Respawn selected": respawn_selected,
		"Pause": toggle_pause, "Collision": toggle_debug}
	for caption in buttons:
		var button := Button.new()
		button.text = caption
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(buttons[caption])
		controls.add_child(button)
	stack.add_child(panel)

func update_panel() -> void:
	var lines := PackedStringArray(["P01 PLACEHOLDER | WASD normalized intent | Motor/AI behavior/water/combat/animation pending",
		"Tick %s / paused %s | Layers world=6 actor=7 target=8 | Collision toggle shows logical boxes" % [tick, paused]])
	for index in range(actors.size()):
		var a := actors[index]
		lines.append("%s %s %s [%s] id=%s gen=%s attack=%s interaction=%s peer=%s" % [">" if index == selected else " ", index, a.profile.species_id, a.adapter.owner_mode, a.actor_id, a.spawn_generation, a.state.attack_id, a.state.interaction_id, a.state.interaction_peer])
		lines.append("desired=%s actual=%s yaw=%.2f life=%s locomotion=%s action=%s time=%.3fs reject=%s" % [a.motor.desired_velocity_mps, a.motor.actual_velocity_mps, a.rotation.y, a.state.life, a.state.locomotion, a.state.action, a.state.action_time_s, a.last_rejection])
	lines.append("Skeleton=0 PLACEHOLDER / clip=none / grounded=UNVERIFIED / immersion=UNVERIFIED / collision=profile.body_size_m")
	panel.text = "\n".join(lines)
