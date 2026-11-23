extends SceneTree
## Stand-in encounters use the real scene ports. No synthetic emitter ships in the scene.

const Opening = preload("res://scenes/opening/opening_sequence.tscn")

var _checks := 0
var _failures := 0
var _danger: Array[Dictionary] = []
var _sight: Array[StringName] = []
var _feedback: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var bay = Opening.instantiate()
	root.add_child(bay)
	bay.rescue.set_physics_process(false) # This test supplies its own encounter edges.
	bay.events.danger_changed.connect(func(event): _danger.append(event))
	bay.events.jaguar_sight_changed.connect(func(event): _sight.append(event.kind))
	bay.feedback.event_reported.connect(func(event, _strength, _played): _feedback.append(event))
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
	_check(not bay.gateway.controller.connected() and cues._calls.stream == null, "keyboard and empty audio by default")
	_check(bay.report_juvenile_danger(alarm, &"first", juvenile, threat, point, true, "白木旁的幼体"), "silent danger activates")
	var rescue: Vector3i = bay.flow.ticket()
	_check(rescue.y == bay.Flow.Beat.RESCUE and _danger.size() == 1, "one accepted danger advances without a hand controller or sound")
	var marker: Node3D = cues._markers.get(juvenile.get_instance_id(), {}).get("marker")
	_check(marker != null and marker.visible and marker.global_position == point
		and marker.get_child_count() == 1 and marker.get_child(0) is MeshInstance3D
		and bay._alarm_letter.visible and bay._alarm_letter.text == "A"
		and not cues._markers.has(other.get_instance_id()), "the HUD letter and ripple appear without overhead text")
	_check(not _danger.is_empty() and _danger[0].juvenile == juvenile and _danger[0].threat == threat
		and _danger[0].position == point and _danger[0].is_read_only(), "one immutable event includes juvenile, threat and origin")
	_check(_feedback == ["offspring_warning"] and bay.feedback._player.stream == null
		and bay.noise.emitted_count == 0, "presentation requests a single haptic cue with neither playback nor AI noise")
	_check(not bay.report_juvenile_danger(rescue, &"first", juvenile, threat, point, true, "白木旁的幼体")
		and not bay.report_juvenile_danger(alarm, &"old_beat", juvenile, threat, point, false, "白木旁的幼体"), "duplicate and previous-beat edges rejected")
	_check(bay.report_juvenile_danger(rescue, &"second", other, threat, other.global_position, true, "另一只幼体"), "a second individual can alert")
	_check(bay.report_juvenile_danger(rescue, &"first_end", juvenile, threat, point, false, "白木旁的幼体")
		and not cues._markers.has(juvenile.get_instance_id()) and cues._markers.has(other.get_instance_id()), "clear removes only the matching juvenile cue")
	_check(_danger.size() == 3 and not _danger[2].active and _danger[2].juvenile == juvenile
		and _danger[2].threat == threat and _danger[2].position == point, "clear preserves the full danger context")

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
		and bay.feedback.history.is_empty() and bay.noise.last_event.is_empty(), "restart clears active cue, feedback and noise")
	_check(not bay.report_juvenile_danger(rescue, &"late", other, threat, other.global_position, true, "另一只幼体", 3.0)
		and not bay.events.report_jaguar_sight(rescue, &"late_sight", jaguar, bay.mother, point, false), "previous-run danger and sight produce no output")
	_check(_danger.size() == 3 and _sight.size() == 3 and bay.noise.emitted_count == 0, "stale events are invisible to every subscriber")
	var test_clip := AudioStreamWAV.new()
	test_clip.mix_rate = 16000
	var samples := PackedByteArray()
	samples.resize(test_clip.mix_rate)
	test_clip.data = samples
	cues.set_call_audio(test_clip)
	_check(bay.report_juvenile_danger(next_alarm, &"first", juvenile, threat, point, true, "白木旁的幼体"), "only the new round's event triggers even with a reused producer ID")
	await process_frame
	var next_rescue: Vector3i = bay.flow.ticket()
	_check(next_rescue.y == rescue.y and _danger.size() == 4 and cues._calls.stream == test_clip
		and cues._calls.global_position == point and cues._calls.playing
		and bay.noise.emitted_count == 0, "replacement audio plays from the source without changing flow or AI hearing")
	cues.set_call_audio(null)
	_check(not cues._calls.playing and cues._markers.has(juvenile.get_instance_id()), "disconnecting audio preserves the visual cue")
	_check(bay.report_juvenile_danger(next_rescue, &"audible_second", other, threat, other.global_position, true, "另一只幼体", 3.0)
		and bay.noise.emitted_count == 1 and bay.noise.last_event.type == "OFFSPRING_WARNING"
		and bay.noise.last_event.opening_ticket == next_rescue
		and bay.noise.last_event.position == other.global_position and not cues._calls.playing, "explicit gameplay noise carries scope and works with audio disconnected")
	_check(bay.events.report_jaguar_sight(next_rescue, &"see", jaguar, bay.mother, point, true)
		and _sight.back() == &"jaguar_discovered", "new round starts with fresh sight state")
	for result in [&"tegu_approached", &"tegu_hit", &"tegu_withdrawn", &"juveniles_regrouped"]:
		bay.flow.report(bay.flow.ticket(), result, result)
	_check(cues._markers.is_empty() and not bay._alarm_letter.visible
		and bay.noise.last_event.is_empty(), "leaving rescue clears leftover cues and old alarm noise")
	_check(not bay.events.report_jaguar_sight(next_rescue, &"old_lost", jaguar, bay.mother, point, false)
		and bay.events.report_jaguar_sight(bay.flow.ticket(), &"current_lost", jaguar, bay.mother, point, false)
		and _sight.back() == &"jaguar_lost_sight", "later beats reject old vision deliveries while keeping valid sight state")
	var stage_captions_match := true
	for step in 16:
		var result: StringName = bay.flow.expected()
		if result.is_empty():
			break
		var advanced: bool = bay.flow.report(bay.flow.ticket(), result, StringName("caption_fixture/%s" % result))
		stage_captions_match = (stage_captions_match and advanced and not bay._objective.visible
			and bay._objective.text.is_empty() and not bay.action_label.visible)
	_check(stage_captions_match and bay.flow.expected().is_empty(), "after the quick-turn prompt, every later gate and completion stay caption-free")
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


func _check(condition: bool, label: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
