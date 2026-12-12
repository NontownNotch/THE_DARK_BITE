extends SceneTree

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")
const AMBUSH := &"jaguar_ambush_hit"
const EXIT := &"jaguar_exited_alive"

class MovementProbe extends Node:
	var heard_frame := -1
	var movement := 0.0

	func request_environment(command: Dictionary) -> bool:
		movement = command.get("movement", 0.0)
		if movement > 0.0:
			heard_frame = command.get("movement_frame", -1)
		return true

	func update_attack_feedback(_ready_to_attack: bool, _released: bool) -> void:
		pass

	func stop_feedback(_keep_triggers: bool) -> void:
		movement = 0.0

var bay
var jaguar
const EXPECTED_JUVENILES := 5

var _checks := 0
var _failures := 0
var _results: Array[StringName] = []
var _guard_now := 100.0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var full_run := "--full-run" in OS.get_cmdline_user_args()
	bay = Opening.instantiate()
	bay.get_node("Bay/InputGateway").start_live = false
	root.add_child(bay)
	bay.opening_juveniles._rng.seed = 43
	if full_run:
		current_scene = bay
	jaguar = bay.counter.jaguar
	bay.flow.lifecycle.connect(_record)
	var alarm = bay.downstream.guard.alarm
	var alarm_frames := {"active": 0, "outside": 0, "mismatch": 0, "entered": false}
	var observe_alarm := func() -> void:
		if bay.flow.beat != Flow.Beat.AMBUSH:
			return
		var group: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
		var center := Vector3.ZERO
		for member in group:
			center += member.global_position
		center /= group.size()
		var radius: float = bay.downstream.guard.tegu_pack.danger_radius()
		var inside: bool = (jaguar.global_position - center).slide(Vector3.UP).length() <= radius
		var withdrawing: bool = bay.ambush.is_withdrawing()
		alarm_frames.entered = alarm_frames.entered or inside
		var active: bool = inside or not (alarm_frames.entered or withdrawing)
		var callers: Array[Node3D] = alarm.directed_juveniles()
		if active:
			alarm_frames.active += 1
			if alarm.species != &"jaguar" or callers.size() != group.size():
				alarm_frames.mismatch += 1
		else:
			alarm_frames.outside += int(withdrawing)
			if alarm.species != &"" or not callers.is_empty():
				alarm_frames.mismatch += 1
	alarm.frame_resolved.connect(observe_alarm)
	await _frames(12)
	var guided_preview := "--guided-preview" in OS.get_cmdline_user_args()
	if full_run:
		var guard = bay.downstream.guard
		guard.alarm.clock = func() -> float: return _guard_now
		var tick_start: int = bay.mother._motor.advance_count
		await _frames(6)
		_check(guard.is_physics_processing() and not bay.is_physics_processing()
			and bay.mother._motor.advance_count == tick_start + 6 and bay.mother_actions == guard.mother_actions
			and bay.combat.get_parent() == guard and bay.feedback.get_parent() == guard
			and bay.events == guard.alarm.directed_events and guard.life.receiver_for(bay.mother) != null,
			"the guard runtime owns the tutorial actions and advances the original mother once per frame")
		_check(guard.encounter_clock._waits.is_empty() and not is_finite(guard.jaguar._replacement_at)
			and not guard.can_spawn(), "guard refresh stays dormant throughout the tutorial")
		await _play_opening_to_ambush()
		_guard_now = 300.0
		_check(guard.encounter_clock._waits.is_empty() and not is_finite(guard.jaguar._replacement_at),
			"time spent in the nine beats cannot pre-start the refresh clocks")
	else:
		await _jump_to_ambush()
	_check(bay._bite_available and bay.combat.contact_candidates.is_valid(), "opening uses the production swept bite")
	await _keyboard_detour(full_run or guided_preview, guided_preview)
	alarm.frame_resolved.disconnect(observe_alarm)
	_check(alarm_frames.active > 0 and alarm_frames.outside > 0 and alarm_frames.mismatch == 0,
		"all five maintain the warning in range and clear it while the jaguar is still withdrawing")
	if full_run:
		_check(bay.flow.beat == Flow.Beat.COMPLETE and _results.count(&"mother_reunited") == 1,
			"the keyboard reaches the single completion from the normal opening")
		await _tap(KEY_E)
		await _frames(45)
		await _swim_to(Vector3(-4.5, 0.0, 83.0))
		_check(current_scene == bay and bay.mother.global_position.z > bay._downstream_gate.global_position.z,
			"reunion and passing the old gate still require swimming to the outlet")
		await _verify_guard_handoff()
	elif not guided_preview:
		_results.clear()
		await _test_keyboard_splash()
		await _test_mother_priority()
		await _vision_and_hits()
		await _test_manual_reunion_during_withdrawal()
		await _test_manual_reunion_during_withdrawal(true)
		await _test_departure_opens_both_barriers()
	print("Opening %s %d/%d passed" % ["full keyboard" if full_run else "ambush", _checks - _failures, _checks])
	if is_instance_valid(current_scene):
		current_scene.queue_free()
	elif is_instance_valid(bay):
		bay.queue_free()
	await process_frame
	quit(int(_failures > 0))


func _verify_guard_handoff() -> void:
	var guard = bay.downstream.guard
	var tegu_deadline: float = guard.encounter_clock._deadline()
	var jaguar_deadline: float = guard.jaguar._replacement_at
	var jaguar_min: float = _guard_now + guard.jaguar.first_spawn_seconds
	_check(guard.encounter_clock._started_at == _guard_now and guard.jaguar._first_spawn_pending
		and jaguar_deadline >= jaguar_min and jaguar_deadline <= jaguar_min + guard.jaguar.replacement_random_max_seconds,
		"the completed reunion starts both countdowns before the group reaches the guard water")
	_guard_now += 5.0
	var mother: Node3D = bay.mother
	var camera: Camera3D = bay.camera_rig.camera
	var gateway: Node = bay.gateway
	var motor: Node = bay.mother._motor
	var routes: Node = bay.mother.routes
	var group: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
	var display = group[0].get_node("JuvenileVisual")
	var movement = guard.feedback._movement_player
	var objective = guard.get_node("ObjectiveUI")
	var objective_label: Label = objective._label
	var rig = bay.camera_rig
	_check(objective.visible and not objective._panel.visible and objective_label.text.contains("水道")
		and display._configured,
		"the shared objective and swim animation are staged before arrival")
	var toggle_ui := InputEventKey.new()
	toggle_ui.pressed = true
	toggle_ui.keycode = KEY_F1
	bay.debug_overlay._input(toggle_ui)
	_check(objective._panel.visible, "the opening F1 switch reveals the embedded guard objective")
	bay.debug_overlay._input(toggle_ui)
	_check(not objective._panel.visible, "the opening F1 switch hides the embedded guard objective")
	var opening_profile: Vector3 = guard._opening_view.profile
	_check(opening_profile.is_equal_approx(guard._camera_view.profile)
		and rig.default_profile.is_equal_approx(opening_profile)
		and is_equal_approx(rig.pitch_degrees, guard._opening_view.pitch)
		and is_equal_approx(rig.pitch_degrees, guard._camera_view.pitch)
		and is_equal_approx(rig.body_screen_bottom, guard._opening_view.body_bottom)
		and is_equal_approx(rig.body_screen_bottom, guard._camera_view.body_bottom),
		"the common follow framing stays consistent while swimming through the river")
	var entry: Marker3D = guard.get_node("OpeningArrival")
	_check(guard.is_inside_tree() and not guard.opening_completed and guard.jaguar.live_actors().is_empty(),
		"the guard terrain is present while its encounters stay dormant")
	await _aim(entry.global_position)
	var prior: Vector3 = mother.global_position
	var group_prior := PackedVector3Array()
	for juvenile in group:
		group_prior.append(juvenile.global_position)
	_key(KEY_W, true)
	var largest_step := 0.0
	var largest_juvenile_step := 0.0
	var largest_stroke_step := 0.0
	var previous_phase: float = display._phase
	var crossed_before_guard := false
	var played_in_channel := false
	for frame in 1050:
		await physics_frame
		largest_step = maxf(largest_step, mother.global_position.distance_to(prior))
		prior = mother.global_position
		largest_stroke_step = maxf(largest_stroke_step, fposmod(display._phase - previous_phase, TAU))
		previous_phase = display._phase
		played_in_channel = played_in_channel or (not guard.opening_completed and movement._target > 0.0)
		for index in group.size():
			largest_juvenile_step = maxf(largest_juvenile_step, group[index].global_position.distance_to(group_prior[index]))
			group_prior[index] = group[index].global_position
		crossed_before_guard = crossed_before_guard or (bay.downstream.beyond_opening(prior) and not guard.opening_completed)
		if guard.opening_completed:
			break
	print("Continuous join: mother ", mother.global_position, " entry ", entry.global_position,
		" max travel ", largest_step, " / juvenile ", largest_juvenile_step,
		" juvenile positions ", group_prior)
	_check(crossed_before_guard and guard.opening_completed and current_scene == bay,
		"mother crosses the physical seam and guard starts in the same scene after the shoal arrives")
	if not guard.opening_completed:
		_key(KEY_W, false)
		return
	_check(guard.mother == mother and guard.mother._motor == motor and guard.gateway == gateway
		and bay.mother.routes == routes and root.get_camera_3d() == camera and largest_step < 0.35,
		"mother, motor, navigation, camera and input remain continuous through the join")
	var anchors: Array[Node3D] = guard.map.juvenile_anchors()
	var same_group: bool = guard._juveniles.size() == group.size() and anchors.size() == group.size() and group.size() == 5
	for index in group.size():
		same_group = same_group and guard._juveniles[index] == group[index] and anchors[index] == group[index] \
			and guard.map.can_swim_at(group[index].global_position)
	_check(same_group and largest_juvenile_step < 0.10 and guard.alarm.species == &"",
		"all five existing juveniles swim into guard water with no positional jump")
	var arrival: Vector3 = mother.global_position
	var facing: Vector3 = -mother.global_basis.z
	await _frames(36)
	_key(KEY_W, false)
	_check(objective.visible and objective._label == objective_label and objective_label.text.contains("岸边")
		and not bay._objective.is_visible_in_tree() and bay._objective.text.is_empty()
		and played_in_channel and guard.feedback._movement_player == movement and movement._target > 0.0
		and largest_stroke_step < 0.35,
		"the guard objective takes over and moving feedback persists without restarting juvenile strokes")
	var upstream: Vector3 = bay.downstream._channel.get_point_position(1)
	upstream.y = mother.global_position.y
	var route: Dictionary = mother.routes.request_path(upstream, guard.juvenile_group._center(), "mother")
	_check(route.ok and not route.points.is_empty(), "guard navigation can plan from upstream to the actual shoal")
	_check(current_scene == bay and (mother.global_position - arrival).dot(facing) > 0.75,
		"holding W continues swimming after the guard round starts")
	_check(guard.encounter_clock._deadline() == tegu_deadline and guard.jaguar._replacement_at == jaguar_deadline,
		"arrival preserves both original spawn deadlines")
	await _verify_guard_tools(guard, camera)
	_guard_now = minf(tegu_deadline, jaguar_deadline) - 0.01
	await _frames(4)
	_check(guard.tegu_pack.members.is_empty() and guard.jaguar.live_actors().is_empty(),
		"neither guard species spawns before its deadline")
	_guard_now = maxf(tegu_deadline, jaguar_deadline)
	for retry in 4:
		await _frames(12)
		if guard.encounter_clock._served and not guard.jaguar.live_actors().is_empty():
			break
		_guard_now += guard.encounter_clock.spawn_retry_seconds
	print("Guard refresh: now=", _guard_now, " tegu deadline=", tegu_deadline,
		" mode=", guard.encounter_clock.mode, " alarm=", guard.alarm.species,
		" tegu count=", guard.tegu_pack.members.size())
	var actors: Array = guard.jaguar.live_actors()
	_check(actors.size() == 1 and actors[0]._mother == mother and actors[0].main_motor != null,
		"the automatic refresh starts a production jaguar bound to the shared mother")
	_check(guard.tegu_pack.members.size() == guard.tegu_pack.group_size and guard.encounter_clock._served,
		"automatic refresh also starts the production tegu group on the joined map")


func _verify_guard_tools(guard, camera: Camera3D) -> void:
	await _tap(KEY_F3)
	var zone: Node3D = guard.get_node("GameplayZones")
	var debug = guard.mother.routes.get_node("WaypointDebug")
	_check(zone.debug_volumes and guard.gateway.mode == "keyboard_demo" and not guard.gateway.opening_reveals,
		"F3 switches to guard zone diagnostics without changing input mode")
	await _tap(KEY_4)
	_check(debug._preview and guard.mother.routes.last_result.reason != "idle", "guard waypoint preview queries the live shoal")
	await _tap(KEY_F3)
	await _tap(KEY_F4)
	var rig = bay.camera_rig
	_check(root.get_camera_3d() == rig._overview and rig.overview_position.is_equal_approx(
		guard.map.terrain.to_global(guard._camera_view.overview_position)) \
		and rig.collision_mask == guard._camera_view.collision_mask
		and not rig.find_children("CameraCanopy*", "StaticBody3D", false, false).is_empty(),
		"guard overview and canopy collision cover its placed terrain")
	await _tap(KEY_F4)
	_check(root.get_camera_3d() == camera and guard.life.active and guard.feedback.water_feedback.movement_loop,
		"returning from overview keeps the original follow camera and guard feedback")
	await _tap(KEY_C)
	var menu = guard.get_node("PlaytestMenu")
	_check(root.get_camera_3d() == menu._juvenile_camera and menu._juvenile_camera != null,
		"the guard close-up can follow the first original juvenile")
	await _tap(KEY_C)


func _jump_to_ambush() -> void:
	_key(KEY_8, true, true)
	await _frames(3)
	_key(KEY_8, false, true)
	await _frames(8)


func _play_opening_to_ambush() -> void:
	await _tap(KEY_ENTER)
	await _wait_for(func() -> bool: return paused and bay.flow.expected() == &"tegu_approached", 1250)
	var feedback = bay.feedback
	var driver: Node = feedback.adapter
	var probe := MovementProbe.new()
	root.add_child(probe)
	feedback.adapter = probe
	var movement_audio = feedback._movement_player
	_check(not movement_audio.playing and probe.movement == 0.0, "the waiting lesson keeps movement feedback idle")
	_key(KEY_W, true)
	await _wait_for(func() -> bool: return movement_audio._target > 0.0 or bay.flow.expected() == &"tegu_hit", 730)
	_check(movement_audio.playing and movement_audio._target > 0.0
		and probe.movement > 0.0 and probe.heard_frame >= 0,
		"whitewood swimming starts the shared audio and sends a synchronized movement haptic")
	await _wait_for(func() -> bool: return paused and bay.flow.expected() == &"tegu_hit", 730)
	_key(KEY_W, false)
	_check(not movement_audio.playing and probe.movement == 0.0 and not feedback.water_feedback.is_active(),
		"the attack tutorial clears only the stopped movement feedback")
	feedback.adapter = driver
	probe.queue_free()
	await _frames(6)
	var guard = bay.downstream.guard
	var warning := {"weak_end": -1, "strong_start": -1, "visible_at_start": false,
		"quiet": 0, "lead": 0, "quiet_clean": true, "lead_clean": true}
	var observe_event := func(event: StringName, quality: StringName) -> void:
		if event == &"alarm_ended" and quality == &"weak":
			warning.weak_end = Engine.get_physics_frames()
		elif event == &"alarm_started" and quality == &"strong":
			warning.strong_start = Engine.get_physics_frames()
			warning.visible_at_start = jaguar.visible and jaguar.active_in_level
	var observe_frame := func() -> void:
		if warning.weak_end >= 0 and warning.strong_start < 0:
			warning.quiet += 1
			warning.quiet_clean = warning.quiet_clean and guard.alarm.species == &"" and not jaguar.visible \
				and not bay._alarm_letter.visible and not guard._outline.visible and guard.spatial_hearing.source == &"" \
				and not paused
		elif warning.strong_start >= 0 and not paused:
			warning.lead += 1
			warning.lead_clean = warning.lead_clean and guard.alarm.species == &"jaguar" \
				and guard.alarm.directed_juveniles().size() == 5 and guard._outline.visible \
				and guard.spatial_hearing.source == &"juvenile_alarm"
	feedback.guard_event_reported.connect(observe_event)
	guard.alarm.frame_resolved.connect(observe_frame)
	await _tap(KEY_SPACE)
	await _wait_for(func() -> bool: return paused and bay.flow.expected() == &"turn_completed_facing_jaguar", 1250)
	guard.alarm.frame_resolved.disconnect(observe_frame)
	feedback.guard_event_reported.disconnect(observe_event)
	print("Whitewood warning timing: ", warning, " tutorial tick=", Engine.get_physics_frames())
	var ticks := Engine.physics_ticks_per_second
	_check(warning.weak_end >= 0 and warning.strong_start - warning.weak_end >= ceili(bay.counter.quiet_before_jaguar_seconds * ticks)
		and warning.quiet_clean, "the actual weak alarm ends before the quiet interval and the jaguar reveal")
	_check(warning.visible_at_start and warning.lead >= ceili(bay.counter.jaguar_warning_lead_seconds * ticks)
		and warning.lead_clean and paused and bay._objective.text == "按下 L1 + R1 快速转身",
		"the visible jaguar starts the five-juvenile strong alarm before the turn tutorial pauses")
	await _tap(KEY_E)
	await _wait_for(func() -> bool: return bay.flow.expected() == &"jaguar_approached", 180)
	_key(KEY_W, true)
	await _wait_for(func() -> bool: return bay.flow.expected() == &"jaguar_counter_hit", 1250)
	_key(KEY_W, false)
	await _wait_for(func() -> bool: return paused and bay.flow.beat == Flow.Beat.SPLASH, 900)
	await _tap(KEY_Q)
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.ESCORT, 450)
	_key(KEY_W, true)
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.AMBUSH, 1500)
	_key(KEY_W, false)
	_check(bay.flow.beat == Flow.Beat.AMBUSH and bay.escort.arrived_count == 5,
		"the normal keyboard opening reaches the refuge with all five")


func _keyboard_detour(skip_lookback: bool, pause_once: bool) -> void:
	var spawn: Vector3 = jaguar.global_position
	if skip_lookback:
		await _wait_for(func() -> bool: return bay._jaguar_shot.current, 60)
		_check(bay._jaguar_shot.current, "the refuge lookback begins on the full keyboard route")
		await _tap(KEY_ENTER)
	for frame in 760:
		await physics_frame
		if bay._lookback_played and not bay._jaguar_shot.current:
			break
	await _frames(3)
	_check(jaguar.global_position.distance_to(spawn) > 2.0 and jaguar.active_in_level
		and jaguar.senses.visual_interference == 0.0, "a sighted jaguar moves to search outside the bay")
	if not skip_lookback:
		_key(KEY_A, true)
		await _frames(3)
		_key(KEY_A, false)
		_check(bay.escort.at_bypass_controls, "fresh steering after release hands the junction over to the player")
		await _test_downstream_gate()
		await _jump_to_ambush()
		await _wait_for(func() -> bool: return paused, 760)
		await _frames(3)
	var observed := {"previous": jaguar.global_position, "peak_mps": 0.0}
	var sample_approach := func() -> void:
		var next: Vector3 = jaguar.global_position
		var index: int = bay.ambush._bay_index
		if index >= 0 and index < bay.ambush._bay_route.size() - 1:
			var step: Vector3 = next - observed.previous
			var speed := step.slide(Vector3.UP).length() * Engine.physics_ticks_per_second
			observed.peak_mps = maxf(observed.peak_mps, speed)
		observed.previous = next
	physics_frame.connect(sample_approach)
	var covered := await _swim_detour_with_forward_only(pause_once)
	physics_frame.disconnect(sample_approach)
	_check(covered and bay.mother.global_position.x < -4.5, "the production motor exits the covered tunnel with W")
	_check(bay.ambush._returned_through_cave, "the actual west exit releases the downstream leg")
	var exit_lead: float = jaguar.global_position.z - bay.ambush._mouth.global_position.z
	var approach_cap: float = jaguar.routine.stalk_speed * bay.ambush.refuge_approach_speed_ratio
	print("West mouth: jaguar downstream lead=", exit_lead, " m, approach peak=", observed.peak_mps, " m/s")
	_check(exit_lead > jaguar.body_radius, "the leopard is already ahead toward the refuge at the actual west exit")
	_check(observed.peak_mps > 0.0 and observed.peak_mps <= approach_cap + jaguar.safe_margin
		and approach_cap < jaguar.routine.stalk_speed, "the approach advances below the original stalk speed")
	await _aim(jaguar.global_position)
	await _frames(45)
	var camera: Camera3D = bay.camera_rig.camera
	var eyes: Vector3 = jaguar.to_global(jaguar.senses.eye_offset)
	var lookout := PhysicsRayQueryParameters3D.create(camera.global_position, eyes, jaguar.senses.occluder_mask)
	_check(camera.is_position_in_frustum(eyes) and bay.get_world_3d().direct_space_state.intersect_ray(lookout).is_empty(),
		"the follow camera can frame the live jaguar from the observation mouth")
	await _test_downstream_ambush(skip_lookback)


func _swim_detour_with_forward_only(pause_once: bool) -> bool:
	var start: Vector3 = bay.mother.global_position
	var bend: Vector3 = bay.get_node("Bay/Marks/BypassBend").global_position
	var reached_east := false
	var covered := false
	var guided := false
	var wet := true
	var frames := 0
	_key(KEY_W, true)
	for frame in 3100:
		await physics_frame
		frames = frame
		reached_east = reached_east or bay.mother.global_position.x > bend.x - bay.mother._body_shape.size.z
		guided = guided or bay.cave_guide.active
		covered = covered or bay.cave_cue.visible
		if frame % 15 == 0:
			wet = wet and bay.escort.wet_at(bay.mother.global_position)
		if guided and bay.cave_guide._bypass_curve == null:
			break
		if pause_once and frame == 300:
			_key(KEY_W, false)
			await _frames(8)
			var stopped: Vector3 = bay.mother.global_position
			await _frames(40)
			_check(not bay.cave_guide.active and bay.mother.global_position.is_equal_approx(stopped),
				"letting go pauses the guided swim without losing the detour")
			_key(KEY_W, true)
	_key(KEY_W, false)
	await _frames(4)
	print("Guided detour: ", frames, " frames from ", start, " to ", bay.mother.global_position)
	_check(not paused and reached_east and guided and covered and wet and bay.cave_guide._bypass_curve == null,
		"holding only W from the junction follows the eastern detour and rejoins the main waterway")
	return covered


func _test_downstream_ambush(full_run: bool) -> void:
	var route: Path3D = bay.get_node("Bay/Routes/Downstream")
	var downstream := route.to_global(route.curve.get_point_position(1))
	downstream.y = jaguar.launch.y
	for frame in 1800:
		await physics_frame
		if jaguar.global_position.distance_to(downstream) <= jaguar.safe_margin:
			break
	var gate: StaticBody3D = bay._downstream_gate
	print("Jaguar downstream point: expected=", downstream, " actual=", jaguar.global_position)
	var pressure = bay.ambush.refuge_threat
	var accepted_hits: int = pressure.accepted_hits
	if not full_run:
		_check(pressure.accepted_hits == 1 and jaguar.receiver.accepted_hits == 0,
			"while unseen, the jaguar resolves one real juvenile strike before continuing downstream")
	_check(jaguar.global_position.distance_to(downstream) <= jaguar.safe_margin
		and jaguar.global_position.z < gate.global_position.z and -jaguar.global_basis.z.dot(Vector3.BACK) > 0.9,
		"the jaguar stops facing downstream on the playable side of the wall")
	for point in [Vector3(-4.2, 0, 54.9), Vector3(-4.7, 0, 65.2), Vector3(-4.5, 0, 71.5)]:
		await _swim_to(point)
	await _aim(downstream)
	_key(KEY_SPACE, true)
	await _frames(4)
	_key(KEY_SPACE, false)
	await _wait_for(func() -> bool: return bay.flow.expected() == EXIT, 95)
	print("Downstream rear bite: ", bay.combat.last_result, " mother=", bay.mother.global_position)
	_check(_results.count(AMBUSH) == 1 and bay.flow.expected() == EXIT,
		"a keyboard bite from behind the downstream jaguar triggers the real ambush")
	_check(not bay.ambush.is_withdrawing() and _gate_blocks_at(0.0),
		"a rear bite leaves the gate closed until the jaguar actually begins to withdraw")
	await _wait_for(func() -> bool: return bay.ambush.is_withdrawing(), 95)
	_check(jaguar.visible and bay.flow.expected() == EXIT and bay._downstream_gate.collision_layer == 0
		and not _gate_blocks_at(0.0), "the gate is open on the first withdrawal frame while the jaguar is still present")
	if not full_run:
		await _swim_to(Vector3(downstream.x, 0, gate.global_position.z + bay.mother._body_shape.size.z))
		_check(bay.mother.global_position.z > gate.global_position.z and bay.ambush.is_withdrawing()
			and bay.flow.expected() == EXIT, "keyboard swimming passes the old gate before the jaguar exits")
	var destination := _upstream_exit()
	var stayed_in_water := true
	var threat_until_arrival := true
	var waited_for_exit := true
	for frame in 2300:
		await physics_frame
		if jaguar.visible:
			waited_for_exit = waited_for_exit and not bay.reunion._requested
			stayed_in_water = stayed_in_water and jaguar._touching_water() \
				and is_equal_approx(jaguar.global_position.y, jaguar.launch.y)
			if jaguar.global_position.distance_to(destination) > jaguar.safe_margin:
				threat_until_arrival = threat_until_arrival and bay.flow.expected() == EXIT
		if bay.flow.beat == Flow.Beat.REUNION:
			break
	print("Downstream ambush water exit: actual=", jaguar.global_position, " expected=", destination)
	_check(stayed_in_water and threat_until_arrival and _results.count(EXIT) == 1 and bay.flow.beat == Flow.Beat.REUNION
		and not jaguar.visible and jaguar.global_position.distance_to(destination) <= jaguar.safe_margin,
		"the whole downstream withdrawal stays at waterline and clears once at the upstream Coast endpoint")
	_check(bay._objective.is_visible_in_tree() and bay._objective.text == "沿水道继续前进进入地图",
		"the timed downstream subtitle starts when the jaguar reaches the exit")
	_check(waited_for_exit, "neutral input keeps the original post-exit return timing")
	_check(bay.downstream.guard.alarm.species == &"" and not bay.downstream.guard._outline.visible
		and bay.downstream.guard.spatial_hearing.source != &"juvenile_alarm" and pressure.accepted_hits == accepted_hits,
		"the physical exit leaves the group alarm and audio cleared")
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.COMPLETE, 900)
	_check(bay.flow.beat == Flow.Beat.COMPLETE and bay.escort._in_refuge(bay.mother.global_position)
		and not _gate_blocks_at(0.0), "the physical departure leads to a physical reunion with the gate still open")


func _test_keyboard_splash() -> void:
	await _jump_to_ambush()
	await _wait_for(func() -> bool: return paused, 760)
	await _tap(KEY_Q)
	_check(paused and bay.splash.cooldown <= 0.0, "Q leaves the lateral lesson paused")
	await _tap(KEY_A)
	_check(not paused and bay.escort.at_bypass_controls and "Q 甩水" in bay.controls.text,
		"the playable ambush shows the splash key")
	var refuge: Vector3 = bay.get_node("Bay/Marks/Refuge").global_position
	_mother_at(Vector3(27.0, 0, 42.0), refuge)
	await _tap(KEY_Q)
	_check(bay.splash.reason == "not_water" and bay.splash.cooldown <= 0.0, "dry bank cannot start a splash")
	_jaguar_at(refuge, PI)
	_mother_at(Vector3(-5.2, 0, 42.0), refuge)
	var ambush = bay.ambush
	ambush._bay_index = ambush._bay_route.size() - 1
	await _frames(45)
	var facing: Vector3 = -jaguar.global_basis.z
	_mother_at(jaguar.global_position + facing * jaguar.attack.attack_radius, jaguar.global_position)
	var mother_windup := func() -> bool:
		return (jaguar.senses.target_confirmed and jaguar.attack.stage == jaguar.attack.Stage.WINDUP
			and not ambush.refuge_threat.pouncing)
	await _wait_for(mother_windup, 180)
	var windup_started: bool = mother_windup.call()
	var mother_hits: int = jaguar.receiver.accepted_hits
	await _tap(KEY_Q)
	_check(bay.splash.pending, "Q starts the real splash windup during the ambush")
	await _wait_for(func() -> bool: return not bay.splash.pending, 30)
	await _frames(3)
	print("Ambush Q: windup=", windup_started, " result=", bay.splash.reason, " target=", bay.splash.hit_target,
		" interference=", jaguar.senses.visual_interference, " head turn=", jaguar._head_turn)
	_check(bay.splash.reason == "released" and bay.splash.hit_target == str(jaguar.name)
		and jaguar.senses.visual_interference > 0.0 and not jaguar.senses.target_confirmed and absf(jaguar._head_turn) > 0.01,
		"the keyboard splash briefly blinds the nearby leopard and turns its head")
	_check(windup_started and jaguar.receiver.accepted_hits == mother_hits
		and jaguar.attack.stage != jaguar.attack.Stage.WINDUP and bay.flow.expected() == AMBUSH,
		"a real splash cancels a pending pounce and keeps the ambush active")
	await _tap(KEY_Q)
	_check(bay.splash.reason == "cooldown", "the ambush shares the normal splash cooldown")


func _test_mother_priority() -> void:
	await _jump_to_ambush()
	bay._finish_refuge_lookback()
	bay.escort.at_bypass_controls = true
	var life = bay.downstream.guard.life
	var health = life.receiver_for(bay.mother).health
	var starting_hp: int = health.hp
	var ambush = bay.ambush
	var threat = ambush.refuge_threat
	var hit_pulses: Array[bool] = []
	var on_feedback := func(event: String, _strength: float, played: bool):
		if event == "mother_struck":
			hit_pulses.append(played)
	bay.feedback.event_reported.connect(on_feedback)
	var refuge: Vector3 = bay.get_node("Bay/Marks/Refuge").global_position
	_jaguar_at(refuge, PI)
	_mother_at(Vector3(-5.2, 0, 42.0), refuge)
	ambush._bay_index = ambush._bay_route.size() - 1
	var before: int = jaguar.attack.attack_id
	await _frames(45)
	_check(threat._wait_remaining > 0.0 and not threat.pouncing and jaguar.attack.attack_id == before
		and bay.downstream.guard.alarm.directed_juveniles().size() == EXPECTED_JUVENILES, "arriving at the juveniles preserves the group warning and starts the waiting window")
	for frame in 240:
		await physics_frame
		if threat._wait_remaining <= jaguar.senses.confirmation_seconds * 0.5:
			break
	var facing: Vector3 = -jaguar.global_basis.z
	var exposed: Vector3 = jaguar.global_position + facing * jaguar.attack.attack_radius
	_mother_at(exposed, jaguar.global_position)
	var started_juvenile_pounce := false
	for frame in 220:
		await physics_frame
		started_juvenile_pounce = started_juvenile_pounce or threat.pouncing
		if jaguar.receiver.accepted_hits > 0:
			break
	print("Refuge redirect: juvenile windup=", started_juvenile_pounce, " juvenile hits=", threat.accepted_hits,
		" mother hits=", jaguar.receiver.accepted_hits, " vision=", jaguar.senses.reason)
	_check(started_juvenile_pounce and threat.accepted_hits == 0 and jaguar.receiver.accepted_hits == 1
		and health.hp == starting_hp - life.jaguar_damage and bay.flow.expected() == AMBUSH,
		"real confirmation interrupts the juvenile windup and the accepted hit costs mother HP")
	_check(_mother_hit_visible() and hit_pulses == [true], "the accepted hit shows a directional recoil and plays one hit cue")
	var started_mother_bite := false
	for frame in 420:
		await physics_frame
		if not started_mother_bite and jaguar.attack.stage == jaguar.attack.Stage.WINDUP \
				and jaguar.attack._elapsed >= jaguar.attack.windup_seconds - 6.0 / 60.0:
			started_mother_bite = true
			_key(KEY_SPACE, true)
			await physics_frame
			_key(KEY_SPACE, false)
		if jaguar.receiver.accepted_hits >= 2:
			break
	_check(jaguar.receiver.accepted_hits >= 2 and jaguar.attack.attack_id > before + 1
		and health.hp == starting_hp - 2 * life.jaguar_damage,
		"the encounter pursues and bites the exposed mother again after recovery")
	var driver = bay.bite._driver
	_check(started_mother_bite and not driver.clock.alias.is_empty() and _mother_hit_visible() and hit_pulses == [true, true],
		"a second confirmed hit shows the recoil while the mother's keyboard bite is still running")
	_log_rejected_contact(hit_pulses)
	# Keep the round alive while exercising the repeated threat selection below.
	life.heal(bay.mother, health.max_hp)
	await _lose_mother_and_return(refuge, true)
	_check(not bay.action_label.visible and hit_pulses.size() == 2, "hidden mothers and juvenile bites show no mother hit cue")
	var prior_juvenile_hits: int = threat.accepted_hits
	var prior_mother_hits: int = jaguar.receiver.accepted_hits
	facing = -jaguar.global_basis.z
	_mother_at(jaguar.global_position + facing * jaguar.attack.attack_radius, jaguar.global_position)
	for frame in 240:
		await physics_frame
		if jaguar.receiver.accepted_hits > prior_mother_hits:
			break
	_check(jaguar.receiver.accepted_hits > prior_mother_hits, "the jaguar can prioritize the mother after a juvenile strike")
	var attempted_again := await _lose_mother_and_return(refuge)
	_check(attempted_again and prior_juvenile_hits == 1
		and threat.accepted_hits <= prior_juvenile_hits + 1,
		"resuming routine can start a fresh juvenile attack after a prior resolved juvenile strike")
	bay.feedback.event_reported.disconnect(on_feedback)


func _mother_hit_visible() -> bool:
	var driver = bay.bite._driver
	var right: bool = bay.bite.actor.global_basis.x.dot(jaguar.global_position - bay.bite.actor.global_position) > 0.0
	var layer := "HurtRight" if right else "Hurt"
	var other := "Hurt" if right else "HurtRight"
	return bay.action_label.visible and bay.action_label.text == "母鳄被咬中" \
		and driver.tree.get("parameters/%s/blend_amount" % layer) == 1.0 \
		and driver.tree.get("parameters/%s/blend_amount" % other) == 0.0


func _log_rejected_contact(pulses: Array[bool]) -> void:
	var contact := {"attacker_id": jaguar.get_instance_id(), "attack_id": jaguar.attack.attack_id}
	var rejected: bool = not jaguar.receiver.receive_attack(contact)
	_check(rejected and pulses.size() == 2, "a duplicate accepted attack ID cannot replay the mother hit feedback")


func _lose_mother_and_return(refuge: Vector3, expect_hit := false) -> bool:
	var ambush = bay.ambush
	var encounter = ambush.mother_encounter
	var threat = ambush.refuge_threat
	var prior_mother_hits: int = jaguar.receiver.accepted_hits
	var prior_juvenile_hits: int = threat.accepted_hits
	var prior_attack: int = jaguar.attack.attack_id
	var last_seen: Vector3 = encounter.last_seen
	_mother_at(Vector3(-5.2, 0, 42.0), refuge)
	for frame in 350:
		await physics_frame
		if encounter.search.active:
			break
	_check(encounter.search.active and encounter.search.last_known_position.is_equal_approx(last_seen),
		"losing the mother starts formal search at the last confirmed location")
	var waited_at_refuge := false
	for frame in 1700:
		await physics_frame
		waited_at_refuge = waited_at_refuge or (not encounter.search.active and threat._wait_remaining > 0.0)
		if waited_at_refuge and ((expect_hit and threat.accepted_hits > prior_juvenile_hits) or threat._finished):
			break
	print("Refuge return: loss setting=", encounter.lost_sight_seconds, " search setting=", encounter.search.search_seconds,
		" elapsed=", encounter.search.elapsed, " juvenile hits=", threat.accepted_hits)
	var attempted: bool = waited_at_refuge and jaguar.attack.attack_id > prior_attack
	_check(not encounter.search.active and encounter.search.search_end_reason == "TIMEOUT"
		and attempted and (not expect_hit or threat.accepted_hits == prior_juvenile_hits + 1)
		and jaguar.receiver.accepted_hits == prior_mother_hits,
		"search expires without hidden hits and routine returns to wait before a juvenile pounce")
	return attempted and threat._finished


func _test_downstream_gate() -> void:
	var gate: StaticBody3D = bay._downstream_gate
	var shape := (gate.get_node("Shape") as CollisionShape3D).shape as BoxShape3D
	var size := shape.size
	var edge := size.x * 0.5 - 1.0
	_check(gate.get_child_count() == 1 and _gate_blocks_at(-edge) and _gate_blocks_at(0.0) and _gate_blocks_at(edge),
		"the collision-only downstream gate closes the channel across both banks")
	var junction_z: float = bay.mother.global_position.z
	_key(KEY_S, true)
	await _frames(52)
	_key(KEY_S, false)
	_check(bay.mother.global_position.z < junction_z - 1.0, "the mother can back into the main channel from the junction")
	await _aim(Vector3(bay.mother.global_position.x, 0, gate.global_position.z + size.z))
	_key(KEY_W, true)
	await _frames(160)
	_key(KEY_SPACE, true)
	await _frames(4)
	_key(KEY_SPACE, false)
	await _frames(95)
	_key(KEY_W, false)
	var front: Vector3 = bay.mother.to_global(Vector3(0, 0, bay.mother_body_z_bounds_m.x))
	print("Downstream gate: mother=", bay.mother.global_position, " front=", front,
		" gate face z=", gate.global_position.z - size.z * 0.5)
	_check(front.z <= gate.global_position.z - size.z * 0.5 + bay.mother.collision_margin
		and bay.flow.expected() == AMBUSH, "forward and a bite cannot put the mother past the downstream gate")


func _gate_blocks_at(offset: float) -> bool:
	return _barrier_blocks_at(bay._downstream_gate, offset)


func _barrier_blocks_at(gate: StaticBody3D, offset := 0.0) -> bool:
	var shape := (gate.get_child(0) as CollisionShape3D).shape as BoxShape3D
	var center := Vector3(gate.global_position.x + offset, 0.0, gate.global_position.z)
	var extent := Vector3.BACK * shape.size.z
	var ray := PhysicsRayQueryParameters3D.create(center - extent, center + extent, bay.mother.obstacle_mask)
	return bay.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == gate


func _test_departure_opens_both_barriers() -> void:
	var guard = bay.downstream.guard
	var outlet: StaticBody3D = bay.downstream._outlet
	guard.set_physics_process(false)
	bay._enter_preview(Flow.Beat.REUNION)
	await _frames(2)
	_check(_gate_blocks_at(0.0) and _barrier_blocks_at(outlet), "both barriers block before the departure opens")
	bay.begin_downstream_departure()
	_check(bay._downstream_gate.collision_layer == 0 and outlet.collision_layer == 0,
		"opening the escort drops both layers immediately without a leopard withdrawal")
	bay._sync_downstream_gate()
	await _frames(2)
	_check(not _gate_blocks_at(0.0) and not _barrier_blocks_at(outlet),
		"the next frame still has a clear route at both barrier positions")
	var entry: Marker3D = guard.get_node("OpeningArrival")
	var start := Vector3(entry.global_position.x, 0.0, bay._downstream_gate.global_position.z)
	start.z -= bay.mother._body_shape.size.z * 2.0
	_mother_at(start, entry.global_position)
	for frame in 800:
		await physics_frame
		bay.mother.advance({"source": "keyboard", "forward": 1.0, "turn": 0.0, "side": 0}, 1.0 / 60.0)
		if bay.mother.global_position.z >= entry.global_position.z:
			break
	_check(bay.mother.global_position.z >= entry.global_position.z
		and bay.downstream.is_guard_water(bay.mother.global_position)
		and bay.flow.beat == Flow.Beat.REUNION,
		"the mother swims past both barriers into guard water before opening completion")
	bay._enter_preview(Flow.Beat.STRAGGLER)
	await _frames(2)
	_check(_gate_blocks_at(0.0) and _barrier_blocks_at(outlet), "restarting restores both physical barriers")
	guard.set_physics_process(true)


func _vision_and_hits() -> void:
	# Freeze only the stage clock for repeatable geometry. The full keyboard,
	# perception, jaw sweep, resolver and withdrawal still run on real frames.
	await _jump_to_ambush()
	bay._finish_refuge_lookback()
	bay.downstream.guard.set_physics_process(false)
	var ambush = bay.ambush
	var senses = jaguar.senses
	_jaguar_at(Vector3(-3.6, 0, 41.15), PI)
	_mother_at(Vector3(-4.45, 0, 45.15), Vector3(-3.6, 0, 41.15))
	await _step(50)
	_check(senses.target_confirmed and senses.visible_now, "the watch mouth has clear rays and can expose the mother")
	await _bite()
	_check(bay.combat.last_result.reason == "target_rejected" and bay.flow.expected() == AMBUSH,
		"a real frontal contact against the confirming jaguar is rejected")
	_mother_at(Vector3(-4.45, 0, 45.15), Vector3(-3.6, 0, 41.15))
	senses.reset()
	await _step(3, false)
	await _bite(false)
	_check(not senses.target_confirmed and bay.combat.last_result.reason == "target_rejected"
		and bay.flow.expected() == AMBUSH, "an undetected frontal bite still fails the side/rear arc")

	var across_mud := Vector3(2.9, 0, 45.7)
	var watch_bank := Vector3(-0.3, 0, 42.85)
	var toward_mud := across_mud - watch_bank
	var bank_yaw := atan2(-toward_mud.x, -toward_mud.z)
	var exposed := Vector3(-4.85, 0, 44.2)
	var toward_exposed := exposed - watch_bank
	_jaguar_at(watch_bank, atan2(-toward_exposed.x, -toward_exposed.z))
	_mother_at(exposed, watch_bank)
	await _step(50)
	_check(senses.target_confirmed, "the jaguar can reacquire a visible mother at the bank edge")
	jaguar.rotation.y = bank_yaw
	_mother_at(across_mud, watch_bank)
	# Face the bank for the sight test, then face away to isolate combat occlusion.
	await _step(3)
	_check(not senses.target_confirmed and senses.reason == "occluded" and not senses.rays.is_empty()
		and senses.rays.all(func(ray): return ray.blocked and "MudBank" in ray.collider),
		"mud physically blocks the vision rays after exposure")
	jaguar.rotation.y = bank_yaw + PI
	var before_cover_bite: int = bay.combat.attack_id
	await _bite()
	_check(bay.combat.attack_id > before_cover_bite and bay.combat.last_result.hits == 0 and bay.flow.expected() == AMBUSH,
		"an aligned attack from the rear across mud cannot resolve")

	_jaguar_at(Vector3(-3.0, 0, 38.8), 0.0)
	_mother_at(Vector3(-3.0, 0, 43.1), Vector3(-3.0, 0, 38.8))
	await _step(3)
	var eyes: Vector3 = jaguar.to_global(senses.eye_offset)
	var splash_origin := eyes + Vector3.BACK
	_check(senses.apply_visual_interference(jaguar, splash_origin, Vector3.FORWARD, bay.splash.interference_seconds),
		"real splash perception accepts a clear water strike")
	await _bite()
	_check(bay.combat.last_result.reason == "target_rejected" and bay.flow.expected() == AMBUSH,
		"a valid rear contact is rejected while sight is still disrupted")

	await _step(180)
	_mother_at(Vector3(-3.0, 0, 43.1), Vector3(-3.0, 0, 38.8))
	await _step(3)
	var hit_position: Vector3 = jaguar.global_position
	await _bite(false)
	_check(bay.combat.last_result.hits == 1 and bay.flow.expected() == EXIT and jaguar.visible and jaguar.active_in_level,
		"the first clear rear bite starts withdrawal while the threat still exists")
	var hit_id: int = ambush._hit_id
	_mother_at(Vector3(-3.0, 0, 43.1), Vector3(-3.0, 0, 38.8))
	await _step(3)
	await _bite(false)
	_check(bay.combat.attack_id > hit_id and bay.combat.last_result.hits == 0 and _results.count(AMBUSH) == 1,
		"a second actual bite cannot consume the ambush again")
	bay.escort.at_bypass_controls = true
	# Place the follower upstream of the bay on a straight approach, with room
	# to follow the retreat across the bend without overtaking the leopard.
	_mother_at(Vector3(-4.1, 0, 54.0), Vector3(-4.1, 0, 45.0))
	bay.downstream.guard.set_physics_process(true)
	await _wait_for(func() -> bool: return ambush.is_withdrawing(), 100)
	_key(KEY_W, true)
	await _frames(35)
	print("Brief pursuit: elapsed=", bay.reunion._pursuit_elapsed,
		" mother=", bay.mother.global_position, " jaguar=", jaguar.global_position)
	_check(bay.reunion._pursuit_elapsed > 0.0 and not bay.mother.returning,
		"a brief forward chase actually moves toward the leopard without yet taking control")
	_key(KEY_W, false)
	await _frames(8)
	_check(is_zero_approx(bay.reunion._pursuit_elapsed) and not bay.reunion._requested,
		"letting go cancels the partial pursuit")
	_key(KEY_W, true)
	await _wait_for(func() -> bool: return bay.mother.returning, 230)
	_key(KEY_W, false)
	_check(bay.mother.returning and bay.reunion._requested and ambush.is_withdrawing()
		and bay.flow.expected() == EXIT and not _gate_blocks_at(0.0),
		"sustained keyboard pursuit requests the real return while the leopard is still in the water")
	var return_start: Vector3 = bay.mother.global_position
	var moved_home_before_exit := false
	var swam_upstream := false
	for frame in 1600:
		await physics_frame
		moved_home_before_exit = moved_home_before_exit or (jaguar.visible and bay.mother.global_position.z > return_start.z + 1.0)
		swam_upstream = swam_upstream or (jaguar.visible and jaguar._clip == &"swim" and jaguar._touching_water()
			and jaguar.global_position.z < hit_position.z - 12.0)
		if bay.flow.beat == Flow.Beat.REUNION:
			break
	_check(swam_upstream, "the same live jaguar swims farther upstream after the repeated bite")
	_check(moved_home_before_exit, "the production motor takes the mother back before the leopard has exited")
	_check(bay.flow.beat == Flow.Beat.REUNION and not jaguar.visible and not jaguar.active_in_level
		and jaguar.global_position.distance_to(_upstream_exit()) <= jaguar.safe_margin
		and _results.count(EXIT) == 1, "only physical arrival at the exit clears the threat once")
	_check(not _gate_blocks_at(0.0), "the downstream gate stays open after physical exit and during reunion")
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.COMPLETE, 1300)
	_check(bay.flow.beat == Flow.Beat.COMPLETE and not _gate_blocks_at(0.0),
		"the downstream gate remains open after completion")
	_key(KEY_R, true)
	await _frames(3)
	_key(KEY_R, false)
	await _frames(3)
	_check(bay.flow.beat == Flow.Beat.STRAGGLER and ambush._hit_id == 0 and not jaguar.visible
		and not bay.reunion.met_juveniles and not bay.reunion._requested and is_zero_approx(bay.reunion._pursuit_elapsed)
		and _gate_blocks_at(0.0), "R clears the ambush state and closes the downstream gate")


func _test_manual_reunion_during_withdrawal(chase_again := false) -> void:
	_results.clear()
	await _jump_to_ambush()
	bay._lookback_played = true
	bay._finish_refuge_lookback()
	bay.escort.at_bypass_controls = true
	bay.downstream.guard.set_physics_process(false)
	_jaguar_at(Vector3(-3.0, 0, 38.8), 0.0)
	_mother_at(Vector3(-3.0, 0, 43.1), Vector3(-3.0, 0, 38.8))
	await _step(3, false)
	await _bite(false)
	bay.downstream.guard.set_physics_process(true)
	await _wait_for(func() -> bool: return bay.ambush.is_withdrawing(), 100)
	await _tap(KEY_E)
	await _frames(45)
	for point in [Vector3(-4.0, 0, 45.0), Vector3(-4.0, 0, 54.9), Vector3(-5.0, 0, 64.8)]:
		await _swim_to(point)
	_check(bay.reunion.met_juveniles and not bay.reunion._requested and bay.ambush.is_withdrawing()
		and bay.downstream.guard.alarm.species == &"" and not _gate_blocks_at(0.0),
		"an early keyboard reunion leaves the passage open after the out-of-range leopard stops the alarm")
	if chase_again:
		await _test_pursuit_after_meeting()
		return
	var guard = bay.downstream.guard
	var alarm = guard.alarm
	var normal_clock: Callable = alarm.clock
	await _aim(Vector3(-4.5, 0, 80.0))
	_check(guard.is_opening_reuniting() and bay.downstream._outlet.collision_layer != 0
		and guard.encounter_clock._waits.is_empty(), "the early reunion is active before departure")
	var group: Array[MeshInstance3D] = bay.rescue.regrouped_juveniles()
	var prior_tail: Vector3 = group[-1].global_position
	var finished_at: float = alarm.clock.call() + alarm.respite_remaining() + 0.01
	alarm.clock = func() -> float: return finished_at
	await _frames(2)
	_check(not guard.is_opening_reuniting() and not _gate_blocks_at(0.0)
		and not _barrier_blocks_at(bay.downstream._outlet) and jaguar.visible
		and bay.flow.expected() == EXIT and guard.encounter_clock._waits.is_empty() and not guard.can_spawn(),
		"the frame after the reunion ends opens the route while the leopard is still withdrawing")
	await _swim_to(Vector3(-4.5, 0, 79.0))
	_check(bay.mother.global_position.z > bay._downstream_gate.global_position.z and bay.downstream._front_m > 0.0
		and group[-1].global_position.z > prior_tail.z and bay.ambush.is_withdrawing()
		and not bay.reunion._requested, "keyboard movement leads the original shoal downstream before the leopard exits")
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.COMPLETE, 1600)
	_check(_results.count(EXIT) == 1 and _results.count(&"mother_reunited") == 1
		and bay.flow.beat == Flow.Beat.COMPLETE and not bay.mother.returning and not guard.encounter_clock._waits.is_empty(),
		"the actual exit finishes the opening and starts the clocks without a second reunion")
	alarm.clock = normal_clock


func _test_pursuit_after_meeting() -> void:
	await _tap(KEY_E)
	await _frames(45)
	await _aim(Vector3(-4.1, 0, 50.0))
	_key(KEY_W, true)
	await _wait_for(func() -> bool: return bay.mother.returning, 430)
	_key(KEY_W, false)
	_check(bay.reunion.met_juveniles and bay.reunion._requested and bay.mother.returning
		and bay.ambush.is_withdrawing() and not _gate_blocks_at(0.0),
		"pursuing the still-withdrawing leopard after meeting the juveniles requests a fresh return")
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.COMPLETE, 1200)
	_check(_results.count(EXIT) == 1 and _results.count(&"mother_reunited") == 1
		and not bay.reunion._requested and bay.escort._in_refuge(bay.mother.global_position),
		"the renewed return completes at the refuge after the actual exit, once")


func _upstream_exit() -> Vector3:
	var coast: Path3D = bay.get_node("Bay/Routes/Coast")
	var endpoint := coast.to_global(coast.curve.get_point_position(0))
	endpoint.y = jaguar.launch.y
	return endpoint


func _jaguar_at(point: Vector3, yaw: float) -> void:
	jaguar.global_transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(point.x, jaguar.launch.y, point.z))


func _mother_at(point: Vector3, target: Vector3) -> void:
	bay.mother._motor.reset_main_at(Transform3D(Basis.looking_at((target - point).slide(Vector3.UP)),
		Vector3(point.x, 0.18, point.z)))


func _step(count: int, observe := true) -> void:
	for frame in count:
		await physics_frame
		if observe:
			jaguar.senses.observe(jaguar, bay.mother, 1.0 / 60.0)
		bay._advance_controls(bay.gateway.read_intent(), 1.0 / 60.0)
		bay.ambush.publish_hit()


func _bite(observe := true) -> void:
	_key(KEY_SPACE, true)
	await _step(4, observe)
	_key(KEY_SPACE, false)
	await _step(95, observe)
	print("Bite result ", bay.combat.last_result, " mother=", bay.mother.global_position, " jaguar=", jaguar.global_position)


func _aim(point: Vector3) -> void:
	for frame in 130:
		var offset: Vector3 = point - bay.mother.global_position
		var error := angle_difference(bay.mother.rotation.y, atan2(-offset.x, -offset.z))
		if absf(error) < 0.04:
			break
		_key(KEY_A if error > 0.0 else KEY_D, true)
		await physics_frame
		_key(KEY_A if error > 0.0 else KEY_D, false)
	await _frames(3)


func _swim_to(point: Vector3) -> void:
	await _aim(point)
	_key(KEY_W, true)
	for frame in 440:
		await physics_frame
		var offset: Vector3 = (point - bay.mother.global_position).slide(Vector3.UP)
		if offset.length() < 0.30 or offset.dot(-bay.mother.global_basis.z) < 0.0:
			break
	_key(KEY_W, false)
	await _frames(4)
	print("Keyboard leg ", point, " reached ", bay.mother.global_position)


func _record(action: StringName, _ticket: Vector3i, detail: StringName) -> void:
	if action == &"success":
		_results.append(detail)


func _wait_for(condition: Callable, limit: int) -> void:
	for frame in limit:
		if condition.call():
			return
		await physics_frame
	print("Wait timed out at ", bay.flow.expected(), " mother=", bay.mother.global_position,
		" jaguar=", jaguar.global_position, " return=", bay.mother.return_path_reason)


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(3)
	_key(code, false)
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
	if not condition:
		_failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
