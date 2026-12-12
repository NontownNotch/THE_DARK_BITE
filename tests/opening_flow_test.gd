extends SceneTree
## Only this test supplies stand-in gameplay results. The scene is exercised through keys.

const Flow = preload("res://scripts/opening/opening_flow.gd")
const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const SEQUENCE := [
	[&"calibration_ready", &"juvenile_danger_started"],
	[&"tegu_approached", &"tegu_hit", &"tegu_withdrawn", &"juveniles_regrouped"],
	[&"jaguar_warning_presented", &"turn_completed_facing_jaguar"],
	[&"jaguar_approached"],
	[&"jaguar_counter_hit", &"mother_recovered_in_shallows"],
	[&"jaguar_sight_disrupted"],
	[&"all_juveniles_in_refuge"],
	[&"jaguar_ambush_hit", &"jaguar_exited_alive"],
	[&"mother_reunited"],
]

class ResultStandIn:
	var sink: Callable

	func send(scope: Vector3i, kind: StringName, id: StringName, success := true) -> bool:
		return sink.call(scope, kind, id, success)

var _checks := 0
var _failures := 0
var _trace: Array[StringName] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_test_flow()
	await _test_opening()
	await _test_alarm_skip()
	await _test_beat_previews()
	await _test_guard_preview()
	print("O03 %d/%d passed" % [_checks - _failures, _checks])
	quit(0 if _failures == 0 else 1)


func _test_flow() -> void:
	var flow := Flow.new()
	var stand_in := ResultStandIn.new()
	stand_in.sink = flow.report
	flow.lifecycle.connect(func(action, _scope, _detail): _trace.append(action))
	flow.finished.connect(func(): _trace.append(&"completion_signal"))
	flow.restart()
	var old := flow.ticket()
	_check(_trace == [&"enter", &"prompt"], "first enter precedes its prompt")
	_check(not stand_in.send(old, &"mother_reunited", &"early"), "future result cannot advance")
	_check(stand_in.send(old, &"calibration_ready", &"initial_input"), "input readiness opens the alarm gate")
	var awaiting_alarm := flow.ticket()
	_check(awaiting_alarm != old and awaiting_alarm.y == Flow.Beat.STRAGGLER, "readiness cannot satisfy the alarm")
	_check(not stand_in.send(old, &"juvenile_danger_started", &"old_gate"), "previous step rejected even within the same beat")
	_check(not stand_in.send(awaiting_alarm, &"juvenile_danger_started", &"early"), "early delivery cannot be restamped")
	_check(not stand_in.send(awaiting_alarm, &"juvenile_danger_started", &"initial_input"), "accepted delivery cannot be restamped")
	_trace.clear()
	flow.restart()
	_check(_trace == [&"leave", &"enter", &"prompt"], "restart cleans up before entering")
	_check(flow.ticket().x != old.x and not stand_in.send(old, &"calibration_ready", &"initial_input"), "same gate in previous run rejected")
	for beat in SEQUENCE.size():
		for step in SEQUENCE[beat].size():
			var kind: StringName = SEQUENCE[beat][step]
			var scope := flow.ticket()
			var event_id := StringName("stand-in/%d/%d" % [beat, step])
			_check(scope.y == beat and scope.z == step and flow.expected() == kind, "expected gate %s" % kind)
			_check(flow.protects_juveniles(), "juveniles protected while waiting for %s" % kind)
			_trace.clear()
			var miss_id := StringName("%s/miss" % event_id)
			_check(stand_in.send(scope, kind, miss_id, false) and flow.ticket() == scope and _trace == [&"retry"], "miss stays in %s" % kind)
			_check(not stand_in.send(scope, kind, miss_id), "duplicate miss cannot become success at %s" % kind)
			_trace.clear()
			_check(stand_in.send(scope, kind, event_id), "current verified result accepted for %s" % kind)
			if beat == Flow.Beat.REUNION:
				_check(_trace == [&"success", &"leave", &"finished", &"completion_signal"], "completion follows reunion cleanup")
			elif step == SEQUENCE[beat].size() - 1:
				_check(_trace == [&"success", &"leave", &"enter", &"prompt"], "next beat follows cleanup for %s" % kind)
			else:
				_check(_trace == [&"success", &"prompt"], "another real result still required after %s" % kind)
			_check(not stand_in.send(scope, kind, event_id), "no repeat of %s" % kind)
	_check(flow.beat == Flow.Beat.COMPLETE and not flow.protects_juveniles(), "completed once after accepting the reunion result")
	_check(not stand_in.send(flow.ticket(), &"mother_reunited", &"late"), "completed sequence accepts no further results")


func _test_opening() -> void:
	var bay := Opening.instantiate()
	bay.get_node("Bay/InputGateway").pose.python_executable = "res://tests/missing_python_for_opening_test.exe"
	root.add_child(bay)
	bay.rescue.set_physics_process(false) # Keep the clock and input test independent of O04's live actors.
	await _frames(6)
	var start: Vector3 = bay.mother.global_position
	var dropout: Node3D = bay.get_node("Bay/Blocking/Dropout")
	var follow: Camera3D = bay.camera_rig.camera
	var presses := [KEY_W, KEY_E, KEY_SPACE, KEY_Q, KEY_RIGHT]
	var calibration_scope: Vector3i = bay.flow.ticket()
	var zone_debug: CanvasLayer = bay.downstream.guard.get_node("GameplayZones/ZoneDebug")
	_check(root.get_camera_3d() == follow and bay._objective.text == "面对摄像头，请勿移动身体或 DualSense"
		and bay._objective.visible and bay._objective.modulate.a > 0.0 and bay._objective.modulate.a < 1.0
		and not bay.controls.visible and not bay.depth_label.visible
		and not bay.action_label.visible and not zone_debug.visible,
		"calibration fades in the centered subtitle and hides the corner text, including guard zone diagnostics")
	_check(bay.gateway.mode == "live_hardware" and bay.gateway.pose_enabled
		and bay.gateway.pose.bridge_status.begins_with("FAILED: missing Python"),
		"the full opening defaults to camera mode and attempts to start the bridge")
	await _tap(KEY_F2)
	_check(bay.gateway.mode == "keyboard_demo" and bay.flow.ticket() == calibration_scope,
		"F2 switches to keyboard without skipping calibration on bridge failure")
	await _tap(KEY_F1)
	_check(bay.controls.visible and "Enter 键盘开始" in bay.controls.text
		and bay.depth_label.visible and bay.action_label.visible and bay._objective.visible and not zone_debug.visible,
		"F1 shows opening readouts while inactive guard diagnostics remain hidden")
	await _tap(KEY_F1)
	_check(not bay.controls.visible and not bay.depth_label.visible and not bay.action_label.visible
		and not zone_debug.visible and bay._objective.visible,
		"F1 hides all corner text again and retains the calibration subtitle")
	for key in presses:
		_key(key, true)
	await _frames(180)
	_check(bay.mother.global_position.distance_to(start) < 0.05 and bay.combat.attack_id == 0 and not bay.splash.pending, "early W/E/Space/Q have no effect while waiting")
	_check(is_zero_approx(bay.camera_rig._look_offset) and bay.flow.ticket() == calibration_scope and not bay.counter.jaguar.visible,
		"waiting and camera-look inputs cannot start a shot")
	var subtitle = bay._objective
	var subtitle_frames := ceili((subtitle.subtitle_hold_seconds + 2.0 * subtitle.subtitle_fade_seconds)
		* Engine.physics_ticks_per_second) + 4
	var saw_fade_out := false
	for frame in subtitle_frames:
		if not subtitle.visible:
			break
		saw_fade_out = saw_fade_out or (subtitle.modulate.a > 0.0 and subtitle.modulate.a < 1.0)
		await physics_frame
	_check(saw_fade_out and not subtitle.visible and subtitle.text.is_empty() and bay.flow.ticket() == calibration_scope,
		"the calibration subtitle fades out while readiness still waits for input")
	await _tap(KEY_ENTER)
	var alarm_scope: Vector3i = bay.flow.ticket()
	var whitewood_start: Vector3 = bay.mother.global_position
	var juvenile_start := dropout.global_transform
	_check(root.get_camera_3d() == bay._rescue_shot and not bay.counter.jaguar.visible and bay.flow.expected() == &"juvenile_danger_started",
		"Enter still confirms keyboard readiness and opens the first alarm shot after the subtitle expires")
	await _frames(30)
	_check(bay.mother.global_position.distance_to(whitewood_start) < 0.05 and bay.combat.attack_id == 0
		and absf(bay.mother.rotation.y) < 0.001 and is_zero_approx(bay.splash.cooldown), "held controls cannot cross the calibration boundary")
	bay.flow.report(alarm_scope, &"juvenile_danger_started", &"fixture/alarm")
	await _frames(4)
	_check(root.get_camera_3d() == follow and bay.mother.global_position.distance_to(whitewood_start) < 0.05,
		"returning to the gameplay camera still requires fresh controls")
	var rescue_scope: Vector3i = bay.flow.ticket()
	for key in presses:
		_key(key, false)
	await _frames(4)
	_key(KEY_W, true)
	await _frames(20)
	_key(KEY_W, false)
	_check(bay.mother.global_position.z < whitewood_start.z - 0.8, "fresh W re-enables the real motor")
	await _tap(KEY_SPACE)
	await _frames(70)
	_check(bay.combat.attack_id == 0 and bay.flow.ticket() == rescue_scope,
		"bite input is blocked during the approach")
	await _tap(KEY_Q)
	await _frames(21)
	_check(not bay.splash.pending and is_zero_approx(bay.splash.cooldown) and bay.flow.ticket() == rescue_scope,
		"splash input is blocked during the approach")
	await _tap(KEY_T)
	_check(bay.flow.ticket() == rescue_scope and root.get_camera_3d() == follow, "T keeps current progress and camera")
	await _frames(170)
	_check(bay.flow.ticket() == rescue_scope and dropout.global_transform == juvenile_start and bay.flow.protects_juveniles(),
		"waiting preserves the juvenile and cannot complete by timeout")
	await _tap(KEY_R)
	var restarted: Vector3i = bay.flow.ticket()
	_check(restarted == Vector3i(alarm_scope.x + 1, 0, 0) and root.get_camera_3d() == follow
		and bay.mother.global_position.distance_to(start) < 0.05 and is_zero_approx(bay.splash.cooldown), "R restarts calibration at the shoal")
	bay.rescue.set_physics_process(true)
	await _test_camera_readiness(bay, restarted, follow)
	bay.queue_free()
	await process_frame


func _test_alarm_skip() -> void:
	var bay := Opening.instantiate()
	bay.get_node("Bay/InputGateway").start_live = false
	root.add_child(bay)
	await _frames(6)
	var calibration_opacity: float = bay._objective.modulate.a
	await _tap(KEY_ENTER)
	_check(bay._objective.visible and bay._objective.modulate.a < calibration_opacity,
		"confirming early starts fading the calibration subtitle immediately")
	var start: Vector3 = bay.mother.global_position
	var scope: Vector3i = bay.flow.ticket()
	await _tap(KEY_ENTER)
	_check(root.get_camera_3d() == bay.camera_rig.camera and bay.flow.ticket() == scope,
		"skipping the moving reveal immediately returns the follow view without advancing the encounter")
	_key(KEY_RIGHT, true)
	await _frames(24)
	_key(KEY_RIGHT, false)
	_check(not is_zero_approx(bay.camera_rig._look_offset) and bay.mother.global_position == start
		and not bay._objective.visible,
		"arrow look works after the skipped shot and the calibration subtitle has cleared")
	_key(KEY_W, true)
	await _frames(360)
	_check(paused and bay.mother.global_position == start and root.get_camera_3d() == bay.camera_rig.camera
		and bay.flow.expected() == &"tegu_approached" and not bay._alarm_letter.visible
		and bay.alarm_cues.has_individual_alarm(),
		"the skipped shot still produces the warning and requires fresh W at handoff")
	_key(KEY_W, false)
	await _frames(4)
	await _tap(KEY_W)
	_check(not paused, "a fresh forward press hands movement back after the skipped shot")
	await _tap(KEY_R)
	_check(not bay.alarm_cues.has_individual_alarm() and not bay._alarm_letter.visible,
		"restart clears the visual alarm")
	bay.queue_free()
	await process_frame


func _test_camera_readiness(bay, scope: Vector3i, follow: Camera3D) -> void:
	var gateway = bay.gateway
	var overlay = bay.debug_overlay
	gateway.mode = "live_hardware"
	gateway.pose_enabled = true
	gateway.require_fresh_opening_intent()
	await _tap(KEY_ENTER)
	_check(bay.flow.ticket() == scope and root.get_camera_3d() == follow
		and bay._objective.text == "面对摄像头，请勿移动身体或 DualSense",
		"Enter cannot bypass an unready camera or replace the calibration subtitle")
	_check(not overlay._preview_image.visible, "calibration waits for an image")
	var image := Image.create(32, 24, false, Image.FORMAT_RGB8)
	image.fill(Color.DARK_CYAN)
	var jpeg := image.save_jpg_to_buffer()
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _frames(2)
	_check(not overlay.visible and overlay._preview_image.visible,
		"calibration shows the tracking frame with F1 diagnostics closed")
	await _tap(KEY_V)
	_check(not overlay._preview_image.visible and bay.flow.ticket() == scope, "V can hide the calibration image")
	await _tap(KEY_V)
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _tap(KEY_F1)
	_check(overlay.visible and overlay._preview_image.visible,
		"F1 can show separate diagnostics alongside the tracking preview")
	gateway.pose._accept({"v": 1, "seq": 1, "valid": true, "quality": 1.0, "side": 0}, Time.get_ticks_msec())
	await _frames(3)
	_check(bay.flow.ticket() == scope, "legacy tracking alone cannot prove camera calibration")
	for packet in [[2, false, 0.0], [3, true, 0.5]]:
		_camera_packet(gateway, packet[0], packet[1], packet[2])
		await _frames(3)
		_check(bay.flow.ticket() == scope and root.get_camera_3d() == follow and bay._camera_ready_hold.is_stopped(),
			"uncalibrated or non-neutral camera remains at the shoal without starting the hold")
	_camera_packet(gateway, 4, true)
	await _frames(3)
	_check(bay.flow.ticket() == scope and root.get_camera_3d() == follow and not bay._camera_ready_hold.is_stopped(),
		"a fresh calibrated neutral camera frame starts the hold at the shoal")
	_camera_packet(gateway, 5, false)
	await _frames(3)
	_check(bay.flow.ticket() == scope and bay._camera_ready_hold.is_stopped(), "tracking loss cancels a running camera hold")
	for sequence in range(6, 55):
		_camera_packet(gateway, sequence, true)
		await _frames(6)
	_check(bay.flow.ticket() == scope and root.get_camera_3d() == follow,
		"the follow camera stays at the shoal through the first 4.9 seconds of the hold")
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	_camera_packet(gateway, 55, true)
	await _frames(12)
	_check(bay.flow.expected() == &"juvenile_danger_started" and root.get_camera_3d() == bay._rescue_shot,
		"the five-second camera hold finishes and starts the alarm shot automatically")
	_check(overlay._preview_image.visible
		and overlay._preview_image.modulate.a > 0.0 and overlay._preview_image.modulate.a < 1.0,
		"calibration completion fades the tracking preview")
	var sequence := 56
	for step in 3:
		_camera_packet(gateway, sequence, true)
		sequence += 1
		await _frames(6)
	_check(overlay.visible and not overlay._preview_image.visible and overlay._preview_image.texture == null,
		"the faded preview stays closed with F1 diagnostics open")
	await _tap(KEY_F1)
	await _tap(KEY_V)
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _frames(2)
	_check(not overlay.visible and overlay._preview_image.visible,
		"V can reopen the tracking preview during play with F1 closed")
	await _tap(KEY_V)
	for step in 60:
		_camera_packet(gateway, sequence, true)
		sequence += 1
		await _frames(6)
		if paused:
			break
	_check(paused and gateway.pose.can_process(), "pose reception stays active while the rescue world is paused")
	_camera_packet(gateway, sequence, false, 0.0, 0.8)
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _frames(3)
	_check(paused and gateway.pose.tracking_lost and overlay._preview_image.visible,
		"an uncalibrated forward packet opens the loss preview and cannot resume the lesson")
	_camera_packet(gateway, sequence + 1, true, 0.6, -0.5)
	await _frames(3)
	_check(paused and not overlay._preview_image.visible,
		"tracking recovery closes the automatic preview without resuming the forward lesson")
	var start: Vector3 = bay.mother.global_position
	_camera_packet(gateway, sequence + 2, true, 0.6, 0.8)
	await _frames(12)
	_check(not paused and bay._forward_dim.visible and bay._forward_dim.self_modulate.a < 1.0
		and not bay._objective.visible and not bay.action_label.visible
		and bay.flow.expected() == &"tegu_approached"
		and bay.mother.global_position.distance_to(start) > 0.02,
		"a valid lowered-head sample resumes the rescue and clears the subtitle while the shade fades")
	await _frames(20)
	_check(not bay._forward_dim.visible, "the lowered-head resume completes its fade-out")


func _test_beat_previews() -> void:
	var bay = Opening.instantiate()
	bay.get_node("Bay/InputGateway").start_live = false
	root.add_child(bay)
	await _frames(6)
	var startup: Vector3i = bay.flow.ticket()
	await _tap(KEY_4)
	_check(bay.flow.ticket() == startup and bay.controls.text == "Enter 键盘开始", "digits alone do not jump and the keyboard start stays visible")
	await _jump(2)
	var rescue_scope: Vector3i = bay.flow.ticket()
	_check(rescue_scope == Vector3i(startup.x + 1, Flow.Beat.RESCUE, 0) and paused
		and bay.rescue.tegu.visible and bay._objective.text == "低头以前进",
		"beat 2 opens the playable forward lesson with the tegu in place")
	_key(KEY_W, true)
	await _wait_for_gate(bay, &"tegu_hit", 330)
	_key(KEY_W, false)
	_check(paused and bay.flow.expected() == &"tegu_hit" and bay.rescue.tegu.active_in_level,
		"beat 2 still requires actual movement before the bite lesson")
	_key(KEY_E, true)
	await _jump(3)
	var warning_frames := ceili(bay.counter.jaguar_warning_lead_seconds * Engine.physics_ticks_per_second)
	await _wait_for_gate(bay, &"turn_completed_facing_jaguar", warning_frames + 8)
	await _frames(3)
	_check(bay.flow.expected() == &"turn_completed_facing_jaguar" and paused and bay._forward_dim.visible
		and bay._objective.text == "按下 L1 + R1 快速转身"
		and bay.counter.jaguar.visible and root.get_camera_3d() == bay.camera_rig.camera
		and not bay.alarm_cues.has_individual_alarm() and not bay.rescue.tegu.visible,
		"jumping from the bite pause opens the quick-turn pause and a held E cannot start it")
	_check(not bay.flow.report(rescue_scope, &"tegu_approached", &"preview/stale"), "a jump rejects the old run's results")
	_key(KEY_E, false)
	await _frames(3)
	await _tap(KEY_E)
	await _wait_for_gate(bay, &"jaguar_approached", 90)
	_check(bay.counter.jaguar.visible and root.get_camera_3d() == bay.camera_rig.camera,
		"beat 3 allows the live approach after a collision-checked turn")
	await _jump(4)
	_check(bay.flow.expected() == &"jaguar_approached" and root.get_camera_3d() == bay.camera_rig.camera
		and bay.counter.jaguar.visible and bay.counter._facing_jaguar()
		and not bay._objective.visible and "W/S 前后" in bay.controls.text,
		"beat 4 starts with the follow camera, approach bindings and no subtitle")
	var start: Transform3D = bay.mother.global_transform
	await _tap(KEY_E)
	await _frames(32)
	_check(is_equal_approx(absf(angle_difference(start.basis.get_euler().y, bay.mother.global_rotation.y)), PI),
		"a second quick turn remains available during the approach")
	await _tap(KEY_SPACE)
	await _frames(65)
	_check(bay.combat.attack_id > 0 and (bay.mother.global_position - start.origin).slide(Vector3.UP).length() < 0.02,
		"the attack remains available and adds no unguided forward lunge")
	await _frames(215)
	_check(bay.counter.jaguar.at_launch() and bay.counter.jaguar.attack.attack_id == 0
		and bay.counter.jaguar.loader.player.current_animation == &"float_idle" and bay.flow.expected() == &"jaguar_approached",
		"after entering the water the waiting jaguar floats and the approach still requires player movement")
	await _jump(5)
	_check(bay.flow.expected() == &"jaguar_counter_hit" and bay.counter.jaguar.receiver.accepted_hits == 0
		and not bay._objective.visible, "beat 5 starts without subtitles and waits for the actual counter result")
	_key(KEY_W, true)
	await _wait_for_gate(bay, &"mother_recovered_in_shallows", 320)
	_key(KEY_W, false)
	_check(bay.flow.expected() == &"mother_recovered_in_shallows" and bay.counter.jaguar.receiver.accepted_hits == 1,
		"beat 5 plays a real leopard hit")
	for number in range(6, 10):
		await _jump(number)
		var splash_lesson := number == 6
		var reunion_prompt := number == 9
		_check(bay.flow.expected() == SEQUENCE[number - 1][0] and ("母鳄回到幼体身边" in bay.controls.text) == reunion_prompt
			and bay._objective.visible == (splash_lesson or reunion_prompt) and paused == splash_lesson
			and (not reunion_prompt or bay._objective.text == "沿水道继续前进进入地图")
			and bay.counter.jaguar.receiver.accepted_hits == 0,
			"beat %d stages the correct tutorial or preview" % number)
		if splash_lesson:
			await _tap(KEY_Q)
	_check(not bay.counter.jaguar.visible, "the reunion preview has the leopard offstage")
	await _jump(1)
	_check(bay.flow.expected() == &"calibration_ready" and root.get_camera_3d() == bay.camera_rig.camera
		and bay.mother.global_transform.is_equal_approx(bay.rescue.calibration_mother.global_transform), "beat 1 returns to the original starting pose")
	await _tap(KEY_R)
	_check(not bay._preview_active and bay.flow.expected() == &"calibration_ready", "R returns to the normal opening")
	bay.queue_free()
	await process_frame


func _test_guard_preview() -> void:
	for from_splash in [false, true]:
		var bay = Opening.instantiate()
		bay.get_node("Bay/InputGateway").start_live = false
		root.add_child(bay)
		await _frames(6)
		var guard = bay.downstream.guard
		var group: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
		var mother = bay.mother
		var motor = mother._motor
		var scope: Vector3i = bay.flow.ticket()
		await _tap(KEY_0)
		_check(bay.flow.ticket() == scope and not guard.opening_completed, "0 without Shift leaves the opening in place")
		if from_splash:
			await _jump(6)
			_check(paused and bay._tutorial == bay.Tutorial.SPLASH, "the splash tutorial is paused before Shift+0")
		_key(KEY_0, true, true)
		await _frames(3)
		_key(KEY_0, false, true)
		await _frames(6)
		var arrival: Marker3D = guard.get_node("OpeningArrival")
		_check(guard.opening_completed and bay.flow.beat == Flow.Beat.COMPLETE and not paused
			and mother.global_position.distance_to(Vector3(arrival.global_position.x, mother.global_position.y,
				arrival.global_position.z)) < 0.05,
			"Shift+0 starts guard play at the existing arrival marker")
		var all_in_guard_water: bool = group.size() == 5 and guard._juveniles.size() == group.size()
		for index in group.size():
			all_in_guard_water = all_in_guard_water and guard._juveniles[index] == group[index] \
				and guard.map.can_swim_at(group[index].global_position)
		_check(guard.mother == mother and guard.mother._motor == motor and all_in_guard_water
			and root.get_camera_3d() == bay.camera_rig.camera and guard.can_spawn(),
			"the same mother, camera and five juveniles are ready in the guard reach")
		var now: float = guard.alarm.clock.call()
		var deadline: float = guard.encounter_clock._deadline()
		_check(deadline > now and guard.jaguar._replacement_at > now
			and guard.tegu_pack.members.is_empty() and guard.jaguar.live_actors().is_empty(),
			"the guard spawn countdowns start fresh")
		var guard_scope: Vector3i = bay.flow.ticket()
		_key(KEY_0, true, true)
		await _frames(3)
		_key(KEY_0, false, true)
		_check(guard_scope == bay.flow.ticket() and deadline == guard.encounter_clock._deadline(),
			"repeating Shift+0 during guard play leaves its state intact")
		var position: Vector3 = mother.global_position
		_key(KEY_W, true)
		await _frames(18)
		_key(KEY_W, false)
		_check(mother.global_position.z > position.z + 0.25, "guard movement works immediately after the shortcut")
		bay.queue_free()
		await process_frame


func _wait_for_gate(bay, gate: StringName, frames: int) -> void:
	for index in frames:
		if bay.flow.expected() == gate:
			return
		await physics_frame


func _jump(number: int) -> void:
	var key := (KEY_1 + number - 1) as Key
	_key(key, true, true)
	await _frames(3)
	_key(key, false, true)
	await _frames(6)


func _camera_packet(gateway, sequence: int, calibrated: bool, turn := 0.0, forward := 0.0) -> void:
	gateway.pose._accept({"v": 3, "seq": sequence, "valid": true, "quality": 1.0,
		"side": int(signf(turn)), "x": turn, "forward": forward, "capture_id": sequence,
		"capture_age_ms": 0, "sent_unix_ms": Time.get_unix_time_from_system() * 1000.0,
		"session": "opening-calibration-test", "revision": 1, "calibrated": calibrated,
		"paused": false}, Time.get_ticks_msec())


func _tap(key: Key) -> void:
	_key(key, true)
	await _frames(3)
	_key(key, false)
	await _frames(3)


func _key(key: Key, pressed: bool, shift := false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	event.shift_pressed = shift
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for index in count:
		await physics_frame


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
