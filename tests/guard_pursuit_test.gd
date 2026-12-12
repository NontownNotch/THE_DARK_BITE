extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Tegu = preload("res://scripts/guard_loop/guard_tegu.gd")
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const TICK := 1.0 / 60.0
const SWIM_LANE_Z := 2.1

var guard
var now := 0.0
var checks := 0
var failures := 0
var returns := 0
var reunions := 0
var sense_queries := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	await open_guard()
	await tegu_chase()
	await open_guard()
	await jaguar_chase()
	print("G07 chase, return and lockout: %d/%d passed" % [checks - failures, checks])
	unload_current_scene()
	await process_frame
	quit(int(failures > 0))


func open_guard() -> void:
	check(change_scene_to_file(SCENE) == OK, "normal guard entry loads")
	await scene_changed
	guard = current_scene
	guard.juvenile_group._rng.seed = 37
	guard.jaguar._spawn_sampler.rng.seed = 112
	guard.tegu_pack._spawn_rng.seed = 37
	now = guard.encounter_clock._started_at
	guard.alarm.clock = func() -> float: return now
	guard.noise.movement_muted = true
	returns = 0
	reunions = 0
	guard.feedback.guard_event_reported.connect(func(event, _quality):
		returns += int(event == &"forced_return")
		reunions += int(event == &"reunion"))
	await frames(12)
	tap(KEY_M)


func tegu_chase() -> void:
	tap(KEY_N)
	await frames(4)
	var pack = guard.tegu_pack
	check(pack.members.size() == 3, "N admits the real group")
	if pack.members.size() != 3:
		return
	var survivors: Array = pack.members.duplicate()
	var first: Tegu = survivors.pop_front()
	var target: Tegu = survivors[0]
	await forward_for(12)
	check(guard.pursuit.elapsed == 0.0 and pack.pursuit_targets().is_empty(), "no chase before the first kill")
	# Reproduce the confirmed kill at the same boundary as the combat receiver.
	pack.confirm_death(first)
	pack._remove(first)
	move_tegu(target, -24.5, SWIM_LANE_Z)
	move_tegu(survivors[1], 18.0, 2.0)
	check(pack.pursuit_targets().has(target), "first kill exposes live withdrawing peers")
	check(guard.pursuit_seconds == 4.0, "normal entry loads the four-second pursuit time")
	place_mother(-12.0, SWIM_LANE_Z, 0.0)
	await forward_for(12)
	check(guard.pursuit.elapsed == 0.0, "parallel movement past withdrawing tegu is excluded")
	place_mother(-12.0, SWIM_LANE_Z, PI * 0.5)
	await frames(5)
	check(guard.pursuit.elapsed == 0.0, "stationary mother does not accumulate")
	await forward_for(84)
	check(is_equal_approx(guard.pursuit.elapsed, 1.4) and returns == 0,
		"1.4 seconds of aligned keyboard pursuit leaves the mother under player intent")
	await frames(1)
	check(guard.pursuit.elapsed == 0.0 and returns == 0, "one released tick breaks continuity")
	place_mother(-12.0, SWIM_LANE_Z, PI * 0.5)
	guard.life.receiver_for(guard.mother).health.hp = 6
	var juvenile: Node3D = guard.map.juvenile_anchors()[0]
	guard.life.receiver_for(juvenile).health.hp = 2
	guard.alarm.request_entry(target, Alarm.TEGU)
	await frames(2)
	guard.alarm.report_disposition(target, Alarm.Disposition.SAFE_RETREAT)
	await frames(2)
	check(guard._reunion_pending, "resolved alarm owes a reunion")
	var chase_frames := roundi(guard.pursuit_seconds / TICK)
	# Give the four-second timing check enough room in the same water lane.
	Input.action_press("intent_forward", 0.3)
	await frames(chase_frames - 1)
	check(returns == 0 and is_equal_approx(guard.pursuit.elapsed, (chase_frames - 1) * TICK),
		"one physical tick before threshold is still player movement")
	await frames(1)
	check(returns == 1 and guard.mother.returning and guard.pursuit.is_locked(), "tegu triggers one forced return on threshold")
	tap(KEY_SPACE)
	tap(KEY_Q)
	var bite_id: int = guard.combat.attack_id
	await frames(12)
	check(guard.mother.returning and returns == 1 and not guard.splash.pending and guard.combat.attack_id == bite_id,
		"return owns movement and rejects new attacks and splash windup")
	Input.action_release("intent_forward")
	var original: Vector3 = guard.tegu_pack.center()
	guard.juvenile_group._place_formation(original + Vector3(-5.0, 0.0, -4.5))
	check(await until(func(): return not guard.mother.returning, 720), "return navigation terminates")
	check(guard.juvenile_group.is_mother_near(guard.reunion_radius_m)
		and (guard.mother.global_position - original).slide(Vector3.UP).length() > guard.reunion_radius_m,
		"mother reaches the moved juveniles, clear of the original reunion radius")
	check(guard.pursuit.is_locked() and guard._reunion_pending and reunions == 0
		and guard.life.receiver_for(guard.mother).health.hp == 6 and guard.life.receiver_for(juvenile).health.hp == 2
		and not guard.life.heal(guard.mother, 1), "arrival retains both missing health pools and the owed reunion")
	sense_queries = 0
	guard.sortie.query_patrol = func():
		sense_queries += 1
		return guard.jaguar.sense_patrol()
	tap(KEY_Y)
	await frames(3)
	var deadline: float = guard.pursuit._locked_until
	now = deadline - TICK
	await frames(1)
	check(guard.pursuit.is_locked() and sense_queries == 0 and reunions == 0, "one tick before expiry keeps both gates shut")
	now = deadline
	await frames(2)
	check(not guard.pursuit.is_locked() and sense_queries > 0 and guard.sortie.candidate == guard.jaguar.actor,
		"on expiry, standing still queries the real patrol")
	check(reunions == 1 and guard.life.receiver_for(guard.mother).health.hp == 9
		and guard.life.receiver_for(juvenile).health.hp == 3, "on expiry, safety and proximity repay the reunion once")
	await frames(4)
	check(returns == 1 and reunions == 1 and not guard._reunion_pending, "extra frames neither repeat return nor heal")


func jaguar_chase() -> void:
	tap(KEY_Y)
	await frames(4)
	var leopard: Node3D = guard.jaguar.actor
	check(is_instance_valid(leopard), "Y spawns a real jaguar")
	if not is_instance_valid(leopard):
		return
	check(guard.jaguar.pursuit_target() == null, "patrol is ineligible")
	var motor = leopard.main_motor
	motor.body.motor.reset_pose(motor.body, Transform3D(Basis(Vector3.UP, PI * 0.5),
		Vector3(-20.0, motor.body.global_position.y, SWIM_LANE_Z)))
	leopard.motion.sync_proxy()
	# The first-hit handler starts the real withdrawal, including its route.
	guard.jaguar._on_stealth_hit(1)
	place_mother(-12.0, SWIM_LANE_Z, PI * 0.5)
	await forward_for(24)
	check(guard.jaguar.pursuit_target() == leopard and guard.pursuit.elapsed > 0.0, "retreating jaguar counts")
	await frames(1)
	check(returns == 0 and not guard.pursuit.is_locked(), "short jaguar chase leaves recovery available")
	var mother_health = guard.life.receiver_for(guard.mother).health
	mother_health.hp = 6
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.JAGUAR)
	await frames(2)
	guard.alarm.report_disposition(source, Alarm.Disposition.SAFE_RETREAT)
	await frames(2)
	var center: Vector3 = guard.tegu_pack.center()
	place_mother(center.x, center.z, 0.0)
	await frames(2)
	check(reunions == 1 and mother_health.hp == 9 and not guard.life.healing_blocked,
		"ordinary safe return pays the owed reunion without a lockout")
	place_mother(-12.0, SWIM_LANE_Z, PI * 0.5)
	Input.action_press("intent_forward", 0.3)
	await frames(roundi(guard.pursuit_seconds / TICK) + 2)
	Input.action_release("intent_forward")
	check(returns == 1 and guard.pursuit.is_locked(), "jaguar crosses the same physical chase threshold")
	guard.request_restart()
	await scene_changed
	guard = current_scene
	await frames(3)
	check(not guard.mother.returning and not guard.pursuit.is_locked() and guard.pursuit.elapsed == 0.0
		and not guard.life.healing_blocked and not guard.sortie.sensing_disabled, "R resets the round and both gates")


func move_tegu(target: Tegu, x: float, z: float) -> void:
	target.flee_speed = 0.0
	target.body.global_position = Vector3(x, target.body.global_position.y, z)
	target.sync_pose()


func place_mother(x: float, z: float, yaw: float) -> void:
	var motor = guard.mother._motor
	var y: float = motor._water_probe.settings.float_center_y(guard.map.water_plane.global_position.y,
		motor.body.profile.body_size_m.y)
	motor.reset_main_at(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, z)))


func forward_for(count: int) -> void:
	set_key(KEY_W, true)
	await frames(count)
	set_key(KEY_W, false)


func frames(count: int) -> void:
	for index in count:
		await physics_frame


func until(predicate: Callable, limit: int) -> bool:
	for index in limit:
		await physics_frame
		if predicate.call():
			return true
	return false


func tap(code: Key) -> void:
	set_key(code, true)
	set_key(code, false)


func set_key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL ", label)
