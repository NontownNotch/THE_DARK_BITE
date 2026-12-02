extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const Clock = preload("res://scripts/guard_loop/guard_encounter_clock.gd")
const TICK := 1.0 / 60.0

var guard
var now := 0.0
var checks := 0
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	if "--first-jaguar" in OS.get_cmdline_user_args():
		await first_natural_spawn()
		await replacement(Alarm.Disposition.DEAD)
		await replacement(Alarm.Disposition.LEFT_MAP)
		print("G06 natural first jaguar and replacement: %d/%d passed" % [checks - failures, checks])
		unload_current_scene()
		await process_frame
		quit(int(failures > 0))
		return
	if "--late-patrol" not in OS.get_cmdline_user_args():
		await stay_boundary()
		await pause_countdown()
		await stay_and_retry()
		await ordinary_away()
		await reunion_ordinary_departure()
		await reunion_sortie_departure()
		await sense_and_sortie()
		await departure_away_from_sensed_patrol()
		await replacement(Alarm.Disposition.DEAD)
		await replacement(Alarm.Disposition.LEFT_MAP)
	await late_patrol_after_departure(false)
	await late_patrol_after_departure(true)
	await sortie_outcomes_reset_waits()
	await sortie_retreat_after_return()
	print("G06 sortie and spawn timing: %d/%d passed" % [checks - failures, checks])
	unload_current_scene()
	await process_frame
	quit(int(failures > 0))


func open_guard() -> void:
	change_scene_to_file(SCENE)
	await scene_changed
	guard = current_scene
	guard.juvenile_group._rng.seed = 37
	guard.jaguar._spawn_sampler.rng.seed = 112
	guard.encounter_clock._rng.seed = 73
	now = guard.encounter_clock._started_at
	guard.alarm.clock = func() -> float: return now
	await frames(3)


func first_natural_spawn() -> void:
	await open_guard()
	guard.encounter_clock.guard_wait_seconds = INF
	var slot = guard.jaguar
	var due: float = slot._replacement_at
	var rng_state: int = slot._replacement_rng.state
	check(slot.first_spawn_seconds == 30.0 and due >= now + 30.0 and due <= now + 45.0,
		"opening schedules the first patrol for 30–45 seconds")
	if not is_finite(due):
		return
	await at(due - TICK)
	check(guard.guard_status().jaguar == 0, "no first leopard before its deadline")
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.TEGU)
	var radius: float = slot.spawn_min_radius_m
	slot.spawn_min_radius_m = 1000.0
	await at(due)
	var retry: float = slot._spawn_retry_at
	check(guard.guard_status().jaguar == 0 and retry > now and slot._replacement_at == due,
		"no valid first spawn preserves the deadline and schedules a retry")
	slot.spawn_min_radius_m = radius
	await at(retry - TICK)
	check(guard.guard_status().jaguar == 0, "no retry before the existing retry interval")
	await at(retry)
	check(guard.guard_status().jaguar == 1 and slot._replacement_rng.state == rng_state
		and not is_finite(slot._replacement_at), "first eligible retry spawns one leopard without Y or another draw")
	check(slot.spawn_point.is_finite() and (slot.spawn_point - slot.center()).slide(Vector3.UP).length() > radius,
		"the first wild leopard uses a real distant spawn point")
	check(guard.alarm.species == Alarm.TEGU and not slot.allows_step(slot.spawn_point, slot.center()),
		"the first patrol can spawn during weak alarm and still respects the approach gate")
	await open_guard()
	guard.encounter_clock.guard_wait_seconds = INF
	due = guard.jaguar._replacement_at
	check(is_finite(due) and guard.guard_status().jaguar == 0, "a fresh round schedules independently")
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	var id := leopard.get_instance_id()
	await at(due)
	check(guard.guard_status().jaguar == 1 and guard.jaguar.actor.get_instance_id() == id
		and not is_finite(guard.jaguar._replacement_at), "Y before the first deadline prevents a duplicate")


func stay_boundary() -> void:
	await open_guard()
	var clock = guard.encounter_clock
	var due := expected_deadline(30.0)
	check(clock._extra_wait >= 0.0 and clock._extra_wait <= 15.0,
		"initial stay samples an extra wait in the approved range")
	check(clock.playtest_status().ends_with("%.1f 秒" % (due - now)),
		"playtest countdown includes the sampled wait")
	await at(due - TICK)
	check(not guard.tegu_pack.occupied(), "normal stay has no group one tick before its sampled deadline")
	await at(due)
	check(guard.tegu_pack.members.size() == 3, "normal stay admits the first group at its sampled deadline")


func pause_countdown() -> void:
	await open_guard()
	var clock = guard.encounter_clock
	var button := guard.get_node("PlaytestMenu").find_child("ToggleTeguCountdown", true, false) as Button
	var due := expected_deadline(30.0)
	await at(due - 2.0)
	var status: String = clock.playtest_status()
	button.pressed.emit()
	await at(due + 5.0)
	check(clock.tegu_countdown_paused and clock.playtest_status() == status, "menu pauses displayed tegu timer")
	check(not guard.tegu_pack.occupied() and guard.tegu_pack.can_request_spawn(),
		"automatic spawn waits while manual spawn remains available")
	button.pressed.emit()
	await at(due + 7.0 - TICK)
	check(not clock.tegu_countdown_paused and not guard.tegu_pack.occupied(), "resume preserves the remaining wait")
	await at(due + 7.0)
	check(guard.tegu_pack.members.size() == 3, "automatic spawn occurs at resumed deadline")


func stay_and_retry() -> void:
	await open_guard()
	var pack = guard.tegu_pack
	var clock = guard.encounter_clock
	check(clock.guard_wait_seconds == 30.0 and clock.sortie_allowance_seconds == 45.0 \
		and clock.away_wait_seconds == 15.0 and clock.wait_random_max_seconds == 15.0 \
		and clock.leave_radius_m == 12.0 and clock.spawn_retry_seconds == 0.5 \
		and clock.sortie_half_angle_degrees == 120.0 \
		and guard.jaguar.defeat_replacement_seconds == 45.0 and guard.jaguar.live_exit_replacement_seconds == 45.0 \
		and guard.jaguar.replacement_random_max_seconds == 15.0,
		"normal entry loads the three encounter waits and existing playtest defaults")
	var due := expected_deadline(30.0)
	var sampled: float = clock._extra_wait
	var rng_state: int = clock._rng.state
	var inner: float = pack.spawn_min_radius_m
	var radius: float = pack.spawn_radius_m
	# Keep a valid band, but put every candidate outside the actual map.
	pack.spawn_min_radius_m = 1000.0
	pack.spawn_radius_m = 1001.0
	await at(due - TICK)
	check(pack.group_id == 0 and guard.encounter_clock._retry_at == 0.0, "one tick before stay boundary")
	await at(due)
	var retry: float = due + guard.encounter_clock.spawn_retry_seconds
	check(not pack.occupied() and guard.encounter_clock._retry_at == retry, "no reachable spawn points create no reservation")
	pack.spawn_min_radius_m = inner
	pack.spawn_radius_m = radius
	await at(retry - TICK)
	check(pack.group_id == 0, "no early spin after a failed spawn")
	await at(retry)
	check(pack.members.size() == 3 and pack.group_id == 1, "next legal attempt admits all three via normal spawn")
	check(clock._extra_wait == sampled and clock._rng.state == rng_state,
		"failed spawn and retry reuse the original draw")
	for member in pack.members.duplicate():
		pack._remove(member)
	await at(retry + guard.encounter_clock.guard_wait_seconds)
	check(not pack.occupied() and pack._next_group_id == 1, "continuous stay episode admits one group")
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.TEGU)
	await frames()
	var expected := RandomNumberGenerator.new()
	expected.state = clock._rng.state
	guard.alarm.report_disposition(source, Alarm.Disposition.LEFT_MAP)
	await frames()
	var safe_until: float = now + guard.alarm.weak_respite_seconds
	check(clock._served and clock._rng.state == expected.state, "weak alarm release preserves the prior clock")
	await at(safe_until - TICK)
	check(clock._served and not pack.occupied() and clock._rng.state == expected.state,
		"weak reunion preserves the prior clock until its last tick")
	await at(safe_until)
	check(clock._started_at == now and clock._extra_wait == expected.randf_range(0.0, 15.0)
		and clock._rng.state == expected.state and not clock._served,
		"weak reunion end draws once for the next stay countdown")


func ordinary_away() -> void:
	await open_guard()
	var center: Vector3 = guard.tegu_pack.center()
	var initial: Transform3D = guard.mother.global_transform
	var clock = guard.encounter_clock
	var stay_due := expected_deadline(30.0)
	var outside: Vector3 = center + Vector3.FORWARD * (clock.leave_radius_m + 1.0)
	var expected := RandomNumberGenerator.new()
	expected.state = clock._rng.state
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.JAGUAR)
	await frames()
	check(guard.alarm.species == Alarm.JAGUAR, "strong warning wins the shared spawn gate")
	place_mother(outside)
	await frames()
	check(guard.encounter_clock.mode == Clock.Mode.AWAY and guard.tegu_pack.group_id == 0, "ordinary away waits during warning")
	check(clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"ordinary departure draws once")
	var ordinary_due := expected_deadline(15.0)
	for trip in range(2):
		guard.mother._motor.reset_main_at(initial)
		await at(now + TICK)
		check(clock.mode == Clock.Mode.STAY and expected_deadline(30.0) == stay_due and clock._rng.state == expected.state,
			"trip %d resumes the original stay deadline and draw" % trip)
		place_mother(outside)
		await at(now + TICK)
		check(clock.mode == Clock.Mode.AWAY and expected_deadline(15.0) == ordinary_due and clock._rng.state == expected.state,
			"trip %d resumes the original away deadline and draw" % trip)
	await at(ordinary_due)
	check(not guard.tegu_pack.occupied(), "active warning blocks an expired away timer")
	guard.alarm.report_disposition(source, Alarm.Disposition.LEFT_MAP)
	await frames()
	check(clock.mode == Clock.Mode.AWAY and expected_deadline(15.0) == ordinary_due
		and clock._rng.state == expected.state and clock._waits.size() == 2,
		"strong alarm release does not reset a mother already outside")
	var safe_until: float = now + guard.alarm.strong_respite_seconds
	await at(safe_until - TICK)
	check(guard.tegu_pack.group_id == 0 and clock._rng.state == expected.state,
		"strong reunion blocks the old expired wait and preserves its draw")
	await at(safe_until)
	check(clock._started_at == now and clock._extra_wait == expected.randf_range(0.0, 15.0)
		and clock._rng.state == expected.state and clock._waits.size() == 1 and not guard.tegu_pack.occupied(),
		"strong reunion end resets the away deadline before attempting a spawn")
	var renewed_away_due := expected_deadline(15.0)
	guard.mother._motor.reset_main_at(initial)
	await frames()
	check(clock.mode == Clock.Mode.STAY and clock._started_at == now and expected_deadline(30.0) > stay_due
		and clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"the stay deadline recorded before the alarm was discarded")
	place_mother(outside)
	await frames()
	check(clock.mode == Clock.Mode.AWAY and not guard.tegu_pack.occupied()
		and expected_deadline(15.0) == renewed_away_due and clock._rng.state == expected.state,
		"leaving again uses the reset away deadline, not the deadline before the alarm")
	await at(renewed_away_due)
	check(guard.tegu_pack.members.size() == 3, "the new away deadline admits one group after respite")
	guard.mother._motor.reset_main_at(initial)
	await frames()
	place_mother(outside)
	await frames()
	check(clock.mode == Clock.Mode.AWAY and clock._started_at == now and expected_deadline(15.0) > now,
		"after one group has appeared, a new ordinary wait starts from the new departure")


func reunion_ordinary_departure() -> void:
	await open_guard()
	var clock = guard.encounter_clock
	var home: Transform3D = guard.mother.global_transform
	var initial_start: float = clock._started_at
	var direction := Vector3(-1.0, 0.0, -0.4).normalized()
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.TEGU)
	await frames()
	await at(now + 1.0)
	guard.alarm.report_disposition(source, Alarm.Disposition.LEFT_MAP)
	await frames()
	var safe_until: float = now + guard.alarm.weak_respite_seconds
	var center: Vector3 = guard.tegu_pack.center()
	place_mother(center + direction * (clock.leave_radius_m + 1.0))
	await frames()
	check(clock.mode == Clock.Mode.AWAY and clock._waits[Clock.Mode.STAY].started_at == initial_start,
		"a position fixture without a swim step does not end the pending reset")
	guard.mother._motor.reset_main_at(home)
	await frames()
	var expected := RandomNumberGenerator.new()
	expected.state = clock._rng.state
	await at(now + 1.0)
	await swim_across_boundary(direction)
	check(clock.mode == Clock.Mode.AWAY and clock._started_at == now and clock._waits.size() == 1
		and clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"ordinary keyboard departure during reunion restarts all waits once")
	var renewed_due := expected_deadline(15.0)
	guard.mother._motor.reset_main_at(home)
	await frames()
	check(clock.mode == Clock.Mode.STAY and clock._started_at == now
		and clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"the stay clock discarded by early departure starts fresh on return")
	await at(now + TICK)
	await swim_across_boundary(direction)
	check(clock.mode == Clock.Mode.AWAY and expected_deadline(15.0) == renewed_due
		and clock._rng.state == expected.state,
		"another ordinary crossing in the same reunion preserves the new countdown")
	await at(safe_until)
	check(expected_deadline(15.0) == renewed_due and clock._rng.state == expected.state,
		"reunion end does not reset again after an early ordinary departure")
	await at(renewed_due - TICK)
	check(not guard.tegu_pack.occupied(), "no early group after a reunion departure")
	await at(renewed_due)
	check(guard.tegu_pack.members.size() == 3, "the early-reset deadline admits one group")


func reunion_sortie_departure() -> void:
	await open_guard()
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	var clock = guard.encounter_clock
	var initial_start: float = clock._started_at
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.TEGU)
	await frames()
	guard.alarm.report_disposition(source, Alarm.Disposition.LEFT_MAP)
	await frames()
	var safe_until: float = now + guard.alarm.weak_respite_seconds
	await at(now + 1.0)
	await swim_across_boundary(Vector3(-1.0, 0.0, -0.4).normalized())
	check(clock.mode == Clock.Mode.SORTIE and guard.sortie.target == leopard
		and clock._waits[Clock.Mode.STAY].started_at == initial_start,
		"a sortie crossing during reunion does not discard the saved stay wait")
	await at(safe_until)
	check(clock.mode == Clock.Mode.SORTIE and clock._started_at == now and clock._waits.size() == 1,
		"a sortie crossing still waits for reunion end before resetting")


func sense_and_sortie() -> void:
	await open_guard()
	var locations: Array[Vector3] = []
	guard.feedback.guard_sense_location_reported.connect(func(point: Vector3): locations.append(point))
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	check(guard.sortie.candidate == leopard and not guard.sortie.has_target(), "stationary result appears without selecting a sortie")
	var start: Transform3D = guard.mother.global_transform
	tap(KEY_P)
	await frames(30)
	check(guard.mother.global_position.slide(Vector3.UP).is_equal_approx(start.origin.slide(Vector3.UP))
		and is_zero_approx(angle_difference(start.basis.get_euler().y, guard.mother.global_rotation.y))
		and not guard.mother.returning, "sensing leaves the mother's horizontal pose and route unchanged")
	check(locations == [guard.sortie._location], "FeedbackManager publishes exactly one world position for this stop")
	check(not guard.sortie.has_target(), "former P shortcut does not select a sortie")
	Input.action_press("intent_forward")
	await frames()
	check(not guard.sortie.has_target() and guard.sortie.candidate == null, "real displacement stops sensing without starting a sortie in the nest")
	Input.action_release("intent_forward")
	await frames()
	check(guard.sortie.candidate == leopard, "actual stop automatically offers the same live patrol again")
	guard.sortie.sensing_disabled = true
	await frames()
	check(not guard.sortie.has_target() and guard.sortie.candidate == null and not guard.sortie._location.is_finite(),
		"disabled sensing clears location evidence")
	guard.sortie.sensing_disabled = false
	await frames()
	var stale := Node3D.new()
	guard.add_child(stale)
	guard.sortie.query_patrol = func() -> Node3D: return stale
	await frames()
	check(not guard.sortie.has_target() and guard.sortie.candidate == null, "substitute cannot pass a stale or foreign actor")
	guard.sortie.query_patrol = guard.jaguar.sense_patrol
	var warning := Node3D.new()
	guard.add_child(warning)
	guard.alarm.request_entry(warning, Alarm.TEGU)
	await frames()
	check(guard.sortie.candidate == null, "warning blocks the automatic result")

	await open_guard()
	start = guard.mother.global_transform
	leopard = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	var expected := RandomNumberGenerator.new()
	expected.state = guard.encounter_clock._rng.state
	var crossing_angle: float = await swim_across_boundary(Vector3(0.35, 0.0, -1.0).normalized())
	check(crossing_angle > 90.0 and crossing_angle <= 120.0,
		"actual side departure is %.2f degrees from the sensed bearing" % crossing_angle)
	check(guard.encounter_clock.mode == Clock.Mode.SORTIE and guard.sortie.target == leopard,
		"side departure inside the widened angle is inferred as a sortie")
	if guard.encounter_clock.mode != Clock.Mode.SORTIE:
		return
	check(guard.encounter_clock._extra_wait == expected.randf_range(0.0, 15.0)
		and guard.encounter_clock._rng.state == expected.state, "sortie departure draws once")
	var due := expected_deadline(45.0)
	await at(due - TICK)
	check(guard.tegu_pack.group_id == 0, "one tick before sortie timeout has no tegu")
	await at(due)
	check(guard.tegu_pack.members.size() == 3 and guard.tegu_pack.group_id == 1, "exact sortie timeout admits one group")
	guard.mother._motor.reset_main_at(start)
	await frames()
	check(not guard.jaguar.active_hunt and guard.encounter_clock.mode == Clock.Mode.STAY,
		"return after timeout ends the locked outing")


func departure_away_from_sensed_patrol() -> void:
	await open_guard()
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	var crossing_angle: float = await swim_across_boundary(Vector3(1.0, 0.0, -0.4).normalized())
	check(crossing_angle > 120.0 and guard.encounter_clock.mode == Clock.Mode.AWAY and not guard.sortie.has_target() \
		and not guard.tegu_pack.occupied(),
		"departure at %.2f degrees from a known patrol starts an ordinary departure wait" % crossing_angle)
	var due := expected_deadline(15.0)
	await at(due - TICK)
	check(not guard.tegu_pack.occupied(), "ordinary departure has no group one tick before its sampled deadline")
	await at(due)
	check(guard.tegu_pack.members.size() == 3 and guard.tegu_pack.group_id == 1,
		"ordinary departure admits the first group at its sampled deadline")


func swim_across_boundary(direction: Vector3) -> float:
	# Start inside the boundary in known open water. Only keyboard movement can cross it.
	var center: Vector3 = guard.tegu_pack.center()
	var pose: Transform3D = guard.mother.global_transform
	var position: Vector3 = center + direction * (guard.encounter_clock.leave_radius_m - 0.8)
	pose.origin = Vector3(position.x, pose.origin.y, position.z)
	pose.basis = Basis(Vector3.UP, atan2(-direction.x, -direction.z))
	guard.mother._motor.reset_main_at(pose)
	await frames()
	check(guard.encounter_clock.mode == Clock.Mode.STAY and guard.sortie.candidate == guard.jaguar.actor,
		"fixture starts within the guard radius with a real sensed patrol")
	var patrol_location: Vector3 = guard.sortie._location
	Input.action_press("intent_forward")
	for frame in 90:
		if guard.encounter_clock.mode != Clock.Mode.STAY:
			break
		await physics_frame
	Input.action_release("intent_forward")
	var before: Vector3 = guard.sortie._before
	var step: Vector3 = (guard.mother.global_position - before).slide(Vector3.UP)
	return rad_to_deg(step.angle_to((patrol_location - before).slide(Vector3.UP)))


func late_patrol_after_departure(group_already_spawned: bool) -> void:
	await open_guard()
	# Start in open water just past the guard radius, before adding a real leopard.
	var clock = guard.encounter_clock
	var center: Vector3 = guard.tegu_pack.center()
	var away_direction := Vector3(1.0, 0.0, -0.4).normalized()
	place_mother(center + away_direction * (clock.leave_radius_m + 1.0))
	await frames()
	check(clock.mode == Clock.Mode.AWAY and not is_instance_valid(guard.jaguar.actor),
		"ordinary departure begins before a patrol exists")
	var ordinary_due := expected_deadline(15.0)
	if group_already_spawned:
		await at(ordinary_due)
		check(guard.tegu_pack.members.size() == 3, "initial ordinary wait already admitted one group")
	else:
		await at(now + TICK)
	var group_id: int = guard.tegu_pack.group_id
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	check(guard.sortie.candidate == leopard and clock.mode == Clock.Mode.AWAY,
		"late patrol is sensed outside the guard radius while stationary")
	var expected := RandomNumberGenerator.new()
	expected.state = clock._rng.state
	var pose: Transform3D = guard.mother.global_transform
	var toward: Vector3 = guard.sortie._location - pose.origin
	pose.basis = Basis(Vector3.UP, atan2(-toward.x, -toward.z))
	guard.mother._motor.reset_main_at(pose)
	Input.action_press("intent_forward")
	await frames()
	Input.action_release("intent_forward")
	var distance_before := (pose.origin - center).slide(Vector3.UP).length()
	var distance_after: float = (guard.mother.global_position - center).slide(Vector3.UP).length()
	check(distance_after < distance_before and not guard.juvenile_group.is_mother_near(clock.leave_radius_m),
		"real keyboard swim approaches the patrol without returning to the juveniles")
	check(clock.mode == Clock.Mode.SORTIE and guard.sortie.target == leopard,
		"ordinary departure upgrades to sortie after a patrol appears")
	if clock.mode != Clock.Mode.SORTIE:
		return
	if group_already_spawned:
		check(clock._rng.state == expected.state and guard.tegu_pack.group_id == group_id,
			"an already served outing upgrades without starting a second countdown")
	else:
		check(clock._started_at == now and clock._extra_wait == expected.randf_range(0.0, 15.0)
			and clock._rng.state == expected.state, "upgrading starts one new sortie countdown")
		var sortie_due := expected_deadline(45.0)
		# Remove the valid patrol briefly so production logic drops the lock.
		guard.jaguar.actor.active_in_level = false
		await at(now + TICK)
		check(clock.mode == Clock.Mode.AWAY and expected_deadline(15.0) == ordinary_due and clock._rng.state == expected.state,
			"losing the patrol resumes the earlier ordinary deadline")
		guard.jaguar.actor.active_in_level = true
		await frames()
		check(guard.sortie.candidate == leopard, "stationary mother senses the restored patrol")
		Input.action_press("intent_forward")
		await frames()
		Input.action_release("intent_forward")
		check(clock.mode == Clock.Mode.SORTIE and expected_deadline(45.0) == sortie_due and clock._rng.state == expected.state,
			"regaining the patrol resumes the earlier sortie deadline")
		await at(ordinary_due)
		check(not guard.tegu_pack.occupied(), "old ordinary deadline no longer admits a group")
		await at(sortie_due)
		check(guard.tegu_pack.members.size() == 3, "new sortie deadline admits one group")


func sortie_outcomes_reset_waits() -> void:
	await open_guard()
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	await swim_across_boundary(Vector3(-1.0, 0.0, -0.4).normalized())
	var clock = guard.encounter_clock
	check(guard.sortie.target == leopard and clock.mode == Clock.Mode.SORTIE, "patrol is the locked sortie target")
	await at(now + TICK)
	var expected := RandomNumberGenerator.new()
	expected.state = clock._rng.state
	guard.jaguar._report(Alarm.Disposition.SAFE_RETREAT)
	await frames()
	check(clock.mode == Clock.Mode.SORTIE and clock._started_at == now and clock._waits.size() == 1
		and clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"successful sortie retreat resets every clock even without an alarm")

	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.JAGUAR)
	await frames()
	check(guard.alarm.species == Alarm.JAGUAR, "strong warning is active before the defeat")
	await at(now + TICK)
	guard.jaguar.actor.active_in_level = false
	guard.jaguar._on_killed()
	guard.alarm.report_disposition(source, Alarm.Disposition.DEAD)
	await frames()
	check(clock.mode == Clock.Mode.AWAY and clock._waits.has(Clock.Mode.SORTIE) and clock._waits.size() == 2
		and clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"sortie defeat and alarm release defer the shared reset despite losing the target outside")
	var delay: float = guard.jaguar._replacement_at - now
	check(is_equal_approx(guard.alarm.respite_remaining(), guard.alarm.strong_respite_seconds)
		and delay >= 45.0 and delay <= 60.0,
		"strong respite and defeat replacement keep their independent deadlines")
	await at(now + guard.alarm.strong_respite_seconds)
	check(clock.mode == Clock.Mode.AWAY and clock._started_at == now and clock._waits.size() == 1
		and clock._extra_wait == expected.randf_range(0.0, 15.0) and clock._rng.state == expected.state,
		"sortie defeat and alarm release reset only once at reunion end")


func sortie_retreat_after_return() -> void:
	await open_guard()
	var home: Transform3D = guard.mother.global_transform
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	await swim_across_boundary(Vector3(-1.0, 0.0, -0.4).normalized())
	check(guard.sortie.target == leopard, "leopard is selected when the retreat-driving bite lands")
	guard.jaguar._on_stealth_hit(1)
	guard.mother._motor.reset_main_at(home)
	await frames()
	check(not guard.sortie.has_target() and guard.encounter_clock.mode == Clock.Mode.STAY,
		"mother returns before the sortie retreat is confirmed")
	await at(now + TICK)
	var clock = guard.encounter_clock
	var expected := RandomNumberGenerator.new()
	expected.state = clock._rng.state
	# Simulate reaching the exit, using the same completion callback as real movement.
	guard.jaguar._finish_retreat()
	await frames()
	check(clock._started_at == now and clock._waits.size() == 1 and clock._extra_wait == expected.randf_range(0.0, 15.0)
		and clock._rng.state == expected.state, "completed sortie retreat still resets the stay wait after returning")
	var delay: float = guard.jaguar._replacement_at - now
	check(guard.jaguar.last_disposition == Alarm.Disposition.LEFT_MAP and delay >= 45.0 and delay <= 60.0,
		"live-exit replacement keeps its independent deadline")


func replacement(disposition: int) -> void:
	await open_guard()
	var leopard: Node3D = await spawn_jaguar()
	if not is_instance_valid(leopard):
		return
	guard.encounter_clock.guard_wait_seconds = INF
	var wait_start: float = guard.encounter_clock._started_at
	var id := leopard.get_instance_id()
	guard.jaguar._replacement_rng.seed = 73 if disposition == Alarm.Disposition.DEAD else 37
	var expected := RandomNumberGenerator.new()
	expected.state = guard.jaguar._replacement_rng.state
	guard.jaguar._report(Alarm.Disposition.SAFE_RETREAT)
	await at(now + guard.jaguar.defeat_replacement_seconds)
	check(guard.jaguar.actor.get_instance_id() == id and not guard.jaguar.can_request_spawn()
		and not is_finite(guard.jaguar._replacement_at) and guard.jaguar._replacement_rng.state == expected.state,
		"live safe retreat keeps the same slot and does not draw a replacement wait")
	check(guard.encounter_clock._started_at == wait_start, "retreat outside a sortie and without alarm release keeps the stay wait")
	# Fixtures emit the encounter's actual lifecycle notification and use production clocks/spawn.
	guard.jaguar._detach_targets()
	guard.jaguar._report(disposition)
	if disposition == Alarm.Disposition.LEFT_MAP:
		leopard.queue_free()
	else:
		guard.jaguar.actor.active_in_level = false
	var due: float = guard.jaguar._replacement_at
	check(due == now + 45.0 + expected.randf_range(0.0, 15.0)
		and guard.jaguar._replacement_rng.state == expected.state,
		"disposition %d draws one 45–60 second deadline (%.2f seconds)" % [disposition, due - now])
	await at(due - TICK)
	check(guard.guard_status().jaguar == 0 and guard.jaguar._replacement_rng.state == expected.state,
		"disposition %d does not automatically replace before the sampled deadline" % disposition)
	if disposition == Alarm.Disposition.LEFT_MAP:
		var source := Node3D.new()
		guard.add_child(source)
		guard.alarm.request_entry(source, Alarm.TEGU)
		await at(due)
		check(guard.guard_status().jaguar == 0 and guard.jaguar._replacement_at == due
			and guard.jaguar._replacement_rng.state == expected.state,
			"active warning defers the automatic replacement without drawing again")
		guard.alarm.report_disposition(source, Alarm.Disposition.LEFT_MAP)
		await frames()
		due = now + guard.alarm.weak_respite_seconds
	await at(due)
	check(is_instance_valid(guard.jaguar.actor) and guard.jaguar.actor.active_in_level \
		and guard.jaguar.actor.get_instance_id() != id, "disposition %d replaces at the first permitted boundary" % disposition)
	if disposition == Alarm.Disposition.DEAD:
		await manual_replacement()


func manual_replacement() -> void:
	var id: int = guard.jaguar.actor.get_instance_id()
	tap(KEY_Y)
	await frames()
	check(guard.jaguar.actor.get_instance_id() == id, "Y keeps the existing live leopard")
	guard.jaguar.actor.active_in_level = false
	guard.jaguar._on_killed()
	var automatic_due: float = guard.jaguar._replacement_at
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.TEGU)
	await frames()
	tap(KEY_Y)
	tap(KEY_Y)
	await frames()
	check(now < automatic_due and guard.guard_status().jaguar == 1
		and guard.jaguar.actor.get_instance_id() != id and not is_finite(guard.jaguar._replacement_at),
		"Y fills the free slot now and cancels the scheduled automatic replacement")
	var position: Vector3 = guard.jaguar.actor.global_position
	var center: Vector3 = guard.tegu_pack.center()
	check(guard.alarm.species == Alarm.TEGU and not guard.jaguar.allows_step(position, center),
		"the manually spawned leopard still obeys the juvenile-circle gate")


func spawn_jaguar() -> Node3D:
	tap(KEY_M)
	tap(KEY_Y)
	await frames()
	var leopard: Node3D = guard.jaguar.actor
	check(is_instance_valid(leopard), "normal M/Y admission creates the live patrol")
	return leopard


func place_mother(point: Vector3) -> void:
	var pose: Transform3D = guard.mother.global_transform
	pose.origin = Vector3(point.x, pose.origin.y, point.z)
	guard.mother._motor.reset_main_at(pose)


func at(value: float) -> void:
	now = value
	await frames()


func expected_deadline(base_wait: float) -> float:
	return guard.encounter_clock._started_at + base_wait + guard.encounter_clock._extra_wait


func frames(count := 2) -> void:
	for i in count + 1:
		await physics_frame


func tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", description])
