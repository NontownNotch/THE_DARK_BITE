extends SceneTree
## Opening entry replay through the real gateway and production mother clock.

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")

var bay
var _finished := 0
var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	bay = Opening.instantiate()
	root.add_child(bay)
	bay.flow.finished.connect(func() -> void: _finished += 1)
	await _frames(12)
	var original: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
	await _from_jaguar_shore()
	await _already_near()
	await _restart_while_escorting(original)
	print("O08 %d/%d passed" % [_checks - _failures, _checks])
	bay.queue_free()
	await process_frame
	quit(int(_failures > 0))


func _from_jaguar_shore() -> void:
	await _tap(KEY_9, true)
	var mother = bay.mother
	var start: Vector3 = mother.global_position
	var center := _pair_center()
	var expected: Vector3 = bay.get_node("JaguarCounter/Shallows").global_position
	_check(start.slide(Vector3.UP).distance_to(expected.slide(Vector3.UP)) < 1.0
		and start.slide(Vector3.UP).distance_to(center.slide(Vector3.UP)) > 25.0,
		"Shift+9 starts a visible return distance away in the jaguar shallows")
	_check(mother.returning and not bay.counter.jaguar.active_in_level
		and bay._downstream_gate.collision_layer != 0 and bay.care_position == center,
		"the return request targets the real pair with the downstream gate closed")
	var route: Dictionary = mother.routes.last_result
	print("Reunion route: ", route, " start=", start, " target=", center)
	_check(route.ok and not route.points.is_empty(), "the mother has a swept route to the bay")
	await _tap(KEY_F3)
	_check(bay.gateway.mode == "live_hardware" and mother.returning, "USB mode preserves the in-flight return")
	await _tap(KEY_F3)
	var scope: Vector3i = bay.flow.ticket()
	_key(KEY_S, true)
	await _tap(KEY_T)
	var held_at: Vector3 = mother.global_position
	await _frames(12)
	_check(mother.global_position.is_equal_approx(held_at) and bay.flow.ticket() == scope and mother.returning,
		"T waits for fresh input without resetting the route or flow")
	_key(KEY_S, false)
	var distance := 0.0
	var largest_step := 0.0
	var previous: Vector3 = mother.global_position
	var in_water := true
	for frame in 1800:
		if bay.flow.beat == Flow.Beat.COMPLETE:
			break
		await physics_frame
		var point: Vector3 = mother.global_position
		var step := (point - previous).slide(Vector3.UP).length()
		largest_step = maxf(largest_step, step)
		distance += step
		previous = point
		if frame % 12 == 0:
			in_water = in_water and bay.escort.wet_at(point)
	print("Reunion travel: ", distance, " m, max horizontal step ", largest_step,
		" m, end=", mother.global_position, " planner=", mother.return_path_reason)
	_check(in_water and distance > 25.0 and largest_step <= mother.return_speed / 60.0 + mother.collision_margin,
		"letting go resumes continuous water travel without a teleport")
	_check(_finished == 1 and bay.flow.beat == Flow.Beat.COMPLETE and bay._downstream_gate.collision_layer == 0
		and root.get_camera_3d() == bay.camera_rig.camera and bay.escort._in_refuge(mother.global_position),
		"the gate opens only after the mother physically reunites under the follow camera")
	await _frames(30)
	_check(_finished == 1 and bay.events._danger.is_empty(), "waiting cannot finish twice or revive the alarm")


func _already_near() -> void:
	bay.set_physics_process(false)
	await _tap(KEY_9, true)
	var mother = bay.mother
	var center := _pair_center()
	var original: Vector3 = bay.rescue.dropout.global_position
	bay.rescue.dropout.global_position = bay.get_node("JaguarCounter/Shallows").global_position
	mother._motor.reset_main_at(Transform3D(mother.global_basis, Vector3(center.x, mother.global_position.y, center.z)))
	bay.set_physics_process(true)
	await _frames(30)
	_check(_finished == 1 and bay._downstream_gate.collision_layer != 0, "one missing juvenile blocks a near reunion")
	bay.rescue.dropout.global_position = original
	bay.counter.jaguar.active_in_level = true
	await _frames(30)
	_check(_finished == 1 and bay._downstream_gate.collision_layer != 0, "an active threat blocks a near reunion")
	bay.counter.jaguar.active_in_level = false
	await _frames(30)
	_check(_finished == 2 and not mother.returning and not bay.reunion._requested and mother.return_path_reason == "idle"
		and bay._downstream_gate.collision_layer == 0,
		"once the full group is safe nearby, the reunion completes without a remote return")


func _restart_while_escorting(original: Array[MeshInstance3D]) -> void:
	await _tap(KEY_7, true)
	_key(KEY_W, true)
	await _frames(90)
	_check(bay.flow.beat == Flow.Beat.ESCORT and bay.escort._group.size() == 5, "W starts leading the five through the water")
	await _tap(KEY_R)
	_key(KEY_W, false)
	await _frames(12)
	_check(bay.flow.expected() == &"calibration_ready" and not paused and not bay.mother.returning
		and bay._downstream_gate.collision_layer != 0 and bay.escort._group.is_empty(),
		"R while escorting returns to the keyboard opening and closes the gate")
	_check(bay.rescue.regrouped_juveniles() == original and bay.events._danger.is_empty()
		and bay.alarm_cues._markers.is_empty() and not bay._alarm_letter.visible,
		"the reset has the same five juveniles and no stale alarm or marker")
	await _tap(KEY_ENTER)
	_check(bay.flow.expected() == &"juvenile_danger_started", "the keyboard opening can be played again")


func _pair_center() -> Vector3:
	return bay.rescue.dropout.global_position.lerp(bay.rescue.companion.global_position, 0.5)


func _tap(code: Key, shift := false) -> void:
	_key(code, true, shift)
	await _frames(3)
	_key(code, false, shift)
	await _frames(6)


func _key(code: Key, pressed: bool, shift := false) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.shift_pressed = shift
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _check(condition: bool, label: String) -> void:
	_checks += 1
	_failures += int(not condition)
	print("%s %s" % ["PASS" if condition else "FAIL", label])
