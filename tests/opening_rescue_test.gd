extends SceneTree
## Drive the real scene through InputGateway. All encounter evidence comes from actors.

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")
const SharedBiteSettings = preload("res://resources/animal/p08_bite_settings.tres")
const JaguarClips = preload("res://resources/animal/jaguar_p09_v1.tres")

class TriggerOutput extends "res://scripts/input/dualsense_triggers.gd":
	var modes: Array[String] = []
	func _start() -> void:
		_attempted = true
	func _send(command: Dictionary) -> bool:
		modes.append(command.mode)
		return true

class TestTriggers extends "res://scripts/input/dualsense_adapter.gd":
	var attached := false
	var left := 0.0
	var right := 0.0
	var l1 := false
	var r1 := false
	func _init() -> void:
		adaptive_triggers = TriggerOutput.new()
	func sample(_delta: float) -> Dictionary:
		return {"connected": attached, "left": left, "right": right, "l1": l1, "r1": r1}
	func update_attack_feedback(ready: bool, controls_released: bool = true) -> void:
		adaptive_triggers.set_ready(ready and attached, controls_released)
	func request_attack_trigger(strong: bool, gain: float) -> bool:
		return adaptive_triggers.attack(strong, gain)

var _checks := 0
var _failures := 0
var _bay


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	AudioServer.set_bus_mute(0, true)
	var shared_mouth: Vector3 = SharedBiteSettings.mouth_offset_m
	_bay = Opening.instantiate()
	_bay.get_node("Bay/InputGateway").start_live = false
	var triggers: TestTriggers
	if "--synthetic-triggers" in OS.get_cmdline_user_args():
		var gateway = _bay.get_node("Bay/InputGateway")
		gateway.controller.free()
		triggers = TestTriggers.new()
		gateway.controller = triggers
	root.add_child(_bay)
	var rescue = _bay.rescue
	var juveniles: Array[MeshInstance3D] = rescue._shoal_juveniles
	var shoal_starts: Array[Vector3] = []
	for juvenile in juveniles:
		shoal_starts.append(juvenile.global_position)
	var dropout: Vector3 = rescue.dropout.global_position
	var original_yaw: float = rescue.dropout.rotation.y
	var dropout_id: int = rescue.dropout.get_instance_id()
	var shoal: Vector3 = _bay.get_node("Bay/Marks/Shoal").global_position
	var whitewood: Vector3 = _bay.get_node("Bay/Props/Whitewood").global_position
	var old_distance := (Vector3(-3.7, 0, -12.5) - shoal).slide(Vector3.UP).length()
	var new_distance := (whitewood - shoal).slide(Vector3.UP).length()
	var mother_at_shoal: Vector3 = _bay.mother.global_position
	var tegu_start: Vector3 = rescue.tegu.global_position
	var flanks: Array = rescue.flanks.members
	var jaguar = _bay.counter.jaguar
	_check(_bay._bite_available, "uses the production P06 bite")
	_check(_bay.bite.settings != SharedBiteSettings and SharedBiteSettings.mouth_offset_m == shared_mouth
		and _bay.bite.sweep.settings == _bay.bite.settings, "the opening fits its own sweep without changing the shared bite settings")
	_check(absf(new_distance * 2.0 - old_distance) <= 0.02, "whitewood is half its previous planar distance from the shoal")
	_check(_uses_model_textures(_bay.bite._driver.loader.model)
		and _uses_model_textures(rescue._dropout_visual._loader.model)
		and _uses_model_textures(rescue._companion_visual._loader.model)
		and _uses_model_textures(rescue.tegu._loader.model),
		"mother, juveniles and tegu display their original model materials")
	await _frames(12)
	var follow: Camera3D = _bay.camera_rig.camera
	var visible_juveniles := juveniles.size() == 4
	for juvenile in juveniles:
		var ray := PhysicsRayQueryParameters3D.create(follow.global_position, juvenile.global_position, _bay.mother.obstacle_mask)
		visible_juveniles = (visible_juveniles and juvenile.is_visible_in_tree()
			and follow.is_position_in_frustum(juvenile.global_position)
			and follow.get_world_3d().direct_space_state.intersect_ray(ray).is_empty())
	_check(visible_juveniles, "four juveniles are visible from the ordinary follow camera at startup")
	_check(rescue.dropout.is_visible_in_tree() and dropout.distance_to(_bay.get_node("Bay/Props/Whitewood").global_position) < 3.0
		and not juveniles.has(rescue.dropout), "the fifth juvenile already exists beside whitewood during calibration")
	await _frames(198)
	var group_center := Vector3.ZERO
	for index in juveniles.size():
		group_center += juveniles[index].global_position / juveniles.size()
	_check(root.get_camera_3d() == _bay.camera_rig.camera and _bay.mother.global_position == mother_at_shoal
		and (-_bay.mother.global_basis.z).dot((group_center - mother_at_shoal).normalized()) > 0.9,
		"normal follow view watches upstream juveniles from a stationary mother")
	_check(_group_stays_at_shoal(juveniles, shoal_starts) and _mother_fits_in_shoal(),
		"mother fits the shoal and the four can move around their starting center")
	_check(_bay.flow.expected() == &"calibration_ready" and not jaguar.visible and not rescue.tegu.visible
		and not _bay.alarm_cues.has_individual_alarm() and not _bay._alarm_letter.visible, "waiting cannot start a shot or an alarm")
	var follow_position: Vector3 = follow.global_position
	var dim: ColorRect = _bay._forward_dim
	await _tap(KEY_ENTER)
	var closeup: Camera3D = _bay._rescue_shot
	_check(root.get_camera_3d() == closeup and not rescue.tegu.visible and closeup.global_position.distance_to(follow_position) < 1.0,
		"the push-in begins from the live follow viewpoint")
	_check(closeup.environment == follow.environment and _bay.mother.global_position == mother_at_shoal,
		"the follow lighting and on-screen mother position carry through the push")
	_check(rescue.dropout.get_instance_id() == dropout_id and rescue.dropout.global_position == dropout
		and rescue.dropout.rotation.y == original_yaw and rescue.dropout.is_visible_in_tree(),
		"the moving shot observes the same lone juvenile already beside whitewood")
	await _frames(20)
	_check(_bay._objective.text.is_empty() and not rescue.tegu.visible and not dim.visible,
		"the push starts without a top subtitle or an early tegu entrance")
	_check(rescue.dropout.global_position == dropout and _group_stays_at_shoal(juveniles, shoal_starts)
		and rescue.tegu.global_position == tegu_start, "the animals stay in place at the start of the push")
	await _frames(143)
	_check(root.get_camera_3d() == closeup and not closeup.global_transform.is_equal_approx(_bay._alarm_closeup)
		and rescue.tegu.visible and rescue.tegu.global_position != tegu_start,
		"at the original 2.8 seconds the push is still moving and the tegu is approaching")
	_check(flanks.size() == 2 and flanks.all(func(flank):
		return flank.actor.visible and not flank.actor.global_position.is_equal_approx(flank.points[0].global_position)),
		"both flanks advance from other directions during the same opening shot")
	_check(not rescue._tegu_in_water() and not _bay.alarm_cues.has_individual_alarm() and rescue.dropout.rotation.y == original_yaw,
		"land approach creates neither an alarm nor a look-back")
	await _wait_for(&"tegu_approached", 330)
	var water_position: Vector3 = rescue.tegu.global_position
	_check(rescue._tegu_in_water() and water_position.distance_to(rescue.water_entry.global_position) < 0.2
		and water_position.distance_to(dropout) > rescue.alarm_distance_m
		and _bay.events.active_dangers().any(func(event): return event.mark_location and event.juvenile == rescue.dropout)
		and not _bay._alarm_letter.visible and rescue.dropout.rotation.y != original_yaw,
		"the straggler looks back and alerts on actual water entry while the tegu is still far away")
	_check(_bay._objective.text.is_empty() and not dim.visible,
		"the alarm starts without readouts or darkening during the push")
	var start: Vector3 = _bay.mother.global_position
	_key(KEY_W, true)
	await _frames(100)
	_check(_bay.mother.global_position.distance_to(start) < 0.05 and root.get_camera_3d() == closeup
		and closeup.global_position.distance_to(dropout) < follow_position.distance_to(dropout)
		and closeup.is_position_in_frustum(rescue.tegu.global_position) and closeup.is_position_in_frustum(dropout),
		"the closer shot holds both subjects in frame during the swim")
	_check(rescue.tegu.global_position.distance_to(water_position) > 2.0 and rescue.playing_water_approach(),
		"the tegu continues a sustained water approach after the entry alarm")
	var approach_ticks := 100
	for frame in 360:
		if not rescue.playing_water_approach():
			break
		await physics_frame
		approach_ticks += 1
	var tegu_facing: Vector3 = -rescue.tegu.global_basis.z
	var toward_dropout: Vector3 = (dropout - rescue.tegu.global_position).slide(Vector3.UP).normalized()
	_check(root.get_camera_3d() == follow and tegu_facing.dot(toward_dropout) > 0.999
		and rescue.tegu.global_position.is_equal_approx(rescue.get_node("Threat").global_position),
		"the next shot begins on the same frame the tegu reaches its mark facing the juvenile")
	_check(rescue.flanks.is_ready() and flanks.all(func(flank):
		var point: Vector3 = flank.actor.global_position
		return (point.is_equal_approx(flank.points[-1].global_position) and _bay.escort.wet_at(point)
			and flank.alarmed and not flank.actor.active_in_level)),
		"both flanks reach distinct water approaches and share the warning without intercepting the tutorial bite")
	_check(paused and dim.visible and dim.size == root.get_visible_rect().size
		and _bay._objective.visible and _bay._objective.text == "低头以前进" and _bay._objective.z_index > dim.z_index
		and is_zero_approx(dim.self_modulate.a),
		"the camera cuts and pauses with the subtitle before the full-screen layer starts dimming")
	_check(is_equal_approx(_bay.alarm_push_seconds, 5.6) and closeup.global_transform.is_equal_approx(_bay._alarm_closeup)
		and is_equal_approx(closeup.fov, _bay._alarm_closeup_fov),
		"the full 5.6 second push completes before the immediate handoff")
	var water_distance: float = rescue.water_entry.global_position.distance_to(rescue.tegu.global_position)
	var old_approach_seconds := water_distance / 1.45
	_check(absf(float(approach_ticks) / Engine.physics_ticks_per_second - old_approach_seconds * 0.5) < 0.06,
		"the tegu covers the original approach water leg in half the time")
	await _frames(10)
	_check(paused and _bay.mother.global_position == mother_at_shoal and _group_stays_at_shoal(juveniles, shoal_starts)
		and _bay.alarm_cues.has_individual_alarm(), "a W held during the prior shot leaves the handoff paused on the opening marks")
	_check(paused and dim.self_modulate.a > 0.0 and dim.self_modulate.a < 1.0,
		"the new shot gradually darkens while the world is paused")
	_key(KEY_W, false)
	await _frames(900)
	_check(paused and _bay.flow.expected() == &"tegu_approached" and not jaguar.visible
		and rescue.dropout.global_position == dropout and _bay.alarm_cues.has_individual_alarm()
		and is_equal_approx(dim.self_modulate.a, 1.0),
		"long silent waiting leaves the rescue paused and available")
	await _check_pause_ui("forward tutorial", mother_at_shoal)
	await _tap(KEY_S)
	await _tap(KEY_SPACE)
	await _tap(KEY_ENTER)
	_check(paused and _bay.combat.attack_id == 0 and _bay.mother.global_position == mother_at_shoal,
		"backward, bite and Enter do not resume or advance the lesson")
	await _tap(KEY_W)
	_check(not paused and dim.visible and dim.self_modulate.a > 0.0 and dim.self_modulate.a < 1.0
		and _bay._objective.text.is_empty() and not _bay._objective.visible and not _bay.action_label.visible
		and _bay.gateway.process_mode == Node.PROCESS_MODE_INHERIT,
		"a fresh W tap resumes with no subtitles and starts a gradual fade-out")
	await _frames(26)
	_check(not dim.visible and is_zero_approx(dim.self_modulate.a),
		"the dim layer finishes fading to clear")
	var waiting_position: Vector3 = _bay.mother.global_position
	var waiting_yaw: float = _bay.mother.global_rotation.y
	_key(KEY_S, true)
	_key(KEY_D, true)
	_key(KEY_RIGHT, true)
	await _tap(KEY_SPACE)
	await _tap(KEY_E)
	await _tap(KEY_Q)
	await _tap(KEY_F4)
	await _frames(36)
	_check(_bay.mother.global_position.is_equal_approx(waiting_position)
		and is_equal_approx(_bay.mother.global_rotation.y, waiting_yaw)
		and _bay.flow.expected() == &"tegu_approached" and _bay.combat.attack_id == 0
		and not _bay.splash.pending and is_zero_approx(_bay.splash.cooldown),
		"reverse, steering, far bite, quick turn and splash cannot move or act while stopped")
	_check(root.get_camera_3d() == follow and is_zero_approx(_bay.camera_rig._look_offset),
		"manual camera controls are unavailable during the forward lesson")
	var initial_alignment: float = (-_bay.mother.global_basis.z).dot(rescue._target_offset().normalized())
	_key(KEY_W, true)
	await _frames(60)
	_check(_bay.mother.global_position.distance_to(waiting_position) > 2.0
		and (-_bay.mother.global_basis.z).dot(rescue._target_offset().normalized()) > initial_alignment,
		"W still drives automatic alignment with opposite movement keys held")
	_key(KEY_W, false)
	Input.flush_buffered_events()
	var release_position: Vector3 = _bay.mother.global_position
	await _frames(24)
	var release_travel: Vector3 = (_bay.mother.global_position - release_position).slide(Vector3.UP)
	_check(release_travel.is_zero_approx() and _bay.flow.expected() == &"tegu_approached",
		"releasing W stops forward travel without ending the approach lesson")
	_key(KEY_S, false)
	_key(KEY_D, false)
	_key(KEY_RIGHT, false)
	await _tap(KEY_T)
	_check(_bay.flow.expected() == &"tegu_approached", "recalibration preserves rescue")
	_key(KEY_W, true)
	await _frames(4)
	_key(KEY_SPACE, true)
	await _wait_for(&"tegu_hit", 500)
	var arrived_position: Vector3 = _bay.mother.global_position
	await _frames(65)
	_check(_bay.flow.expected() == &"tegu_hit" and _bay.mother.global_position == arrived_position
		and rescue._within_bite_prompt() and absf(rescue._target_offset().length() - rescue._bite_stop_distance()) < 0.02,
		"reaching the bite mark stops the mother even while W is held")
	_check(paused and _bay._objective.visible and _bay._objective.text == "按下 L2 + R2 以攻击"
		and "Space 攻击" in _bay.controls.text and is_equal_approx(dim.self_modulate.a, 1.0)
		and _bay.alarm_cues.has_individual_alarm() and _bay.combat.attack_id == 0 and rescue.dropout.global_position == dropout,
		"the bite mark pauses and dims with the attack tutorial despite a previously held Space")
	await _check_pause_ui("attack tutorial", arrived_position)
	var clearance := _gap_to_hurtbox(rescue, true)
	_check(clearance >= rescue.bite_gap_m - 0.02, "the ready pose leaves a gap between the fitted snout and tegu hurtbox")
	print("Opening stop: %.4f m center distance, %.4f m snout to hurtbox" % [rescue._target_offset().length(), clearance])
	_key(KEY_SPACE, false)
	await _tap(KEY_Q)
	await _tap(KEY_E)
	await _tap(KEY_F4)
	_check(paused and _bay.combat.attack_id == 0 and _bay.mother.global_position == arrived_position
		and root.get_camera_3d() == follow, "unrelated inputs cannot leave the attack tutorial")

	var bite_position: Vector3 = rescue.tegu.global_position
	var attack_heading: float = _bay.mother.global_rotation.y
	if triggers != null:
		var output: TriggerOutput = triggers.adaptive_triggers
		_check(not output.modes.has("feedback"), "without a USB device the trigger wall stays off")
		triggers.attached = true
		triggers.left = 0.9
		await _tap(KEY_F3)
		_check(_bay.gateway.mode == "live_hardware" and not output.modes.has("feedback"),
			"held trigger cannot arm the wall when entering USB mode in the tutorial")
		triggers.left = 0.0
		await _frames(48)
		_check(paused and output.modes.count("feedback") == 1 and output.modes.back() == "feedback",
			"release arms the trigger wall while the attack tutorial is still paused")
		triggers.left = 0.9
		await _frames(4)
		_check(paused and _bay.combat.attack_id == 0 and output.modes.back() == "feedback",
			"a single trigger preserves the wall and cannot leave the attack tutorial")
		triggers.right = 0.9
		await _frames(8)
		_check(not paused and _bay.combat.attack_id > 0, "both triggers start the production bite directly from pause")
		_check(output.modes.slice(-3) == ["feedback", "off", "vibration"] and output.modes.count("vibration") == 1,
			"accepted bite drops the wall before sending one recoil pulse")
		triggers.left = 0.0
		triggers.right = 0.0
		_bay.gateway.mode = "keyboard_demo"
	else:
		await _tap(KEY_SPACE)
		_check(not paused and _bay.combat.attack_id > 0, "one Space press starts the production bite directly from pause")
	_key(KEY_D, true)
	_key(KEY_Q, true)
	_key(KEY_E, true)
	_key(KEY_R, true)
	_key(KEY_F4, true)
	await _frames(3)
	_check(_bay._attack_locked and not _bay._objective.visible and not _bay.action_label.visible
		and not _bay.splash.pending and _bay.splash.cooldown == 0.0 and root.get_camera_3d() == follow
		and is_equal_approx(_bay.mother.global_rotation.y, attack_heading),
		"held movement, quick turn, splash, reset and camera keys are ignored while biting")
	for key in [KEY_W, KEY_D, KEY_Q, KEY_E, KEY_R, KEY_F4]:
		_key(key, false)
	await _wait_for(&"tegu_withdrawn", 170)
	_check(_bay.flow.expected() == &"tegu_withdrawn" and _bay.combat.last_result.get("hits", 0) == 1
		and rescue.tegu.accepted_attack_id == _bay.combat.last_result.get("attack_id")
		and rescue.tegu.dead and not rescue.tegu.active_in_level and not jaguar.visible,
		"the accepted tutorial bite kills the original tegu")
	_check(_bay._action_text == "咬中" and not _bay.feedback.history.any(
		func(entry: String): return entry.begins_with("attack_weak ")),
		"a successful bite keeps the readout without a second tone or basic rumble")
	_check(_gap_to_hurtbox(rescue, false) > 0.0, "the bite makes contact without advancing the mother's torso into the tegu")
	_check(not _bay._objective.visible and not _bay.action_label.visible,
		"the hit and retreat do not display action captions")
	var regroup_position: Vector3 = rescue.get_node("Regroup").global_position
	var started_during_bite := false
	var arrived := false
	var waited_for_group_alarm := true
	var kept_follow := true
	var held_after_bite := false
	var held_in_place := true
	var hold_pose := Transform3D.IDENTITY
	var saw_first_exit := false
	var waited_for_second_exit := true
	var saw_death := false
	var swim_ticks := 0
	for frame in 360:
		var juvenile_position: Vector3 = rescue.dropout.global_position
		if not arrived and juvenile_position != dropout:
			if swim_ticks == 0:
				started_during_bite = _bay._attack_locked
			swim_ticks += 1
			arrived = juvenile_position.is_equal_approx(regroup_position)
		if not _bay._attack_locked:
			if not held_after_bite:
				held_after_bite = true
				hold_pose = _bay.mother.global_transform
				_key(KEY_W, true)
			held_in_place = held_in_place and _bay.mother.global_transform.is_equal_approx(hold_pose)
		var remaining := 0
		for flank in flanks:
			remaining += int(flank.actor.visible)
		kept_follow = kept_follow and root.get_camera_3d() == follow and (remaining == 0 or not jaguar.visible)
		if remaining == 1:
			saw_first_exit = true
			waited_for_second_exit = waited_for_second_exit and _bay.flow.expected() == &"tegu_withdrawn" \
				and _bay.downstream.guard.alarm.species == &"tegu"
		saw_death = saw_death or rescue.tegu._loader.player.assigned_animation == &"death"
		if _bay.flow.expected() == &"turn_completed_facing_jaguar":
			waited_for_second_exit = waited_for_second_exit and remaining == 0
			break
		waited_for_group_alarm = waited_for_group_alarm and not _bay._objective.visible
		await physics_frame
	_check(saw_death and rescue.tegu.global_position.is_equal_approx(bite_position),
		"the original tegu plays its death clip and stays where it was bitten")
	_check(saw_first_exit and waited_for_second_exit, "the first flank to leave cannot unlock quick turn")
	var swim_seconds := float(swim_ticks) / Engine.physics_ticks_per_second
	var expected_swim_seconds: float = dropout.distance_to(regroup_position) / rescue.juvenile_swim_speed_mps
	_check(started_during_bite and arrived and absf(swim_seconds - expected_swim_seconds) < 0.04,
		"the straggler starts on the hit and swims home at the configured speed across multiple frames")
	print("Opening regroup: %.4f s measured across %d frames at %.4f m/s configured" % [
		swim_seconds, swim_ticks, rescue.juvenile_swim_speed_mps])
	_check(held_after_bite and held_in_place, "W cannot move the mother between bite recovery and the group alarm")
	_check(kept_follow and _bay.get_node_or_null("Reveal/Regroup") == null,
		"attack, retreat and both alarms keep the gameplay camera, with the jaguar hidden until the flanks leave")
	_check(flanks.all(func(flank):
		return (not flank.actor.visible and not flank.actor.dead and flank.next_point < 0
			and flank.actor.global_position.is_equal_approx(flank.points[0].global_position)))
		and not _bay.alarm_cues.has_individual_alarm() and not _bay._alarm_letter.visible,
		"both survivors reach their own exits alive and the first alarm clears")
	var regrouped_homes := shoal_starts.duplicate()
	regrouped_homes.append(regroup_position)
	_check(waited_for_group_alarm and _bay.flow.expected() == &"turn_completed_facing_jaguar"
		and arrived and _group_stays_at_shoal(rescue.regrouped_juveniles(), regrouped_homes),
		"the replacement alarm waits for the straggler to reach the shoal")
	await _frames(3)
	_check(paused and dim.visible and _bay._objective.visible and not _bay.action_label.visible
		and _bay._objective.text == "按下 L1 + R1 快速转身", "the rescue hands off to the quick-turn pause with the exact subtitle")
	await _test_jaguar_counter(hold_pose, follow, triggers)
	await _tap(KEY_R)
	_check(not jaguar.visible and rescue.dropout.global_position == dropout and rescue.dropout.get_instance_id() == dropout_id
		and _group_stays_at_shoal(juveniles, shoal_starts)
		and root.get_camera_3d() == _bay.camera_rig.camera and _bay.flow.expected() == &"calibration_ready"
		and rescue.tegu.global_position.distance_to(tegu_start) < 0.4
		and not rescue.tegu.dead and rescue.tegu.accepted_attack_id == 0
		and flanks.all(func(flank): return not flank.actor.visible and flank.next_point == 1 and not flank.alarmed)
		and not _bay.alarm_cues.has_individual_alarm(),
		"restart restores actors and clears the previous contact and alarm")
	_check(_bay._objective.visible and _bay._objective.text == "面对摄像头，请勿移动身体或 DualSense",
		"restart restores the calibration subtitle at the beginning")
	await _tap(KEY_ENTER)
	await _tap(KEY_R)
	await _frames(350)
	_check(_bay.flow.expected() == &"calibration_ready" and root.get_camera_3d() == follow
		and not rescue.tegu.visible and rescue.tegu.global_position == tegu_start,
		"restart during the push cancels the pending tegu entrance")
	await _tap(KEY_ENTER)
	await _frames(355)
	_check(paused and dim.self_modulate.a > 0.0 and dim.self_modulate.a < 1.0,
		"the forward lesson begins fading again on the restarted rescue")
	await _tap(KEY_R)
	_check(not paused and not _bay._forward_dim.visible and _bay.flow.expected() == &"calibration_ready",
		"restart during the lesson releases its pause and dim")
	await _tap(KEY_ENTER)
	await _frames(355)
	var partial_opacity := dim.self_modulate.a
	await _tap(KEY_W)
	_check(not paused and dim.self_modulate.a > 0.0 and dim.self_modulate.a < partial_opacity,
		"W during fade-in reverses from the current opacity")
	await _tap(KEY_R)
	_check(not dim.visible and not paused, "restart during fade-out clears the remaining dim")
	await _tap(KEY_ENTER)
	await _frames(355)
	_check(paused, "the reloaded run still pauses at the handoff")
	_bay.queue_free()
	await process_frame
	await process_frame
	_check(not paused, "leaving the opening while paused releases its tree pause")
	print("Opening O04: %d/%d passed" % [_checks - _failures, _checks])
	quit(1 if _failures else 0)


func _check_pause_ui(lesson: String, frozen_position: Vector3) -> void:
	var gateway = _bay.gateway
	var overlay = _bay.debug_overlay
	var previous_mode: String = gateway.mode
	var previous_pose: bool = gateway.pose_enabled
	var previous_note: String = gateway.note
	gateway.mode = "live_hardware"
	gateway.pose_enabled = true
	await _frames(3)
	_check(paused and _bay.controls.can_process() and overlay.can_process()
		and not overlay._preview_image.visible and overlay._preview_http.can_process()
		and _bay._objective.visible and not _bay.controls.visible and not _bay.depth_label.visible
		and not _bay.action_label.visible
		and not _bay.rescue.can_process() and not _bay.camera_rig.can_process(),
		"%s keeps teaching text visible while gameplay is paused and readouts are hidden" % lesson)
	gateway.note = "pause UI refresh"
	await _tap(KEY_F1)
	_check(overlay.visible and _bay.controls.visible and not overlay._preview_image.visible
		and _bay._objective.visible and _bay._alarm_letter.visible and _bay.depth_label.visible
		and "pause UI refresh" in overlay._label.text, "%s F1 reveals live UI without hiding the lesson" % lesson)
	await _tap(KEY_V)
	var jpeg := Image.create(32, 24, false, Image.FORMAT_RGB8).save_jpg_to_buffer()
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _frames(2)
	_check(overlay._preview_image.visible, "%s V opens the preview while paused" % lesson)
	await _tap(KEY_V)
	await _tap(KEY_F1)
	_check(not overlay._preview_image.visible and not _bay._alarm_letter.visible and not overlay.visible
		and not _bay.controls.visible and _bay._objective.visible and not _bay.depth_label.visible
		and not _bay.action_label.visible
		and paused and _bay.mother.global_position == frozen_position, "%s hides readouts while the lesson stays on screen" % lesson)
	gateway.note = previous_note
	gateway.pose_enabled = previous_pose
	gateway.mode = previous_mode


func _test_jaguar_counter(rescue_pose: Transform3D, follow: Camera3D, triggers: TestTriggers) -> void:
	var counter = _bay.counter
	var jaguar = counter.jaguar
	var mother = _bay.mother
	var direct := "--direct-counter" in OS.get_cmdline_user_args()
	_key(KEY_W, false)
	_check(root.get_camera_3d() == follow and mother.global_transform.is_equal_approx(rescue_pose)
		and jaguar.visible and _bay.downstream.guard.alarm.species == &"jaguar" and "W 前进" not in _bay.controls.text,
		"the strong alarm and visible jaguar are already present at the turn lesson")
	var jaguar_before_turn: Vector3 = jaguar.global_position
	_key(KEY_RIGHT, true)
	_key(KEY_W, true)
	for key in [KEY_S, KEY_A, KEY_D, KEY_Q, KEY_SPACE, KEY_F4]:
		await _tap(key)
	await _tap(KEY_ENTER)
	await _frames(150)
	_key(KEY_RIGHT, false)
	_key(KEY_W, false)
	_check(_bay.flow.expected() == &"turn_completed_facing_jaguar" and mother.global_transform.is_equal_approx(rescue_pose)
		and paused and root.get_camera_3d() == follow and jaguar.global_position.is_equal_approx(jaguar_before_turn)
		and is_equal_approx(_bay._forward_dim.self_modulate.a, 1.0),
		"movement, bite, splash, camera, Enter and waiting leave the dimmed turn lesson paused")

	var blocker := StaticBody3D.new()
	blocker.disable_mode = CollisionObject3D.DISABLE_MODE_KEEP_ACTIVE
	var hull := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.25, 1.0, 0.25)
	hull.shape = box
	blocker.add_child(hull)
	_bay.add_child(blocker)
	blocker.global_position = rescue_pose * Vector3(-1.15, 0.1, -0.9)
	await _frames(4)
	if triggers != null:
		_bay.gateway.mode = "live_hardware"
		triggers.l1 = true
		triggers.r1 = true
		await _frames(3)
		_check(paused, "shoulders already held when the controller starts polling cannot lift the pause")
		triggers.l1 = false
		triggers.r1 = false
		await _frames(3)
		triggers.l1 = true
		await _frames(3)
		_check(paused and mother.global_transform.is_equal_approx(rescue_pose), "one shoulder button leaves the quick-turn lesson paused")
		triggers.r1 = true
		await _frames(3)
		_check(not paused and not _bay._objective.visible, "both shoulder buttons lift the pause and clear the quick-turn subtitle")
		triggers.l1 = false
		triggers.r1 = false
		_bay.gateway.mode = "keyboard_demo"
	else:
		_key(KEY_E, true)
		await _frames(3)
		_check(not paused and not _bay._objective.visible, "E lifts the pause and clears the quick-turn subtitle")
		_key(KEY_E, false)
	await _frames(38)
	_check(_bay.flow.expected() == &"turn_completed_facing_jaguar" and "再试一次" in _bay._objective.text
		and jaguar.global_position.is_equal_approx(jaguar_before_turn), "a collision-stopped quick turn cannot start the leopard approach")
	blocker.queue_free()
	mother._motor.reset_main_at(rescue_pose)
	await _frames(45)
	await _tap(KEY_E)
	_check(mother.motion_state == mother.Motion.QUICK_TURN and jaguar.global_position.is_equal_approx(jaguar_before_turn)
		and root.get_camera_3d() == follow, "the follow camera shows the turn before the leopard advances")
	await _wait_for(&"jaguar_approached", 65)
	var turned_pose: Transform3D = mother.global_transform
	_check(is_equal_approx(absf(angle_difference(rescue_pose.basis.get_euler().y, mother.global_rotation.y)), PI)
		and root.get_camera_3d() == follow and jaguar.visible and "W/S 前后" in _bay.controls.text
		and not _bay._objective.visible, "the physical turn starts the approach in the same follow camera")
	_key(KEY_A, true)
	await _tap(KEY_Q)
	_key(KEY_A, false)
	_key(KEY_D, true)
	await _frames(12)
	_check(mother.global_transform.is_equal_approx(turned_pose) and jaguar.attack.attack_id == 0
		and not _bay.splash.pending and is_zero_approx(_bay.splash.cooldown),
		"standing, lateral input and splash cannot move the mother or begin the counter")
	var first_launch: Vector3 = jaguar.launch
	var shared_camera := true
	var moved_together := false
	var entry_in_frame := false
	var stroked_in_water := false
	var last_jaguar: Vector3 = jaguar.global_position
	var last_mother: Vector3 = mother.global_position
	_key(KEY_W, true)
	for frame in 380:
		if _bay.flow.expected() == &"jaguar_counter_hit":
			break
		await physics_frame
		shared_camera = shared_camera and root.get_camera_3d() == follow
		entry_in_frame = entry_in_frame or (jaguar.global_position.y < _bay.water.global_position.y
			and follow.is_position_in_frustum(jaguar.global_position))
		stroked_in_water = stroked_in_water or (jaguar._touching_water() and jaguar.loader.player.current_animation == &"swim")
		moved_together = moved_together or (not jaguar.at_launch()
			and jaguar.global_position.distance_to(last_jaguar) > 0.001
			and mother.global_position.distance_to(last_mother) > 0.001)
		last_jaguar = jaguar.global_position
		last_mother = mother.global_position
	_key(KEY_D, false)
	_check(shared_camera and moved_together and entry_in_frame,
		"the follow camera frames the jaguar entering the water while the mother can advance")
	_check(stroked_in_water, "water contact switches the advancing jaguar to its swimming strokes")
	var at_contact: Vector3 = mother.global_position
	var root_gap: float = at_contact.distance_to(jaguar.global_position)
	print("Opening mutual reach: root gap=%.4f mother reach=%.4f jaguar gap to torso=%.4f jaguar reach=%.4f water depth=%s" % [
		root_gap, counter._mother_attack_range(), jaguar.global_position.distance_to(jaguar.mother_contact_point(mother)),
		jaguar.attack.attack_radius, _bay.water.sample_at(jaguar.global_position).get("depth_m")])
	_check(_bay.flow.expected() == &"jaguar_counter_hit" and counter._within_both_ranges()
		and root_gap > counter._mother_attack_range() - mother.waypoint_tolerance
		and jaguar.global_position.y < _bay.water.global_position.y and counter._in_shallows(jaguar.global_position),
		"the approach stops at mutual reach with the jaguar physically in shallow water")
	await _frames(4)
	_key(KEY_W, false)
	_check((mother.global_position - at_contact).slide(Vector3.UP).length() < 0.01,
		"holding forward at mutual reach cannot move through the jaguar")
	_check(counter._response == counter.Response.AVAILABLE and jaguar.attack.attack_id == 0
		and jaguar.loader.player.current_animation == &"float_idle" and not _bay._objective.visible,
		"the confirmed jaguar stops and floats while the player's response window is open")
	var remaining_frames := ceili(counter._response_seconds_left * Engine.physics_ticks_per_second)
	if direct:
		# Take the option near the end of the window so the original deadline occurs during the bite.
		await _frames(maxi(0, remaining_frames - 12))
		var previous_attack: int = _bay.combat.attack_id
		await _tap(KEY_SPACE)
		var warning := "被美洲豹发现后，攻击无法对美洲豹造成伤害"
		_check(_bay.combat.attack_id > previous_attack and _bay._objective.visible and _bay._objective.text == warning,
			"the accepted mother bite shows the exact warning about being discovered")
		var waited_for_bite := true
		for frame in 120:
			if jaguar.attack.attack_id > 0:
				break
			waited_for_bite = waited_for_bite and not _bay.mother_attack_finished() and _bay._objective.text == warning
			await physics_frame
		_check(waited_for_bite and _bay.mother_attack_finished() and jaguar.attack.attack_id == 1
			and _bay._objective.visible and _bay._objective.text == warning,
			"the jaguar waits for the mother's attack to finish before the warning fades")
		_check(_bay.combat.last_result.get("hits") == 0 and _bay.combat.last_result.get("reason") == "target_rejected"
			and (mother.global_position - at_contact).slide(Vector3.UP).length() < 0.01,
			"the mother's actual contact at mutual range is rejected after discovery")
		_check(_bay._action_text == "咬空" and not _bay.feedback.history.any(
			func(entry: String): return entry.begins_with("water_ripple ")),
			"a missed bite keeps the readout without a second tone or basic rumble")
	else:
		var acted_at := 0
		var no_caption := true
		for frame in remaining_frames + 5:
			if jaguar.attack.attack_id > 0:
				break
			await physics_frame
			acted_at += 1
			no_caption = no_caption and not _bay._objective.visible
		_check(jaguar.attack.attack_id == 1 and abs(acted_at - remaining_frames) <= 1 and no_caption,
			"with no player attack the jaguar attacks at the deadline without a subtitle")
	_check(jaguar.senses.target_confirmed and jaguar.loader.player.current_animation == &"swim_bite"
		and follow.is_position_in_frustum(jaguar.global_position),
		"the follow camera shows the confirmed jaguar using a water bite")
	if not direct:
		_key(KEY_S, true)
		var stayed_at_surface := true
		for frame in 45:
			await physics_frame
			stayed_at_surface = stayed_at_surface and is_equal_approx(jaguar.global_position.y, first_launch.y)
		_key(KEY_S, false)
		_check(stayed_at_surface, "the water bite keeps the jaguar's root at its swimming height")
		_check(_bay.flow.expected() == &"jaguar_counter_hit" and jaguar.attack.last_result.get("hits") == 0
			and counter._retry and jaguar.receiver.accepted_hits == 0 and jaguar.global_position.distance_to(first_launch) > mother.waypoint_tolerance
			and not _bay._objective.visible and "W 接近" in _bay.controls.text,
			"backing away yields a miss and leaves the retry available without subtitles")
		var swam_back := false
		for frame in 125:
			await physics_frame
			swam_back = swam_back or jaguar.loader.player.current_animation == &"swim"
		_check(jaguar.attack.attack_id == 1 and _bay.flow.expected() == &"jaguar_counter_hit",
			"waiting after a miss cannot start another attack")
		_check(jaguar.at_launch() and swam_back and jaguar.loader.player.current_animation == &"float_idle",
			"a miss is followed by swimming back and floating at the launch point")
		_key(KEY_W, true)
	await _wait_for(&"mother_recovered_in_shallows", 320)
	_key(KEY_W, false)
	var attempt_count := 1 if direct else 2
	_check(_bay.flow.expected() == &"mother_recovered_in_shallows" and jaguar.receiver.accepted_hits == 1
		and jaguar.attack.attack_id == attempt_count and jaguar.attack.last_result.get("hits") == 1
		and not _bay._objective.visible, "the actual pounce contact settles once without a recovery subtitle")
	var close: float = JaguarClips.gait_metadata.native_clips.swim_bite.markers_s.close
	_check(absf(jaguar.loader.player.current_animation_position - close) <= 1.0 / Engine.physics_ticks_per_second,
		"the water bite closes at confirmed contact")
	await _wait_for(&"jaguar_sight_disrupted", 120)
	var recovered: Vector3 = mother.global_position
	var push: Vector3 = (recovered - counter._hit_origin).slide(Vector3.UP)
	print("Opening recoil: horizontal=%.4f lateral=%.4f" % [push.length(), absf(mother.global_basis.x.dot(push))])
	_check(_bay.flow.expected() == &"jaguar_sight_disrupted" and counter._in_shallows(recovered)
		and absf(mother.global_basis.x.dot(push)) > mother.collision_margin
		and jaguar.loader.player.current_animation == &"float_idle",
		"the swept retreat reaches shallow water while the jaguar floats")
	await _frames(3)
	_check(paused and _bay._objective.text == "快速摇头以甩起水花致盲敌人", "the recoil hands off to the splash pause")
	await _tap(KEY_Q)
	await _frames(24)
	var continuation_key := KEY_W if _bay.flow.beat == Flow.Beat.ESCORT else KEY_S
	_key(continuation_key, true)
	await _frames(210)
	_key(continuation_key, false)
	await _frames(3)
	_check(mother.global_position.distance_to(recovered) > 0.1 and _bay.flow.beat in [Flow.Beat.SPLASH, Flow.Beat.ESCORT],
		"the mother can move again after the counter and splash lesson")


func _gap_to_hurtbox(rescue, use_head: bool) -> float:
	var direction: Vector3 = rescue._target_offset().normalized()
	var target: CollisionShape3D = rescue.tegu.get_node("Hurtbox/Shape")
	var motor = _bay.mother._motor
	var shape: CollisionShape3D = motor.body.get_node("BodyCollision")
	var pose := shape.global_transform
	if use_head:
		shape = motor.avoidance._head_body.get_child(0)
		pose = motor.avoidance._head_pose(motor.body.global_transform) * shape.transform
	return -_box_front(target.global_transform, target.shape.size, -direction) - _box_front(pose, shape.shape.size, direction)


func _box_front(pose: Transform3D, size: Vector3, direction: Vector3) -> float:
	var local_axis := pose.basis.transposed() * direction
	return pose.origin.dot(direction) + (size * 0.5).dot(local_axis.abs())


func _uses_model_textures(model: Node3D) -> bool:
	if model == null:
		return false
	var textured := false
	for view: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if view.material_override != null or view.mesh == null:
			return false
		for surface in view.mesh.get_surface_count():
			var material := view.mesh.surface_get_material(surface) as BaseMaterial3D
			if view.get_surface_override_material(surface) != null:
				return false
			textured = textured or (material != null and material.albedo_texture != null)
	return textured


func _group_stays_at_shoal(juveniles: Array[MeshInstance3D], starts: Array[Vector3]) -> bool:
	var drift := Vector3.ZERO
	var center := Vector3.ZERO
	for point in starts:
		center += point / starts.size()
	var radius: float = _bay.downstream.guard.juvenile_group.member_radius_m
	for index in juveniles.size():
		var point := juveniles[index].global_position
		if not _bay.escort.wet_at(point) or (point - center).slide(Vector3.UP).length() > radius + 0.01:
			return false
		drift += point - starts[index]
	return (drift / starts.size()).length() < 0.01


func _mother_fits_in_shoal() -> bool:
	var model: Node3D = _bay.bite._driver.loader.model
	for view: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		var bounds := view.global_transform * view.get_aabb()
		for x in [bounds.position.x, bounds.end.x]:
			for z in [bounds.position.z, bounds.end.z]:
				if not _in_shoal(Vector3(x, 0.0, z)):
					return false
	return _in_shoal(_bay.mother.global_position)


func _in_shoal(position: Vector3) -> bool:
	return is_equal_approx(snappedf(_bay.water.sample_at(position).get("depth_m", -1.0), 0.01), 0.25)


func _wait_for(gate: StringName, max_frames: int) -> void:
	for frame in max_frames:
		if _bay.flow.expected() == gate:
			return
		await physics_frame
	if _bay.flow.expected() != gate:
		print("Timed out waiting for %s at %s. Mother=%s, tegu=%s, combat=%s" % [
			gate, _bay.flow.expected(), _bay.mother.global_position, _bay.rescue.tegu.global_position, _bay.combat.last_result])


func _frames(count: int) -> void:
	for frame in count:
		await physics_frame


func _tap(key: Key) -> void:
	_key(key, true)
	await _frames(3)
	_key(key, false)
	await _frames(3)


func _key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
