extends Node3D
## P09 actual shared Motor/Tree consumer; no legacy AI or production migration.
var actor: AnimalActor
var tick := 0
var selected := 0
var names: Array = []
var label := Label.new()
var camera := Camera3D.new()
var gateway = preload("res://scripts/animal/lab_input_gateway.gd").new()
var bite := false
var released := false
var combat = preload("res://scripts/animal/jaguar_lab_combat.gd").new()
var ai_motion := JaguarMotionAdapter.new()
var ai_proxy := Node3D.new()
var ai_routine = preload("res://scripts/level01/jaguar_routine.gd").new()
var ai_enabled := false

static func make_profile(config: AnimalLabConfig) -> AnimalProfile:
	var profile: AnimalProfile = config.profiles[1].duplicate()
	profile.animation_set = load("res://resources/animal/jaguar_p09_v1.tres")
	profile.attack_profile = profile.animation_set.attack_profile
	profile.rig_map = load("res://assets/models/animals/jaguar/p09/jaguar_native_review_v3.rig.tres")
	profile.capabilities = profile.capabilities.duplicate()
	if profile.capabilities.is_empty():
		profile.capabilities = PackedStringArray(["walk", "run", "swim", "bite", "pounce"])
	if not "crawl" in profile.capabilities:
		profile.capabilities.append("crawl") # Shared low-stance semantic, actual clip = stalk.
	return profile

func _ready() -> void:
	var config: AnimalLabConfig = load("res://resources/animal/lab_config.tres")
	var profile := make_profile(config)
	names = profile.animation_set.gait_metadata.native_clips.keys()
	actor = load("res://scenes/tests/animal_actor.tscn").instantiate()
	actor.profile = profile
	actor.position.y = profile.body_size_m.y / 2
	actor.collision_layer = config.actor_layer
	actor.collision_mask = config.world_layer | config.actor_layer
	actor.get_node("AnimationDriver").set_script(preload("res://scripts/animal/skeletal_animation_driver.gd"))
	actor.get_node("GroundingSolver").set_script(preload("res://scripts/animal/native_gait_support.gd"))
	add_child(actor)
	actor.adapter.set_control_owner(&"Player")
	driver().build(actor)
	var floor_body := StaticBody3D.new()
	floor_body.collision_layer = config.world_layer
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
	add_child(floor_body)
	add_child(combat)
	combat.configure(actor)
	add_child(ai_proxy)
	add_child(ai_motion)
	ai_motion.bind(actor, ai_proxy)
	add_child(ai_routine)
	ai_routine.actor = ai_proxy
	ai_routine.motion = ai_motion
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = driver().settings.preview_sun_degrees
	add_child(sun)
	camera.position = Vector3(3, 1.5, 3)
	add_child(camera)
	camera.look_at(Vector3(0, 0.4, 0))
	camera.current = true
	gateway.legacy_mode = false
	gateway.camera = camera
	add_child(gateway)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	label.position = Vector2(16, 16)
	canvas.add_child(label)

func driver():
	return actor.get_node("AnimationDriver")

func _physics_process(dt: float) -> void:
	tick += 1
	var intent: AnimalIntent = gateway.read_intent()
	intent.crouch = Input.is_physical_key_pressed(KEY_CTRL)
	var aliases: Dictionary = driver().animation_set.gait_metadata.clips
	var spec: Dictionary = aliases.crawl if intent.crouch else aliases.burst if intent.sprint else aliases.low_walk
	var full_speed: float = actor.motor.avoidance.move_speed * actor.motor.avoidance.forward_speed_multiplier
	intent.move_world *= minf(1, float(spec.reference_speed_mps) / full_speed)
	intent.sprint = false # Requested run speed, not the old Mother's burst action.
	if bite:
		combat.request()
	bite = false
	released = false
	if ai_enabled:
		ai_motion.sync_proxy()
		if ai_routine.state in ["TRAVEL", "STALK"]:
			ai_routine._travel(dt)
	else:
		actor.adapter.submit(intent)
	actor.advance(dt, tick)
	ai_motion.record_feedback()
	label.text = "P09 Jaguar shared Motor/Tree | %s %.2fs | %s\nWASD / Shift run / Ctrl stalk / SPACE pounce / R reset\nTAB %s / ENTER preview / H hurt / K death / V SIM swim / N Routine fixture\nhits=%s | AI=%s %s | visual + terrain IK + full production AI UNVERIFIED" % [driver().clock.alias, actor.state.action_time_s, combat.rejection, names[selected], combat.target.accepted_hits, ai_enabled, ai_motion.reason]

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or event.echo:
		return
	if event.physical_keycode == KEY_SPACE:
		bite = event.pressed
		released = not event.pressed
	if not event.pressed:
		return
	match event.physical_keycode:
		KEY_TAB: selected = (selected + 1) % names.size()
		KEY_ENTER:
			if names[selected] == "death":
				actor.state.life = &"Dead"
			elif StringName(names[selected]) == actor.profile.attack_profile.action_id:
				combat.request()
			else:
				driver().request(StringName(names[selected]), true)
		KEY_H: driver().request(&"hurt_L", true)
		KEY_K: actor.state.life = &"Dead"
		KEY_R:
			actor.reset_actor()
			gateway.release_input()
			bite = false
			released = false
			ai_motion.clear_request()
		KEY_N:
			ai_enabled = not ai_enabled
			actor.release_control()
			actor.adapter.set_control_owner(&"AI" if ai_enabled else &"Player")
			ai_motion.clear_request()
			if ai_enabled:
				var config: AnimalLabConfig = load("res://resources/animal/lab_config.tres")
				var endpoint: Vector3 = config.target_positions_m[1]
				endpoint.y = actor.global_position.y
				ai_motion.points = PackedVector3Array([endpoint])
				ai_motion._index = 0
				ai_routine._clue = true
				ai_routine._arrival_action = "OBSERVE"
				ai_routine.state = "STALK"
		KEY_V:
			actor.release_control()
			driver().simulated_water = &"SurfaceSwim" if driver().simulated_water == &"Ground" else &"Ground"

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(actor):
		gateway.release_input()
		actor.release_control()
		bite = false
		released = false
