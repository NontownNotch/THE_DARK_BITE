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
		push_error("P06_CHARGE_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func step(press := false, release := false) -> void:
	tick += 1
	var intent := AnimalIntent.create(Vector2.ZERO, &"Player")
	intent.legacy = true
	intent.attack_pressed = press
	intent.attack_released = release
	actor.adapter.submit(intent)
	actor.advance(1.0 / 60.0, tick)

func point(name: String) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(name)).origin

func settle(surface: bool) -> void:
	actor.reset_actor()
	driver.simulated_water = &"SurfaceSwim" if surface else &"Ground"
	for frame in range(40):
		step()
		await physics_frame

func run() -> void:
	var source_set: AnimalAnimationSet = load("res://resources/animal/mother_p06_v1.tres")
	var source_before := source_set.metadata_overrides.duplicate(true)
	var base_before := source_set.base_set.gait_metadata.duplicate(true)
	lab = load("res://scenes/tests/animal_animation_lab.tscn").instantiate()
	root.add_child(lab)
	lab.set_physics_process(false)
	actor = lab.actors[0]
	driver = actor.get_node("AnimationDriver")
	support = actor.get_node("GroundingSolver")
	sk = driver.loader.skeleton
	check(driver.available and actor.profile.attack_profile.valid(), "validated charge profile and clips")
	check(driver.motion != lab.actors[1].get_node("AnimationDriver").motion, "motion state instance independent")
	var coarse = preload("res://scripts/animal/action_motion.gd").new()
	coarse.begin(actor, actor.profile.attack_profile, true)
	coarse.advance(0, actor.profile.attack_profile.duration_seconds())
	var coarse_position := Vector3.ZERO
	var coarse_peak := 0.0
	for segment: Vector3 in coarse.segments:
		coarse_position += segment
		coarse_peak = maxf(coarse_peak, coarse_position.y)
	check(coarse.segments.size() >= 4 and absf(coarse_peak - 0.25) < 0.001, "coarse tick retains lower trajectory apex andkey sweeps")
	check(absf(coarse_position.y) < 0.001 and absf(Vector2(coarse_position.x, coarse_position.z).length() - 1.3) < 0.001, "coarse motion reaches same final displacement")
	await settle(true)
	driver.sample(actor, 0)
	var body_before: Dictionary = {}
	for name in ["pelvis", "chest", "spine_02", "tail_01", "tail_12"]:
		body_before[name] = point(name)
	var model_before: Transform3D = driver.loader.model.transform
	var raw_tip: Vector3 = support.head_alignment.tip_world()
	support.head_alignment.sample(driver.settings.swim_water_level_m, 1)
	var tip: Vector3 = support.head_alignment.tip_world()
	var unchanged := model_before.is_equal_approx(driver.loader.model.transform)
	for name in body_before:
		unchanged = unchanged and (body_before[name] as Vector3).distance_to(point(name)) < 0.000001
	check(unchanged, "only neck/head changed;body/back/tail andmodel transform preserved")
	check(tip.y > raw_tip.y and absf(tip.y - driver.settings.swim_water_level_m) < 0.0001, "calibrated snout skin point reaches waterline")
	var max_tip_error := 0.0
	for frame in range(30):
		step()
		max_tip_error = maxf(max_tip_error, absf(support.head_alignment.tip_world().y - driver.settings.swim_water_level_m))
		await physics_frame
	check(max_tip_error < 0.0001, "snout remains aligned during breathing")
	print("HEAD_ONLY raw_tip_y=", raw_tip.y, " adjusted_y=", tip.y, " max_error_m=", max_tip_error)
	await settle(false)
	var origin := actor.global_position
	var old_id := actor.state.attack_id
	var neutral_jaw := sk.get_bone_pose_rotation(sk.find_bone("jaw"))
	step(true)
	check(driver.clock.alias == &"charge_lunge" and actor.state.attack_id == old_id + 1, "button starts ground charged lunge once")
	step(false, true)
	check(driver.clock.alias == &"charge_lunge", "tap release does not cancel committed charge")
	var charge_root_delta := 0.0
	var max_jaw_angle := 0.0
	var markers: Dictionary = {}
	for frame in range(78):
		step()
		if driver.clock.time_s > 0 and driver.clock.time_s < float(actor.profile.attack_profile.phases_seconds[0]):
			charge_root_delta = maxf(charge_root_delta, Vector2(actor.global_position.x - origin.x, actor.global_position.z - origin.z).length())
		max_jaw_angle = maxf(max_jaw_angle, neutral_jaw.angle_to(sk.get_bone_pose_rotation(sk.find_bone("jaw"))))
		for event: Dictionary in driver.clock.events:
			markers[event.marker] = int(markers.get(event.marker, 0)) + 1
		await physics_frame
	var ground_travel := Vector2(actor.global_position.x - origin.x, actor.global_position.z - origin.z).length()
	check(charge_root_delta < 0.001, "windup visibly charges before root lunge")
	check(max_jaw_angle > 0.5, "charge opens jaw widely")
	check(absf(ground_travel - 1.0) < 0.01, "ground attack actually lunges1m viaMotor")
	check(driver.clock.alias == &"" and driver.motion.segments.is_empty(), "completed action clears pending movement")
	check(markers.get("active_start") == 1 and markers.get("active_end") == 1 and markers.get("recovery_end") == 1, "charge markers cross once")
	check(neutral_jaw.angle_to(sk.get_bone_pose_rotation(sk.find_bone("jaw"))) < 0.02, "recovery closes jaw without repeat opening")
	print("GROUND_CHARGE travel_m=", ground_travel, " max_open_rad=", max_jaw_angle, " markers=", markers)
	await settle(true)
	origin = actor.global_position
	step(true)
	check(driver.clock.alias == &"surface_charge_lunge", "surface button selects leap attack")
	var peak := 0.0
	var tip_peak := 0.0
	var airborne_frames := 0
	for frame in range(94):
		step()
		peak = maxf(peak, actor.global_position.y - origin.y)
		tip_peak = maxf(tip_peak, support.head_alignment.tip_world().y - driver.settings.swim_water_level_m)
		airborne_frames += int(actor.motor.action_airborne)
		await physics_frame
	var water_travel := Vector2(actor.global_position.x - origin.x, actor.global_position.z - origin.z).length()
	check(peak > 0.24 and peak < 0.27 and airborne_frames > 0, "surface attack root uses lower0.25m leap")
	check(tip_peak > coarse_peak * 0.5, "surface height compensation does not cancel visible leap")
	check(absf(water_travel - 1.3) < 0.01 and absf(actor.global_position.y - origin.y) < 0.01, "surface lunge travels1.3m andlands")
	check(not actor.motor.action_airborne and not driver.motion.active and not driver.clock.query_open, "landing clears air/motion/window state")
	check(absf(support.head_alignment.tip_world().y - driver.settings.swim_water_level_m) < 0.001, "after recovery snout returns to waterline")
	print("WATER_CHARGE travel_m=", water_travel, " peak_y=", peak, " tip_peak_above_surface=", tip_peak)
	await settle(false)
	var wall := StaticBody3D.new()
	wall.collision_layer = actor.collision_mask & ~actor.collision_layer
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(6, 3, 0.2)
	wall.add_child(shape)
	lab.add_child(wall)
	wall.position = actor.global_position + Vector3(0, 1, -(actor.profile.body_size_m.z / 2 + actor.profile.head_extent_m.z + 0.25))
	await physics_frame
	origin = actor.global_position
	step(true)
	var blocked := false
	for frame in range(60):
		step()
		blocked = blocked or actor.last_rejection == &"action_blocked"
		await physics_frame
	check(blocked and origin.distance_to(actor.global_position) < 0.4, "whole-body lunge stops atwall")
	check(not driver.motion.active and driver.motion.segments.is_empty() and driver.clock.displacement_m == Vector3.ZERO and not driver.clock.query_open, "wall cancellation clears query and future displacement")
	wall.free()
	await physics_frame
	await settle(true)
	step(true)
	for frame in range(26):
		step()
		await physics_frame
	check(actor.motor.action_airborne, "interrupt case reached airborne phase")
	var stale: Dictionary = driver.clock.identity.duplicate()
	driver.request(&"hurt_L", true)
	for frame in range(65):
		step()
		await physics_frame
	check(not actor.motor.action_airborne and not driver.motion.active and not driver.clock.query_open, "hurt interruption still lands andclears attack")
	var retained_id := actor.state.attack_id
	actor.reset_actor()
	step()
	check(not actor.accepts_identity(stale) and actor.state.attack_id == retained_id and driver.motion.segments.is_empty(), "reset invalidates old motion identity while retaining IDs")
	# Raw animations against Blender references, excluding post-Tree head correction.
	driver.tree.active = false
	var player: AnimationPlayer = driver.loader.player
	var spec: Dictionary = actor.profile.animation_set.gait_metadata.clips
	var roundtrip := 0.0
	var roots_fixed := true
	for alias in ["charge_lunge", "surface_charge_lunge"]:
		var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/animals/animations/p04/mother_%s_%s.json" % [alias, spec[alias].output_version]))
		player.play(alias)
		for phase in range(5):
			player.seek(phase / 4.0 * float(spec[alias].duration_s), true)
			roots_fixed = roots_fixed and sk.get_bone_pose_position(sk.find_bone("root")).length() < 0.00001
			for bone in range(sk.get_bone_count()):
				var actual: Vector3 = driver.loader.model.global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_pose(bone).origin
				var ref: Array = report.reference_heads_godot_m[phase][sk.get_bone_name(bone)]
				roundtrip = maxf(roundtrip, actual.distance_to(Vector3(ref[0], ref[1], ref[2])))
	check(roundtrip < 0.001, "390 charged clip bone samples within1mm")
	check(roots_fixed, "attack clips stay in place;Motor is only real root writer")
	check(source_before == source_set.metadata_overrides and base_before == source_set.base_set.gait_metadata, "timing derivation does not mutate shared source/base metadata")
	print("CHARGE_ROUNDTRIP max_m=", roundtrip)
	print("P06_CHARGED_CHECKS=", checks, " FAILURES=", failures)
	lab.free()
	quit(1 if failures else 0)
