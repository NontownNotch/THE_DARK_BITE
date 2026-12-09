extends SceneTree
## Stand-in encounters use the real scene ports. No synthetic emitter ships in the scene.

const Opening = preload("res://scenes/opening/opening_sequence.tscn")

var _checks := 0
var _failures := 0
var _danger: Array[Dictionary] = []
var _sight: Array[StringName] = []
var _feedback: Array[Array] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var bay = Opening.instantiate()
	root.add_child(bay)
	bay.rescue.set_physics_process(false) # This test supplies its own encounter edges.
	bay.events.danger_changed.connect(func(event): _danger.append(event))
	bay.events.jaguar_sight_changed.connect(func(event): _sight.append(event.kind))
	bay.feedback.guard_event_reported.connect(func(event, quality): _feedback.append([event, quality]))
	var guard = bay.downstream.guard
	var round_alarm = guard.alarm
	var juvenile: Node3D = bay.get_node("Bay/Blocking/Dropout")
	var other: Node3D = bay.get_node("Bay/Blocking/SecondJuvenile")
	var threat: Node3D = bay.get_node("Bay/Blocking/TeguEntrance")
	var jaguar: Node3D = bay.get_node("Bay/Blocking/JaguarBank")
	var cues = bay.alarm_cues
	var old_reveal: Vector3i = bay.flow.ticket()
	_check(not bay.report_juvenile_danger(old_reveal, &"early", juvenile, threat, juvenile.global_position, true, "掉队幼体"), "calibration rejects a premature danger delivery")
	await _tap(KEY_ENTER)
	var point := juvenile.global_position
	var alarm: Vector3i = bay.flow.ticket()
	_check(not bay.gateway.controller.connected() and guard.spatial_hearing.source == &"", "keyboard begins with no active alarm")
	_check(bay.report_juvenile_danger(alarm, &"first", juvenile, threat, point, true, "白木旁的幼体"), "danger activates by keyboard")
	var rescue: Vector3i = bay.flow.ticket()
	_check(rescue.y == bay.Flow.Beat.RESCUE and _danger.size() == 1, "one accepted danger advances without a hand controller or sound")
	var marker: Node3D = cues._markers.get(juvenile.get_instance_id(), {}).get("marker")
	_check(marker != null and marker.visible and marker.global_position == point
		and marker.get_child_count() == 1 and marker.get_child(0) is MeshInstance3D
		and not bay._alarm_letter.visible and bay._alarm_letter.text == "A"
		and not cues._markers.has(other.get_instance_id()), "the ripple appears with the HUD letter hidden")
	var toggle_ui := InputEventKey.new()
	toggle_ui.pressed = true
	toggle_ui.keycode = KEY_F1
	bay.debug_overlay._input(toggle_ui)
	_check(bay._alarm_letter.visible, "F1 reveals the active alarm letter")
	bay.debug_overlay._input(toggle_ui)
	_check(not bay._alarm_letter.visible and marker.visible, "F1 hides the letter while the world alarm stays active")
	_check(not _danger.is_empty() and _danger[0].juvenile == juvenile and _danger[0].threat == threat
		and _danger[0].position == point and _danger[0].is_read_only(), "one immutable event includes juvenile, threat and origin")
	await round_alarm.frame_resolved
	_check(_feedback == [[&"alarm_started", &"weak"]] and round_alarm.species == &"tegu"
		and guard.spatial_hearing._loop_clip == guard.juvenile_alarm_sound and bay.noise.emitted_count == 0,
		"whitewood uses the shared weak alarm, loop and feedback without adding AI noise")
	_check(_outlined(guard) == 1 and round_alarm.directed_juveniles() == [juvenile],
		"the warning outlines the straggler without highlighting the safe shoal")
	_check(not bay.report_juvenile_danger(rescue, &"first", juvenile, threat, point, true, "白木旁的幼体")
		and not bay.report_juvenile_danger(alarm, &"old_beat", juvenile, threat, point, false, "白木旁的幼体"), "duplicate and previous-beat edges rejected")
	_check(bay.report_juvenile_danger(rescue, &"second", other, threat, other.global_position, true, "另一只幼体"), "a second individual can alert")
	_check(bay.report_juvenile_danger(rescue, &"first_end", juvenile, threat, point, false, "白木旁的幼体")
		and not cues._markers.has(juvenile.get_instance_id()) and cues._markers.has(other.get_instance_id()), "clear removes only the matching juvenile cue")
	_check(_danger.size() == 3 and not _danger[2].active and _danger[2].juvenile == juvenile
		and _danger[2].threat == threat and _danger[2].position == point, "clear preserves the full danger context")
	await round_alarm.frame_resolved
	_check(_outlined(guard) == 1 and round_alarm.directed_juveniles() == [other]
		and round_alarm.source_count(&"tegu") == 1 and _feedback.size() == 1,
		"clearing one juvenile keeps the shared threat active for the other")

	_check(not bay.events.report_jaguar_sight(rescue, &"premature_lost", jaguar, bay.mother, point, false), "cannot lose an unconfirmed target")
	_check(bay.events.report_jaguar_sight(rescue, &"see", jaguar, bay.mother, point, true)
		and not bay.events.report_jaguar_sight(rescue, &"duplicate_see", jaguar, bay.mother, point, true)
		and bay.events.report_jaguar_sight(rescue, &"lost", jaguar, bay.mother, point, false)
		and bay.events.report_jaguar_sight(rescue, &"see_again", jaguar, bay.mother, point, true), "sight exposes discovered, lost and reconfirmed edges")
	_check(_sight == [&"jaguar_discovered", &"jaguar_lost_sight", &"jaguar_reconfirmed"] and bay.flow.ticket() == rescue,
		"sight events cannot substitute for actual lesson results")

	await _tap(KEY_R)
	await _tap(KEY_ENTER)
	var next_alarm: Vector3i = bay.flow.ticket()
	_check(cues._markers.is_empty() and not bay._alarm_letter.visible
		and bay.feedback.history.is_empty() and bay.noise.last_event.is_empty()
		and round_alarm.species == &"" and not guard._outline.visible
		and guard.spatial_hearing.source == &"", "restart clears the shared alarm, cue, feedback and noise")
	_check(not bay.report_juvenile_danger(rescue, &"late", other, threat, other.global_position, true, "另一只幼体", 3.0)
		and not bay.events.report_jaguar_sight(rescue, &"late_sight", jaguar, bay.mother, point, false), "previous-run danger and sight produce no output")
	_check(_danger.size() == 3 and _sight.size() == 3 and bay.noise.emitted_count == 0, "stale events are invisible to every subscriber")
	var test_clip := AudioStreamWAV.new()
	test_clip.mix_rate = 16000
	var samples := PackedByteArray()
	samples.resize(test_clip.mix_rate)
	test_clip.data = samples
	guard.juvenile_alarm_sound = test_clip
	_check(bay.report_juvenile_danger(next_alarm, &"first", juvenile, threat, point, true, "白木旁的幼体"), "only the new round's event triggers even with a reused producer ID")
	await round_alarm.frame_resolved
	var next_rescue: Vector3i = bay.flow.ticket()
	_check(next_rescue.y == rescue.y and _danger.size() == 4 and guard.spatial_hearing._loop_clip == test_clip
		and guard.spatial_hearing._point == point and guard.spatial_hearing.playing
		and bay.noise.emitted_count == 0, "shared audio locates the juvenile without changing flow or AI hearing")
	guard.juvenile_alarm_sound = null
	await round_alarm.frame_resolved
	_check(not guard.spatial_hearing.playing and cues._markers.has(juvenile.get_instance_id()) and _outlined(guard) == 1,
		"muting the shared alarm clip preserves both visual cues")
	_check(bay.report_juvenile_danger(next_rescue, &"audible_second", other, threat, other.global_position, true, "另一只幼体", 3.0)
		and bay.noise.emitted_count == 1 and bay.noise.last_event.type == "OFFSPRING_WARNING"
		and bay.noise.last_event.opening_ticket == next_rescue
		and bay.noise.last_event.position == other.global_position and not guard.spatial_hearing.playing, "explicit gameplay noise carries scope and works with audio muted")
	_check(bay.events.report_jaguar_sight(next_rescue, &"see", jaguar, bay.mother, point, true)
		and _sight.back() == &"jaguar_discovered", "new round starts with fresh sight state")
	for result in [&"tegu_approached", &"tegu_hit", &"tegu_withdrawn", &"juveniles_regrouped"]:
		bay.flow.report(bay.flow.ticket(), result, result)
	_check(cues._markers.is_empty() and not bay._alarm_letter.visible
		and bay.noise.last_event.is_empty(), "leaving rescue clears leftover cues and old alarm noise")
	await round_alarm.frame_resolved
	_check(round_alarm.species == &"" and _outlined(guard) == 0 and not bay.counter.jaguar.visible,
		"the last weak source clears before revealing the next threat")
	var warning_ticks := ceili((bay.counter.quiet_before_jaguar_seconds + bay.counter.jaguar_warning_lead_seconds) \
		* Engine.physics_ticks_per_second)
	for frame in warning_ticks + 8:
		await round_alarm.frame_resolved
		if paused and bay.flow.expected() == &"turn_completed_facing_jaguar":
			break
	_check(round_alarm.species == &"jaguar" and _outlined(guard) == 5 and round_alarm.respite_remaining() == 0.0
		and _feedback.back() == [&"alarm_started", &"strong"] and bay.counter.jaguar.visible
		and paused and bay.flow.expected() == &"turn_completed_facing_jaguar",
		"the jaguar appears and the strong alarm resolves before the turn lesson")
	bay._clear_tutorial_pause()
	await round_alarm.frame_resolved
	_check(guard.spatial_hearing._loop_clip == guard.strong_juvenile_alarm_sound and guard.spatial_hearing.playing,
		"the strong positional alarm sounds when the turn lesson resumes")
	_check(not bay.events.report_jaguar_sight(next_rescue, &"old_lost", jaguar, bay.mother, point, false)
		and bay.events.report_jaguar_sight(bay.flow.ticket(), &"current_lost", jaguar, bay.mother, point, false)
		and _sight.back() == &"jaguar_lost_sight", "later beats reject old vision deliveries while keeping valid sight state")
	var stage_captions_match := true
	var jaguar_position_before_boundary := Vector3.ZERO
	for step in 16:
		var result: StringName = bay.flow.expected()
		if result.is_empty():
			break
		if result == &"jaguar_ambush_hit":
			await round_alarm.frame_resolved
			var strong_starts := _feedback.count([&"alarm_started", &"strong"])
			var refuge = bay.ambush.refuge_threat
			var group: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
			_check(round_alarm.species == &"jaguar" and _outlined(guard) == group.size()
				and round_alarm.directed_juveniles() == group and not bay._alarm_letter.visible,
				"beat eight starts with a group warning and no individual location marker")
			refuge._begin_wait()
			await round_alarm.frame_resolved
			_check(round_alarm.directed_juveniles() == group and refuge._target in group
				and _outlined(guard) == group.size(),
				"choosing a pounce target leaves the whole shoal in alarm")
			refuge.restart_pressure()
			await round_alarm.frame_resolved
			_check(round_alarm.species == &"jaguar" and _outlined(guard) == group.size()
				and _feedback.count([&"alarm_started", &"strong"]) == strong_starts,
				"resuming a search does not restart the group alarm")
			var center := Vector3.ZERO
			for member in group:
				center += member.global_position
			center /= group.size()
			var radius: float = guard.tegu_pack.danger_radius()
			var actor: Node3D = bay.counter.jaguar
			jaguar_position_before_boundary = actor.global_position
			guard.set_physics_process(false)
			actor.global_position = center + Vector3.RIGHT * (radius - 0.25)
			refuge.update_alarm_range(false)
			await round_alarm.frame_resolved
			actor.global_position = center + Vector3.RIGHT * (radius + 0.25)
			refuge.update_alarm_range(false)
			await round_alarm.frame_resolved
			_check(round_alarm.species == &"" and _outlined(guard) == 0
				and round_alarm.directed_juveniles().is_empty() and guard.spatial_hearing.source == &""
				and _feedback.back() == [&"alarm_ended", &"strong"] and bay.flow.expected() == result,
				"leaving the circle clears the alarm without resolving the encounter")
			actor.global_position = center + Vector3.RIGHT * (radius - 0.25)
			refuge.update_alarm_range(false)
			await round_alarm.frame_resolved
			_check(_outlined(guard) == group.size() and round_alarm.directed_juveniles() == group
				and _feedback.count([&"alarm_started", &"strong"]) == strong_starts + 1,
				"reentering the circle raises one group alarm")
			guard.set_physics_process(true)
		if result == &"jaguar_exited_alive":
			await round_alarm.frame_resolved
			_check(round_alarm.species == &"jaguar" and guard._outline.visible,
				"a confirmed bite inside the circle keeps the group alarm active")
			bay.counter.jaguar.global_position = jaguar_position_before_boundary
		var advanced: bool = bay.flow.report(bay.flow.ticket(), result, StringName("caption_fixture/%s" % result))
		var after_exit := result in [&"jaguar_exited_alive", &"mother_reunited"]
		var expected_caption := "沿水道继续前进进入地图" if after_exit else ""
		stage_captions_match = (stage_captions_match and advanced and bay._objective.is_visible_in_tree() == after_exit
			and bay._objective.text == expected_caption and not bay.action_label.visible)
		if result == &"jaguar_exited_alive":
			await round_alarm.frame_resolved
			_check(round_alarm.species == &"" and not bay._alarm_letter.visible and not guard._outline.visible,
				"entering reunion after the exit clears the strong alarm")
	_check(stage_captions_match and bay.flow.expected().is_empty(),
		"the downstream subtitle starts at the jaguar exit and survives completion")
	await round_alarm.frame_resolved
	_check(round_alarm.species == &"" and not guard._outline.visible and guard.spatial_hearing.source == &""
		and guard.encounter_clock._waits.size() == 1 and not guard.can_spawn(),
		"completion clears the opening alarm and starts the original gated refresh clock")
	bay._enter_preview(bay.Flow.Beat.RESCUE)
	bay._clear_tutorial_pause()
	for result in [&"tegu_approached", &"tegu_hit", &"tegu_withdrawn", &"juveniles_regrouped"]:
		bay.flow.report(bay.flow.ticket(), result, StringName("restart_fixture/%s" % result))
	await round_alarm.frame_resolved
	var strong_events := _feedback.count([&"alarm_started", &"strong"])
	_check(bay.flow.expected() == &"jaguar_warning_presented" and not bay.counter.jaguar.visible,
		"the second rescue can enter the quiet interval again")
	await _tap(KEY_R)
	for frame in warning_ticks + 8:
		await round_alarm.frame_resolved
	_check(bay.flow.expected() == &"calibration_ready" and round_alarm.species == &"" and not bay.counter.jaguar.visible
		and _feedback.count([&"alarm_started", &"strong"]) == strong_events,
		"restart during the quiet interval cancels the previous jaguar reveal")
	bay.queue_free()
	await process_frame
	print("O03 events %d/%d passed" % [_checks - _failures, _checks])
	quit(0 if _failures == 0 else 1)


func _tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	await physics_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	await physics_frame


func _outlined(guard: Node) -> int:
	var count := 0
	for mask: SubViewport in guard._outline._masks:
		count += int(mask.render_target_update_mode == SubViewport.UPDATE_ALWAYS)
	return count


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
