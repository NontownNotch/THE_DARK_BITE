extends SceneTree
var checks := 0
var failures := 0
var lab
var actor: AnimalActor
var driver
var support
var tick := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("P06_FEEDBACK_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func step(forward := 0.0, dt := 1.0 / 60.0) -> void:
	tick += 1
	var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
	intent.legacy = true
	intent.forward = forward
	actor.adapter.submit(intent)
	actor.advance(dt, tick)

func run() -> void:
	lab = load("res://scenes/tests/animal_animation_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	actor = lab.actors[0]
	driver = actor.get_node("AnimationDriver")
	support = actor.get_node("GroundingSolver")
	await physics_frame
	check(driver.available and support.available, "valid graph, paths, masks and limb chains")
	check(lab.camera.projection == Camera3D.PROJECTION_PERSPECTIVE, "requested perspective projection")
	var camera_position: Vector3 = lab.camera.position
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	lab.camera._unhandled_input(wheel)
	check(lab.camera.position.distance_to(lab.camera.focus) < camera_position.distance_to(lab.camera.focus), "wheel zoom changes perspective distance")
	check(actor.profile.main_movement_overrides.is_empty() and actor.motor.avoidance.move_speed == 3.0, "production movement defaults retained")
	var strides: Array[float] = []
	var frequencies: Array[float] = []
	for speed in [0.2, 0.6, 1.2, 2.4, 4.5]:
		support.advance_motion(speed, speed, 0, 0.05)
		strides.append(support.stride_m)
		frequencies.append(support.cadence_hz)
		check(absf(support.stride_m * support.cadence_hz - speed) < 0.00001, "stride times cadence matches %.1fm/s" % speed)
		check(support.stride_m <= support.max_stride_m + 0.00001, "stride respects measured limb reach")
	check(strides[0] < strides[-1] and frequencies[0] < frequencies[-1], "both stride and cadence adapt across speeds")
	print("ADAPTIVE_GAIT max_stride_m=", support.max_stride_m, " strides=", strides, " Hz=", frequencies)
	for frame in range(45):
		step()
		await physics_frame
	var feet_height_ok := true
	for foot: Dictionary in support.contact.values():
		feet_height_ok = feet_height_ok and absf((foot.target as Vector3).y - driver.settings.foot_sole_clearance_m) < 0.002 and float(foot.error_m) < 0.005
	check(support.contact.size() == 4 and feet_height_ok, "four standing paws on actual floor within5mm IK error")
	var sk: Skeleton3D = driver.loader.skeleton
	var tail := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("tail_12")).origin
	check(tail.y > driver.settings.foot_sole_clearance_m, "tail is above paw contact plane")
	var previous: Dictionary = {}
	var locked_samples := 0
	var max_slip := 0.0
	var max_error := 0.0
	var speed_now := 0.0
	for frame in range(80):
		step(1.0)
		speed_now = actor.motor.actual_velocity_mps.length()
		for name in support.contact:
			var foot: Dictionary = support.contact[name]
			var actual := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(name)).origin
			max_error = maxf(max_error, actual.distance_to(foot.target))
			if foot.planted and previous.has(name) and previous[name].cycle == support._feet[name].cycle and previous[name].planted:
				max_slip = maxf(max_slip, actual.distance_to(previous[name].position))
				locked_samples += 1
			previous[name] = {"cycle": support._feet[name].cycle, "planted": foot.planted, "position": actual}
		await physics_frame
	check(absf(speed_now - 4.5) < 0.02, "actual normal speed remains4.5m/s")
	check(locked_samples > 0 and max_slip < 0.005, "planted support feet remain world locked")
	check(max_error < 0.005, "moving foot targets reachable without stretching")
	print("GROUND_SUPPORT locks=", locked_samples, " max_slip_m=", max_slip, " max_target_error_m=", max_error)
	step()
	check(support.cadence_hz == 0 and support.stride_m == 0, "resolved stop stops stride and phase progression")
	check(driver.request(&"bite_snap"), "bite accepted")
	for frame in range(52):
		step()
	check(driver.clock.alias == &"" and is_equal_approx(driver.visual_action_time_s, 0.78), "fade keeps final visual action time instead of restarting at0")
	var spec: Dictionary = actor.profile.animation_set.gait_metadata.clips
	check(spec.bite_snap.reopen_after_bite == false, "P06 bite recovery cannot reopen jaw")
	check(spec.swim_turn_L.tail_rad > spec.swim_slow.tail_rad and spec.swim_turn_R.tail_rad > spec.swim_slow.tail_rad, "turn clips use larger lateral tail amplitude")
	check(float(spec.swim_slow.bone_curves.chest.amplitude_rad) > 0 and float(spec.swim_fast.bone_curves.chest.amplitude_rad) > float(spec.swim_slow.bone_curves.chest.amplitude_rad), "front body motion present and increases at faster swim")
	driver.simulated_water = &"SurfaceSwim"
	actor.motor.angular_velocity_radps = 0.8
	driver.snapshot = {"actual_velocity_mps": Vector3.FORWARD, "grounded": true}
	driver.sample(actor, 0.05)
	check(driver.tree.get("parameters/Base/SurfaceSwim/Turn/blend_position") < 0 and driver.tree.get("parameters/Base/SurfaceSwim/TurnWeight/blend_amount") > 0, "actual left turn consumes left-turn swim clip")
	actor.motor.angular_velocity_radps = -0.8
	driver.sample(actor, driver.settings.swim_blend_s)
	check(driver.tree.get("parameters/Base/SurfaceSwim/Turn/blend_position") > 0, "actual right turn consumes right-turn swim clip")
	# Verify raw revised clips against their offline Blender bone samples.
	driver.tree.active = false
	var player: AnimationPlayer = driver.loader.player
	var max_roundtrip := 0.0
	for alias in ["bite_snap", "swim_slow", "swim_fast", "swim_turn_L", "swim_turn_R"]:
		var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/animals/animations/p04/mother_%s_%s.json" % [alias, spec[alias].output_version]))
		var clip := player.get_animation(alias)
		check(absf(clip.length - float(spec[alias].duration_s)) < 0.001, "duration preserved " + alias)
		player.play(alias)
		for index in range(5):
			player.seek(index / 4.0 * clip.length, true)
			for bone in range(sk.get_bone_count()):
				var actual: Vector3 = driver.loader.model.global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_pose(bone).origin
				var ref: Array = report.reference_heads_godot_m[index][sk.get_bone_name(bone)]
				max_roundtrip = maxf(max_roundtrip, actual.distance_to(Vector3(ref[0], ref[1], ref[2])))
	check(max_roundtrip < 0.001, "five new clips:975 bone samples match Blender within1mm")
	player.play(&"bite_snap")
	player.seek(0.5, true)
	var closed := sk.get_bone_pose_rotation(sk.find_bone("jaw"))
	var last_angle := INF
	var monotonic := true
	for index in range(41):
		player.seek(0.78 * index / 40.0, true)
		var angle := sk.get_bone_pose_rotation(sk.find_bone("jaw")).angle_to(closed)
		monotonic = monotonic and angle <= last_angle + 0.001
		last_angle = angle
	check(monotonic and last_angle < 0.001, "single close with no second jaw opening across41 samples")
	print("REVISED_CLIP_ROUNDTRIP max_error_m=", max_roundtrip)
	print("P06_FEEDBACK_CHECKS=", checks, " FAILURES=", failures)
	lab.free()
	quit(1 if failures else 0)
