extends SceneTree

class HapticProbe extends Node:
	var samples: Array[Vector2] = []
	var qualities: Array[StringName] = []

	func request_juvenile_haptic(gains: Vector2, quality: StringName) -> bool:
		samples.append(gains)
		qualities.append(quality)
		return true

	func update_attack_feedback(_ready_for_attack: bool, _released: bool) -> void:
		pass

	func stop_feedback(_keep_triggers: bool) -> void:
		pass

var checks := 0
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)


func run() -> void:
	var guard = load("res://scenes/guard_loop/main_guard.tscn").instantiate()
	guard.get_node("InputGateway").pose.port = 0
	root.add_child(guard)
	var hearing = guard.spatial_hearing
	var mother: Node3D = guard.mother
	mother.global_transform = Transform3D(Basis.IDENTITY, Vector3(17, 2, 9))
	var origin := mother.global_position
	var distance: float = hearing.half_distance_m
	var left: Dictionary = hearing.locate(origin + Vector3.LEFT * distance)
	var right: Dictionary = hearing.locate(origin + Vector3.RIGHT * distance)
	var front: Dictionary = hearing.locate(origin + Vector3.FORWARD * distance)
	var back: Dictionary = hearing.locate(origin + Vector3.BACK * distance)
	var center: Dictionary = hearing.locate(origin + Vector3.UP)
	check(is_equal_approx(left.pan, -right.pan) and left.pan < 0, "mirrored stereo pan")
	check(left.haptic_left > left.haptic_right and is_equal_approx(left.haptic_left, right.haptic_right),
		"mirrored left/right haptic preview")
	check(is_equal_approx(front.gain, 0.5) and front.blur < back.blur and front.cutoff_hz > back.cutoff_hz,
		"front and rear at equal distance")
	check(is_zero_approx(front.pan) and is_zero_approx(back.pan) and front.haptic_left == front.haptic_right,
		"centerline balanced")
	check(center.blur == 0.0 and center.gain == 1.0 and center.pan == 0.0, "coincident XZ position")
	var far: Dictionary = hearing.locate(origin + Vector3.RIGHT * distance * 3.0)
	check(far.gain < right.gain and far.blur > right.blur and far.pan < right.pan, "distance attenuates and spreads")
	check(hearing.locate(Vector3.INF).is_empty(), "nonfinite source ignored")
	var marker := Node3D.new()
	guard.add_child(marker)
	marker.global_position = origin + Vector3.RIGHT * distance
	var bus_count := AudioServer.bus_count
	guard._report_sensed_patrol(marker)
	check(hearing.source == &"patrol" and hearing.sample == right and not hearing.playing
		and AudioServer.bus_count == bus_count, "default patrol is preview only")
	var camera := Camera3D.new()
	guard.add_child(camera)
	camera.make_current()
	camera.rotation.y = PI
	hearing._process(0.0)
	check(hearing.sample == right, "camera turn leaves sample intact")
	marker.global_position = origin
	mother.rotation.y = PI
	hearing._process(0.0)
	check(is_equal_approx(hearing.sample.pan, left.pan), "mother turn relocalizes the emitted point")
	hearing._process(hearing.preview_seconds)
	check(hearing.sample.is_empty() and hearing.preview_text().is_empty(), "preview expires")
	check_alarm_audio(guard)
	check_reunion_calls(guard)
	hearing._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	guard._report_sensed_patrol(marker)
	check(hearing.sample.is_empty(), "unfocused preview suppressed")
	check_heartbeat(guard)
	check_reunion_haptics(guard)
	guard.free()
	check(AudioServer.bus_count == bus_count, "round disposal releases only its audio bus")
	print("spatial hearing: %s/%s" % [checks - failures, checks])
	quit(1 if failures else 0)


func check_alarm_audio(guard) -> void:
	var hearing = guard.spatial_hearing
	var weak: AudioStreamWAV = guard.juvenile_alarm_sound
	var strong: AudioStreamWAV = guard.strong_juvenile_alarm_sound
	guard.alarm.species = &"tegu"
	guard._on_alarm_started(&"tegu")
	var index := AudioServer.get_bus_index(hearing.bus)
	check(hearing.source == &"juvenile_alarm" and hearing.sample == hearing.locate(guard.juvenile_group._center())
		and hearing.playing and index > 0, "alarm uses juvenile group and private audio bus")
	var loop: AudioStreamWAV = hearing.stream
	check(weak.resource_path.ends_with("spectacled_caiman_juvenile_contact_asa.wav")
		and loop.data == weak.data and not loop.stereo
		and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end == 206031,
		"weak alarm loops the requested mono recording at its original length")
	var filter := AudioServer.get_bus_effect(index, 0) as AudioEffectLowPassFilter
	var pan := AudioServer.get_bus_effect(index, 1) as AudioEffectPanner
	check(is_equal_approx(filter.cutoff_hz, hearing.sample.cutoff_hz) and is_equal_approx(pan.pan, hearing.sample.pan)
		and is_equal_approx(hearing.volume_linear, 0.36 * hearing.sample.gain),
		"weak audio filter, panner and doubled level follow spatial sample")
	for juvenile: Node3D in guard._juveniles:
		juvenile.global_position += Vector3.LEFT * 4.0
	guard._physics_process(1.0 / 60.0)
	hearing._process(weak.get_length() + 1.0)
	check(hearing.stream == loop and hearing.playing and hearing.sample == hearing.locate(guard.juvenile_group._center()),
		"weak cue follows moving juveniles without restarting or expiring")
	guard.alarm.species = &""
	guard._on_alarm_ended(&"tegu")
	check(hearing.sample.is_empty() and not hearing.playing, "weak alarm resolution clears sound")
	guard.alarm.species = &"jaguar"
	guard._on_alarm_started(&"jaguar")
	loop = hearing.stream
	check(strong.resource_path.ends_with("yacare_caiman_juvenile_distress_thevenet_exp1.wav")
		and loop.data == strong.data and not loop.stereo
		and loop.loop_mode == AudioStreamWAV.LOOP_FORWARD and loop.loop_end == 749700,
		"strong alarm loops the requested recording downmixed to mono at its original length")
	check(is_equal_approx(hearing.volume_linear, 0.36 * hearing.sample.gain),
		"strong audio level uses the same doubled gain")
	hearing._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not hearing.playing, "focus loss stops active alarm audio")
	hearing._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	guard._physics_process(1.0 / 60.0)
	check(hearing.playing and hearing.stream.data == strong.data, "active strong alarm resumes when focused")
	guard.alarm.species = &""
	guard._on_alarm_ended(&"jaguar")
	check(hearing.sample.is_empty() and not hearing.playing, "strong alarm resolution clears sound")


func check_heartbeat(guard) -> void:
	var probe := HapticProbe.new()
	guard.add_child(probe)
	guard.feedback.adapter = probe
	var point: Vector3 = guard.juvenile_group._center()
	var position := point + Vector3.LEFT * 8.0
	guard.mother._motor.reset_main_at(Transform3D(Basis.IDENTITY, position))
	guard.alarm.species = &"jaguar"
	guard._physics_process(1.0 / 60.0)
	check(probe.qualities.back() == &"strong" and probe.samples.back().y > probe.samples.back().x,
		"strong alarm requests a spatial heartbeat from the juvenile group")
	var strong: Vector2 = probe.samples.back()
	guard._on_alarm_ended(&"jaguar")
	check(probe.samples.back() == Vector2.ZERO, "ending strong alarm clears heartbeat individually")
	probe.samples.clear()
	guard.alarm.species = &"tegu"
	guard._physics_process(1.0 / 60.0)
	check(probe.samples.size() == 1 and probe.qualities.back() == &"weak" and probe.samples.back().y > probe.samples.back().x,
		"weak alarm localizes heartbeat to the juvenile group on the right")
	check(strong.y > probe.samples.back().y * 1.6, "strong heartbeat target is substantially stronger")
	guard.mother._motor.reset_main_at(Transform3D(Basis(Vector3.UP, PI), position))
	guard._physics_process(guard.feedback.water_feedback.context_interval)
	check(probe.samples.size() == 2 and probe.samples.back().x > probe.samples.back().y,
		"weak alarm refresh follows mother's current heading")
	guard._on_alarm_ended(&"tegu")
	check(probe.samples.size() == 3 and probe.samples.back() == Vector2.ZERO,
		"ending weak alarm clears heartbeat individually")


func check_reunion_calls(guard) -> void:
	var hearing = guard.spatial_hearing
	hearing._reunion_rng.seed = 12
	guard.alarm.clock = func() -> float: return 100.0
	guard.alarm._respite_until = 108.0
	guard._on_alarm_ended(&"tegu")
	var point: Vector3 = guard.juvenile_group._center()
	guard.mother._motor.reset_main_at(Transform3D(Basis.IDENTITY, point + Vector3.LEFT * 8.0))
	guard._advance_reunion()
	guard._update_juvenile_feedback(3.0, false, true)
	check(hearing.source == &"", "alarm ending at a distance does not play a reunion call")
	guard.mother._motor.reset_main_at(Transform3D(Basis.IDENTITY, point + Vector3.LEFT * 2.0))
	guard._advance_reunion()
	guard._update_juvenile_feedback(0.0, false, true)
	check(hearing.source == &"juvenile_reunion" and hearing.playing and hearing.sample == hearing.locate(point),
		"confirmed reunion starts a call at the group center")
	var initial: AudioStreamWAV = hearing.stream
	for juvenile: Node3D in guard._juveniles:
		juvenile.global_position += Vector3.UP * 0.1 + Vector3.RIGHT * 0.25
	guard._update_juvenile_feedback(10.0, false, true)
	hearing._process(0.0)
	check(hearing.playing and hearing.stream == initial and hearing.sample == hearing.locate(guard.juvenile_group._center()),
		"live call follows the group without restarting")
	var heard := {}
	var gaps: Array[float] = []
	for index in 3:
		var clip: AudioStreamWAV = hearing.stream
		heard[clip.resource_path.get_file()] = not clip.stereo and clip.loop_mode == AudioStreamWAV.LOOP_DISABLED
		gaps.append(hearing._reunion_wait)
		if index == 2:
			break
		hearing.clear_cue()
		guard._update_juvenile_feedback(0.5, false, true)
		check(not hearing.playing, "a call leaves a quiet gap after finishing")
		guard._update_juvenile_feedback(2.0, false, true)
	check(heard == {"brv_79_sm_audios2.wav": true, "brv_79_sm_audios6.wav": true, "brv_79_sm_audios7.wav": true},
		"all three supplied mono recordings play once before the next shuffle")
	check(gaps.min() >= 1.0 and gaps.max() <= 2.5 and gaps.min() < gaps.max(), "gaps vary within the configured range")
	guard._on_alarm_started(&"jaguar")
	check(hearing.source == &"juvenile_alarm" and hearing._reunion_wait == 0.0, "new alarm clears the reunion calls and wait")
	guard._on_alarm_ended(&"jaguar")
	guard._advance_reunion()
	guard._update_juvenile_feedback(0.0, false, true)
	var restarted: bool = hearing.source == &"juvenile_reunion" and hearing.playing
	guard.mother._motor.reset_main_at(Transform3D(Basis.IDENTITY, point + Vector3.LEFT * 8.0))
	guard._update_juvenile_feedback(0.0, false, true)
	check(restarted and hearing.source == &"" and not hearing.playing, "leaving the group stops the active call")


func check_reunion_haptics(guard) -> void:
	var probe: HapticProbe = guard.feedback.adapter
	probe.samples.clear()
	guard.alarm.species = &""
	guard.alarm.clock = func() -> float: return 100.0
	guard.alarm._respite_until = 108.0
	guard._on_alarm_ended(&"tegu")
	var point: Vector3 = guard.juvenile_group._center()
	var near_pose := Transform3D(Basis.IDENTITY, point + Vector3.LEFT * 2.0)
	var far_pose := Transform3D(Basis.IDENTITY, point + Vector3.LEFT * 8.0)
	guard.mother._motor.reset_main_at(far_pose)
	guard._advance_reunion()
	guard._physics_process(1.0 / 60.0)
	check(probe.samples.is_empty(), "alarm ending while far does not play reunion haptics")
	guard.mother._motor.reset_main_at(near_pose)
	guard.life.healing_blocked = true
	guard._advance_reunion()
	guard._update_juvenile_feedback(1.0 / 60.0, false, true)
	check(probe.samples.is_empty(), "proximity without reunion confirmation is silent")
	guard.life.healing_blocked = false
	guard._advance_reunion()
	guard._physics_process(1.0 / 60.0)
	check(probe.samples.size() == 1 and probe.qualities.back() == &"gentle" and probe.samples.back().y > probe.samples.back().x,
		"confirmed reunion plays cloth toward the juvenile group")
	guard.mother._motor.reset_main_at(far_pose)
	guard._physics_process(1.0 / 60.0)
	check(probe.samples.size() == 2 and probe.samples.back() == Vector2.ZERO, "leaving the group stops reunion haptics")
	guard.mother._motor.reset_main_at(near_pose)
	guard._physics_process(1.0 / 60.0)
	check(probe.samples.size() == 2, "returning without a new reunion confirmation stays silent")
	guard.alarm._respite_until = 0.0
	guard._on_alarm_ended(&"jaguar")
	guard._advance_reunion()
	guard._physics_process(1.0 / 60.0)
	check(guard._reunion_gathering and probe.qualities.back() == &"gentle",
		"confirmed late reunion plays during juvenile gathering")
	guard._on_alarm_started(&"jaguar")
	check(probe.samples.back() == Vector2.ZERO, "new alarm clears reunion feedback")
	guard.alarm._respite_until = 108.0
	guard._on_alarm_ended(&"jaguar")
	guard._advance_reunion()
	guard._physics_process(1.0 / 60.0)
	check(probe.qualities.back() == &"gentle", "new confirmed reunion starts a fresh cloth cue")
	guard.alarm._respite_until = 100.0
	guard._physics_process(1.0 / 60.0)
	check(probe.samples.back() == Vector2.ZERO, "respite ending stops cloth even while mother remains nearby")
