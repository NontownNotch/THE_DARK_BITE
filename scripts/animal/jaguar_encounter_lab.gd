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
var _visual_dry_y := 0.0

func _ready() -> void:
	level = load("res://scenes/main.tscn").instantiate()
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
	var model: Node3D = animation.loader.model
	_visual_dry_y = model.position.y
	var visible := AABB()
	var sampled := false
	var mother: Node3D = level.mother
	var to_mother := mother.global_transform.affine_inverse()
	for mesh: MeshInstance3D in mother.get_node("VisualRoot").find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh != null and mesh.is_visible_in_tree():
			var bounds: AABB = (to_mother * mesh.global_transform) * mesh.get_aabb()
			visible = visible.merge(bounds) if sampled else bounds
			sampled = true
	var metadata: Dictionary = body.profile.animation_set.gait_metadata
	var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://" + str(metadata.rig_report)))
	var rest_bounds: Array = report.diagnostic_samples[0].blender_xyz_bounds_m
	var jaguar_length := float(rest_bounds[1][1]) - float(rest_bounds[1][0])
	if not sampled or visible.size.z <= 0.0 or jaguar_length <= 0.0:
		return
	mother_visible_length_m = visible.size.z
	jaguar_display_scale = mother_visible_length_m * float(metadata.encounter_mother_length_ratio) / jaguar_length
	model.scale = Vector3.ONE * jaguar_display_scale
	_visual_dry_y -= float(rest_bounds[2][0]) * jaguar_display_scale
	model.position.y = _visual_dry_y

func _update_display_waterline(animation: Node) -> void:
	if not animation.available:
		return
	var model: Node3D = animation.loader.model
	var probe: AnimalWaterProbe = body.get_node("WaterProbe")
	var pivot := body.profile.body_size_m.y * probe.settings.float_fraction
	model.position.y = _visual_dry_y + (1.0 - jaguar_display_scale) * pivot * probe.water_weight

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
