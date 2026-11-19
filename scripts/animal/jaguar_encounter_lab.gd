extends Node3D
## Instantiate the real level in isolation with an explicitly scheduled Jaguar.
const ProfileFactory = preload("res://scripts/animal/jaguar_animation_lab.gd")
var level
var ai
var body: AnimalActor
var motion: JaguarMotionAdapter
var hurt_regions: Dictionary
var tick := 0
var label := Label.new()
var gateway = preload("res://scripts/animal/lab_input_gateway.gd").new()
var _strike := false
var _reset := false
var _shore_test := false
var _walk_goal := Vector3.ZERO
var jaguar_display_scale := 1.0
var mother_visible_length_m := 0.0
var display = preload("res://scripts/animal/jaguar_encounter_display.gd").new()

func _ready() -> void:
	level = load("res://scenes/main.tscn").instantiate()
	level.use_jaguar_p09 = false
	level.use_tegu_p10 = false
	level.use_mother_motor = false
	level.use_mother_p06 = false
	level.use_mother_p07_water = false
	level.use_mother_p13_pose = false
	var input = level.get_node("InputGateway")
	input.start_live = false
	input.pose.port = 0
	add_child(level)
	level.set_physics_process(false)
	input.set_process_unhandled_key_input(false)
	level.feedback.adapter = null
	ai = level.jaguar
	ai.hide()
	var config: AnimalLabConfig = load("res://resources/animal/lab_config.tres")
	body = load("res://scenes/tests/animal_actor.tscn").instantiate()
	body.profile = ProfileFactory.make_profile(config)
	var territory_zone = ai.territory.get_zone("F")
	var spawn: Vector3 = ai.territory.ground(territory_zone.observation_anchors[0])
	_walk_goal = ai.territory.ground(territory_zone.scent_anchors[0])
	body.position = to_local(spawn)
	body.position.y += body.profile.body_size_m.y / 2 - level.mother.routes.jaguar_height
	body.rotation.y = atan2(spawn.x - _walk_goal.x, spawn.z - _walk_goal.z)
	body.collision_layer = config.actor_layer
	body.collision_mask = level.mother.routes.obstacle_mask
	_bind_water()
	body.get_node("AnimationDriver").set_script(preload("res://scripts/animal/skeletal_animation_driver.gd"))
	body.get_node("GroundingSolver").set_script(preload("res://scripts/animal/native_gait_support.gd"))
	add_child(body)
	var animation = body.get_node("AnimationDriver")
	animation.build(body)
	if animation.available:
		_match_mother_length(animation)
		hurt_regions = preload("res://scripts/animal/jaguar_hurt_regions.gd").new().attach(body, animation.loader.skeleton, config.target_layer)
	motion = JaguarMotionAdapter.new()
	add_child(motion)
	motion.bind(body, ai, level.mother.routes, level.offspring, ai.territory.allowed)
	ai.territory.path_projection = motion.navigation_point
	ai.motion = motion
	ai.routine.motion = motion
	motion.clear_request()
	start_walk_test()
	ai.stealth_hit_received.connect(_on_stealth_hit)
	ai.jaguar_killed.connect(func(): body.state.life = &"Dead")
	add_child(gateway)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	canvas.add_child(label)
	label.position = Vector2(16, 16)

func _match_mother_length(animation: Node) -> void:
	display.configure(body, animation, level.mother, level.mother.get_node("VisualRoot"))
	jaguar_display_scale = display.scale
	mother_visible_length_m = display.mother_length_m

func _update_display_waterline(animation: Node) -> void:
	if animation.available:
		display.sample(body, animation)

func _bind_water() -> void:
	var plane: MeshInstance3D = level.get_node("TerrainRoot/Water/FloodWater_NoCollision")
	var settings: AnimalWaterSettings = load("res://resources/animal/p07_water_settings.tres").duplicate()
	settings.speed_mps = float(body.profile.animation_set.gait_metadata.native_clips.swim.reference_speed_mps)
	var volume := AnimalWaterVolume.new()
	volume.settings = settings
	volume.bottom_mask = body.collision_mask
	volume.size_m = (plane.mesh as PlaneMesh).size
	add_child(volume)
	volume.global_transform = plane.global_transform
	var motor := body.get_node("AnimalMotor")
	motor.set_script(preload("res://scripts/animal/water_motor.gd"))
	motor.settings = settings
	var probe := body.get_node("WaterProbe")
	probe.set_script(preload("res://scripts/animal/water_probe.gd"))
	probe.settings = settings

func step_ai(delta: float) -> void:
	if _reset:
		reset_lab()
	if _shore_test:
		_shore_test = false
		start_shore_test()
	var input: AnimalIntent = gateway.read_intent()
	var previous: Vector3 = level.mother.global_position
	level.mother.advance({"forward": input.forward, "turn": input.turn,
		"side": input.side, "dash_pressed": false}, delta)
	var position: Vector3 = level.mother.global_position
	level.noise.sample(position, position.distance_to(previous) / delta, false, delta, 1.0, level.mother.get_instance_id())
	motion.begin_ai_tick()
	motion.crouch_requested = ai.encounter.state == "STALK_MOTHER" or ai.routine.state == "STALK"
	ai.advance(delta)
	motion.finish_ai_tick(delta)
	var animation := body.get_node("AnimationDriver")
	animation.follow_encounter_bite(ai.attack)
	tick += 1
	body.advance(delta, tick)
	_update_display_waterline(animation)
	motion.record_feedback()
	if _strike:
		level.combat.request_attack("normal")
		_strike = false
	level.combat.advance(delta, level.mother, [ai])
	label.text = "P09 Jaguar Encounter | WASD mother / Space attack / R reset / T shore route\n%s / %s / %s | speed %.2f m/s | %s | stealth %d/%d" % [
		ai.encounter.state, ai.routine.state, body.state.locomotion, body.motor.actual_velocity_mps.slide(Vector3.UP).length(),
		motion.reason, ai.health.stealth_hit_count, ai.health.required_hits]

func _physics_process(delta: float) -> void:
	step_ai(delta)

func reset_lab() -> void:
	_reset = false
	_shore_test = false
	_strike = false
	gateway.release_input()
	level.reset_loop()
	body.reset_actor()
	motion.clear_request()
	motion.sync_proxy()
	start_walk_test()

func start_walk_test() -> bool:
	if not ai.active_in_level or ai.is_chasing() or ai.encounter.state == "HURT":
		return false
	var path: Dictionary = ai.territory.request_path(ai.global_position, _walk_goal)
	motion.reason = path.reason
	if not path.ok:
		return false
	ai.routine._start_path(path.points, "SCENT_CHECK")
	return true

func start_shore_test() -> bool:
	if not ai.active_in_level or ai.is_chasing() or ai.encounter.state == "HURT":
		return false
	return ai.routine.begin_zone("E")

func _on_stealth_hit(count: int) -> void:
	if count < maxi(2, ai.health.required_hits):
		body.get_node("AnimationDriver").request(&"hurt_L", true)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			_strike = true
		elif event.physical_keycode == KEY_R:
			_reset = true
		elif event.physical_keycode == KEY_T:
			_shore_test = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		gateway.release_input()
		_strike = false
		_shore_test = false
