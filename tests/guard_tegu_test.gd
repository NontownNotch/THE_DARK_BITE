extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Tegu = preload("res://scripts/guard_loop/guard_tegu.gd")
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const TeguSetup = preload("res://scripts/animal/tegu_actor_setup.gd")

var guard
var checks := 0
var failures := 0
var evaded := 0
var kills: Array = []
var _last_positions: Dictionary[int, Vector3] = {}
var _peak_speed := 0.0
var _peak_evasion := 0.0
var _peak_withdrawal := 0.0
var _peak_escape_turn := 0.0
var _peak_speed_context := ""


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--g04-bank" in args:
		await verify_bank(Vector3(0, 0, 5), 0, 0.0, 480)
		await verify_bank(Vector3(18, 0, -17), 2, -0.6, 660)
		finish()
		return
	check(change_scene_to_file(SCENE) == OK, "normal guard entry loads")
	await scene_changed
	guard = current_scene
	guard.juvenile_group._rng.seed = 37
	guard.tegu_pack._spawn_rng.seed = 37
	await frames(12)
	if "--g04-random-water-spawn" in args:
		await verify_random_water_spawn()
		finish()
		return
	if "--g04-far-withdrawal" in args:
		await verify_far_withdrawal()
		finish()
		return
	if "--g04-quick-turn" in args:
		await verify_quick_turn()
		finish()
		return
	if "--guard-shore-recovery" in args:
		await verify_shore_recovery()
		finish()
		return
	if "--guard-fork-steering" in args:
		await verify_fork_steering()
		finish()
		return
	if "--guard-native-shore" in args:
		await verify_native_shore()
		finish()
		return
	if "--guard-shore-detour" in args:
		await verify_shore_detour()
		finish()
		return
	if "--guard-shore-graze" in args:
		await verify_shore_graze()
		finish()
		return
	if "--guard-retreat-detour" in args:
		await verify_retreat_detour()
		finish()
		return
	if "--guard-log-release" in args:
		await verify_log_release()
		finish()
		return
	if "--g04-warning-entry" in args:
		await verify_warning_entry()
		finish()
		return
	if "--g04-ranges" in args:
		await verify_range_preview()
		finish()
		return
	var pack = guard.tegu_pack
	var near_fixture := ("--g04-near-fixture" in args or "--g04-reacquire" in args
		or "--g04-front-confirm" in args or "--g04-rear-confirm" in args
		or Array(args).any(func(arg: String) -> bool: return arg.begins_with("--g04-refuge")))
	if near_fixture:
		_use_near_spawn_fixture(pack)
	pack.member_killed.connect(func(id, actor, first): kills.append([id, actor, first]))
	check(pack.members.is_empty(), "normal entry starts quiet")
	tap(KEY_M)
	tap(KEY_N)
	await frames(3)
	var count: int = pack.members.size()
	check(count == 3 and pack.members.all(func(member: Tegu) -> bool: return member.admitted),
		"keyboard spawns and admits exactly three real actors")
	if count != 3:
		finish()
		return
	var members: Array[Tegu] = pack.members.duplicate()
	if "--g04-withdrawal-warning" in args:
		await verify_withdrawal_warning(members)
		finish()
		return
	var front: Tegu = pack.members[0]
	if "--g04-strike-interval" in args or "--g04-strike-interval-near" in args:
		await verify_strike_interval(members[1], "--g04-strike-interval-near" in args)
		finish()
		return
	if "--g04-refuge" in OS.get_cmdline_user_args():
		await verify_refuge(front)
		finish()
		return
	if "--g04-refuge-intercept" in args:
		await verify_refuge_intercept(front)
		finish()
		return
	for side in [1, 2]:
		if "--g04-refuge-flank=%d" % side in OS.get_cmdline_user_args():
			await verify_refuge_flank(members[side], side == 1)
			finish()
			return
	if "--g04-reacquire" in OS.get_cmdline_user_args():
		await verify_reacquire(front)
		finish()
		return
	if "--g04-front-confirm" in args or "--g04-rear-confirm" in args:
		await verify_confirmed_side(front, "--g04-front-confirm" in args)
		finish()
		return
	var front_escape := {}
	var fixed_alarm_time: float = guard.alarm.clock.call()
	guard.alarm.clock = func() -> float: return fixed_alarm_time
	var motion_sample := _sample_motion.bind(members, front.get_instance_id(), front_escape)
	physics_frame.connect(motion_sample)
	var flanks: Array[Tegu] = [members[1], members[2]]
	check(members.all(main_rig_present), "all three members use the Main P10 skeleton and scale")
	var group: int = pack.group_id
	var start_center: Vector3 = pack.center()
	var starts := PackedVector3Array()
	for member in members:
		starts.append(member.global_position)
	var apart := true
	for index in starts.size():
		for other in range(index + 1, starts.size()):
			var a := (starts[index] - start_center).slide(Vector3.UP).normalized()
			var b := (starts[other] - start_center).slide(Vector3.UP).normalized()
			apart = apart and pack._separated(starts[index], starts[other]) and a.dot(b) < 0.75
	check(apart and members.all(func(member): return member.group_id == group), "three distinct starting directions share one group ID")
	check(not pack.request_spawn(), "reserved group rejects a second spawn")
	check(not front.receive_attack({"attack_id": 1}), "unconfirmed attack cannot kill")
	front.enemy_evaded.connect(func(): evaded += 1)
	var start_front := starts[0]
	print("START ", starts, " mother ", guard.mother.global_position, " young ", start_center)
	aim_mother(front.global_position, 2.1, (start_center - start_front).slide(Vector3.UP).normalized())
	var guard_position: Vector3 = guard.mother.global_position
	var pursued := false
	var swam := false
	var rear: Tegu
	var evade_frame := -1
	var pull_away_frame := -1
	var dodge_origin := Vector3.ZERO
	var dodge_distance := 0.0
	for frame in 900:
		if evade_frame < 0 and front.behavior == Tegu.Behavior.EVADE:
			evade_frame = frame
			dodge_origin = front.perception.last_seen_position
			dodge_distance = (front.global_position - dodge_origin).slide(Vector3.UP).length()
			print("EVADE START frame=", frame, " position=", front.global_position, " mother=", dodge_origin,
				" heading=", -front.global_basis.z, " path=", front._path)
		if evade_frame >= 0 and pull_away_frame < 0 and front.behavior == Tegu.Behavior.EVADE:
			var distance := (front.global_position - dodge_origin).slide(Vector3.UP).length()
			if distance - dodge_distance >= 0.5:
				pull_away_frame = frame - evade_frame
		swam = swam or flanks.any(func(member): return member.body != null and member.body.get_node("AnimationDriver").swim_speed_weight > 0.05)
		if evaded > 0 and not pursued:
			pursued = true
			key(KEY_W, true)
		if pursued and frame % 24 == 23:
			key(KEY_W, false)
		for flank in flanks:
			if flank.behavior == Tegu.Behavior.ATTACK_PREPARE:
				rear = flank
				break
		if rear != null:
			break
		await physics_frame
	key(KEY_W, false)
	check(swam, "normal guard movement drives the P10 swim blend")
	check(evaded > 0 and front.global_position.distance_to(start_front) > 0.3, "front actor independently evades")
	check(pursued and guard.mother.global_position.distance_to(guard_position) > 0.15, "keyboard pursues the front actor")
	check(rear != null and rear.global_position.distance_to(starts[members.find(rear)]) > 2.0,
		"blind-side actor actually approaches and pauses")
	check(guard.alarm.source_count(Alarm.TEGU) == 3 and kills.is_empty(), "evasion retains all three weak alarm sources")
	if rear != null:
		var before := rear.global_position
		await frames(15)
		check(before.distance_to(rear.global_position) < 0.01 and hp() == 3, "windup remains still without early damage")
		var blocker := cover_between(rear.global_position, rear._target.global_position)
		await frames(4)
		check(rear.behavior != Tegu.Behavior.ATTACK_PREPARE and hp() == 3, "solid cover cancels unfinished windup")
		blocker.queue_free()
		var saw_lunge := false
		for frame in 780:
			saw_lunge = saw_lunge or flanks.any(func(member):
				return member.body != null and member.body.get_node("AnimationDriver").clock.alias in [&"lunge_short", &"swim_lunge_short"])
			if hp() < 3:
				for flank in flanks:
					if flank._attack.last_result.get("hits", 0) == 1:
						rear = flank
				break
			await physics_frame
		check(saw_lunge, "live guard strike plays a P10 short lunge")
		if not saw_lunge or hp() != 2:
			print("REAR after cover ", rear.debug_text(), " health ", hp())
	check(hp() == 2, "blind-side actor lands exactly one real shared-group damage")
	check(guard.life.receiver_for(guard.mother).health.hp == 9, "tegu attack leaves mother life intact")
	if rear == null:
		physics_frame.disconnect(motion_sample)
		finish()
		return
	var victim_id := rear.enemy_id
	var survivors: Array[Tegu] = members.duplicate()
	survivors.erase(rear)
	var alarm_ends: Array[int] = []
	guard.alarm.alarm_ended.connect(func(species: StringName):
		if species == Alarm.TEGU:
			alarm_ends.append(pack.members.size()))
	var exit_distances: Array[float] = []
	for survivor in survivors:
		survivor.enemy_removed.connect(func(reason):
			if reason == "exited":
				exit_distances.append((survivor.global_position - pack.center()).slide(Vector3.UP).length()))
	await keyboard_bite(rear)
	print("BITE ", guard.combat.last_result, " KILLS ", kills, " FRONT ", front.debug_text())
	check(guard.combat.last_result.get("hits") == 1 and kills == [[group, victim_id, true]],
		"one valid keyboard bite kills exactly one member")
	check(survivors.all(func(member): return is_instance_valid(member) and member.behavior == Tegu.Behavior.FLEE),
		"first kill orders both survivors to withdraw")
	check(pack.occupied() and not pack.request_spawn(), "withdrawal retains the group slot")
	var stayed_withdrawing := true
	for frame in 2100:
		if not pack.occupied():
			break
		for survivor in survivors:
			if is_instance_valid(survivor):
				stayed_withdrawing = stayed_withdrawing and survivor.behavior in [Tegu.Behavior.FLEE, Tegu.Behavior.EXITED]
		await physics_frame
	for survivor in survivors:
		if is_instance_valid(survivor) and survivor.body != null:
			print("EXIT pending ", survivor.enemy_id, " ", survivor.global_position, " goal ", survivor._escape_goal,
				" waypoint ", survivor._index, "/", survivor._path.size(), " mode ", survivor.body.state.locomotion,
				" rejection ", survivor.body.motor.last_rejection, " at exit ", survivor._at_exit, " outside ", survivor._outside)
	check(alarm_ends.size() == 1 and alarm_ends[0] > 0, "weak alarm ends while safely retreating survivors remain on the map")
	check(guard.alarm.species == &"" and guard.alarm.respite_remaining() > 0.0,
		"safe retreat clears the last threat and starts respite")
	check(stayed_withdrawing, "neither animated survivor resumes attacking while departing")
	check(not pack.request_spawn(), "respite rejects replacement")
	physics_frame.disconnect(motion_sample)
	var mother_limit: float = guard.mother.continuous_speed_limit_mps()
	print("ESCAPE first_evade_frame=", evade_frame, " frames_to_half_meter=", pull_away_frame, " peak_evasion_mps=", _peak_evasion,
		" peak_withdrawal_mps=", _peak_withdrawal, " peak_turn_radps=", _peak_escape_turn,
		" actual_max_mps=", _peak_speed, " mother_limit_mps=", mother_limit, " peak_context=", _peak_speed_context)
	print("ESCAPE DISTANCE ", front_escape, " actual_exit_distances=", exit_distances)
	check(_peak_evasion > 0.0 and _peak_evasion < mother_limit and _peak_withdrawal > mother_limit,
		"actual individual evasion stays below the mother speed and group withdrawal exceeds it")
	check(pull_away_frame >= 0 and pull_away_frame <= 90, "threatened tegu opens half a meter within 1.5 seconds of evasion")
	var two_meter_frames: int = front_escape.get("frames_to_two_meters", -1)
	check(two_meter_frames >= 0 and two_meter_frames <= 2 * Engine.physics_ticks_per_second,
		"front tegu opens two meters within two seconds of the first evasion")
	var expected_clearance := 10.0 if near_fixture else 6.0
	check(front_escape.get("max_added_distance", 0.0) >= expected_clearance,
		"first evasion opens the expected clearance on the fixture's terrain")
	check(exit_distances.size() == 2 and exit_distances.all(func(distance): return distance >= 26.5),
		"both live survivors step to farther reachable exits before settling")
	finish()


func verify_far_withdrawal() -> void:
	var pack = guard.tegu_pack
	var center: Vector3 = pack.center()
	guard.alarm.clock = func() -> float: return 0.0
	guard.juvenile_group.set_alarm_frozen(true)
	tap(KEY_M)
	tap(KEY_N)
	await frames(1)
	check(pack.members.size() == 3, "keyboard admits three real tegus")
	if pack.members.size() != 3:
		return
	var first: Tegu = pack.members[0]
	var survivors: Array[Tegu] = [pack.members[1], pack.members[2]]
	aim_mother(center, 2.5, Vector3.FORWARD)
	var mother: Vector3 = guard.mother.global_position
	var previous := PackedVector3Array()
	var peak_speeds := PackedFloat32Array([0.0, 0.0])
	var initial_distance := PackedFloat32Array()
	var exits := PackedFloat32Array([-1.0, -1.0])
	var exit_from_juveniles := PackedFloat32Array([-1.0, -1.0])
	var first_gain := PackedInt32Array([-1, -1])
	var stopped := PackedInt32Array([0, 0])
	var longest_stop := PackedInt32Array([0, 0])
	for index in survivors.size():
		var actor := survivors[index]
		var offset := Vector3(-1.0 if index == 0 else 1.0, 0, -0.3) * 5.0
		place_tegu(actor, center + offset)
		var direction: Vector3 = (mother - actor.global_position).slide(Vector3.UP)
		actor.body.global_rotation.y = atan2(-direction.x, -direction.z)
		actor.sync_pose()
		previous.append(actor.global_position)
		initial_distance.append(direction.length())
		actor.enemy_removed.connect(func(reason: String):
			if reason == "exited":
				exits[index] = (actor.global_position - guard.mother.global_position).slide(Vector3.UP).length()
				exit_from_juveniles[index] = actor._nest_distance(pack.center()))
	pack.confirm_death(first)
	pack._remove(first)
	for actor in survivors:
		var candidates: PackedVector3Array = pack.exit_points(actor)
		var reachable := PackedVector3Array()
		for point in candidates:
			var route: Dictionary = actor._route_to(actor.global_position, point)
			if route.ok:
				reachable.append(point)
		print("TEGU PLAN probe ", actor.global_position, " candidates=", candidates.size(), " reachable=", reachable)
	for frame in 3000:
		if pack.members.is_empty():
			break
		await physics_frame
		for index in survivors.size():
			var actor := survivors[index]
			if not is_instance_valid(actor) or not actor.active_in_level:
				continue
			var position_now := actor.global_position
			var speed := (position_now - previous[index]).slide(Vector3.UP).length() * Engine.physics_ticks_per_second
			peak_speeds[index] = maxf(peak_speeds[index], speed)
			if frame in [1, 120, 300, 900, 1800]:
				print("TEGU PLAN frame=", frame, " pos=", position_now, " goal=", actor._escape_goal,
					" remaining=", actor._path.size() - actor._index, " route=", actor.route_reason)
			var distance := (position_now - mother).slide(Vector3.UP).length()
			if first_gain[index] < 0 and distance >= initial_distance[index] + 2.0:
				first_gain[index] = frame
			if first_gain[index] >= 0:
				stopped[index] = stopped[index] + 1 if position_now.distance_to(previous[index]) < 0.005 else 0
				longest_stop[index] = maxi(longest_stop[index], stopped[index])
			previous[index] = position_now
	for index in survivors.size():
		print("TEGU FAR member=", index, " gain_frames=", first_gain[index], " stopped_frames=", longest_stop[index],
			" exit_from_mother=", exits[index], " exit_from_young=", exit_from_juveniles[index], " last=", previous[index],
			" peak_mps=", peak_speeds[index], " mother_mps=", guard.mother.continuous_speed_limit_mps())
		check(peak_speeds[index] > guard.mother.continuous_speed_limit_mps(),
			"actual group withdrawal exceeds the mother's sustained speed")
		check(first_gain[index] >= 0 and first_gain[index] <= 4 * Engine.physics_ticks_per_second,
			"first two meters away gained within four seconds")
		check(longest_stop[index] <= 75, "withdrawal has no prolonged stationary gap after the initial turn")
		check(exits[index] >= 42.0 and exit_from_juveniles[index] > pack.danger_radius(),
			"actual disappearance only once far from the mother and outside juvenile danger")


func verify_withdrawal_warning(members: Array[Tegu]) -> void:
	var pack = guard.tegu_pack
	var alarm = guard.alarm
	var initial_wait: float = guard.encounter_clock._started_at
	var now: Array[float] = [initial_wait]
	alarm.clock = func() -> float: return now[0]
	var released: Array[StringName] = []
	alarm.alarm_ended.connect(func(kind: StringName): released.append(kind))
	var center: Vector3 = pack.center()
	place_tegu(members[0], center + Vector3.BACK * 3.0)
	place_tegu(members[1], center + Vector3.LEFT * 6.0)
	place_tegu(members[2], center + Vector3.RIGHT * 6.0)
	await frames(3)
	check(alarm.species == Alarm.TEGU and alarm.source_count(Alarm.TEGU) == 3, "each live in-ring tegu registers a source")

	var first := members[1]
	var last := members[2]
	# Enter production group withdrawal at the confirmed-kill boundary.
	pack.confirm_death(members[0])
	pack._remove(members[0])
	check(first.behavior == Tegu.Behavior.FLEE and last.behavior == Tegu.Behavior.FLEE,
		"first confirmed death commits both survivors to withdrawal")
	first.flee_speed = 0.0
	last.flee_speed = 0.0
	var required_frames := ceili(first.resolved_seconds * Engine.physics_ticks_per_second)
	place_tegu(first, center + Vector3(-0.5, 0.0, -1.0).normalized() * (first.nest_danger_radius + 2.0))
	await frames(required_frames - 2)
	check(alarm.source_count(Alarm.TEGU) == 2 and released.is_empty(),
		"brief time outside does not clear the first source")
	await frames(5)
	check(first._outside >= first.resolved_seconds and not first._at_exit and not alarm.has_source(first),
		"confirmed safe retreat clears its source before reaching an exit")
	check(alarm.has_source(last) and alarm.species == Alarm.TEGU and released.is_empty(),
		"last live in-ring survivor still sustains the warning")

	place_tegu(last, center + Vector3(0.5, 0.0, -1.0).normalized() * (last.nest_danger_radius + 2.0))
	await frames(required_frames - 2)
	check(alarm.has_source(last) and released.is_empty(), "last survivor also waits the existing outside confirmation")
	now[0] += 6.0
	await frames(5)
	check(not last._at_exit and alarm.species == &"" and not guard.juvenile_group.is_alarm_frozen() and released == [Alarm.TEGU],
		"last safe retreat clears the warning exactly once")
	check(is_equal_approx(alarm.respite_remaining(), alarm.weak_respite_seconds)
		and guard.encounter_clock._started_at == initial_wait, "warning clearance starts respite and preserves the encounter wait")
	check(pack.members.size() == 2 and pack.occupied() and not pack.can_request_spawn(),
		"live survivors retain the single group slot")
	await frames(4)
	check(released == [Alarm.TEGU], "remaining outside does not send another alarm end")
	now[0] += alarm.weak_respite_seconds
	await frames(3)
	check(guard.encounter_clock._started_at == now[0] and pack.members.size() == 2 and pack.occupied(),
		"reunion end resets the wait while live survivors retain the slot")


func place_tegu(member: Tegu, point: Vector3) -> void:
	member.body.global_position = Vector3(point.x, member.body.global_position.y, point.z)
	member.sync_pose()


func verify_quick_turn() -> void:
	var mother = guard.mother
	var initial: Transform3D = mother.global_transform
	var yaw: float = mother.rotation.y
	var planner = mother._motor.avoidance
	var turn_frames := 0
	key(KEY_E, true, false)
	for frame in 80:
		await physics_frame
		if mother.motion_state == mother.Motion.QUICK_TURN:
			turn_frames += 1
	check(turn_frames == ceili(planner.quick_turn_seconds * Engine.physics_ticks_per_second),
		"E executes one quick turn using the installed planner's existing timing")
	check(is_equal_approx(absf(angle_difference(yaw, mother.rotation.y)), PI)
		and (mother.global_position - initial.origin).slide(Vector3.UP).length() < 0.02,
		"holding E past cooldown turns half a circle exactly once and in place")
	check(not guard.splash.pending and guard.combat.last_result.is_empty(), "E leaves splash and combat idle")
	key(KEY_E, false, false)
	await frames(2)
	var reversed: float = mother.rotation.y
	key(KEY_E, true, false)
	await frames(32)
	key(KEY_E, false, false)
	check(is_equal_approx(absf(angle_difference(reversed, mother.rotation.y)), PI),
		"releasing and pressing E can turn back")
	print("G04 QUICK TURN frames=", turn_frames, " duration=", planner.quick_turn_seconds,
		" cooldown=", planner.burst_cooldown, " sweep_step=", planner.burst_turn_step)

	guard.request_restart()
	await scene_changed
	guard = current_scene
	await frames(12)
	mother = guard.mother
	planner = mother._motor.avoidance
	yaw = mother.rotation.y
	initial = mother.global_transform
	var side: Vector3 = -mother.global_basis.x * 1.6
	var wall := cover_between(mother.global_position + side, mother.global_position + side)
	wall.global_rotation.y = yaw
	var shape := wall.get_child(0).shape as BoxShape3D
	shape.size = Vector3(0.24, 2.0, 8.0)
	await frames(2)
	check(not planner._is_clear(yaw + PI * 0.5, Vector3.ZERO), "wall intersects the ordinary rotation sweep")
	var turn_origin: Vector3 = mother.global_position
	var last_turn_position := turn_origin
	var blocked := false
	key(KEY_E, true, false)
	for frame in 35:
		await physics_frame
		blocked = blocked or mother.motion_state == mother.Motion.BLOCKED
		if mother.motion_state == mother.Motion.QUICK_TURN:
			last_turn_position = mother.global_position
	key(KEY_E, false, false)
	var actual_angle := absf(angle_difference(yaw, mother.rotation.y))
	var drift: float = (mother.global_position - turn_origin).slide(Vector3.UP).length()
	print("G04 QUICK TURN wall angle=", rad_to_deg(actual_angle), " blocked=", blocked, " horizontal drift=", drift,
		" initial=", initial.origin, " before E=", turn_origin, " last turn=", last_turn_position,
		" current=", mother.global_position)
	check(not blocked and is_equal_approx(actual_angle, PI) and drift < 0.02,
		"E completes the half turn against a wall without horizontal travel")

	var toward_wall := side.normalized()
	var wall_yaw := atan2(-toward_wall.x, -toward_wall.z)
	mother._motor.reset_main_at(Transform3D(Basis(Vector3.UP, wall_yaw), initial.origin - toward_wall * 0.8))
	key(KEY_W, true, false)
	await frames(40)
	key(KEY_W, false, false)
	check((mother.global_position - wall.global_position).dot(toward_wall) < 0.0,
		"ordinary forward intent still cannot cross the terrain")

	mother._motor.reset_main_at(initial)
	wall.collision_layer = planner.peer_layer
	await frames(4)
	check(planner.peer_layer != 0, "the same fixture can occupy the existing animal collision layer")
	key(KEY_E, true, false)
	await frames(35)
	key(KEY_E, false, false)
	check(absf(angle_difference(yaw, mother.rotation.y)) < PI - 0.2,
		"E still respects the peer collision check")
	wall.queue_free()

	var binding := InputEventKey.new()
	binding.physical_keycode = KEY_E
	unload_current_scene()
	await process_frame
	await process_frame
	check(not InputMap.action_has_event("intent_quick_turn", binding), "guard E binding is removed on scene exit")


func verify_shore_recovery() -> void:
	var mother = guard.mother
	guard.set_physics_process(false)
	var start: Transform3D = mother.global_transform
	var volume: AnimalWaterVolume = guard.map._water
	# Reproduce an edge just beyond the contact solver's sideways recovery.
	# The normal GuardMap and physical Motor enforce the authored water volume.
	volume.global_position.x = start.origin.x - 0.12 + volume.size_m.x * 0.5
	var side: Vector3 = mother.global_basis.x * 0.55
	var wall := cover_between(start.origin + side, start.origin + side)
	wall.global_rotation.y = mother.global_rotation.y
	(wall.get_child(0).shape as BoxShape3D).size = Vector3(0.5, 2.0, 8.0)
	await frames(2)
	print("GUARD SHORE edge start=", volume.has_swim_column(start.origin),
		" dry side=", not volume.has_swim_column(start.origin - side),
		" volume=", volume.global_position, " size=", volume.size_m)
	check(volume.has_swim_column(start.origin) and not volume.has_swim_column(start.origin - side),
		"normal scene fixture starts wet with dry space across the edge")
	guard.set_physics_process(true)
	var stayed_wet := true
	for frame in 12:
		await physics_frame
		stayed_wet = stayed_wet and volume.has_swim_column(mother.global_position)
	print("GUARD SHORE idle initial=", start.origin, " final=", mother.global_position, " wet=", stayed_wet)
	check(stayed_wet, "idle collision recovery keeps the mother in the water")
	check(mother.global_position.y < start.origin.y and mother._motor.body.state.locomotion == &"SurfaceSwim",
		"rejecting lateral recovery still lets the mother settle into the water")

	mother._motor.reset_main_at(start)
	key(KEY_E, true, false)
	var wet_after_turn := true
	for frame in 45:
		await physics_frame
		wet_after_turn = wet_after_turn and volume.has_swim_column(mother.global_position)
	key(KEY_E, false, false)
	var angle: float = absf(angle_difference(start.basis.get_euler().y, mother.global_rotation.y))
	print("GUARD SHORE after E pose=", mother.global_position, " angle=", rad_to_deg(angle), " wet=", wet_after_turn)
	check(wet_after_turn, "collision recovery stays wet during and after E")
	check(is_equal_approx(angle, PI), "E still completes the half turn beside the shore")

	guard.set_physics_process(false)
	mother._motor.reset_main_at(start)
	var motor = mother._motor
	var actor: AnimalActor = motor.body
	var motion = preload("res://scripts/animal/action_motion.gd").new()
	motion.water = true
	motion.origin_y = start.origin.y
	motion.profile = actor.profile.attack_profile
	motion.identity = actor.identity()
	motion.segments.append(Vector3.DOWN * 0.025)
	var blocked: bool = motor.advance_action(actor, motion, actor.profile, motor._last_tick + 1, 1.0 / 60.0)
	print("GUARD SHORE action pose=", actor.global_position, " blocked=", blocked, " path=", motor.action_path.size())
	check(blocked and volume.has_swim_column(actor.global_position) and motor.action_path.size() == 1,
		"action contact recovery rejects the dry landing before recording a bite path")
	wall.queue_free()


func verify_fork_steering() -> void:
	var mother = guard.mother
	var start: Transform3D = mother.global_transform
	var point := start.origin + Vector3.FORWARD * 3.8
	var splitter := cover_between(point, point)
	(splitter.get_child(0).shape as BoxShape3D).size = Vector3(1.8, 2.0, 3.0)
	await frames(2)
	for side: float in [1.0, -1.0]:
		var bank_point := point + Vector3.LEFT * side * 2.0
		var bank := cover_between(bank_point, bank_point)
		(bank.get_child(0).shape as BoxShape3D).size = Vector3(2.2, 2.0, 3.0)
		await frames(2)
		mother._motor.reset_main_at(start)
		var planner = mother._motor.avoidance
		planner._avoid_side = -side
		key(KEY_W, true)
		var picked_opposite := false
		for frame in 16:
			await physics_frame
			if not is_nan(planner._avoid_heading) and planner._avoid_heading * side < 0.0:
				picked_opposite = true
				break
		check(picked_opposite, "forward alone picks the original bypass")
		var steer_key := KEY_A if side > 0.0 else KEY_D
		key(steer_key, true)
		await frames(2)
		var wrong_frames := 0
		for frame in 12:
			await physics_frame
			if not is_nan(planner._avoid_heading) and angle_difference(mother.rotation.y, planner._avoid_heading) * side < -0.001:
				wrong_frames += 1
		bank.queue_free()
		await frames(2)
		var crossed := false
		var steering := true
		for frame in 210:
			await physics_frame
			if steering and not is_nan(planner._avoid_heading) and angle_difference(mother.rotation.y, planner._avoid_heading) * side < -0.001:
				wrong_frames += 1
			var lateral: float = (start.origin.x - mother.global_position.x) * side
			if steering and lateral > 1.4 and mother.rotation.y * side > 0.65:
				key(steer_key, false, false)
				steering = false
			if lateral > 1.0 and mother.global_position.z < splitter.global_position.z - 1.5:
				crossed = true
				break
		key(steer_key, false)
		key(KEY_W, false)
		await frames(2)
		print("GUARD FORK side=", side, " opposite_frames=", wrong_frames, " crossed=", crossed,
			" position=", mother.global_position, " yaw=", mother.rotation.y)
		check(wrong_frames == 0, "held steering does not request an opposite bypass")
		check(crossed, "mother clears the splitter through the requested open branch")


func verify_shore_detour() -> void:
	var motor = guard.mother._motor
	var actor: AnimalActor = motor.body
	var water: AnimalWaterVolume = guard.map._water
	var y: float = motor._water_probe.settings.float_center_y(water.global_position.y, actor.profile.body_size_m.y)
	var start := Vector3(-7.5, y, -31.0)
	motor.reset_main_at(Transform3D(Basis(Vector3.UP, 2.5), start))
	check(water.has_swim_column(start), "D west fallen trunk approach starts in the water")
	guard.encounter_clock.cancel_initial_countdowns()
	key(KEY_W, true)
	var stayed_wet := true
	var halfway := start
	for frame in 360:
		await physics_frame
		stayed_wet = stayed_wet and water.has_swim_column(actor.global_position)
		if frame == 179:
			halfway = actor.global_position
	key(KEY_W, false)
	check(stayed_wet, "the D detour stays in the swimmable water")
	check(actor.global_position.distance_to(start) > 6.0 and actor.global_position.distance_to(halfway) > 2.0,
		"holding forward clears the D west fallen trunk and continues swimming")


func verify_shore_graze() -> void:
	var motor = guard.mother._motor
	var actor: AnimalActor = motor.body
	var water: AnimalWaterVolume = guard.map._water
	var y: float = motor._water_probe.settings.float_center_y(water.global_position.y, actor.profile.body_size_m.y)
	guard.encounter_clock.cancel_initial_countdowns()
	for approach: Vector3 in [Vector3(1.0, PI, 7.0), Vector3(-13.0, 1.6, -44.0)]:
		var start := Vector3(approach.x, y, approach.z)
		motor.reset_main_at(Transform3D(Basis(Vector3.UP, approach.y), start))
		motor.avoidance._avoid_side = 1.0
		var frames_since_progress := 100
		var retreated_while_moving := false
		var stayed_wet := true
		key(KEY_W, true)
		for frame in 150:
			var before := actor.global_position
			var forward := -actor.global_basis.z
			await physics_frame
			var motion := (actor.global_position - before).slide(Vector3.UP)
			frames_since_progress += 1
			if motion.dot(forward) < -0.003:
				retreated_while_moving = retreated_while_moving or frames_since_progress <= 3
			elif motion.length() > 0.025:
				frames_since_progress = 0
			stayed_wet = stayed_wet and water.has_swim_column(actor.global_position)
		key(KEY_W, false)
		check(not retreated_while_moving, "the mother does not retreat immediately after progress at %s" % start)
		check(stayed_wet and actor.global_position.distance_to(start) > 1.0,
			"the mother continues along the shore at %s" % start)


func verify_retreat_detour() -> void:
	var motor = guard.mother._motor
	var actor: AnimalActor = motor.body
	var water: AnimalWaterVolume = guard.map._water
	var height: float = motor._water_probe.settings.float_center_y(water.global_position.y, actor.profile.body_size_m.y)
	var start := Vector3(1.6, height, -38.5)
	motor.reset_main_at(Transform3D(Basis(Vector3.UP, -PI / 2.0), start))
	guard.encounter_clock.cancel_initial_countdowns()
	var retreated := false
	var stayed_wet := true
	var halfway := start
	key(KEY_W, true)
	for frame in 360:
		var before := actor.global_position
		var forward := -actor.global_basis.z
		await physics_frame
		retreated = retreated or (actor.global_position - before).dot(forward) < -0.005
		stayed_wet = stayed_wet and water.has_swim_column(actor.global_position)
		if frame == 179:
			halfway = actor.global_position
	key(KEY_W, false)
	check(retreated, "the north fallen trunk approach triggers an automatic retreat during held forward input")
	check(stayed_wet, "the retreat and chosen turn keep the mother in swimmable water")
	check(actor.global_position.distance_to(start) > 5.0 and actor.global_position.distance_to(halfway) > 3.0,
		"holding forward continues past the log after retreat without a steering input")


func verify_log_release() -> void:
	var motor = guard.mother._motor
	var actor: AnimalActor = motor.body
	var water: AnimalWaterVolume = guard.map._water
	var half_height := actor.profile.body_size_m.y * 0.5
	var surface := water.global_position.y
	var y: float = motor._water_probe.settings.float_center_y(surface, actor.profile.body_size_m.y)
	var start := Vector3(-5.7, y, -29.0)
	motor.reset_main_at(Transform3D(Basis(Vector3.UP, PI / 2.0), start))
	guard.encounter_clock.cancel_initial_countdowns()
	key(KEY_W, true)
	var stayed_wet := true
	for frame in 180:
		await physics_frame
		stayed_wet = stayed_wet and water.has_swim_column(actor.global_position) and actor.global_position.y >= surface - half_height
	key(KEY_W, false)
	check(stayed_wet, "trunk release stays in the swimmable column and within torso depth")
	check(actor.global_position.distance_to(start) > 4.0, "holding forward passes the trapped pose by the west fallen trunk")

	var trapped_yaw := 0.8874636888504
	var trapped := Transform3D(Basis(Vector3.UP, trapped_yaw), Vector3(-7.452067, y, -29.57649))
	motor.reset_main_at(trapped)
	key(KEY_S, true)
	await frames(60)
	key(KEY_S, false)
	check(actor.global_position.distance_to(trapped.origin) > 0.5 and water.has_swim_column(actor.global_position),
		"reverse alone frees the mother from the recorded west trunk contact")
	motor.reset_main_at(trapped)
	key(KEY_D, true)
	await frames(60)
	key(KEY_D, false)
	check(angle_difference(trapped_yaw, actor.global_rotation.y) < -0.1 and water.has_swim_column(actor.global_position),
		"steering toward open water frees the mother from the recorded west trunk contact")


func verify_native_shore() -> void:
	var motor = guard.mother._motor
	var actor: AnimalActor = motor.body
	var water: AnimalWaterVolume = guard.map._water
	var dt := 1.0 / Engine.physics_ticks_per_second
	var y: float = motor._water_probe.settings.float_center_y(water.global_position.y, actor.profile.body_size_m.y)
	guard.set_physics_process(false)
	var fork := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-25.0, y, -2.0))
	motor.reset_main_at(fork)
	motor.avoidance._avoid_side = -1.0
	key(KEY_W, true)
	for frame in 6:
		motor.advance_main(guard.gateway.read_intent(false), dt)
	check(angle_difference(actor.rotation.y, motor.avoidance._avoid_heading) < 0.0, "authored west turn first selects a right bypass")
	key(KEY_A, true)
	motor.advance_main(guard.gateway.read_intent(false), dt)
	var selected: float = motor.avoidance._avoid_heading
	var previous_yaw := actor.rotation.y
	check(angle_difference(previous_yaw, selected) > 0.2, "authored west turn accepts the left request")
	key(KEY_A, false)
	motor.advance_main(guard.gateway.read_intent(false), dt)
	check(angle_difference(previous_yaw, actor.rotation.y) > 0.0, "releasing A retains the chosen turn at the original shore")
	var fork_exit := actor.global_position
	for frame in 45:
		motor.advance_main(guard.gateway.read_intent(false), dt)
	var fork_travel := actor.global_position - fork_exit
	print("GUARD NATIVE FORK travel=", fork_travel, " wet=", water.has_swim_column(actor.global_position))
	check(fork_travel.dot(-fork.basis.x) > 0.25 and water.has_swim_column(actor.global_position),
		"forward intent continues into the left water route after release")
	key(KEY_W, false)
	await frames(2)
	guard.set_physics_process(true)
	for approach in [Vector3(-22.0, -PI * 0.5, -1.0), Vector3(-20.0, -PI, -3.0), Vector3(-12.0, -PI, 3.0)]:
		var start := Vector3(approach.x, y, approach.z)
		guard.bite.clear()
		motor.reset_main_at(Transform3D(Basis(Vector3.UP, approach.y), start))
		await frames(24)
		var id: int = guard.combat.attack_id
		key(KEY_SPACE, true)
		await frames(2)
		key(KEY_SPACE, false)
		await frames(120)
		var settled := water.has_swim_column(actor.global_position) and actor.state.locomotion == &"SurfaceSwim"
		check(guard.combat.attack_id > id and settled and not motor.action_airborne, "real shore bite settles back into controllable water")
		print("GUARD NATIVE SHORE ", start, " final=", actor.global_position, " swimming=", settled)
		if approach.x == -12.0:
			var before := actor.global_position
			motor.avoidance.sync_pose()
			var back: Vector3 = actor.global_basis.z
			print("GUARD NATIVE ESCAPE back probe=", motor.avoidance._is_clear(actor.rotation.y, back * 0.25),
				" action=", actor.state.action, " pose=", before,
				" terrain=", motor.avoidance._probe(actor.global_transform, Vector3.ZERO),
				" still=", motor.avoidance._is_clear(actor.rotation.y, Vector3.ZERO))
			key(KEY_S, true)
			await frames(24)
			key(KEY_S, false)
			print("GUARD NATIVE ESCAPE final=", actor.global_position, " state=", motor.avoidance.state,
				" control=", guard.gateway.read_intent(false))
			check((actor.global_position - before).slide(Vector3.UP).length() > 0.25, "mother can back away after the shore bite")


func verify_warning_entry() -> void:
	var pack = guard.tegu_pack
	var first_alarm: Dictionary = {}
	var starts: Array[StringName] = []
	guard.alarm.alarm_started.connect(func(kind: StringName):
		starts.append(kind)
		if starts.size() == 1:
			var origin: Vector3 = pack.center()
			var inside := 0
			var distances: Array[float] = []
			for member: Tegu in pack.members:
				var radius := (member.global_position - origin).slide(Vector3.UP).length()
				distances.append(radius)
				if radius <= member.nest_danger_radius:
					inside += 1
			first_alarm.merge({"inside": inside, "distances": distances,
				"sources": guard.alarm.source_count(Alarm.TEGU), "frame": get_frame()}))
	tap(KEY_M)
	tap(KEY_N)
	await frames(3)
	check(pack.members.size() == 3 and pack.members.all(func(member): return member.admitted),
		"all three outside actors are available before warning")
	check(starts.is_empty() and guard.alarm.species == &"" and not guard.juvenile_group.is_alarm_frozen(),
		"outer spawn leaves the juvenile group calm")
	check(guard.guard_status().tegu == 3 and guard.guard_status().alarm == &"",
		"status counts the visible animals without reporting a warning")
	check(not pack.request_spawn(), "outer group occupies the group slot before warning")
	for frame in 900:
		if not starts.is_empty():
			break
		await physics_frame
	check(starts == [Alarm.TEGU] and guard.juvenile_group.is_alarm_frozen(),
		"normal tegu approach starts one real weak alarm")
	print("G04 FIRST WARNING ", first_alarm)
	var inside: int = first_alarm.get("inside", 0)
	check(inside > 0 and inside < 3 and first_alarm.get("sources", 0) == inside,
		"first warning comes from real circle entry and other outside actors stay unregistered")


func verify_random_water_spawn() -> void:
	var pack = guard.tegu_pack
	var group = guard.juvenile_group
	var original: Vector3 = pack.center()
	var origins := [original, Vector3(-1.0, original.y, -4.0), Vector3(2.0, original.y, -4.0),
		Vector3(-4.0, original.y, -4.0), Vector3(5.0, original.y, -4.0)]
	guard.alarm.clock = func() -> float: return 0.0
	group.set_alarm_frozen(true)
	tap(KEY_M)
	for origin: Vector3 in origins:
		check(group._can_place_formation(origin), "fixture is a valid juvenile formation at %s" % origin)
		group._place_formation(origin)
		var previous := PackedVector3Array()
		for draw in 2:
			var center: Vector3 = pack.center()
			var requested_at := Time.get_ticks_usec()
			tap(KEY_N)
			await frames(1)
			var positions := PackedVector3Array()
			for member: Tegu in pack.members:
				positions.append(member.spawn)
			print("TEGU WATER center=", center, " draw=", draw, " us=", Time.get_ticks_usec() - requested_at, " points=", positions)
			check(positions.size() == 3, "normal N admits one complete group at %s" % origin)
			if positions.size() == 3:
				for point in positions:
					var radius := (point - center).slide(Vector3.UP).length()
					check(radius > pack.spawn_min_radius_m and radius < pack.spawn_radius_m
						and guard.map.can_swim_step(point, Vector3.ZERO, Basis.IDENTITY, pack._probe),
						"spawn is water with body clearance and strictly inside the live band")
				check(pack._separated(positions[0], positions[1]) and pack._separated(positions[0], positions[2])
					and pack._separated(positions[1], positions[2]), "admitted peers have separate starts")
			if draw == 1:
				check(positions.size() == 3 and positions != previous, "a new N request at the same center draws fresh locations")
			previous = positions
			for member in pack.members.duplicate():
				pack._remove(member)
			await frames(4)


func verify_range_preview() -> void:
	var pack = guard.tegu_pack
	var preview: Node3D = guard.get_node("GuardRangePreview")
	var collision = guard.mother._motor
	var danger: MeshInstance3D = preview.get_node("DangerRange")
	var spawn_ring: MeshInstance3D = preview.get_node("TeguSpawnRange")
	var spawn_inner: MeshInstance3D = preview.get_node("TeguSpawnInnerRange")
	check(not preview.visible and not preview.is_processing() and collision._body_debug == null,
		"debug ranges and body overlay start off")
	tap(KEY_B)
	await process_frame
	check(preview.visible and collision._body_debug != null and collision._body_debug.visible,
		"B shows all debug overlays with the menu closed")
	check(danger.is_visible_in_tree() and spawn_ring.is_visible_in_tree()
		and spawn_inner.is_visible_in_tree() and pack.members.is_empty(), "all labeled boundaries are visible before spawning")
	check(_ring_matches_radius(danger, pack.danger_radius()) and _ring_matches_radius(spawn_ring, pack.spawn_radius_m)
		and _ring_matches_radius(spawn_inner, pack.spawn_min_radius_m), "the overlay uses the current gameplay radii")
	check(is_equal_approx(pack.danger_radius(), 16.0) and is_equal_approx(pack.spawn_min_radius_m, 24.0)
		and is_equal_approx(pack.spawn_radius_m, 30.0), "normal entry has the 16 m danger and 24 to 30 m spawn band")
	var before := preview.global_position
	guard.juvenile_group.set_alarm_frozen(true)
	for juvenile: Node3D in guard.map.juvenile_anchors():
		juvenile.global_position += Vector3.RIGHT
	await process_frame
	await process_frame
	var center: Vector3 = pack.center()
	check(is_equal_approx(preview.global_position.x, center.x)
		and is_equal_approx(preview.global_position.z, center.z) and before.distance_to(preview.global_position) > 0.5,
		"both rings follow the live juvenile group center")

	tap(KEY_B)
	await process_frame
	check(not preview.visible and not preview.is_processing() and not collision._body_debug.visible,
		"B hides both overlays together")
	tap(KEY_M)
	var button: Button = guard.get_node("PlaytestMenu").find_child("CollisionAndRanges", true, false)
	button.pressed.emit()
	check(preview.visible and collision._body_debug.visible, "menu button also shows both overlays")
	pack.spawn_min_radius_m = pack.spawn_radius_m
	tap(KEY_N)
	await frames(3)
	check(pack.members.is_empty() and not pack.occupied() and guard.alarm.species == &"",
		"an empty band cannot spawn inside either boundary")
	pack.spawn_min_radius_m = 24.0
	var spawn_center: Vector3 = pack.center()
	tap(KEY_N)
	await frames(3)
	check(pack.members.size() == 3 and guard.alarm.source_count(Alarm.TEGU) == 0,
		"normal group spawning works with the overlays visible and without starting a warning")
	if not pack.members.is_empty():
		var distances: Array[float] = []
		for member in pack.members:
			distances.append((member.spawn - spawn_center).slide(Vector3.UP).length())
		print("G04 SPAWN member_radii=", distances, " danger=", pack.danger_radius())
		check(distances.all(func(distance: float) -> bool: return distance > 24.0 and distance < 30.0),
			"each real spawn is strictly outside 24 m and inside 30 m")
		var exits: PackedVector3Array = pack.exit_points(pack.members[0])
		check(not exits.is_empty() and Array(exits).all(func(point: Vector3):
			return pack.can_finish_withdrawal(pack.members[0], point)),
			"withdrawal destinations are far from the mother and outside the warning ring")
		pack.members[0].nest_danger_radius *= 0.5
		pack.spawn_min_radius_m *= 0.75
		pack.spawn_radius_m *= 1.25
		await process_frame
		await process_frame
		check(_ring_matches_radius(danger, pack.members[0].nest_danger_radius)
			and _ring_matches_radius(spawn_inner, pack.spawn_min_radius_m)
			and _ring_matches_radius(spawn_ring, pack.spawn_radius_m), "preview follows live member and spawn settings")
	button.pressed.emit()
	check(not preview.visible and not collision._body_debug.visible, "menu button hides the overlays together")


func _ring_matches_radius(ring: MeshInstance3D, radius: float) -> bool:
	var mesh := ring.mesh as TorusMesh
	var label: Label3D = ring.get_node("RangeLabel")
	return (is_equal_approx((mesh.inner_radius + mesh.outer_radius) * 0.5, radius)
		and absf(label.position.z) > radius and label.text.ends_with("%.1f m" % radius))


func verify_strike_interval(member: Tegu, mother_near: bool) -> void:
	var pack = guard.tegu_pack
	guard.life.tegu_damage = 0
	guard.juvenile_group.set_alarm_frozen(true)
	if mother_near:
		var outward: Vector3 = (pack.center() - member.global_position).slide(Vector3.UP).normalized()
		aim_mother(pack.center(), 7.8, outward)
		var pose: Transform3D = guard.mother.global_transform
		pose.basis = pose.basis.rotated(Vector3.UP, PI)
		guard.mother._motor.reset_main_at(pose)
	else:
		aim_mother(pack.center(), 18.0)
	check(guard.unguarded_juvenile_attack_delay() == (0.0 if mother_near else 5.0),
		"live juvenile-group distance selects the expected repeat delay")
	var preparation_frames: Array[int] = []
	var lunge_frames: Array[int] = []
	var windups: Array[int] = []
	var contacts: Array[int] = []
	member.enemy_attack_preparing.connect(func(): preparation_frames.append(get_frame()))
	member.body.get_node("CombatAdapter").lunge_started.connect(func(_stamp):
		var frame := get_frame()
		lunge_frames.append(frame)
		windups.append(frame - preparation_frames[-1]))
	member._attack.attack_resolved.connect(func(result):
		if result.hits == 1:
			contacts.append(get_frame()))
	for frame in 1800:
		if contacts.size() >= 2:
			break
		await physics_frame
	check(lunge_frames.size() >= 2 and contacts.size() >= 2, "same tegu completes two real attacks")
	if lunge_frames.size() < 2 or contacts.size() < 2:
		print("STRIKE DIAGNOSTIC ", member.debug_text(), " contacts=", contacts, " windups=", windups)
		return
	var first_windup := roundi(member.attack_prepare_seconds * Engine.physics_ticks_per_second)
	check(absi(windups[0] - first_windup) <= 1, "first windup keeps the normal length")
	var expected_interval := (4 if mother_near else 9) * Engine.physics_ticks_per_second
	var lunge_interval := lunge_frames[1] - lunge_frames[0]
	var contact_interval := contacts[1] - contacts[0]
	check(lunge_interval >= expected_interval and lunge_interval <= expected_interval + 1
		and contact_interval >= expected_interval and contact_interval <= expected_interval + 1,
		"consecutive lunges and contacts use the selected interval within one physical tick")
	print("STRIKE INTERVAL windups=", windups, " starts=", lunge_frames, " contacts=", contacts,
		" interval_frames=", lunge_interval, " contact_interval_frames=", contact_interval)


func _use_near_spawn_fixture(pack) -> void:
	# This interval's outermost interior sample is exactly 6 m.
	pack.spawn_min_radius_m = 5.0
	pack.spawn_radius_m = 6.25


func verify_bank(center: Vector3, member_index: int, angle: float, reveal_frame: int) -> void:
	change_scene_to_file(SCENE)
	await scene_changed
	guard = current_scene
	guard.life.tegu_damage = 0
	guard.juvenile_group._rng.seed = 37
	var pack = guard.tegu_pack
	_use_near_spawn_fixture(pack)
	var shift: Vector3 = (center - pack.center()).slide(Vector3.UP)
	for juvenile: Node3D in guard.map.juvenile_anchors():
		juvenile.global_position += shift
	guard.juvenile_group._travel_center = pack.center()
	_place_bank_mother(center + Vector3(0, 0, -2), center + Vector3(0, 0, -8))
	await frames(12)
	tap(KEY_M)
	tap(KEY_N)
	await frames(3)
	check(pack.members.size() == 3, "normal keyboard entry admits the real group in the bank fixture")
	if pack.members.size() != 3:
		return
	var member: Tegu = pack.members[member_index]
	var nest: Vector3 = pack.center()
	var to_nest := (nest - member.global_position).slide(Vector3.UP).normalized()
	var away := nest + to_nest * 20.0
	_place_bank_mother(member.global_position + to_nest.rotated(Vector3.UP, angle) * 2.1, member.global_position)
	var first_evade := false
	var released_bank := false
	for frame in reveal_frame:
		await physics_frame
		released_bank = released_bank or member._bank_release_goal.is_finite()
		if not first_evade and member.behavior == Tegu.Behavior.EVADE and not member._path.is_empty():
			first_evade = true
			_place_bank_mother(away, nest)
	check(first_evade and released_bank, "same member takes an evasion route and uses bank release")
	var bank_position := member.global_position
	_place_bank_mother(bank_position - member.body.global_basis.z * 7.0, bank_position)
	var saw_guard := false
	var reacted := false
	var moved := false
	for frame in 330:
		await physics_frame
		saw_guard = saw_guard or (member.perception.visible_now and member.perception.target_confirmed)
		reacted = reacted or (saw_guard and member.behavior == Tegu.Behavior.EVADE)
		var displacement := (member.global_position - bank_position).slide(Vector3.UP).length()
		if reacted and displacement > 1.0:
			print("BANK REVEAL ", center, " after=", frame + 1, " displacement=", displacement, " at=", member.global_position)
			moved = true
			break
	check(saw_guard and reacted and moved, "same member sees guarding mother and actually swims away")
	_place_bank_mother(away, nest)
	var initial_hit_count := member.offspring_attack_count
	var contacted := false
	for frame in 1300:
		await physics_frame
		if member.offspring_attack_count > initial_hit_count and member._attack.last_result.get("hits", 0) == 1:
			print("BANK REAPPROACH ", center, " after=", frame + 1, " at=", member.global_position)
			contacted = true
			break
	check(contacted, "same member resumes approach and completes valid contact when safe")
	check(pack.members.size() == 3 and guard.alarm.source_count(Alarm.TEGU) == 3,
		"individual bank recovery leaves the pack and alarm live")
	if not moved or not contacted:
		print("BANK DIAGNOSTIC ", bank_position, " -> ", member.global_position, " ", member.debug_text())


func _place_bank_mother(point: Vector3, toward: Vector3) -> void:
	var pose: Transform3D = guard.mother.global_transform
	pose.origin = Vector3(point.x, guard.map.water_plane.global_position.y + 0.7, point.z)
	var direction := toward - point
	pose.basis = Basis(Vector3.UP, atan2(-direction.x, -direction.z))
	guard.mother._motor.reset_main_at(pose)


func verify_refuge_intercept(front: Tegu) -> void:
	guard.life.tegu_damage = 0
	var center: Vector3 = guard.tegu_pack.center()
	aim_mother(front.global_position, 2.1, (center - front.global_position).slide(Vector3.UP).normalized())
	var heading := Vector3.ZERO
	for frame in 240:
		await physics_frame
		if front.behavior == Tegu.Behavior.EVADE and front._index < front._path.size():
			var route := (front._path[front._index] - front.global_position).slide(Vector3.UP).normalized()
			var forward := (-front.global_basis.z).slide(Vector3.UP).normalized()
			if forward.dot(route) > 0.35 and front._evade_replan_remaining > 0.2:
				heading = route
				break
	check(not heading.is_zero_approx(), "real tegu is aiming along its first refuge route during cooldown")
	if heading.is_zero_approx():
		return
	var previous_threat := front._evade_threat_position
	aim_mother(front.global_position, 6.0, heading)
	var sight_frame := -1
	var replan_frame := -1
	for frame in 60:
		await physics_frame
		if sight_frame < 0 and front.perception.visible_now and front.perception.target_confirmed:
			sight_frame = frame
		if front._evade_threat_position != previous_threat and front.behavior == Tegu.Behavior.EVADE:
			replan_frame = frame
			break
	print("REFUGE INTERCEPT sight_frame=", sight_frame, " replan_frame=", replan_frame)
	check(sight_frame >= 0, "tegu sees and confirms the mother on the old escape route")
	check(replan_frame == sight_frame and replan_frame >= 0 and not front._path.is_empty(),
		"confirmed interception changes the refuge on the same frame")
	if replan_frame < 0:
		return
	var start_distance: float = front._nest_distance(guard.mother.global_position)
	await frames(120)
	check(front._nest_distance(guard.mother.global_position) > start_distance + 0.5,
		"the reroute physically increases the distance to the mother")


func verify_refuge(front: Tegu) -> void:
	guard.life.tegu_damage = 0
	var pack = guard.tegu_pack
	var center: Vector3 = pack.center()
	aim_mother(front.global_position, 2.1, (center - front.global_position).slide(Vector3.UP).normalized())
	for frame in 480:
		await physics_frame
		if (front.behavior == Tegu.Behavior.EVADE and not front._path.is_empty()
				and front.global_position.distance_to(front._path[-1]) < 4.0):
			break
	var nearing_refuge := front.behavior == Tegu.Behavior.EVADE and not front._path.is_empty()
	check(nearing_refuge, "real tegu swims toward its first refuge")
	if not nearing_refuge:
		return
	var planned_threat := front._evade_threat_position
	var planned_refuge := front._path[-1]
	var heading := (-front.global_basis.z).slide(Vector3.UP).normalized()
	aim_mother(front.global_position, 8.0, heading)
	var saw_mother := false
	var replanned := false
	var seen_range := -1.0
	var replan_range := -1.0
	for frame in 45:
		await physics_frame
		var distance: float = (front.global_position - guard.mother.global_position).slide(Vector3.UP).length()
		if not saw_mother and front.perception.visible_now and front.perception.target_confirmed:
			saw_mother = true
			seen_range = distance
		if front.behavior == Tegu.Behavior.EVADE and front._evade_threat_position != planned_threat:
			replanned = not front._path.is_empty() and front._path[-1].distance_to(planned_refuge) > front.waypoint_tolerance
			replan_range = distance
			break
	print("REFUGE REVEAL saw=", saw_mother, " range=", seen_range, " reroute range=", replan_range,
		" old=", planned_refuge, " new=", front._path, " ", front.debug_text())
	check(saw_mother and seen_range > front.effective_block_distance, "guarding mother is freshly confirmed beyond close range")
	check(replanned and replan_range > front.effective_block_distance, "tegu changes refuge early during the same evasion")
	if replanned:
		var turn_at := front.global_position
		await frames(75)
		check(turn_at.distance_to(front.global_position) > 0.5, "changing refuge causes actual travel")
	# Move the mother away so there is no fresh guarded route across the water.
	aim_mother(center, 18.0, Vector3.BACK)
	for frame in 600:
		await physics_frame
		if front.behavior == Tegu.Behavior.REPOSITION:
			break
	var settled := front.behavior == Tegu.Behavior.REPOSITION
	check(settled, "tegu settles when danger has gone")
	if not settled:
		return
	var refuge := front.global_position
	var initial_distance := front._nest_distance(pack.center())
	var resumed := false
	for frame in 300:
		await physics_frame
		if front.behavior == Tegu.Behavior.APPROACH and front._nest_distance(pack.center()) < initial_distance - 1.0:
			resumed = true
			print("REFUGE RETURN after ", frame + 1, " frames, refuge=", refuge, " now=", front.global_position)
			break
	if not resumed:
		print("REFUGE RETURN parked=", refuge, " now=", front.global_position, " ", front.debug_text())
	check(resumed, "same animal moves back toward juveniles after its refuge clears")
	check(pack.members.size() == 3 and guard.alarm.source_count(Alarm.TEGU) == 3,
		"individual refuge changes keep the pack and alarm active")


func verify_refuge_flank(member: Tegu, reveal_at_refuge: bool) -> void:
	guard.life.tegu_damage = 0
	var center: Vector3 = guard.tegu_pack.center()
	aim_mother(member.global_position, 2.1, (center - member.global_position).slide(Vector3.UP).normalized())
	for frame in 60:
		await physics_frame
		if member.behavior == Tegu.Behavior.EVADE:
			break
	check(member.behavior == Tegu.Behavior.EVADE and not member._path.is_empty(),
		"flank member starts an actual evasion route")
	if member.behavior != Tegu.Behavior.EVADE:
		return
	aim_mother(center, 18.0, Vector3.BACK)
	for frame in 740:
		await physics_frame
		if member.behavior == Tegu.Behavior.REPOSITION:
			break
	var settled := member.behavior == Tegu.Behavior.REPOSITION
	check(settled, "flank member reaches shelter or stops where blocked")
	if not settled:
		print(member.debug_text(), " position=", member.global_position, " path=", member._path)
		return
	if reveal_at_refuge:
		var bearing: Vector3 = (member.perception.last_seen_position - member.global_position).slide(Vector3.UP).normalized()
		aim_mother(member.global_position, 7.0, bearing)
		var surface_pose: Transform3D = guard.mother.global_transform
		surface_pose.origin.y = guard.map.water_plane.global_position.y
		guard.mother._motor.reset_main_at(surface_pose)
		for frame in 75:
			await physics_frame
			if member.behavior == Tegu.Behavior.EVADE:
				break
		var moved_refuge: bool = (member.behavior == Tegu.Behavior.EVADE
			and member.perception.visible_now and member.perception.target_confirmed and not member._path.is_empty())
		check(moved_refuge, "settled flank member selects a new refuge on confirmed sight")
		if not moved_refuge:
			print(member.debug_text(), " position=", member.global_position, " mother=", guard.mother.global_position)
			return
		aim_mother(center, 18.0, Vector3.BACK)
		for frame in 740:
			await physics_frame
			if member.behavior == Tegu.Behavior.REPOSITION:
				break
		check(member.behavior == Tegu.Behavior.REPOSITION, "flank member makes it to its second refuge")
		if member.behavior != Tegu.Behavior.REPOSITION:
			return
	var refuge := member.global_position
	var initial_distance := member._nest_distance(center)
	var resumed := false
	for frame in 400:
		await physics_frame
		if member.behavior == Tegu.Behavior.APPROACH and member._nest_distance(center) < initial_distance - 1.0:
			resumed = true
			print("FLANK RETURN ", member.enemy_id, " after ", frame + 1, " frames, refuge=", refuge,
				" now=", member.global_position)
			break
	check(resumed, "flank member physically closes on juveniles after shelter")
	if not resumed:
		print(member.debug_text(), " position=", member.global_position, " refuge=", refuge, " path=", member._path)


func verify_confirmed_side(front: Tegu, facing_mother: bool) -> void:
	var center: Vector3 = guard.tegu_pack.center()
	aim_mother(front.global_position, 7.0, (center - front.global_position).slide(Vector3.UP).normalized())
	if not facing_mother:
		var pose: Transform3D = guard.mother.global_transform
		pose.basis = pose.basis.rotated(Vector3.UP, PI)
		guard.mother._motor.reset_main_at(pose)
	for frame in 90:
		await physics_frame
		if front.perception.visible_now and front.perception.target_confirmed:
			var distance: float = (front.global_position - guard.mother.global_position).slide(Vector3.UP).length()
			print("FIRST CONFIRM front=", facing_mother, " distance=", distance,
				" behavior=", Tegu.Behavior.keys()[front.behavior])
			check(distance > front.effective_block_distance, "first confirmation occurs outside the old close range")
			check(front.behavior == (Tegu.Behavior.EVADE if facing_mother else Tegu.Behavior.APPROACH),
				"confirmed front sight stops approach while confirmed rear sight permits it")
			return
	check(false, "tegu genuinely sees and confirms the mother")


func verify_reacquire(front: Tegu) -> void:
	# Keep the fixture running while the other actors follow their actual routes.
	guard.life.tegu_damage = 0
	front.enemy_evaded.connect(func(): evaded += 1)
	var center: Vector3 = guard.tegu_pack.center()
	aim_mother(front.global_position, 2.1, (center - front.global_position).slide(Vector3.UP).normalized())
	for frame in 720:
		if evaded == 1 and front.behavior == Tegu.Behavior.APPROACH and not front._path.is_empty():
			break
		await physics_frame
	check(evaded == 1 and front.behavior == Tegu.Behavior.APPROACH, "same tegu physically completes evasion and selects a new approach")
	if evaded != 1 or front.behavior != Tegu.Behavior.APPROACH:
		print("RETURN APPROACH ", front.debug_text())
		return
	var front_position := front.global_position
	var heading := (-front.global_basis.z).slide(Vector3.UP).normalized()
	aim_mother(front_position, 7.0, heading)
	var defended: Transform3D = guard.mother.global_transform
	var facing_away := defended
	facing_away.basis = facing_away.basis.rotated(Vector3.UP, PI)
	guard.mother._motor.reset_main_at(facing_away)
	await frames(5)
	check(evaded == 1, "view of the mother's blind side does not force a second evasion")
	guard.mother._motor.reset_main_at(defended)
	var cover := cover_between(front.global_position, guard.mother.global_position)
	await frames(5)
	check(evaded == 1 and not front.perception.visible_now, "solid cover blocks the returning tegu's fresh observation")
	cover.queue_free()
	var confirmed_range := -1.0
	var visible_frames := 0
	for frame in 30:
		await physics_frame
		if front.perception.visible_now:
			visible_frames += 1
		if evaded == 2:
			confirmed_range = (front.global_position - guard.mother.global_position).slide(Vector3.UP).length()
			break
	print("REACQUIRE ", front.debug_text(), " visible_frames=", visible_frames,
		" range=", confirmed_range, " evades=", evaded, " previously_at=", front_position)
	check(visible_frames > 0 or evaded == 2, "reapproaching tegu has a fresh line of sight")
	check(evaded == 2 and confirmed_range > front.effective_block_distance,
		"reapproaching tegu evades again on a freshly seen guarded approach")
	if evaded != 2:
		return
	var at_turn := front.global_position
	await frames(120)
	check(front.global_position.distance_to(at_turn) > 0.5 and guard.alarm.source_count(Alarm.TEGU) == 3,
		"second evasion actually travels while the pack and alarm remain active")


func _sample_motion(members: Array[Tegu], front_id: int, front_escape: Dictionary) -> void:
	for member in members:
		if not is_instance_valid(member):
			continue
		var id := member.get_instance_id()
		var current := member.global_position
		var previous: Vector3 = _last_positions.get(id, current)
		_last_positions[id] = current
		var speed := (current - previous).slide(Vector3.UP).length() * Engine.physics_ticks_per_second
		if speed > _peak_speed:
			_peak_speed = speed
			_peak_speed_context = "%s %s %s %s" % [member.enemy_id, Tegu.Behavior.keys()[member.behavior],
				member.body.state.locomotion if member.body != null else &"", current]
		if member.behavior == Tegu.Behavior.EVADE:
			_peak_evasion = maxf(_peak_evasion, speed)
		elif member.behavior == Tegu.Behavior.FLEE:
			_peak_withdrawal = maxf(_peak_withdrawal, speed)
		if member.behavior in [Tegu.Behavior.EVADE, Tegu.Behavior.FLEE] and member.body != null:
			_peak_escape_turn = maxf(_peak_escape_turn, absf(member.body.motor.angular_velocity_radps))
		if id == front_id:
			_sample_front_escape(member, front_escape)


func _sample_front_escape(member: Tegu, sample: Dictionary) -> void:
	if member.behavior != Tegu.Behavior.EVADE:
		if not sample.is_empty():
			sample.finished = true
		return
	if sample.get("finished", false):
		return
	if sample.is_empty():
		var threat: Vector3 = member.perception.last_seen_position
		sample.merge({"threat": threat, "start_distance": (member.global_position - threat).slide(Vector3.UP).length(),
			"max_added_distance": 0.0, "frames": 0, "frames_to_two_meters": -1})
	var offset: Vector3 = member.global_position - sample.threat
	var extra: float = offset.slide(Vector3.UP).length() - sample.start_distance
	sample.max_added_distance = maxf(sample.max_added_distance, extra)
	if extra >= 2.0 and sample.frames_to_two_meters < 0:
		sample.frames_to_two_meters = sample.frames
	sample.frames += 1


func keyboard_bite(target: Tegu) -> void:
	if not is_instance_valid(target) or not guard.life.active:
		return
	var reactions: Array = []
	var releases: Array = []
	guard.bite_reactions.reaction_started.connect(func(event): reactions.append(event))
	guard.bite_reactions.reaction_released.connect(func(event): releases.append(event))
	aim_mother(target.global_position, 4.0, target.global_basis.z)
	for frame in 60:
		await physics_frame
		if guard.bite.actor.state.locomotion in [&"Ground", &"Wade", &"SurfaceSwim"]:
			if guard.bite.actor.state.locomotion != &"SurfaceSwim" or guard.bite._driver.physical_water.water_weight >= 1.0:
				break
	var distance: float = (guard.mother.global_position - target.global_position).slide(Vector3.UP).length()
	print("ATTACK distance=", distance, " radius=", guard.combat.attack_radius,
		" medium=", guard.bite.actor.state.locomotion, " target medium=", target.body.state.locomotion)
	key(KEY_SPACE, true)
	await frames(2)
	key(KEY_SPACE, false)
	var hurt_seen := false
	var death_seen := false
	for frame in 100:
		if not is_instance_valid(target):
			break
		if target.body != null:
			var driver = target.body.get_node("AnimationDriver")
			hurt_seen = hurt_seen or driver.clock.alias in [&"hurt_L", &"hurt_R"]
			death_seen = death_seen or driver._base_name == "Dead"
		await physics_frame
	check(hurt_seen and death_seen, "confirmed Space contact drives P10 hurt and death animation")
	print("P11 reaction count=", reactions.size(), " releases=", releases.size())
	check(distance >= 4.0 and guard.combat.last_result.get("hits", 0) == 1, "visible snout accepts the forward four meter fixture")
	check(reactions.size() == 1 and releases.size() == 1, "guard confirmed contact drives one P11 reaction and release")


func main_rig_present(member: Tegu) -> bool:
	if member.body == null:
		return false
	var driver = member.body.get_node("AnimationDriver")
	return (driver.available and driver.loader.skeleton != null and member.body.is_visible_in_tree()
		and driver.loader.model.scale.is_equal_approx(Vector3.ONE * TeguSetup.MAIN_VISUAL_SCALE)
		and not member.get_node("VisualRoot").visible and member.body.has_node("MotherBiteTarget"))


func cover_between(from: Vector3, to: Vector3) -> StaticBody3D:
	var wall := StaticBody3D.new()
	wall.collision_layer = 5
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.24, 1.5, 0.24)
	collider.shape = box
	wall.add_child(collider)
	guard.add_child(wall)
	wall.global_position = from.lerp(to, 0.5)
	return wall


func aim_mother(point: Vector3, distance: float, offset := Vector3.BACK) -> void:
	var pose: Transform3D = guard.mother.global_transform
	if distance > 0.0:
		pose.origin.x = point.x + offset.x * distance
		pose.origin.z = point.z + offset.z * distance
	var toward := point - pose.origin
	pose.basis = Basis(Vector3.UP, atan2(-toward.x, -toward.z))
	guard.mother._motor.reset_main_at(pose)


func hp() -> int:
	return guard.life.receiver_for(guard.map.juvenile_anchors()[0]).health.hp


func frames(count: int) -> void:
	for index in count:
		await physics_frame


func tap(code: Key) -> void:
	key(code, true)
	key(code, false)


func key(code: Key, pressed: bool, flush := true) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	if flush:
		Input.flush_buffered_events()


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL ", label)


func finish() -> void:
	print("G04 guard tegu: %d/%d passed" % [checks - failures, checks])
	unload_current_scene()
	quit(0 if failures == 0 else 1)
