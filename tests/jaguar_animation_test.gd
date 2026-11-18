extends SceneTree
var checks := 0
var failures := 0
var lab
var actor: AnimalActor
var driver
var tick := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("P09_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func step(dt := 0.02) -> void:
	tick += 1
	actor.advance(dt, tick)

func reset_body() -> void:
	actor.reset_actor()
	driver.simulated_water = &"Ground"
	actor.adapter.set_control_owner(&"Player")
	step()

func wall(z: float) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = actor.collision_mask
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(4, 2, 0.4)
	body.position = Vector3(0, 1, z)
	body.add_child(shape)
	lab.add_child(body)
	return body

func run() -> void:
	lab = load("res://scenes/tests/jaguar_animation_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	actor = lab.actor
	driver = lab.driver()
	await physics_frame
	step()
	check(driver.available and driver.errors.is_empty(), "shared driver native rig build")
	check(driver.loader.missing.is_empty() and driver.loader.unsupported.size() == 3, "all required clips available; diving explicitly unsupported")
	if not driver.available:
		lab.free()
		quit(1)
		return
	var metadata: Dictionary = actor.profile.animation_set.gait_metadata
	check(metadata.native_clips.size() == 32, "native library includes two moving turns and the swim bite")
	check(driver.animation_set.clips.float_idle != driver.animation_set.clips.swim_fast, "resting float is separate from forward strokes")
	check(absf(driver.loader.player.get_animation(&"pounce").length - actor.profile.attack_profile.duration_seconds()) < 0.04, "pounce export agrees with authoritative profile clock")
	for i in range(3):
		var alias: String = ["pounce_takeoff", "pounce_air", "pounce_land"][i]
		check(absf(float(metadata.native_clips[alias].duration_s) - actor.profile.attack_profile.phases_seconds[i]) < 0.000001, "pounce segment agrees with profile")
	check(metadata.native_clips.run.foot_phase != metadata.native_clips.walk.foot_phase, "run has different foot phase")
	check(metadata.native_clips.run.spine_rad > metadata.native_clips.walk.spine_rad, "run spinal flexion")
	check(metadata.native_clips.stalk.height_m < metadata.native_clips.walk.height_m, "stalk low posture")
	check(not metadata.has("clips"), "shared source resource not mutated by alias resolution")
	var sk: Skeleton3D = driver.loader.skeleton
	var support = actor.get_node("GroundingSolver")
	var clips: Dictionary = metadata.native_clips
	check(clips.swim_bite.duration_s == clips.bite.duration_s and clips.swim_bite.markers_s == clips.bite.markers_s, "land and swim bite markers share the resolver timeline")
	var blend_index := 0
	for name in ["walk", "trot", "run"]:
		var reference: float = clips[name].reference_speed_mps
		support.advance_motion(reference, reference, 0, 0)
		check(is_equal_approx(support.blend_position, float(blend_index)), "actual reference speed selects " + name)
		check(is_equal_approx(support.cadence_hz * support.stride_m, reference), "stride and cadence transport at measured speed")
		blend_index += 1
	support.advance_motion(1.0, -0.01, 0, 0)
	check(support.blend_position >= 0 and is_zero_approx(support.cadence_hz), "lateral drift cannot select or advance reverse")
	support.advance_motion(1.0, -1.0, 0, 0)
	check(support.blend_position == -1.0 and support.active_clip == "reverse", "true backward movement selects reverse")
	var asset_forward: Vector3 = sk.to_global(sk.get_bone_global_rest(sk.find_bone(actor.profile.rig_map.bones.head)).origin) - sk.to_global(sk.get_bone_global_rest(sk.find_bone(actor.profile.rig_map.bones.pelvis)).origin)
	check(asset_forward.dot(-actor.global_basis.z) > 0.0, "native head faces along Motor forward")
	reset_body()
	driver.snapshot = {"actual_velocity_mps": Vector3.ZERO, "grounded": true}
	actor.motor.angular_velocity_radps = actor.profile.turn_speed_radps
	driver.sample(actor, 0.05)
	check(driver._ground_name == "TurnL" and driver.turn_phase > 0.0, "actual left angular velocity drives pivot and phase")
	var pivot_time: float = driver.turn_phase
	actor.motor.angular_velocity_radps = -actor.profile.turn_speed_radps
	driver.snapshot.actual_velocity_mps = -actor.global_basis.z * float(clips.walk.reference_speed_mps)
	driver.sample(actor, 0.05)
	check(driver._ground_name == "ArcR" and driver.turn_phase != pivot_time, "actual right angular and forward motion select moving turn")
	reset_body()
	var pelvis := sk.find_bone(actor.profile.rig_map.bones.pelvis)
	var pelvis_start := sk.to_global(sk.get_bone_global_pose(pelvis).origin)
	check(driver.request(&"bite"), "corrected bite is available through the current preview")
	step(float(clips.bite.markers_s.load))
	var loaded := sk.to_global(sk.get_bone_global_pose(pelvis).origin) - pelvis_start
	step(float(clips.bite.markers_s.close) - float(clips.bite.markers_s.load))
	var striking := sk.to_global(sk.get_bone_global_pose(pelvis).origin) - pelvis_start
	check(loaded.y < -0.05 and loaded.dot(-actor.global_basis.z) < 0.0, "full body loads down and back before bite")
	check(striking.dot(-actor.global_basis.z) > 0.05, "full body drives forward at closure")
	for name: String in metadata.native_clips:
		var spec: Dictionary = metadata.native_clips[name]
		check(driver.loader.has_clip(StringName(name)), "native clip available " + name)
		var animation: Animation = driver.loader.player.get_animation(StringName(name))
		check(absf(animation.length - float(spec.duration_s)) < 0.04, "native timing " + name)
		var changes := false
		for track in animation.get_track_count():
			if animation.track_get_key_count(track) < 2:
				continue
			var initial: Variant = animation.track_get_key_value(track, 0)
			for key in animation.track_get_key_count(track):
				var value: Variant = animation.track_get_key_value(track, key)
				if initial is Vector3 and (initial as Vector3).distance_to(value) > 0.0001:
					changes = true
				elif initial is Quaternion and (initial as Quaternion).angle_to(value) > 0.001:
					changes = true
			if spec.loop:
				var last: Variant = animation.track_get_key_value(track, animation.track_get_key_count(track) - 1)
				if initial is Vector3:
					check((initial as Vector3).distance_to(last) < 0.001, "loop position seam " + name)
				elif initial is Quaternion:
					check((initial as Quaternion).angle_to(last) < 0.002, "loop rotation seam " + name)
		check(changes, "not a static pose " + name)
		reset_body()
		check(driver.request(StringName(name), true), "request actual native clip " + name)
		step(float(spec.duration_s) * 0.4)
		check(sk.get_bone_global_pose(sk.find_bone(actor.profile.rig_map.bones.head)).is_finite(), "sampled actual Tree " + name)
	reset_body()
	var crouch := AnimalIntent.create(Vector2.ZERO, &"Player")
	crouch.crouch = true
	actor.adapter.submit(crouch)
	step()
	check(driver.context.crouch and driver._ground_name == "Low", "stalk uses independent low subtree")
	reset_body()
	check(lab.combat.request(), "clear pounce accepted")
	var start := actor.global_position
	step(0.1)
	check(not actor.motor.action_airborne and actor.state.locomotion == &"Ground", "windup does not falsely report airborne")
	for i in range(14):
		step(0.1)
	check(actor.global_position.z < start.z - 1.9, "Motor executed pounce trajectory")
	check(lab.combat.target.accepted_hits == 1, "contact exactly once")
	check(lab.combat.bridge.results == 1 and lab.combat.bridge.major_feedback == 1, "confirmed result/feedback once")
	check(driver.clock.alias == &"" and not driver.motion.active, "normal recovery")
	reset_body()
	lab.combat.target.position.x += 20
	var results: int = lab.combat.bridge.results
	check(lab.combat.request(), "miss pounce accepted")
	for i in range(14):
		step(0.1)
	check(lab.combat.bridge.results == results + 1 and lab.combat.bridge.last.hits == 0, "miss resolves once and recovers")
	reset_body()
	var obstacle := wall(-2)
	await physics_frame
	var sequence: int = lab.combat.port.resolver.attack_id
	check(not lab.combat.request() and lab.combat.rejection == &"pounce_trajectory_blocked", "wall rejected before takeoff")
	check(lab.combat.port.resolver.attack_id == sequence, "preflight rejection allocates no attack")
	obstacle.queue_free()
	await physics_frame
	check(lab.combat.request(), "dynamic wall scenario starts clear")
	step(0.3)
	obstacle = wall(-2)
	await physics_frame
	var blocked := false
	for i in range(14):
		step(0.1)
		blocked = blocked or actor.last_rejection == &"action_blocked"
	check(blocked and not driver.motion.active, "runtime wall cancels motion")
	check(actor.global_position.z > -2, "no traversal through wall")
	obstacle.queue_free()
	await physics_frame
	reset_body()
	var edge := actor.global_transform
	edge.origin.x = 19.5
	edge.basis = Basis(Vector3.UP, -PI / 2)
	actor.motor.reset_pose(actor, edge)
	actor.state.locomotion = &"Ground"
	check(not lab.combat.preflight.check_space(actor, actor.profile.attack_profile), "unsupported landing rejected")
	reset_body()
	check(lab.combat.request(), "reset scenario starts")
	step(0.3)
	results = lab.combat.bridge.results
	actor.reset_actor()
	for i in range(4):
		step(0.3)
	check(lab.combat.bridge.results == results and not driver.motion.active, "reset cancels stale damage/events")
	actor.state.life = &"Dead"
	for i in range(12):
		step(0.2)
	var dead := sk.get_bone_global_pose(sk.find_bone(actor.profile.rig_map.bones.chest))
	step(0.5)
	check(driver._base_name == "Dead" and dead.is_equal_approx(sk.get_bone_global_pose(sk.find_bone(actor.profile.rig_map.bones.chest))), "death holds final pose")
	reset_body()
	actor.adapter.set_control_owner(&"AI")
	lab.ai_motion.clear_request()
	lab.ai_motion.points = PackedVector3Array([actor.global_position + Vector3.FORWARD])
	lab.ai_motion._index = 0
	lab.ai_routine.state = "STALK"
	lab.ai_routine._clue = true
	lab.ai_routine._arrival_action = "OBSERVE"
	for i in range(500):
		lab.ai_motion.sync_proxy()
		var before := actor.global_transform
		lab.ai_routine._travel(0.02)
		check(before.is_equal_approx(actor.global_transform), "real AI request never writes real pose")
		step()
		lab.ai_motion.record_feedback()
		if lab.ai_routine.state == "OBSERVE":
			break
	check(actor.global_position.distance_to(actor.spawn_pose.origin + Vector3.FORWARD) <= lab.ai_motion.waypoint_tolerance, "Routine arrival consumes real position")
	check(lab.ai_routine.state == "OBSERVE" and "arrived" in lab.ai_motion.reason, "Routine transitions on actual arrival")
	reset_body()
	actor.adapter.set_control_owner(&"AI")
	lab.ai_motion.clear_request()
	lab.ai_motion.points = PackedVector3Array([actor.global_position + Vector3.FORWARD])
	lab.ai_motion._index = 0
	lab.ai_routine.state = "STALK"
	actor.motor.motion_constraint = func(_from, _to): return false
	var constrained_start := actor.global_position
	for i in range(3):
		lab.ai_routine._travel(0.02)
		step()
		lab.ai_motion.record_feedback()
	check(actor.global_position.is_equal_approx(constrained_start) and lab.ai_routine.state == "OBSERVE", "real permission rejection stops Motor and returns Routine blocked")
	check(not driver.request(&"pounce", true), "force cannot bypass pounce route permission")
	actor.motor.motion_constraint = lab.ai_motion.allows_pose
	reset_body()
	actor.adapter.set_control_owner(&"AI")
	lab.ai_motion.points = PackedVector3Array([actor.global_position + Vector3.FORWARD])
	actor.reset_actor()
	check(not lab.ai_motion.walk(1, 0.02) and lab.ai_motion.points.is_empty(), "reset invalidates old AI path")
	print("P09_ANIMATION_RESULT checks=%d failures=%d" % [checks, failures])
	lab.free()
	quit(1 if failures else 0)
