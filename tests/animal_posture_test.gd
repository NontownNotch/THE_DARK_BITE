extends SceneTree
var checks := 0
var failures := 0
var tick := 0
var lab
var actor: AnimalActor
var driver
var support
var sk: Skeleton3D

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("P06_POSTURE_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func step(forward := 0.0, sprint := false) -> void:
	tick += 1
	var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
	intent.legacy = true
	intent.forward = forward
	intent.sprint = sprint
	lab.apply_walk_policy(actor, intent)
	actor.adapter.submit(intent)
	actor.advance(1.0 / 60.0, tick)

func point(name: String) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(name)).origin

func bend() -> float:
	var forward := -actor.global_basis.z
	var front := point("head") - point("pelvis")
	front.y = 0
	return forward.signed_angle_to(front.normalized(), Vector3.UP)

func run() -> void:
	lab = load("res://scenes/tests/animal_animation_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	actor = lab.actors[0]
	# The swim assertions below use their own capability, not the editor profile.
	actor.profile = actor.profile.duplicate() as AnimalProfile
	if not "swim" in actor.profile.capabilities:
		actor.profile.capabilities.append("swim")
	driver = actor.get_node("AnimationDriver")
	support = actor.get_node("GroundingSolver")
	sk = driver.loader.skeleton
	check(driver.available and support.available, "valid rig and graph")
	for frame in range(40):
		step()
		await physics_frame
	var max_hip_difference := 0.0
	var max_ik_error := 0.0
	for frame in range(60):
		step(1.0)
		var front_y := (point("upperarm.L").y + point("upperarm.R").y) / 2
		var rear_y := (point("thigh.L").y + point("thigh.R").y) / 2
		max_hip_difference = maxf(max_hip_difference, absf(front_y - rear_y))
		for foot: Dictionary in support.contact.values():
			max_ik_error = maxf(max_ik_error, float(foot.error_m))
		await physics_frame
	check(absf(actor.motor.actual_velocity_mps.length() - driver.settings.walk_speed_mps) < 0.01, "normal walk uses lower requested speed")
	check(support.cadence_hz < 2.5, "walk cadence below previous preferred2.5Hz and original10.696Hz")
	check(max_hip_difference < 0.005, "front/rear limb attachment heights aligned during walk")
	check(max_ik_error < 0.005, "walking paw support remains reachable")
	print("WALK_POSTURE speed=", actor.motor.actual_velocity_mps.length(), " cadence=", support.cadence_hz, " max_hip_difference_m=", max_hip_difference, " max_paw_error_m=", max_ik_error)
	for frame in range(30):
		step(-1.0)
		await physics_frame
	check(absf(actor.motor.actual_velocity_mps.length() - driver.settings.walk_speed_mps) < 0.01, "reverse walking has same lower walk speed")
	actor.reset_actor()
	step(1.0, true)
	check(absf(actor.motor.actual_velocity_mps.length() - 5.0 / 0.35) < 0.02, "original Shift short burst speed preserved")
	actor.reset_actor()
	driver.simulated_water = &"SurfaceSwim"
	for frame in range(30):
		step()
		await physics_frame
	check(is_equal_approx(support.water_weight, 1.0), "surface pose transition completes")
	check(driver.loader.model.basis.is_equal_approx(support._swim_basis), "body surface basis preserved while head alone lifts")
	check(absf(support.head_alignment.tip_world().y - driver.settings.swim_water_level_m) < 0.0001, "snout tip matches waterline after head-only correction")
	lab.paused = true
	lab._physics_process(1.0 / 60.0)
	check(lab.water_surface.visible and is_equal_approx(lab.water_surface.position.y, driver.settings.swim_water_level_m), "visible SIM water surface at configured level")
	step(1.0)
	check(absf(actor.motor.actual_velocity_mps.length() - 4.5) < 0.02, "swim translation retains previous4.5m/s")
	check(driver.swim_speed_weight > 0 and driver.swim_speed_weight < 1, "idle to swim has intermediate blend")
	for frame in range(25):
		step(1.0)
		await physics_frame
	check(is_equal_approx(driver.swim_speed_weight, 1.0), "swim movement blend settles")
	var time_before: float = driver._ambient_time_s
	step()
	check(driver.swim_speed_weight > 0 and driver.swim_speed_weight < 1, "swim to idle has intermediate blend")
	check(driver._ambient_time_s > time_before, "swim phase does not restart when stopping")
	for mode in [&"Wade", &"Dive", &"Airborne", &"BankTransition"]:
		driver.simulated_water = mode
		var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
		intent.legacy = true
		intent.forward = 1
		lab.apply_walk_policy(actor, intent)
		check(intent.forward == 1.0, "other state speed request unchanged " + str(mode))
	driver.simulated_water = &"SurfaceSwim"
	driver.snapshot = {"actual_velocity_mps": Vector3.FORWARD, "grounded": true}
	actor.motor.angular_velocity_radps = 0.8
	driver.sample(actor, 1.0 / 60.0)
	check(driver.swim_turn_weight > 0 and driver.swim_turn_weight < 0.8, "turn bend also blends progressively")
	driver.sample(actor, driver.settings.swim_blend_s)
	support.sample(actor, driver.settings.swim_blend_s)
	var left_bend := bend()
	actor.motor.angular_velocity_radps = -0.8
	driver.sample(actor, driver.settings.swim_blend_s)
	driver.sample(actor, driver.settings.swim_blend_s)
	support.sample(actor, driver.settings.swim_blend_s)
	var right_bend := bend()
	check(left_bend > deg_to_rad(8), "upper body visibly bends left")
	check(right_bend < -deg_to_rad(8), "upper body visibly bends right")
	check(driver.loader.model.basis.is_equal_approx(support._swim_basis), "body surface basis stays unchanged by head alignment during turn")
	print("SWIM_POSTURE head_y=", point("head").y, " tail_y=", point("tail_12").y, " left_rad=", left_bend, " right_rad=", right_bend)
	driver.tree.active = false
	var player: AnimationPlayer = driver.loader.player
	var spec: Dictionary = actor.profile.animation_set.gait_metadata.clips
	var max_error := 0.0
	for alias in ["swim_turn_L", "swim_turn_R"]:
		var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/animals/animations/p04/mother_%s_%s.json" % [alias, spec[alias].output_version]))
		player.play(alias)
		for phase in range(5):
			player.seek(phase / 4.0 * float(spec[alias].duration_s), true)
			for bone in range(sk.get_bone_count()):
				var actual: Vector3 = driver.loader.model.global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_pose(bone).origin
				var ref: Array = report.reference_heads_godot_m[phase][sk.get_bone_name(bone)]
				max_error = maxf(max_error, actual.distance_to(Vector3(ref[0], ref[1], ref[2])))
	check(max_error < 0.001, "390 revised turn bone samples within1mm")
	print("TURN_ROUNDTRIP max_m=", max_error)
	print("P06_POSTURE_CHECKS=", checks, " FAILURES=", failures)
	lab.free()
	quit(1 if failures else 0)
