extends SceneTree

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")

var _bay
var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_bay = Opening.instantiate()
	_bay.get_node("Bay/InputGateway").start_live = false
	_bay.get_node("Bay/InputGateway").pose.port = 0
	root.add_child(_bay)
	_bay.opening_juveniles._rng.seed = 43
	await _check_shallows(43, &"keyboard")
	for seed_value in [4, 5, 901]:
		_bay._enter_preview(Flow.Beat.STRAGGLER)
		_bay.opening_juveniles._rng.seed = seed_value
		_bay.gateway.mode = "live_hardware"
		_bay.gateway.pose_enabled = true
		_bay.gateway.pose.tracking_lost = true
		await _check_shallows(seed_value, &"camera")
	_bay.gateway.mode = "keyboard_demo"
	_bay._enter_preview(Flow.Beat.ESCORT)
	_bay.opening_juveniles._rng.seed = 43
	await _check_escort_pose()
	print("Opening juvenile swim %d/%d passed" % [_checks - _failures, _checks])
	quit(0 if _failures == 0 else 1)


func _check_shallows(seed_value: int, waiting_status: StringName) -> void:
	await process_frame
	var bodies: Array[MeshInstance3D] = _bay.rescue.regrouped_juveniles().slice(0, -1)
	var start := PackedVector3Array()
	var early_excursion := PackedFloat32Array()
	var late_travel := PackedFloat32Array()
	for juvenile in bodies:
		start.append(juvenile.global_position)
		early_excursion.append(0.0)
		late_travel.append(0.0)
	var previous := start.duplicate()
	var center := _center(bodies)
	var mother_start: Vector3 = _bay.mother.global_position
	var waiting := true
	var drift := 0.0
	var in_water := true
	var quiet_frames := 0
	var longest_quiet := 0
	for frame in 1200:
		await physics_frame
		waiting = waiting and _bay.flow.expected() == &"calibration_ready" \
			and _bay.gateway.opening_calibration_status() == waiting_status
		drift = maxf(drift, center.distance_to(_center(bodies)))
		var group_step := 0.0
		for i in bodies.size():
			var point := bodies[i].global_position
			var step := previous[i].distance_to(point)
			group_step += step
			if frame < 90:
				early_excursion[i] = maxf(early_excursion[i], point.distance_to(start[i]))
			elif frame >= 600:
				late_travel[i] += step
			previous[i] = point
			in_water = in_water and _bay.escort.wet_at(point) \
				and point.distance_to(center) <= _bay.downstream.guard.juvenile_group.member_radius_m + 0.001
		quiet_frames = quiet_frames + 1 if group_step < 0.002 else 0
		longest_quiet = maxi(quiet_frames, longest_quiet)
	var started := true
	var kept_swimming := true
	for i in bodies.size():
		started = started and early_excursion[i] >= 0.025
		kept_swimming = kept_swimming and late_travel[i] >= 0.10
	print("Shallows seed=", seed_value, " waiting=", waiting_status, " early=", early_excursion,
		" late=", late_travel, " quiet frames=", longest_quiet, " center drift=", drift)
	_check(waiting and (_bay.mother.global_position - mother_start).slide(Vector3.UP).length() < 0.001,
		"no entry confirmation or pose calibration is needed for the shoal to update")
	_check(started, "all four start swimming before entry confirmation or pose calibration")
	_check(kept_swimming and longest_quiet < 120, "individual swimming continues during an extended wait")
	_check(drift < 0.001 and in_water, "the first beat keeps its center and shallow-water boundary")


func _check_escort_pose() -> void:
	var bodies: Array[MeshInstance3D] = _bay.rescue.regrouped_juveniles()
	for frame in 120:
		await physics_frame
	var starting_pose: Array[Quaternion] = []
	var starting_positions := PackedVector3Array()
	var max_sweep := PackedFloat32Array()
	var max_stroke := PackedFloat32Array()
	var alarm := true
	for juvenile in bodies:
		starting_pose.append(_tail_pose(juvenile))
		starting_positions.append(juvenile.global_position)
		max_sweep.append(0.0)
		max_stroke.append(0.0)
	for frame in 100:
		await process_frame
		for i in bodies.size():
			var display = bodies[i].get_node("JuvenileVisual")
			alarm = alarm and display._alarm_requested and display._fear > 0.9
			max_stroke[i] = maxf(max_stroke[i], display._travel_swim)
			max_sweep[i] = maxf(max_sweep[i], starting_pose[i].angle_to(_tail_pose(bodies[i])))
	print("Escort stroke=", max_stroke, " tail rotation delta=", max_sweep)
	for i in bodies.size():
		_check(bodies[i].global_position.distance_to(starting_positions[i]) > 2.0
			and max_stroke[i] > 0.7 and max_sweep[i] > 0.14,
			"%s travels with a visible tail stroke" % bodies[i].name)
	_check(alarm and _bay.flow.beat == Flow.Beat.ESCORT, "swimming retains the alarm pose during the escort")


func _tail_pose(juvenile: MeshInstance3D) -> Quaternion:
	var display = juvenile.get_node("JuvenileVisual")
	var tail: int = display._joints[display._tail_name(12)]
	return display._loader.skeleton.get_bone_pose_rotation(tail)


func _center(bodies: Array[MeshInstance3D]) -> Vector3:
	var center := Vector3.ZERO
	for juvenile in bodies:
		center += juvenile.global_position
	return center / bodies.size()


func _check(condition: bool, label: String) -> void:
	_checks += 1
	_failures += int(not condition)
	print("PASS " if condition else "FAIL ", label)
