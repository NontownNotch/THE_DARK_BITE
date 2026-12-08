extends JaguarMotionAdapter
## Runs the native body while the original encounter keeps its attack clock.
const ActorScene = preload("res://scenes/tests/animal_actor.tscn")
const ProfileFactory = preload("res://scripts/animal/jaguar_animation_lab.gd")
const LabProfiles = preload("res://resources/animal/lab_config.tres")
var _tick := 0
var _driver
var _opening_goal: Variant
var _swim_speed_mps := 0.0
var _land_move_speed_mps := 0.0
var _water_defaults: AnimalWaterSettings
var display = preload("res://scripts/animal/jaguar_encounter_display.gd").new()

static func _make_body(water: AnimalWaterSettings) -> AnimalActor:
	var profile: AnimalProfile = ProfileFactory.make_profile(LabProfiles)
	if profile.attack_profile == null or not profile.attack_profile.valid() or "swim" not in profile.capabilities:
		push_warning("Main Jaguar: invalid P09 action or swim profile. Using legacy motion.")
		return null
	var native_body: AnimalActor = ActorScene.instantiate()
	native_body.name = "JaguarBody"
	native_body.top_level = true
	native_body.profile = profile
	native_body.collision_layer = 0
	native_body.collision_mask = 0
	native_body.get_node("AnimationDriver").set_script(preload("res://scripts/animal/skeletal_animation_driver.gd"))
	native_body.get_node("GroundingSolver").set_script(preload("res://scripts/animal/native_gait_support.gd"))
	var settings := water.duplicate() as AnimalWaterSettings
	settings.speed_mps = float(profile.animation_set.gait_metadata.native_clips.swim.reference_speed_mps)
	var motor := native_body.get_node("AnimalMotor")
	motor.avoidance.free()
	motor.set_script(preload("res://scripts/animal/water_motor.gd"))
	motor.settings = settings
	var probe := native_body.get_node("WaterProbe")
	probe.set_script(preload("res://scripts/animal/water_probe.gd"))
	probe.settings = settings
	return native_body


static func prepare_body(parent: Node, water: AnimalWaterSettings, clips: AnimationLibrary) -> AnimalActor:
	var native_body := _make_body(water)
	if native_body == null:
		return null
	native_body.hide()
	parent.add_child(native_body)
	var driver = native_body.get_node("AnimationDriver")
	driver.prepared_clips = clips
	driver.build(native_body)
	if not driver.available:
		native_body.queue_free()
		return null
	driver.tree.advance(0.0)
	return native_body


func install(ai, water: AnimalWaterSettings, prepared_body: AnimalActor = null) -> bool:
	var native_body := prepared_body if prepared_body != null else _make_body(water)
	if native_body == null:
		return false
	native_body.collision_mask = ai.motion.routes.obstacle_mask
	var opening_zone = ai.territory.get_zone("F")
	var spawn: Vector3 = ai.motion.home
	var yaw := 0.0
	if ai.guard_port != null:
		spawn = ai.global_position
		yaw = ai.rotation.y
	elif opening_zone != null and not opening_zone.observation_anchors.is_empty() and not opening_zone.scent_anchors.is_empty():
		spawn = ai.territory.ground(opening_zone.observation_anchors[0])
		_opening_goal = ai.territory.ground(opening_zone.scent_anchors[0])
		yaw = atan2(spawn.x - _opening_goal.x, spawn.z - _opening_goal.z)
	spawn.y += native_body.profile.body_size_m.y / 2 - ai.motion.routes.jaguar_height
	var pose := Transform3D(Basis(Vector3.UP, yaw), spawn)
	_driver = native_body.get_node("AnimationDriver")
	if prepared_body != null:
		native_body.reparent(ai)
		native_body.spawn_pose = pose
		native_body.motor.reset_pose(native_body, pose)
		native_body.motor.avoidance.bind(native_body, native_body.profile)
		native_body.show()
	else:
		native_body.transform = pose
		ai.add_child(native_body)
		_driver.build(native_body)
	if not _driver.available:
		native_body.queue_free()
		return false
	bind(native_body, ai, ai.motion.routes, ai.motion.nest, ai.territory.allowed)
	_swim_speed_mps = native_body.motor.settings.speed_mps
	_land_move_speed_mps = native_body.motor.avoidance.move_speed
	_water_defaults = water
	return true

func reset_body() -> void:
	body.reset_actor()
	clear_request()
	sync_proxy()

func start_opening_patrol(ai) -> void:
	if _opening_goal == null:
		return
	var path: Dictionary = ai.territory.request_path(ai.global_position, _opening_goal)
	if path.ok and not path.points.is_empty():
		ai.routine._start_path(path.points, "SCENT_CHECK")

func start_step(ai) -> void:
	begin_ai_tick()
	crouch_requested = ai.encounter.state == "STALK_MOTHER" or ai.routine.state == "STALK"
	if ai.guard_port != null:
		var swim_speed := _swim_speed_mps
		var land_move_speed := _land_move_speed_mps
		if ai.encounter.state == "GUARD_WITHDRAW":
			swim_speed = ai.guard_port.withdrawal_speed_mps()
			land_move_speed = swim_speed / body.motor.avoidance.forward_speed_multiplier
		var pace := swim_speed / _swim_speed_mps
		var water: AnimalWaterSettings = body.motor.settings
		water.speed_mps = swim_speed
		# Match the faster swim to tighter turns and braking at route points.
		water.turn_speed_radps = _water_defaults.turn_speed_radps * pace
		water.lateral_damping_per_s = _water_defaults.lateral_damping_per_s * pace
		water.turn_accel_radps2 = _water_defaults.turn_accel_radps2 * pace * pace
		water.acceleration_mps2 = _water_defaults.acceleration_mps2 * pace * pace
		body.motor.avoidance.move_speed = land_move_speed

func bind_display(mother: Node3D, visual: Node3D) -> void:
	display.configure(body, _driver, mother, visual)

func bind_display_length(mother_length_m: float) -> void:
	display.configure_length(_driver.loader.model, body.profile.animation_set.gait_metadata, mother_length_m)

func navigation_point(point: Vector3) -> Vector3:
	# Old territory routes expect their own terrain height, even when only
	# one end of a pursuit is in water or the native body stands on a slope.
	return routes._surface(point)

func finish_step(ai, delta: float) -> void:
	finish_ai_tick(delta)
	_driver.follow_encounter_bite(ai.attack)
	body.motor.set("allow_blocked_turn_translation", ai.guard_port != null and _submitted)
	_tick += 1
	body.advance(delta, _tick, ai.encounter.state == "HURT")
	display.sample(body, _driver)
	record_feedback()

func on_stealth_hit(_count: int) -> void:
	if not actor.active_in_level:
		body.state.life = &"Dead"
	elif actor.guard_port != null and body.state.locomotion in [&"SurfaceSwim", &"Wade", &"BankTransition"]:
		# The native full-body hurt clip is authored for ground locomotion.
		_driver.local_hurt("L")
	else:
		_driver.request(&"hurt_L", true)
