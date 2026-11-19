extends Node3D
## A level instance runs only the original weak-enemy decisions and the new body.
const Setup = preload("res://scripts/animal/tegu_actor_setup.gd")
const Actor = preload("res://scenes/tests/animal_actor.tscn")
const Target = preload("res://scripts/animal/bite_target.gd")
@export var config: AnimalLabConfig = preload("res://resources/animal/lab_config.tres")
@export var water: AnimalWaterSettings = preload("res://resources/animal/p07_water_settings.tres")
@export var review_scales := Vector3(1, 0.8, 1.2)
var level
var ai
var actors: Array[AnimalActor] = []
var selected := 0
var tick := 0
var clip_index := 0
var clips: Array
var target: Node3D
var camera := Camera3D.new()
var label := Label.new()
var gateway = preload("res://scripts/animal/lab_input_gateway.gd").new()
var bridge = preload("res://scripts/animal/bite_event_bridge.gd").new()

func _ready() -> void:
	level = load("res://scenes/main.tscn").instantiate()
	# This lab owns its injected water and its independently reviewed settings.
	level.use_mother_p07_water = false
	level.use_mother_p13_pose = false
	level.use_tegu_p10 = false
	var input = level.get_node("InputGateway")
	input.start_live = false
	input.pose.port = 0
	level.get_node("EnemyPlaceholder").set_script(preload("res://scripts/animal/tegu_ai_port.gd"))
	add_child(level)
	level.set_physics_process(false)
	level.set_process_unhandled_key_input(false)
	input.set_process_unhandled_key_input(false)
	level.get_node("CameraRig").set_physics_process(false)
	level.get_node("DebugOverlay").hide()
	level.get_node("ObjectiveUI").hide()
	level.feedback.adapter = null
	ai = level.enemy
	_bind_map_water()
	ai.enemy_removed.disconnect(level._on_enemy_removed.bind(ai))
	ai.enemy_removed.connect(_on_removed)
	for index in range(3):
		var body: AnimalActor = Actor.instantiate()
		Setup.configure(body, config.profiles[2], water, ai.flee_speed, deg_to_rad(ai.movement_turn_degrees_per_second))
		body.collision_layer = config.actor_layer
		body.collision_mask = ai.obstacle_mask | config.actor_layer
		body.position = ai.spawn + Vector3.RIGHT * (index * body.profile.body_length_m * 2)
		var heading: Vector3 = ai.patrol_points[1] - ai.spawn
		body.rotation.y = atan2(-heading.x, -heading.z) + TAU * index / 3.0
		add_child(body)
		var driver = body.get_node("AnimationDriver")
		driver.build(body)
		if driver.available:
			driver.loader.model.scale *= review_scales[index]
			preload("res://scripts/animal/jaguar_hurt_regions.gd").new().attach(body, driver.loader.skeleton, config.target_layer)
		actors.append(body)
	ai.bind(actors[0])
	for index in [1, 2]:
		actors[index].adapter.set_control_owner(&"Player")
	var port = actors[0].get_node("CombatAdapter")
	port.set_script(preload("res://scripts/animal/tegu_combat.gd"))
	port.settings = load("res://resources/animal/p10_bite_settings.tres")
	port.configure(actors[0])
	port.lunge_started.connect(bridge.bind_identity)
	port.resolver.attack_resolved.connect(_on_attack_resolved)
	_build_target(port)
	clips = Setup.animation_set.gait_metadata.native_clips.keys()
	add_child(camera)
	camera.current = true
	add_child(gateway)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(label)
	label.position = Vector2(16, 16)
	reset()

func _bind_map_water() -> void:
	var plane: MeshInstance3D = level.get_node("TerrainRoot/Water/FloodWater_NoCollision")
	var volume := AnimalWaterVolume.new()
	volume.settings = water
	volume.bottom_mask = ai.obstacle_mask
	volume.size_m = (plane.mesh as PlaneMesh).size
	add_child(volume)
	volume.global_transform = plane.global_transform

func _build_target(port) -> void:
	target = Target.new()
	target.active_in_level = false
	add_child(target)
	var area := Area3D.new()
	area.collision_layer = port.settings.hurtbox_mask
	area.collision_mask = 0
	target.add_child(area)
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = port.settings.target_radius_m
	area.add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = SphereMesh.new()
	mesh.mesh.radius = port.settings.target_radius_m
	mesh.mesh.height = port.settings.target_radius_m * 2
	area.add_child(mesh)
	target.hide()
	port.register_target(target, [area], target.actor_id, target.spawn_generation)

func _on_attack_resolved(result: Dictionary) -> void:
	bridge.consume(result, actors[0].get_node("CombatAdapter").identity)
	target.active_in_level = false

func reset() -> void:
	level.reset_loop()
	for body in actors:
		body.show()
		if body != actors[0]:
			body.reset_actor()
	bridge.bind_identity(actors[0].identity())
	target.active_in_level = false
	target.hide()
	level.director.start_level()
	level.director.finish_learning(true)

func _on_removed(reason: String) -> void:
	if reason == "killed":
		level._on_weak_resolved(ai, "killed")
	level._record_weak_event("enemy_removed:" + reason, ai)

func _physics_process(dt: float) -> void:
	tick += 1
	var input: AnimalIntent = gateway.read_intent()
	if selected == 0:
		level.mother.advance({"forward": input.forward, "turn": input.turn, "side": input.side}, dt)
	ai.drive(level.offspring, dt, tick)
	for index in [1, 2]:
		var body := actors[index]
		if selected == index:
			input.sprint = false
			body.adapter.submit(input)
		body.advance(dt, tick)
	var focus := actors[selected].global_position
	camera.position = focus + Vector3(2.6, 1.4, 2.8)
	camera.look_at(focus)
	var driver = actors[selected].get_node("AnimationDriver")
	label.text = "P10 | TAB select | WASD move | N approach | U abandon | K hurt/death | R reset\n"
	label.text += "C choose clip | Enter preview (2/3) | Space target + short lunge (1)\n"
	label.text += "%d/3  %s   %s   %s\n%s" % [selected + 1, clips[clip_index], driver.clip, ai.route_reason, ai.debug_text()]

func test_lunge() -> bool:
	var body := actors[0]
	var port = body.get_node("CombatAdapter")
	var swimming := body.state.locomotion == &"SurfaceSwim"
	if not port.request_lunge():
		return false
	target.global_position = body.to_global(body.profile.attack_profile.trajectory_for(swimming)[-1] + port.mouth_offset(swimming))
	target.active_in_level = true
	target.show()
	target.force_update_transform()
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.physical_keycode:
		KEY_TAB: selected = (selected + 1) % actors.size()
		KEY_C: clip_index = (clip_index + 1) % clips.size()
		KEY_ENTER:
			if selected != 0:
				var driver = actors[selected].get_node("AnimationDriver")
				if clips[clip_index] == "death":
					actors[selected].state.life = &"Dead"
				else:
					driver.request(StringName(clips[clip_index]), true)
		KEY_SPACE:
			if selected == 0:
				test_lunge()
		KEY_N: ai.start_approach(true)
		KEY_U: ai.debug_flee()
		KEY_K: ai.receive_attack({"attacker_id": actors[0].get_instance_id(), "attack_id": tick + 1})
		KEY_R: reset()
