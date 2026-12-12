extends SceneTree
## Opening entry replay through the real gateway and production mother clock.

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")

class ReunionHapticProbe extends Node:
	var quality: StringName

	func request_juvenile_haptic(_gains: Vector2, requested: StringName) -> bool:
		quality = requested
		return true


var bay
var _finished := 0
var _checks := 0
var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	bay = Opening.instantiate()
	bay.get_node("Bay/InputGateway").start_live = false
	bay.get_node("Bay/InputGateway").pose.port = 0
	root.add_child(bay)
	bay.flow.finished.connect(func() -> void: _finished += 1)
	await _frames(12)
	var original: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
	await _from_jaguar_shore()
	await _already_near()
	await _restart_while_escorting(original)
	await _after_refuge_alarm()
	print("Opening reunion %d/%d passed" % [_checks - _failures, _checks])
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
	_check(bay.feedback.active_event == "return_home" and not bay.feedback._player.playing,
		"the opening starts autonomous return without the return prompt tone")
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
	bay.downstream.guard.set_physics_process(false)
	await _tap(KEY_9, true)
	var mother = bay.mother
	var center := _pair_center()
	var original: Vector3 = bay.rescue.dropout.global_position
	bay.rescue.dropout.global_position = bay.get_node("JaguarCounter/Shallows").global_position
	mother._motor.reset_main_at(Transform3D(mother.global_basis, Vector3(center.x, mother.global_position.y, center.z)))
	bay.downstream.guard.set_physics_process(true)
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
		and not bay.alarm_cues.has_individual_alarm() and not bay._alarm_letter.visible,
		"the reset has the same five juveniles and no stale alarm or letter")
	await _tap(KEY_ENTER)
	_check(bay.flow.expected() == &"juvenile_danger_started", "the keyboard opening can be played again")


func _after_refuge_alarm() -> void:
	var guard = bay.downstream.guard
	guard.set_physics_process(false)
	bay._enter_preview(Flow.Beat.AMBUSH)
	var countdown := [100.0]
	var original_clock: Callable = guard.alarm.clock
	guard.alarm.clock = func() -> float: return countdown[0]
	var healed_events: Array[StringName] = []
	var record := func(event: StringName, quality: StringName) -> void:
		if event == &"reunion":
			healed_events.append(quality)
	guard.feedback.guard_event_reported.connect(record)
	var adapter: Node = guard.feedback.adapter
	var probe := ReunionHapticProbe.new()
	root.add_child(probe)
	guard.feedback.adapter = probe
	var center: Vector3 = bay.reunion.guard_reunion_center()
	var mother_health = guard.life.receiver_for(bay.mother).health
	var group_health = guard.life.receiver_for(bay.rescue.dropout).health
	mother_health.hp -= 1
	group_health.hp -= 1
	await _frames(3)
	_check(center.is_finite() and guard.alarm.species == &"jaguar"
		and healed_events.is_empty() and mother_health.hp < mother_health.max_hp and group_health.hp < group_health.max_hp,
		"being next to the refuge shoal during a strong alarm does not heal")

	var refuge = bay.ambush.refuge_threat
	var jaguar = bay.counter.jaguar
	var range_m: float = guard.tegu_pack.danger_radius()
	var out_of_range := center + Vector3.RIGHT * (range_m + 1.0)
	jaguar.global_position = out_of_range
	refuge.update_alarm_range(true)
	await _frames(4)
	_check(guard.alarm.species == &"" and healed_events == [&"gentle"]
		and mother_health.hp == mother_health.max_hp and group_health.hp == group_health.max_hp,
		"out-of-range removal heals the mother and group once through GuardLife")
	_check(bay.flow.beat == Flow.Beat.AMBUSH and jaguar.active_in_level
		and guard.spatial_hearing.source == &"juvenile_reunion" and probe.quality == &"gentle",
		"the shared reunion calls and directional haptic start before the physical exit")

	var juveniles: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
	var before := PackedVector3Array()
	for member in juveniles:
		before.append(member.global_position)
	for frame in 60:
		await physics_frame
		bay.opening_juveniles.advance(1.0 / 60.0)
	var moved := false
	var stayed_wet := true
	for index in juveniles.size():
		var point := juveniles[index].global_position
		moved = moved or point.distance_to(before[index]) > 0.04
		stayed_wet = stayed_wet and bay.escort._in_refuge(point)
	_check(moved and stayed_wet and bay.opening_juveniles._circling and healed_events.size() == 1,
		"the shoal uses the shared reunion swim without replaying the restoration")

	var near: Transform3D = bay.mother.global_transform
	var far: Vector3 = bay.get_node("JaguarCounter/Shallows").global_position
	bay.mother._motor.reset_main_at(Transform3D(near.basis, far))
	await _frames(3)
	_check(guard.spatial_hearing.source != &"juvenile_reunion" and probe.quality == &"",
		"leaving the refuge stops the reunion effects")
	bay.mother._motor.reset_main_at(near)
	await _frames(3)
	_check(healed_events.size() == 1, "returning without another alarm does not retry restoration")
	jaguar.global_position = center
	refuge.update_alarm_range(false)
	await _frames(3)
	_check(guard.alarm.species == &"jaguar" and healed_events.size() == 1,
		"jaguar reentry can raise a strong alarm during the opening respite")

	bay.mother._motor.reset_main_at(Transform3D(near.basis, far))
	mother_health.hp -= 1
	jaguar.global_position = out_of_range
	refuge.update_alarm_range(false)
	await _frames(3)
	_check(guard.alarm.species == &"" and healed_events.size() == 1 and mother_health.hp < mother_health.max_hp,
		"clearing a second alarm while the mother is away leaves restoration pending")
	countdown[0] += guard.alarm.strong_respite_seconds + 1.0
	bay.mother._motor.reset_main_at(near)
	await _frames(3)
	_check(healed_events.size() == 2 and mother_health.hp == mother_health.max_hp
		and guard.spatial_hearing.source == &"juvenile_reunion" and probe.quality == &"gentle",
		"late safe arrival consumes the new pending reunion and gets the same feedback")
	jaguar.global_position = center
	refuge.update_alarm_range(false)
	await _frames(3)
	_check(guard.alarm.species == &"jaguar" and guard.spatial_hearing.source == &"juvenile_alarm"
		and probe.quality == &"strong" and healed_events.size() == 2,
		"renewed strong alarm interrupts the active reunion sounds and touch")
	guard.feedback.guard_event_reported.disconnect(record)
	guard.feedback.adapter = adapter
	probe.queue_free()
	guard.alarm.clock = original_clock
	guard.set_physics_process(true)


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
