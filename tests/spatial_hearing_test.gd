extends SceneTree

class HapticProbe extends Node:
	var samples: Array[Vector2] = []
	var qualities: Array[StringName] = []
	var audio_delays: Array[float] = []
	var variants: Array[int] = []

	func request_juvenile_haptic(gains: Vector2, quality: StringName, audio_delay := 0.0, variant := 0) -> bool:
		samples.append(gains)
		qualities.append(quality)
		audio_delays.append(audio_delay)
		variants.append(variant)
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
	check_jaguar_twig(guard)
	check_jaguar_calls(guard)
	check_jaguar_calls_during_tegu_alarm(guard)
	check_jaguar_preparation_call(guard)
	guard.free()
	check(AudioServer.bus_count == bus_count, "round disposal releases only its audio bus")
	await check_opening_jaguar_audio()
	print("spatial hearing: %s/%s" % [checks - failures, checks])
	quit(1 if failures else 0)


func check_opening_jaguar_audio() -> void:
	const Flow = preload("res://scripts/opening/opening_flow.gd")
	var opening = preload("res://scenes/opening/opening_sequence.tscn").instantiate()
	opening.get_node("Bay/InputGateway").start_live = false
	opening.get_node("Bay/InputGateway").pose.port = 0
	root.add_child(opening)
	var guard = opening.downstream.guard
	var alarm = guard.alarm
	var calls = guard.jaguar_calls
	var hearing = guard.spatial_hearing
	var actor = opening.counter.jaguar
	guard.set_physics_process(false)
	alarm.set_physics_process(false)
	calls._wait = 0.0
	alarm._physics_process(0.0)
	check(not calls.playing and not actor.visible, "the hidden scripted jaguar cannot emit a call")
	opening._enter_preview(Flow.Beat.AMBUSH)
	opening._lookback_played = true
	opening.escort.at_bypass_controls = true
	alarm._physics_process(0.0)
	check(alarm.has_source(actor) and calls._wait > 9.9 and not guard.can_spawn(),
		"the scripted jaguar begins the ordinary call wait without enabling the guard spawners")
	calls._wait = 0.0
	guard._advance_encounters()
	check(calls.source == &"jaguar_call" and calls.playing and calls.sample == calls.locate(actor.global_position)
		and hearing.source == &"juvenile_alarm", "a scripted roar is spatial and shares the frame with a jaguar alarm")
	actor.global_position.x += 1.0
	guard._advance_encounters()
	check(calls._point == actor.global_position, "the opening roar follows the authored live actor")

	var threat = opening.ambush.refuge_threat
	threat._begin_wait()
	guard._advance_encounters()
	check(calls.source == &"jaguar_prepare" and calls.playing, "the scripted juvenile attack wait plays the shared prepared call")
	threat._wait_remaining = 0.0
	actor.attack.stage = actor.attack.Stage.ACTIVE
	guard._advance_encounters()
	check(calls.preparation_committed and calls.playing, "a scripted pounce lets the prepared audio finish")
	actor.attack.stage = actor.attack.Stage.READY
	alarm.species = &"tegu"
	guard._advance_encounters()
	check(not calls.playing and calls._wait < 0.0, "the opening tegu alarm interrupts any jaguar voice")

	alarm.clear_directed_alarm()
	guard.clear_opening_reunion()
	actor.global_position = opening.mother.global_position + Vector3.RIGHT * 40.0
	await physics_frame
	opening.advance_directed_frame(1.0 / 60.0)
	check(guard.sortie.is_still(), "the actual opening frame samples a stationary mother")
	var probe := HapticProbe.new()
	guard.add_child(probe)
	guard.feedback.adapter = probe
	guard._jaguar_twig_wait = 0.0
	guard._advance_encounters()
	check(hearing.source == &"jaguar_twig" and hearing.playing
		and hearing.sample == hearing.locate(actor.global_position)
		and not probe.qualities.is_empty() and probe.qualities.back() == &"twig",
		"the opening plays a directional twig or water clip and requests the matching haptic")
	Input.action_press("intent_right")
	opening.advance_directed_frame(1.0 / 60.0)
	Input.action_release("intent_right")
	guard._advance_encounters()
	check(not guard.sortie.is_still() and hearing.source != &"jaguar_twig"
		and not probe.samples.is_empty() and probe.samples.back() == Vector2.ZERO,
		"actual turning in the opening cancels the stationary sound and haptic")
	for step in 12:
		opening.advance_directed_frame(1.0 / 60.0)
	guard._reunion_haptic_active = true
	guard._update_jaguar_twig(12.0)
	check(guard._jaguar_twig_wait < 0.0 and hearing.source != &"jaguar_twig",
		"the opening reunion reserves the stationary cue channel")
	guard.clear_opening_reunion()
	actor.hide()
	guard._advance_encounters()
	check(not calls.playing and guard._jaguar_twig_wait < 0.0, "scripted departure stops both jaguar cues")
	opening._enter_preview(Flow.Beat.STRAGGLER)
	check(not calls.playing and hearing.source == &"", "reset clears scripted jaguar feedback")
	opening.free()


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


func check_jaguar_twig(guard) -> void:
	var hearing = guard.spatial_hearing
	var probe: HapticProbe = guard.feedback.adapter
	probe.samples.clear()
	hearing._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	hearing.clear_cue()
	guard.alarm.species = &""
	var mother: Node3D = guard.mother
	guard.sortie.observe_motion(mother.global_position, mother.global_rotation.y, false)
	guard._update_jaguar_twig(12.0)
	check(hearing.source == &"" and guard._jaguar_twig_wait < 0.0, "no jaguar means no twig cue")
	guard.jaguar._spawn_sampler.rng.seed = 112
	guard.jaguar._spawn()
	var actors: Array[Node3D] = guard.jaguar.live_actors()
	check(actors.size() == 1, "twig check has one live jaguar")
	if actors.is_empty():
		return
	guard._jaguar_twig_rng.seed = 18
	guard.sortie.observe_motion(mother.global_position + Vector3.RIGHT, mother.global_rotation.y, false)
	guard._update_jaguar_twig(12.0)
	check(hearing.source == &"", "moving mother cannot trigger a twig cue")
	guard.sortie.observe_motion(mother.global_position, mother.global_rotation.y + 1.0, false)
	guard._update_jaguar_twig(12.0)
	check(hearing.source == &"", "mother turning in place cannot trigger a twig cue")
	guard.sortie.observe_motion(mother.global_position, mother.global_rotation.y, false)
	guard._update_jaguar_twig(0.0)
	var first_wait: float = guard._jaguar_twig_wait
	check(hearing.source == &"" and first_wait >= 8.0 and first_wait <= 12.0, "twig and water cues wait 8 to 12 seconds")
	guard._update_jaguar_twig(first_wait)
	var clip := hearing.stream as AudioStreamWAV
	check(hearing.source == &"jaguar_twig" and hearing.playing and clip != null and not clip.stereo
		and hearing.sample == hearing.locate(actors.front().global_position), "twig plays at the live jaguar position")
	var sample: Dictionary = hearing.sample
	check(probe.samples.size() == 1 and probe.qualities.back() == &"twig" and probe.audio_delays.back() >= 0.0
		and probe.samples.back().is_equal_approx(Vector2(sample.haptic_left, sample.haptic_right)),
		"twig audio event requests one haptic using the same spatial sample")
	check(is_equal_approx(hearing.volume_linear, guard.feedback.audio_gain * hearing.sample.gain * 8.0),
		"twig uses eight times the original gain at the same distance")
	guard._clear_jaguar_twig()
	check(probe.qualities.back() == &"twig" and probe.samples.back() == Vector2.ZERO,
		"clearing the twig cancels its actuator request")
	actors.front().global_position = mother.global_position
	guard._update_jaguar_twig(12.0)
	check(is_equal_approx(hearing.volume_linear, 1.44), "nearby twig retains the full boost")
	hearing.clear_cue()
	guard._update_jaguar_twig(0.0)
	var second_wait: float = guard._jaguar_twig_wait
	check(second_wait >= 8.0 and second_wait <= 12.0 and second_wait != first_wait, "next twig or water cue gets a fresh delay")
	guard.alarm.species = &"tegu"
	guard._update_jaguar_twig(12.0)
	check(hearing.source == &"" and guard._jaguar_twig_wait < 0.0, "alarm cancels the pending twig")
	guard.alarm.species = &""
	guard._reunion_haptic_active = true
	guard._update_jaguar_twig(12.0)
	check(hearing.source == &"" and guard._jaguar_twig_wait < 0.0, "reunion suppresses the twig")
	guard._reunion_haptic_active = false
	var heard := {}
	for index in 32:
		guard._clear_jaguar_twig()
		guard._update_jaguar_twig(12.0)
		var variant: int = probe.variants.back()
		heard[variant] = hearing.stream == guard.JAGUAR_CUES[variant]
	check(heard == {0: true, 1: true, 2: true, 3: true, 4: true},
		"twig and all four water cues choose matching haptic variants")
	actors.front().hide()
	guard._update_jaguar_twig(0.0)
	check(hearing.source == &"" and not hearing.playing, "last jaguar leaving clears active twig audio")


func check_jaguar_calls(guard) -> void:
	var calls = guard.jaguar_calls
	calls._rng.seed = 47
	calls.update_calls(14.0, guard.jaguar.live_actors(), guard.feedback.audio_gain)
	check(not calls.playing and calls._wait < 0.0, "no live jaguar means no scheduled growl")
	var jaguar: Node3D = guard.jaguar.actor
	if not is_instance_valid(jaguar):
		check(false, "growl check needs a jaguar")
		return
	jaguar.show()
	var live: Array[Node3D] = guard.jaguar.live_actors()
	calls.update_calls(0.0, live, guard.feedback.audio_gain)
	check(not calls.playing and calls._wait >= 10.0 and calls._wait <= 14.0, "first growl waits 10 to 14 seconds")
	var hearing = guard.spatial_hearing
	hearing.present(&"jaguar_twig", jaguar.global_position, guard.JAGUAR_TWIG, guard.feedback.audio_gain)
	var heard := {}
	for index in 3:
		calls.update_calls(14.0, live, guard.feedback.audio_gain)
		var clip := calls.stream as AudioStreamWAV
		if not calls.playing or clip == null:
			check(false, "repeated growl uses its own audio voice")
			return
		heard[clip.resource_path.get_file()] = not clip.stereo and clip.loop_mode == AudioStreamWAV.LOOP_DISABLED
		jaguar.global_position += Vector3.LEFT
		calls.update_calls(0.0, live, guard.feedback.audio_gain)
		calls._process(0.0)
		check(calls.sample == calls.locate(jaguar.global_position) and calls.stream == clip,
			"playing growl follows its jaguar without restarting")
		check(is_equal_approx(calls.volume_linear, guard.feedback.audio_gain * calls.sample.gain * 2.0),
			"growl gain is doubled at the current distance")
		if index < 2:
			calls.clear_cue()
	check(heard == {"jaguar_snap_growl_01.wav": true, "jaguar_snap_growl_02.wav": true, "jaguar_growl_hiss_01.wav": true},
		"the rotation uses all three distinct mono clips")
	check(hearing.source == &"jaguar_twig" and hearing.playing and hearing.bus != calls.bus,
		"growl voice does not interrupt the other spatial cue")
	jaguar.hide()
	calls.update_calls(14.0, guard.jaguar.live_actors(), guard.feedback.audio_gain)
	check(not calls.playing and calls._wait < 0.0, "departure stops the growl and its schedule")


func check_jaguar_calls_during_tegu_alarm(guard) -> void:
	var jaguar = guard.jaguar.actor
	if not is_instance_valid(jaguar):
		check(false, "alarm gate check needs a jaguar")
		return
	var calls = guard.jaguar_calls
	jaguar.show()
	jaguar.encounter.state = "CHASE"
	calls.update_calls(14.0, guard.jaguar.live_actors(), guard.feedback.audio_gain)
	check(calls.source == &"jaguar_call" and calls.playing, "ordinary call plays before the tegu alarm")

	var tegu := Node3D.new()
	guard.add_child(tegu)
	check(guard.alarm.request_entry(tegu, &"tegu"), "tegu requests an alarm through the round arbiter")
	guard.alarm._physics_process(0.0)
	check(guard.alarm.species == &"tegu" and not calls.playing and calls.source == &"",
		"confirmed tegu alarm stops the active jaguar call")
	guard._advance_encounters()
	check(not calls.playing and calls._wait < 0.0, "ordinary calls do not get scheduled during a tegu alarm")

	var radius: float = guard.tegu_pack.danger_radius()
	jaguar.global_position = guard.jaguar.center() + Vector3.RIGHT * (radius - 0.5)
	jaguar.encounter.state = "ATTACK_WINDUP"
	check(guard.jaguar.attack_preparation_actor() == jaguar, "in-ring jaguar is eligible for a preparation call")
	guard._advance_encounters()
	check(not calls.playing and calls.source == &"", "tegu alarm also blocks a preparation call")

	jaguar.encounter.state = "CHASE"
	tegu.free()
	guard.alarm._physics_process(0.0)
	check(guard.alarm.species == &"" and not calls.playing
		and calls._wait >= 10.0 - guard.get_physics_process_delta_time() and calls._wait <= 14.0,
		"ordinary calls start a new random wait after the tegu alarm clears")
	calls.update_calls(14.0, guard.jaguar.live_actors(), guard.feedback.audio_gain)
	check(calls.source == &"jaguar_call" and calls.playing, "ordinary calls can play again after the alarm")


func check_jaguar_preparation_call(guard) -> void:
	var jaguar = guard.jaguar.actor
	if not is_instance_valid(jaguar):
		check(false, "preparation check needs a jaguar")
		return
	var calls = guard.jaguar_calls
	jaguar.show()
	var live: Array[Node3D] = guard.jaguar.live_actors()
	var center: Vector3 = guard.jaguar.center()
	var radius: float = guard.tegu_pack.danger_radius()
	jaguar.global_position = center + Vector3.RIGHT * (radius + 0.5)
	jaguar.encounter.state = "ATTACK_WINDUP"
	check(guard.jaguar.attack_preparation_actor() == null, "attack windup outside the watch ring keeps normal calls")
	jaguar.global_position = center + Vector3.RIGHT * (radius - 0.5)
	calls.update_calls(14.0, live, guard.feedback.audio_gain)
	calls.update_calls(0.0, live, guard.feedback.audio_gain, guard.jaguar.attack_preparation_actor())
	var clip := calls.stream as AudioStreamWAV
	check(calls.source == &"jaguar_prepare" and calls.playing and clip != null and not clip.stereo
		and clip.resource_path.ends_with("jaguar_growl_hiss_prepare.wav")
		and clip.data.size() == 301248 * 2, "inside windup replaces a random call with the second half")
	check(is_equal_approx(calls.volume_linear, guard.feedback.audio_gain * calls.sample.gain * 2.0 * db_to_linear(4.9)),
		"prepared call uses the loudness trim with normal spatial attenuation")
	jaguar.encounter.state = "CHASE"
	guard._advance_encounters()
	check(calls.source != &"jaguar_prepare" and not calls.playing, "cancelled windup stops the prepared cue")
	jaguar.encounter.state = "ATTACK_WINDUP"
	guard._advance_encounters()
	calls.clear_cue()
	calls.update_calls(14.0, live, guard.feedback.audio_gain, guard.jaguar.attack_preparation_actor())
	check(not calls.playing, "same preparation does not repeat a completed cue")
	jaguar.encounter.state = "CHASE"
	calls.update_calls(0.0, live, guard.feedback.audio_gain, guard.jaguar.attack_preparation_actor())
	jaguar.encounter.state = "PAUSE_BEFORE_JUVENILE_ATTACK"
	guard.jaguar._juvenile_pause_target = guard.life.receiver_for(guard._juveniles.front())
	guard.alarm.species = &""
	guard.alarm._respite_until = 0.0
	guard.alarm.request_entry(jaguar, &"jaguar")
	guard.alarm._physics_process(0.0)
	check(calls.source == &"jaguar_prepare" and calls.playing and calls.stream == clip,
		"normal alarm frame requests the same cue during the wait before attacking juveniles")
	jaguar.encounter.state = "ATTACK_JUVENILE"
	guard._advance_encounters()
	check(calls.source == &"jaguar_prepare" and calls.playing and calls.preparation_committed,
		"actual attack transition lets the prepared cue finish")
	jaguar.encounter.state = "ATTACK_RECOVERY"
	guard._advance_encounters()
	check(calls.source == &"jaguar_prepare" and calls.playing and calls.stream == clip,
		"attack recovery preserves the same playback")
	jaguar.global_position = center + Vector3.RIGHT * (radius + 0.5)
	guard._advance_encounters()
	check(calls.source == &"" and not calls.playing and calls._wait >= 10.0 and calls._wait <= 14.0,
		"leaving the ring stops the cue and waits before the next ordinary call")
