extends SceneTree

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")
const EXPECTED_JUVENILES := 5

var bay
var escort
var jaguar
var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	bay = Opening.instantiate()
	bay.get_node("Bay/InputGateway").start_live = false
	root.add_child(bay)
	escort = bay.escort
	jaguar = bay.counter.jaguar
	await _frames(12)
	_key(KEY_Q, true)
	await _tap(KEY_6, true)
	var shallow_pose: Transform3D = bay.mother.global_transform
	var care_at_shoal: Vector3 = bay.care_position
	var camera_at_shoal: Vector3 = bay.camera_rig.default_profile
	_check(bay.flow.beat == Flow.Beat.SPLASH and escort.wet_at(shallow_pose.origin) and paused
		and bay._objective.visible and bay._objective.text == "快速摇头以甩起水花致盲敌人"
		and not bay.controls.visible,
		"beat 6 pauses in shallow water with the splash lesson and rejects a held Q")
	_check(_all_juveniles_visible(), "all five original juvenile displays are visible during the splash lesson")
	var ticket: Vector3i = bay.flow.ticket()
	var camera_pose: Transform3D = bay.camera_rig.camera.global_transform
	var preview_on: bool = bay.gateway.pose.preview_enabled
	var start_clock: float = bay.noise.current_time()
	await _tap(KEY_F1)
	_check(paused and bay.debug_overlay.visible and bay._objective.visible
		and bay.controls.visible and bay.controls.text == "Q 甩水",
		"F1 reveals UI without interrupting the splash lesson")
	await _tap(KEY_F1)
	for key in [KEY_W, KEY_S, KEY_A, KEY_D, KEY_E, KEY_SPACE, KEY_RIGHT, KEY_F2, KEY_F3, KEY_F4, KEY_T, KEY_R, KEY_V, KEY_ENTER]:
		await _tap(key)
	await _tap(KEY_8, true)
	_check(paused and bay.flow.ticket() == ticket and bay.gateway.mode == "keyboard_demo" and not bay.debug_overlay.visible
		and not bay.controls.visible
		and bay.gateway.pose.preview_enabled == preview_on and bay.mother.global_transform.is_equal_approx(shallow_pose)
		and bay.camera_rig.camera.global_transform.is_equal_approx(camera_pose) and bay.noise.current_time() == start_clock
		and bay.combat.attack_id == 0 and root.get_camera_3d() == bay.camera_rig.camera,
		"movement, attacks, camera, preview, mode, reset and skip are locked during the pause")
	_key(KEY_Q, false)
	await _frames(3)
	bay.splash._effects.play(shallow_pose.origin, -shallow_pose.basis.z)
	await _frames(2)
	_check(bay.flow.beat == Flow.Beat.SPLASH and jaguar.senses.visual_interference == 0.0, "particles alone cannot satisfy the lesson")
	var land_pose := shallow_pose
	land_pose.origin = Vector3(8.0, 0.8, 30.5)
	bay.mother._motor.reset_main_at(land_pose)
	await _tap(KEY_Q)
	_check(not paused and bay.splash.reason == "not_water" and _no_subtitles() and bay.flow.beat == Flow.Beat.SPLASH,
		"fresh Q leaves the pause and the real ability rejects dry bank")
	_check(_all_juveniles_visible(), "after the splash pause the same five displays are still visible")
	bay.mother._motor.reset_main_at(Transform3D(shallow_pose.basis.rotated(Vector3.UP, PI), shallow_pose.origin))
	await _tap(KEY_Q)
	await _frames(20)
	_check(bay.splash.reason == "released" and bay.splash.hit_target == "none" and _no_subtitles()
		and bay.flow.beat == Flow.Beat.SPLASH, "wrong-facing release produces effects but stays on beat 6")
	bay.mother._motor.reset_main_at(shallow_pose)
	await _tap(KEY_Q)
	_check(bay.splash.reason == "cooldown" and _no_subtitles() and bay.flow.beat == Flow.Beat.SPLASH,
		"cooldown cannot repeat an attempted hit")
	await _frames(560)
	_check(jaguar.senses.target_confirmed, "the waiting leopard sees the mother before the hit")
	var jaguar_before_splash: Vector3 = jaguar.global_position
	await _tap(KEY_Q)
	await _frames(35)
	_check(bay.flow.beat == Flow.Beat.ESCORT and jaguar.senses.visual_interference > 0.0
		and not jaguar.senses.target_confirmed and absf(jaguar._head_turn) > 0.1 and _no_subtitles(),
		"confirmed splash turns the head and removes vision without subtitles")
	_check(jaguar._head_bone >= 0 and not jaguar.loader.skeleton.get_bone_pose_rotation(jaguar._head_bone).is_equal_approx(jaguar._head_base),
		"head turn reaches the real P09 rig")
	_check(jaguar.global_position.is_equal_approx(jaguar_before_splash) and jaguar.attack.stage == jaguar.attack.Stage.READY,
		"the blinded leopard cannot pursue or attack")
	var waiting_pose: Transform3D = bay.mother.global_transform
	var tail: Node3D = escort._group.back()
	var tail_before := tail.global_position.z
	for key in [KEY_A, KEY_D]:
		await _tap(key)
	await _frames(190)
	_check(bay.mother.global_transform.is_equal_approx(waiting_pose) and tail.global_position.z > tail_before + 2.0
		and escort._group.size() == EXPECTED_JUVENILES and _all_juveniles_visible(),
		"five juveniles lead autonomously while left and right leave the mother in place")
	_check(_cave_obstacle(false) == escort._cave_block and _cave_obstacle(true) == escort._cave_block,
		"the escort physically closes both ends of the actual return cave")
	_check(jaguar.senses.target_confirmed and is_zero_approx(jaguar._head_turn) and bay.flow.beat == Flow.Beat.ESCORT
		and _no_subtitles(), "the leopard recovers without interrupting the autonomous escort")
	_check(is_equal_approx(bay.camera_rig.default_profile.x, camera_at_shoal.x + escort.camera_extra_arm_m),
		"escort widens the existing follow camera target")
	_check(not bay.flow.report(bay.flow.ticket(), &"strong_encounter_bypassed", &"legacy/bypass") and bay.flow.beat == Flow.Beat.ESCORT,
		"the old level's bypass result cannot end the opening")
	var all_arrived_first := false
	var stayed_in_water := true
	_key(KEY_W, true)
	for frame in 1800:
		if bay.flow.beat == Flow.Beat.AMBUSH:
			break
		all_arrived_first = all_arrived_first or (escort.arrived_count == EXPECTED_JUVENILES
			and not escort._in_refuge(bay.mother.global_position) and bay.care_position == care_at_shoal)
		if frame % 12 == 0:
			stayed_in_water = stayed_in_water and escort._group.all(func(juvenile): return escort.wet_at(juvenile.global_position))
		await physics_frame
	print("Guided refuge arrival: mother=", bay.mother.global_position, " juveniles=", escort.arrived_count,
		" progress=", escort._progress_m)
	_check(stayed_in_water, "the loosened formation stays in the authored water through the bends")
	_check(all_arrived_first and escort.arrived_count == EXPECTED_JUVENILES and bay.flow.beat == Flow.Beat.AMBUSH
		and _no_subtitles() and _all_juveniles_visible(), "W alone leads through the bends and care transfers once the mother joins all five")
	_check(_cave_obstacle(false) == null and _cave_obstacle(true) == null,
		"the physical cave reopens when the escape ends")
	await physics_frame
	_check(bay.care_position == escort._refuge.global_position and bay.camera_rig.default_profile == camera_at_shoal and escort._group.all(func(juvenile):
		return escort._in_refuge(juvenile.global_position) and juvenile.get_node("JuvenileVisual")._alarm_requested),
		"care moves into the refuge and all five juveniles use the shared alarm pose")
	var clear_positions := true
	for index in escort._group.size():
		var juvenile: MeshInstance3D = escort._group[index]
		for other in range(index + 1, escort._group.size()):
			clear_positions = clear_positions and juvenile.global_position.distance_to(escort._group[other].global_position) > juvenile.get_aabb().size.x
	_check(clear_positions, "the five juveniles have space between their bodies in the refuge")
	await _test_bypass_approach()
	await _test_lookback_skip()
	for beat in [KEY_8, KEY_9]:
		await _tap(beat, true)
		_check(_all_juveniles_visible() and bay.rescue.regrouped_juveniles().all(func(juvenile): return escort._in_refuge(juvenile.global_position)),
			"the later preview keeps the same five juveniles in the refuge")
	await _tap(KEY_R)
	_check(escort.arrived_count == 0 and bay.flow.beat == Flow.Beat.STRAGGLER and bay.care_position == care_at_shoal
		and _all_juveniles_visible(), "restart restores the original five and care point")
	await _tap(KEY_5, true)
	_key(KEY_W, true)
	for frame in 440:
		if bay.flow.beat == Flow.Beat.SPLASH:
			break
		if bay.flow.expected() == &"mother_recovered_in_shallows":
			_key(KEY_W, false)
		await physics_frame
	_key(KEY_W, false)
	await _frames(6)
	_check(paused and bay.flow.beat == Flow.Beat.SPLASH and jaguar.receiver.accepted_hits == 1
		and escort.wet_at(bay.mother.global_position), "an actual beat 5 counter opens the splash lesson in shallow water")
	var recovered: Vector3 = bay.mother.global_position
	_key(KEY_W, true)
	await _tap(KEY_Q)
	await _frames(30)
	_key(KEY_W, false)
	await _frames(3)
	print("Recoil splash: origin=", recovered, " after=", bay.mother.global_position,
		" gaze dot=", -bay.mother.global_basis.z.dot((jaguar.global_position - recovered).normalized()),
		" eye distance=", recovered.distance_to(jaguar.to_global(jaguar.senses.eye_offset)), " result=", bay.splash.reason,
		" target=", bay.splash.hit_target)
	_check(bay.flow.beat == Flow.Beat.ESCORT and _no_subtitles()
		and is_zero_approx((bay.mother.global_position - recovered).slide(Vector3.UP).length()),
		"Q after normal recoil reaches the escort even if forward is held through the cast")
	await _test_escort_start("after the leopard's counter")
	await _test_reverse_and_pursuit()
	await _tap(KEY_7, true)
	await _test_escort_start("from Shift+7")
	await _tap(KEY_6, true)
	await _tap(KEY_Q)
	for frame in 30:
		if bay.flow.beat == Flow.Beat.ESCORT:
			break
		await physics_frame
	await _test_escort_start("on the first frame after a successful Q")
	await _test_mother_arrives_first()
	await _test_camera_lesson()
	await _test_escort_actions()
	await _test_repeat_splash()
	await _test_formation()
	await _test_camera_lateral_lesson()
	print("O06 %d/%d passed" % [_checks - _failures, _checks])
	quit(0 if _failures == 0 else 1)


func _test_escort_start(source: String) -> void:
	var before: Vector3 = bay.mother.global_position
	var start_progress: float = escort._project(before)
	var downstream: Vector3 = (escort._point(start_progress + escort.follow_gap_m)
		- escort._point(start_progress)).slide(Vector3.UP).normalized()
	var first_stroke := 0
	var downstream_distance := 0.0
	var backed_up := false
	_key(KEY_W, true)
	for frame in range(1, 13):
		await physics_frame
		var position: Vector3 = bay.mother.global_position
		var progress := (position - before).dot(downstream)
		backed_up = backed_up or progress < downstream_distance - 0.001
		downstream_distance = progress
		if first_stroke == 0 and progress > 0.001:
			first_stroke = frame
	_key(KEY_W, false)
	await _frames(3)
	var stopped: Vector3 = bay.mother.global_position
	await _frames(15)
	print("Escort start ", source, ": first downstream stroke at frame ", first_stroke,
		", downstream travel after 12 frames = ", downstream_distance, " m")
	_check(bay.flow.beat == Flow.Beat.ESCORT and first_stroke > 0 and first_stroke <= 2
		and downstream_distance > bay.mother.collision_margin * 5.0 and not backed_up,
		"W immediately advances downstream without reversing " + source)
	_check((bay.mother.global_position - stopped).slide(Vector3.UP).is_zero_approx(),
		"releasing W stops the approach " + source)


func _test_mother_arrives_first() -> void:
	await _tap(KEY_7, true)
	var original_speed: float = escort.swim_speed_mps
	escort.swim_speed_mps = original_speed * 0.5
	var care_at_shoal: Vector3 = bay.care_position
	var tail: Node3D = escort._group.back()
	var swam_ahead := false
	_key(KEY_W, true)
	for frame in 960:
		if bay.flow.beat != Flow.Beat.ESCORT or escort._in_refuge(bay.mother.global_position):
			break
		var progress: float = escort._project(bay.mother.global_position)
		swam_ahead = swam_ahead or progress > escort._project(tail.global_position) + escort.follow_gap_m
		await physics_frame
	_check(swam_ahead and escort._in_refuge(bay.mother.global_position)
		and bay.flow.beat == Flow.Beat.ESCORT and escort.arrived_count < EXPECTED_JUVENILES
		and bay.care_position == care_at_shoal,
		"W can lead the tail into the refuge without ending escort before the five arrive")
	await _frames(75)
	var arrival_limit: float = escort._project(escort._refuge.global_position)
	_check(bay.flow.beat == Flow.Beat.ESCORT and escort._in_refuge(bay.mother.global_position)
		and escort._project(bay.mother.global_position) <= arrival_limit + bay.mother.collision_margin,
		"holding W in the refuge waits at the care point for the juveniles")
	_key(KEY_W, false)
	escort.swim_speed_mps = original_speed
	for frame in 600:
		if bay.flow.beat != Flow.Beat.ESCORT:
			break
		await physics_frame
	_check(bay.flow.beat == Flow.Beat.AMBUSH and escort.arrived_count == EXPECTED_JUVENILES
		and bay.care_position == escort._refuge.global_position,
		"the last juvenile entering triggers the handoff with the mother already in the refuge")


func _test_bypass_approach() -> void:
	var arrival: Vector3 = bay.mother.global_position
	var entrance: Vector3 = bay.get_node("Bay/Marks/BypassEntrance").global_position
	var scope: Vector3i = bay.flow.ticket()
	_key(KEY_W, false)
	await _test_refuge_lookback()
	var stop: Vector3 = bay.mother.global_position
	var clearance := _junction_clearance(entrance)
	print("Bypass approach: bay arrival=", arrival, " stop=", stop, " clearance=", clearance, " junction=", entrance)
	_check(stop.z > arrival.z + 10.0 and absf(stop.x - entrance.x) < 1.0
		and clearance >= 0.0 and clearance < 0.5 and escort.wet_at(stop)
		and not bay._auto_to_bypass and escort.at_bypass_junction(),
		"the mother is already at the original junction when follow resumes without input")
	await _frames(75)
	_check(bay.mother.global_position.distance_to(stop) < 0.05 and bay.flow.ticket() == scope
		and bay.care_position == escort._refuge.global_position and paused
		and bay._objective.text == "左右移动身体以向左右旋转" and bay._objective.visible and bay._forward_dim.visible
		and not bay.controls.visible
		and bay._forward_dim.self_modulate.a > 0.99
		and escort._group.all(func(juvenile): return escort._in_refuge(juvenile.global_position)),
		"the follow camera pauses and dims at the original stop with the requested subtitle")
	await _tap(KEY_F1)
	_check(paused and bay.debug_overlay.visible and bay._objective.visible
		and bay.controls.visible and "A/D" in bay.controls.text,
		"F1 reveals UI without interrupting the lateral lesson")
	await _tap(KEY_F1)
	var start_pose: Transform3D = bay.mother.global_transform
	var attack_id: int = bay.combat.attack_id
	for key in [KEY_S, KEY_SPACE, KEY_E, KEY_Q, KEY_ENTER, KEY_R, KEY_T, KEY_F2, KEY_F3, KEY_F4]:
		await _tap(key)
	await _tap(KEY_9, true)
	_check(paused and bay.flow.ticket() == scope and bay.mother.global_transform.is_equal_approx(start_pose)
		and bay.combat.attack_id == attack_id and root.get_camera_3d() == bay.camera_rig.camera,
		"movement, action, reset, mode and camera shortcuts cannot bypass the lesson")
	_key(KEY_A, true)
	await _frames(12)
	_key(KEY_A, false)
	await _frames(3)
	var left_yaw := angle_difference(start_pose.basis.get_euler().y, bay.mother.rotation.y)
	print("Lateral keyboard A: yaw change=", left_yaw, " paused=", paused, " controls=", escort.at_bypass_controls)
	_check(not paused and escort.at_bypass_controls and bay._objective.is_visible_in_tree()
		and bay._objective.text == "从隐蔽道路接近并攻击敌对生物" and left_yaw > 0.005,
		"a fresh A resumes play, turns left and shows the bypass subtitle")
	_key(KEY_S, true)
	await _frames(75)
	_key(KEY_S, false)
	_check(bay.mother.global_position.z < stop.z - 1.0, "S lets the mother swim back from the junction")
	var backed_up_z: float = bay.mother.global_position.z
	_key(KEY_W, true)
	await _frames(75)
	_key(KEY_W, false)
	_check(bay.mother.global_position.z > backed_up_z + 1.0 and bay.flow.ticket() == scope
		and root.get_camera_3d() == bay.camera_rig.camera and bay._lookback_clock.is_stopped()
		and not paused and not bay._forward_dim.visible and bay._objective.is_visible_in_tree()
		and bay._objective.text == "从隐蔽道路接近并攻击敌对生物",
		"normal swimming retains the bypass subtitle without replaying the shot or lesson")


func _test_refuge_lookback() -> void:
	var mouth: Vector3 = bay.get_node("Bay/Marks/CaveMainMouth").global_position
	var shot: Camera3D = bay._jaguar_shot
	var started := false
	var starts_in_refuge := false
	var mother_before := Vector3.ZERO
	var jaguar_before := Vector3.ZERO
	var mother_swims := false
	var held_before_return := false
	var arrived_before_return := false
	var cat_advance := 0.0
	var framed := false
	for frame in 660:
		await physics_frame
		if not shot.current:
			if started:
				break
			continue
		if not started:
			started = true
			starts_in_refuge = escort._in_refuge(bay.mother.global_position) and not escort.at_bypass_junction()
			mother_before = bay.mother.global_position
			jaguar_before = jaguar.global_position
		mother_swims = mother_swims or mother_before.distance_to(bay.mother.global_position) > 1.0
		held_before_return = held_before_return or (bay._lookback_clock.paused and bay._auto_to_bypass)
		arrived_before_return = arrived_before_return or (escort.at_bypass_junction() and not bay._auto_to_bypass)
		if jaguar.global_position.z < mouth.z:
			cat_advance = maxf(cat_advance, jaguar.global_position.z - jaguar_before.z)
		var eyes: Vector3 = jaguar.to_global(jaguar.senses.eye_offset)
		var view_ray := PhysicsRayQueryParameters3D.create(shot.global_position, eyes, jaguar.senses.occluder_mask)
		var looking_back := shot.global_basis.z.dot(bay.mother.global_basis.z) < 0.0
		framed = framed or (looking_back and shot.is_position_in_frustum(eyes) and shot.is_position_in_frustum(mouth)
			and bay.get_world_3d().direct_space_state.intersect_ray(view_ray).is_empty())
	print("Refuge lookback: mother=", mother_before, " jaguar start=", jaguar_before,
		" advance toward cave=", cat_advance, " final=", jaguar.global_position)
	_check(started and starts_in_refuge and mother_swims and bay.junction_lookback_blend_seconds == 1.25
		and bay._lookback_clock.wait_time == 4.0, "arrival in the refuge starts the slower shot and the automatic swim")
	_check(framed and cat_advance > 0.5,
		"the shot frames both the real advancing jaguar and the return cave before it")
	_check(held_before_return and arrived_before_return and root.get_camera_3d() == bay.camera_rig.camera
		and bay._lookback_clock.is_stopped(), "the rear view holds on approach and returns only after the actual stop")


func _test_lookback_skip() -> void:
	await _tap(KEY_8, true)
	_check(bay._jaguar_shot.current and escort._in_refuge(bay.mother.global_position),
		"the beat 8 preview starts the slower shot directly from the refuge")
	await _tap(KEY_ENTER)
	_check(bay._jaguar_shot.current and bay._auto_to_bypass and bay._skip_lookback_requested
		and bay.flow.expected() == &"jaguar_ambush_hit", "Enter queues the cut while the mother is still swimming")
	_key(KEY_D, true)
	for frame in 500:
		await physics_frame
		if not bay._jaguar_shot.current:
			break
	var stopped_yaw: float = bay.mother.rotation.y
	await _frames(20)
	_check(paused and root.get_camera_3d() == bay.camera_rig.camera and escort.at_bypass_junction()
		and not bay._auto_to_bypass and is_equal_approx(bay.mother.rotation.y, stopped_yaw),
		"the skipped shot pauses at the junction and D held before arrival cannot dismiss the lesson")
	_key(KEY_D, false)
	await _frames(3)
	_key(KEY_D, true)
	await _frames(12)
	_key(KEY_D, false)
	await _frames(3)
	var right_yaw := angle_difference(stopped_yaw, bay.mother.rotation.y)
	print("Lateral keyboard D: yaw change=", right_yaw, " paused=", paused, " controls=", escort.at_bypass_controls)
	_check(not paused and escort.at_bypass_controls and right_yaw < -0.005,
		"a released then repressed D dismisses the lesson and turns right")


func _junction_clearance(entrance: Vector3) -> float:
	var beyond_bay: Vector3 = (entrance - escort._point(escort._finish_m)).slide(Vector3.UP).normalized()
	var front: Vector3 = bay.mother.to_global(Vector3(0.0, 0.0, bay.mother_body_z_bounds_m.x))
	var half_width: float = bay.mother._body_shape.size.x * 0.5
	return (entrance - front).dot(beyond_bay) - absf(bay.mother.global_basis.x.dot(beyond_bay)) * half_width


func _no_subtitles() -> bool:
	return not bay._objective.visible and bay._objective.text.is_empty() and not bay.action_label.visible


func _all_juveniles_visible() -> bool:
	var group: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
	return group.size() == EXPECTED_JUVENILES and group.all(func(juvenile):
		return juvenile.get_node("JuvenileVisual").is_visible_in_tree())


func _test_formation() -> void:
	await _tap(KEY_7, true)
	var starts := PackedInt32Array()
	var departure_guides: PackedVector3Array = escort._guides.duplicate()
	for index in departure_guides.size():
		starts.append(-1)
	var min_lead_offset := INF
	var max_lead_offset := -INF
	var widest := 0.0
	for frame in 180:
		var left := INF
		var right := -INF
		for index in escort._group.size():
			var point: Vector3 = escort._group[index].global_position
			if starts[index] < 0 and not escort._guides[index].is_equal_approx(departure_guides[index]):
				starts[index] = frame
			if frame < 75:
				continue
			var center: Vector3 = escort._point(escort._project(point))
			var side_offset := point.x - center.x
			left = minf(left, side_offset)
			right = maxf(right, side_offset)
			if index == 0:
				min_lead_offset = minf(min_lead_offset, side_offset)
				max_lead_offset = maxf(max_lead_offset, side_offset)
		widest = maxf(widest, right - left)
		await physics_frame
	print("Escort formation: guide departure frames=", starts, " width=", widest, " lead weave=", max_lead_offset - min_lead_offset)
	_check(starts[0] >= 0 and starts[EXPECTED_JUVENILES - 1] > starts[0] + Engine.physics_ticks_per_second * 0.25,
		"the downstream guides start in the original staggered order")
	_check(widest > escort.follow_gap_m * 0.75 and max_lead_offset - min_lead_offset > 0.1 and _all_juveniles_visible(),
		"the five juveniles form a loose spread and weave within the water")


func _cave_obstacle(eastbound: bool) -> Object:
	var west: Vector3 = bay.get_node("Bay/Marks/CaveMainMouth").global_position
	var east: Vector3 = bay.get_node("Bay/Marks/CaveBend").global_position
	west.y = bay.mother.global_position.y
	east.y = west.y
	var query := PhysicsRayQueryParameters3D.create(west if eastbound else east, east if eastbound else west, bay.mother.obstacle_mask)
	return bay.get_world_3d().direct_space_state.intersect_ray(query).get("collider")


func _test_escort_actions() -> void:
	bay.gateway.set_live(false)
	await _tap(KEY_7, true)
	var start: Transform3D = bay.mother.global_transform
	await _tap(KEY_E)
	var motion_states: Dictionary = {}
	for frame in 36:
		motion_states[bay.mother.motion_state] = true
		await physics_frame
	var turn_travel: float = (bay.mother.global_position - start.origin).slide(Vector3.UP).length()
	print("Escort quick turn: yaw delta=", angle_difference(start.basis.get_euler().y, bay.mother.global_rotation.y),
		" horizontal travel=", turn_travel, " states=", motion_states.keys())
	_check(is_equal_approx(absf(angle_difference(start.basis.get_euler().y, bay.mother.global_rotation.y)), PI)
		and turn_travel <= bay.mother.collision_margin, "E executes a full quick turn during escape")
	var attack_id: int = bay.combat.attack_id
	await _tap(KEY_SPACE)
	await _frames(72)
	_check(bay.combat.attack_id == attack_id + 1 and bay.combat.last_result.get("attack_id") == attack_id + 1
		and bay.flow.beat == Flow.Beat.ESCORT, "Space executes and resolves a production bite during escape")
	var west: Vector3 = bay.get_node("Bay/Marks/CaveMainMouth").global_position
	west.y = bay.mother.global_position.y
	bay.mother._motor.reset_main_at(Transform3D(Basis.looking_at(Vector3.RIGHT), west))
	await physics_frame
	var moved: Vector3 = bay.mother._motor.advance_recoil(Vector3.RIGHT * 8.0, 1.0 / Engine.physics_ticks_per_second)
	_check(moved.x < bay.mother._body_shape.size.z and _cave_obstacle(true) == escort._cave_block,
		"the real mother motor cannot cross the cave fill from the main reach")


func _test_repeat_splash() -> void:
	await _tap(KEY_6, true)
	var splash_pose: Transform3D = bay.mother.global_transform
	await _tap(KEY_Q)
	await _frames(30)
	var scope: Vector3i = bay.flow.ticket()
	await _frames(ceili(bay.splash.cooldown * Engine.physics_ticks_per_second) + 2)
	bay.mother._motor.reset_main_at(splash_pose)
	jaguar.attack.reset()
	jaguar.stage_at_launch()
	var prior_hits: int = jaguar.receiver.accepted_hits
	await _tap(KEY_Q)
	var winding_up: bool = jaguar.attack.stage == jaguar.attack.Stage.WINDUP
	if not winding_up:
		winding_up = jaguar.begin_pounce(true)
	await _frames(20)
	_check(bay.flow.beat == Flow.Beat.ESCORT and bay.flow.ticket() == scope and bay.splash.hit_target == str(jaguar.name)
		and jaguar.senses.visual_interference > 0.0, "Q can blind the leopard again without restarting escape or bypassing its cooldown")
	_check(winding_up and jaguar.attack.stage != jaguar.attack.Stage.WINDUP and jaguar.receiver.accepted_hits == prior_hits,
		"a real repeat splash cancels a pending pounce before impact")


func _test_reverse_and_pursuit() -> void:
	await _tap(KEY_6, true)
	var prior_attack_id: int = jaguar.attack.attack_id
	await _tap(KEY_Q)
	await _frames(22)
	var initial_progress: float = escort._project(bay.mother.global_position)
	_key(KEY_S, true)
	await _frames(140)
	_key(KEY_S, false)
	var reversed_progress: float = escort._project(bay.mother.global_position)
	_check(bay.flow.beat == Flow.Beat.ESCORT and reversed_progress < initial_progress - 0.5,
		"S backs the mother along the guided route while juveniles keep leading")
	var starting_range: float = jaguar.global_position.distance_to(jaguar._escort_contact_point())
	var distance_swam := 0.0
	var max_step := 0.0
	var chase_clips: Dictionary = {}
	var highest_paw := -INF
	var lowest_head := INF
	for frame in 750:
		var previous: Vector3 = jaguar.global_position
		await physics_frame
		if jaguar.attack.attack_id != prior_attack_id:
			break
		var step: float = previous.distance_to(jaguar.global_position)
		distance_swam += step
		max_step = maxf(max_step, step)
		if step > 0.0:
			var clip: StringName = jaguar.loader.player.current_animation
			for paw in [&"hand.L", &"hand.R", &"foot.L", &"foot.R"]:
				highest_paw = maxf(highest_paw, _jaguar_bone_y(paw))
			lowest_head = minf(lowest_head, _jaguar_bone_y(&"head"))
			chase_clips[clip] = {"root_y": jaguar.global_position.y, "model_y": jaguar.loader.model.global_position.y,
				"surface_y": bay.water.global_position.y, "touching_water": jaguar._touching_water(),
				"scale": jaguar.loader.model.scale.x, "chest_y": _jaguar_bone_y(&"chest"),
				"head_y": _jaguar_bone_y(&"head"), "front_paw_y": _jaguar_bone_y(&"hand.L")}
	var lead_progress: float = escort._progress_m[0]
	await _frames(Engine.physics_ticks_per_second)
	var leader_speed: float = escort._progress_m[0] - lead_progress
	print("Escort pursuit: reverse=", initial_progress - reversed_progress, " chase distance=", distance_swam,
		" pre-chase range=", starting_range, " max pursuit step=", max_step, " attack result=", jaguar.attack.last_result,
		" juvenile pace=", leader_speed, " chase clips=", chase_clips,
		" highest paw=", highest_paw, " lowest head=", lowest_head)
	var one_frame_distance: float = escort.swim_speed_mps / Engine.physics_ticks_per_second
	_check(leader_speed > 4.0 and absf(leader_speed - escort.swim_speed_mps) <= one_frame_distance + 0.01,
		"the juveniles hold the increased swim pace while the leopard pursues the mother")
	_check(distance_swam > 0.5 and max_step <= jaguar.routine.stalk_speed / Engine.physics_ticks_per_second + 0.001,
		"after visual confirmation the leopard swims at the existing slow stalk speed before lunging")
	_check(chase_clips.keys() == [&"swim"], "the pursuit along the actual water surface uses swimming strokes")
	_check(highest_paw < bay.water.global_position.y and lowest_head > bay.water.global_position.y,
		"the scaled swimming pose keeps its paws beneath the surface and head above it")
	_check(jaguar.attack.attack_id > prior_attack_id and jaguar.receiver.accepted_hits > 0 and bay.flow.beat == Flow.Beat.ESCORT,
		"catching the stationary mother lands a physical pounce and keeps the escort playable")


func _jaguar_bone_y(alias: StringName) -> float:
	var skeleton: Skeleton3D = jaguar.loader.skeleton
	var bone := skeleton.find_bone(jaguar.Rig.bones[alias])
	return skeleton.to_global(skeleton.get_bone_global_pose(bone).origin).y


func _test_camera_lesson() -> void:
	bay.gateway.mode = "live_hardware"
	bay.gateway.pose_enabled = true
	_send_yaw_frames([-12.0, 12.0, -12.0], 0)
	await _tap(KEY_6, true)
	_send_yaw_frames([0.0, 12.0, 24.0], 3)
	await _frames(4)
	_check(paused and bay.gateway.pose.can_process() and not bay.splash.pending,
		"the receiver stays active and only a new fast reversal can pass the camera lesson")
	_send_yaw_frames([24.0, -12.0, 24.0], 6)
	await _frames(28)
	_check(not paused and bay.flow.beat == Flow.Beat.ESCORT and _no_subtitles() and jaguar.senses.visual_interference > 0,
		"one new calibrated shake resumes play and lands one real splash")


func _test_camera_lateral_lesson() -> void:
	await _tap(KEY_8, true)
	bay.gateway.mode = "live_hardware"
	bay.gateway.pose_enabled = true
	await _tap(KEY_ENTER)
	for frame in 500:
		if paused:
			break
		if frame % 8 == 0:
			_send_lateral_pose(0.8, 0.0)
		await physics_frame
	var start_yaw: float = bay.mother.rotation.y
	_send_lateral_pose(0.8, 0.0)
	await _frames(4)
	_check(paused and bay.gateway.pose.can_process() and is_equal_approx(bay.mother.rotation.y, start_yaw),
		"camera reception remains active but a pose held before the lesson cannot release it")
	_send_lateral_pose(0.0, 0.0)
	await _frames(4)
	_check(paused and bay._objective.visible, "returning the camera pose to neutral keeps the lesson paused")
	_send_lateral_pose(0.8, 0.0)
	await _frames(8)
	_check(not paused and escort.at_bypass_controls and angle_difference(start_yaw, bay.mother.rotation.y) < -0.005,
		"a new calibrated lateral pose resumes play and turns right")


func _send_lateral_pose(turn: float, forward: float) -> void:
	var sequence: int = bay.gateway.pose.seq + 1
	var packet := {"v": 3, "seq": sequence, "quality": 1.0, "valid": true, "side": int(signf(turn)), "x": turn,
		"forward": forward, "capture_id": sequence * 140000000, "capture_age_ms": 0.0,
		"sent_unix_ms": Time.get_unix_time_from_system() * 1000.0, "session": "opening-splash-lesson",
		"revision": 0, "calibrated": true, "paused": false}
	bay.gateway.pose._accept(packet, Time.get_ticks_msec())


func _send_yaw_frames(values: Array, start: int) -> void:
	for index in values.size():
		var sequence := start + index
		var pose := {"v": 3, "seq": sequence, "quality": 1.0, "valid": true, "side": 0, "x": 0.0, "forward": 0.0,
			"capture_id": sequence * 140000000, "capture_age_ms": 0.0, "sent_unix_ms": Time.get_unix_time_from_system() * 1000.0,
			"session": "opening-splash-lesson", "revision": 0, "calibrated": true, "paused": false, "head_yaw_deg": values[index]}
		bay.gateway.pose._accept(pose, Time.get_ticks_msec())


func _tap(key: Key, shift := false) -> void:
	_key(key, true, shift)
	await _frames(3)
	_key(key, false, shift)
	await _frames(6)


func _key(key: Key, pressed: bool, shift := false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	event.shift_pressed = shift
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
