extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")

var guard
var now := 0.0
var checks := 0
var failures := 0
var limits := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	await open_guard()
	await mixed_under_weak_alarm()
	await initialize_round()
	await cross_pack_during_respite()
	print("G08 pursuit tally and extra jaguar: %d/%d passed" % [checks - failures, checks])
	unload_current_scene()
	await process_frame
	quit(int(failures > 0))


func open_guard() -> void:
	check(change_scene_to_file(SCENE) == OK, "normal guard scene loads")
	await scene_changed
	await initialize_round()


func initialize_round() -> void:
	guard = current_scene
	guard.tegu_pack._spawn_rng.seed = 37
	guard.jaguar._spawn_sampler.rng.seed = 112
	guard.juvenile_group._rng.seed = 37
	guard.noise.movement_muted = true
	now = guard.encounter_clock._started_at
	guard.alarm.clock = func() -> float: return now
	limits = 0
	guard.feedback.guard_event_reported.connect(func(event, _quality):
		limits += int(event == &"pursuit_limit_reached"))
	await frames(12)
	tap(KEY_M)


func mixed_under_weak_alarm() -> void:
	tap(KEY_Y)
	await frames(3)
	var first_slot = guard.jaguar
	var cat: Node3D = first_slot.actor
	check(is_instance_valid(cat) and guard.pursuit_limit == 3, "Y fills the first slot and limit defaults to three")
	if not is_instance_valid(cat):
		return
	check(distance(first_slot.spawn_point) > first_slot.spawn_min_radius_m, "ordinary first spawn is far")
	var pack := await spawn_pack()
	if pack.size() != 3:
		return
	check(await hit_tegu(pack[0]), "confirmed first kill")
	check(guard.pursuit.tegu_kills == 0 and guard.tegu_pack.pursuit_targets().size() == 2,
		"first kill is exempt and the group withdraws")
	check(await hit_tegu(pack[1]), "confirmed first withdrawing kill")
	check(await hit_tegu(pack[2]), "confirmed second withdrawing kill")
	check(guard.pursuit.tegu_kills == 2 and not guard.pursuit.over_limit and first_slot.slots().size() == 1,
		"limit minus one preserves original rules")

	place_cat(cat, Vector3(-13.0, 0.0, 2.1), PI * 0.5)
	place_mother(Vector3(7.0, 0.0, 2.1), PI * 0.5)
	check(await begin_bite() and commit(cat), "ordinary accepted first leopard hit")
	check(first_slot.pursuit_target() == cat and guard.pursuit.jaguar_hits == 0,
		"hit that starts the leopard withdrawal is exempt")
	# Keep the real withdrawal on a long open leg while the mother separates and rearms it.
	check(await begin_bite(), "empty Space attack starts")
	await until(func(): return guard.combat.stage == guard.combat.Stage.READY, 100)
	check(guard.combat.last_result.get("hits", 0) == 0 and guard.pursuit.jaguar_hits == 0,
		"empty swing during withdrawal adds zero")
	check(first_slot.pursuit_target() == cat and cat.health.rearmed, "withdrawal remains active after separation and rearm")
	# Resolve any alarm raised during the earlier real pack and patrol steps.
	guard.alarm.report_disposition(cat, Alarm.Disposition.SAFE_RETREAT)
	await frames(2)
	now += guard.alarm.respite_remaining() + 0.01
	var weak := Node3D.new()
	guard.add_child(weak)
	guard.alarm.request_entry(weak, Alarm.TEGU)
	await frames(2)
	check(guard.alarm.species == Alarm.TEGU, "weak source is admitted before limit")
	place_cat(cat, Vector3(-13.0, 0.0, 2.1), PI * 0.5)
	check(await begin_bite() and commit(cat), "fresh accepted hit during leopard withdrawal")
	check(not commit(cat) and not cat.receive_attack({"attack_id": guard.combat.attack_id}), "duplicate and direct replay rejected")
	check(guard.pursuit.jaguar_hits == 1 and guard.pursuit.over_limit and limits == 1,
		"mixed species reach limit exactly once")
	await frames(2)
	check(first_slot.pending_near_count() == 1 and guard.alarm.species == Alarm.TEGU
		and first_slot.live_actors().is_empty(), "weak alarm defers near spawn and keeps mutual exclusion")
	var second_slot = first_slot.slots().back()
	second_slot._spawn_sampler.rng.seed = 112
	guard.alarm.report_disposition(weak, Alarm.Disposition.SAFE_RETREAT)
	guard.alarm._physics_process(0.0)
	var extra: Node3D = second_slot.actor
	check(is_instance_valid(extra) and first_slot.pending_near_count() == 0 and guard.alarm.respite_remaining() == 0.0,
		"first permitted resolution fills the reserved slot with no cooldown")
	if not is_instance_valid(extra):
		return
	check(distance(second_slot.spawn_point) <= second_slot.juvenile_detection_radius_m,
		"special spawn is already inside juvenile detection range")
	var opposite_x := -32.0 if extra.global_position.x >= 0.0 else 32.0
	place_mother(Vector3(opposite_x, 0.0, 2.1), PI * 0.5)
	check(await until(func(): return second_slot._tracking, 45), "extra leopard actually acquires the juveniles")
	tap(KEY_Y)
	await frames(4)
	var replacement: Node3D = first_slot.actor
	check(is_instance_valid(replacement) and replacement != cat and first_slot.live_actors().size() == 2
		and distance(first_slot.spawn_point) > first_slot.spawn_min_radius_m, "ordinary replacement fills far and retains the extra")
	if is_instance_valid(replacement) and replacement != cat:
		await verify_dual(replacement, extra)
		await verify_overrun()
		await verify_extra_hit(replacement, extra)
		await verify_stacking()
	guard.request_restart()
	await scene_changed
	guard = current_scene
	check(guard.pursuit.tegu_kills == 0 and guard.pursuit.jaguar_hits == 0 and not guard.pursuit.over_limit
		and not guard.alarm._respite_disabled and guard.jaguar.slots().size() == 1, "R resets counts, sensing, respite and slots")


func cross_pack_during_respite() -> void:
	var pack := await spawn_pack()
	if pack.size() != 3:
		return
	check(await hit_tegu(pack[0]) and await hit_tegu(pack[1]) and await hit_tegu(pack[2]), "first pack yields two counted kills")
	pack = await spawn_pack()
	if pack.size() != 3:
		return
	check(await hit_tegu(pack[0]) and guard.pursuit.tegu_kills == 2, "new pack starts with its own exemption")
	var source := Node3D.new()
	guard.add_child(source)
	guard.alarm.request_entry(source, Alarm.JAGUAR)
	await frames(2)
	guard.alarm.report_disposition(source, Alarm.Disposition.SAFE_RETREAT)
	await frames(2)
	check(guard.alarm.respite_remaining() > 0.0, "strong alarm starts the existing respite below limit")
	check(await hit_tegu(pack[1]), "second pack confirmed withdrawal kill")
	check(guard.pursuit.tegu_kills == 3 and guard.pursuit.over_limit and guard.alarm.respite_remaining() == 0.0,
		"cross-pack threshold cancels the active respite")
	await frames(2)
	var extra: Node3D = guard.jaguar.slots().back().actor
	check(is_instance_valid(extra), "extra spawns even when the original slot is empty")


func verify_dual(first: Node3D, second: Node3D) -> void:
	var alarm = guard.alarm
	var center: Vector3 = guard.tegu_pack.center()
	place_mother(Vector3(-12.0, 0.0, 2.1), PI * 0.5)
	place_cat(first, Vector3(-15.0, 0.0, 2.1), -PI * 0.5)
	place_cat(second, Vector3(-14.6, 0.0, 3.0), PI * 0.5)
	first.perception.observe(first, guard.mother, 1.0 / 60.0)
	second.perception.observe(second, guard.mother, 1.0 / 60.0)
	check(first.perception.visible_now and not second.perception.visible_now, "each leopard samples its own line of sight")
	guard.splash._release()
	check(first.encounter.disruption.active and second.encounter.disruption.active, "one splash independently reaches both leopards")
	for cat in [first, second]:
		cat.encounter.disruption.reset()
		cat.perception.reset()
		cat._noises.clear()
	place_mother(Vector3(23.0, 0.0, 2.1), PI * 0.5)
	place_cat(first, center + Vector3(-10.0, 0.0, 0.0), PI * 0.5)
	place_cat(second, center + Vector3(-8.0, 0.0, 2.0), PI * 0.5)
	check(guard.splash.targets.has(first) and guard.splash.targets.has(second), "both actors register for splash")
	await until(func(): return alarm.source_count(Alarm.JAGUAR) == 2, 90)
	check(alarm.source_count(Alarm.JAGUAR) == 2, "real dual detection raises two strong sources")
	guard.noise.emit_splash(center, 100.0, guard.mother.get_instance_id())
	check(not first._noises.is_empty() and not second._noises.is_empty(), "both independently receive emitted noise")
	var first_slot = guard.jaguar
	var second_slot = first_slot.slots().back()
	first_slot._on_stealth_hit(1)
	place_cat(first, center + Vector3(-38.0, 0.0, 0.0), PI * 0.5)
	await frames(3)
	check(not alarm.has_source(first) and alarm.has_source(second) and alarm.species == Alarm.JAGUAR,
		"one retreat leaves the other threat and warning active")
	alarm.report_disposition(second, Alarm.Disposition.SAFE_RETREAT)
	place_cat(second, center + Vector3(-40.0, 0.0, 0.0), PI * 0.5)
	await frames(2)
	check(alarm.respite_remaining() == 0.0, "subsequent strong warning never starts cooldown")
	var queries := []
	guard.sortie.query_patrol = func():
		queries.append(now)
		return first
	guard.pursuit._locked_until = now + 1.0
	await frames(2)
	now += 1.0
	await frames(3)
	check(queries.is_empty() and not guard.pursuit.is_locked() and not is_instance_valid(guard.sortie.candidate),
		"sensing remains disabled after timed healing lock expires")
	check(second_slot.actor == second and second.health.stealth_hit_count == 0,
		"the extra retains its own unwounded health")


func verify_overrun() -> void:
	var pack := await spawn_pack()
	if pack.size() != 3:
		return
	check(await hit_tegu(pack[0]) and await hit_tegu(pack[1]), "later pack still counts after crossing")
	tap(KEY_Y)
	await frames(3)
	check(guard.pursuit.tegu_kills == 3 and guard.pursuit.jaguar_hits == 1 and limits == 1
		and guard.jaguar.slots().size() == 2 and guard.jaguar.live_actors().size() == 2,
		"overrun does not repeat consequence or create a third slot")


func verify_extra_hit(first: Node3D, extra: Node3D) -> void:
	var first_wounds: int = first.health.stealth_hit_count
	place_cat(extra, Vector3(-13.0, 0.0, 2.1), PI * 0.5)
	place_mother(Vector3(7.0, 0.0, 2.1), PI * 0.5)
	extra.perception.reset()
	check(await begin_bite() and commit(extra), "extra leopard accepts contact through its own receiver")
	check(extra.health.stealth_hit_count == 1 and first.health.stealth_hit_count == first_wounds
		and guard.pursuit.jaguar_hits == 1, "injury affects only the attacked leopard and starts its own retreat")


func verify_stacking() -> void:
	var encounter = guard.jaguar
	var alarm = guard.alarm
	var center: Vector3 = guard.tegu_pack.center()
	for slot in encounter.slots():
		alarm.report_disposition(slot.actor, Alarm.Disposition.SAFE_RETREAT)
		place_cat(slot.actor, center + Vector3(-40.0, 0.0, float(slot._slot_number)), PI * 0.5)
	await frames(2)
	var weak := Node3D.new()
	guard.add_child(weak)
	alarm.request_entry(weak, Alarm.TEGU)
	await frames(2)
	check(alarm.has_source(weak), "weak warning holds later near arrivals")
	var expected_caps := [2, 3, 3, 3, 4, 4, 4, 5, 5, 5, 5]
	for index in expected_caps.size():
		var total := index + 5
		# Hold the warning open while reproducing confirmed outcomes at the production tally boundary.
		guard.pursuit.confirm_tegu_kill()
		var cap: int = expected_caps[index]
		check(guard.pursuit.tegu_kills + guard.pursuit.jaguar_hits == total
			and encounter.slots().size() == cap and encounter.pending_near_count() == cap - 2
			and encounter.live_actors().size() == 2 and limits == 1,
			"count %d reserves capacity %d without entering a weak warning" % [total, cap])
	var slots: Array = encounter.slots()
	if slots.size() != 5:
		return
	for slot in slots.slice(2):
		slot._spawn_sampler.rng.seed = 112
	for member in guard.tegu_pack.members:
		alarm.report_disposition(member, Alarm.Disposition.SAFE_RETREAT)
	alarm.report_disposition(weak, Alarm.Disposition.SAFE_RETREAT)
	alarm._physics_process(0.0)
	check(encounter.pending_near_count() == 0 and encounter.live_actors().size() == 5,
		"the first permitted frame fills all three queued slots once")
	for slot in slots.slice(2):
		check(distance(slot.spawn_point) <= slot.juvenile_detection_radius_m,
			"slot %d spawns inside detection range" % slot._slot_number)
		for peer in slots.slice(2, slot._slot_number - 1):
			check((slot.spawn_point - peer.spawn_point).slide(Vector3.UP).length() > slot._swim_hull.radius * 2.0,
				"new slot %d is clear of slot %d" % [slot._slot_number, peer._slot_number])
	var actors: Array[Node3D] = encounter.live_actors()
	await frames(4)
	check(encounter.live_actors() == actors and not encounter.request_spawn(),
		"later frames and Y cannot create a sixth actor")
	var last = slots.back()
	var old_actor: Node3D = last.actor
	old_actor.active_in_level = false
	last._on_killed()
	tap(KEY_Y)
	await frames(3)
	check(last.actor != old_actor and encounter.live_actors().size() == 5
		and distance(last.spawn_point) > last.spawn_min_radius_m, "last slot replaces far after its first near arrival")


func spawn_pack() -> Array:
	await until(func(): return not guard.tegu_pack.occupied(), 150)
	tap(KEY_N)
	await until(func(): return guard.tegu_pack.members.size() == 3, 30)
	check(guard.tegu_pack.members.size() == 3, "N admits three production tegus")
	return guard.tegu_pack.members.duplicate()


func hit_tegu(target: Node3D) -> bool:
	if not is_instance_valid(target) or not await begin_bite() or not commit(target):
		return false
	if not until_death_ready(target):
		await until(func(): return until_death_ready(target), 140)
	if is_instance_valid(target) and target.death_confirmed:
		var before: int = guard.pursuit.tegu_kills
		guard.tegu_pack.confirm_death(target)
		check(guard.pursuit.tegu_kills == before, "repeat death notification is ignored")
		return true
	return not is_instance_valid(target)


func until_death_ready(target: Node3D) -> bool:
	return not is_instance_valid(target) or target.death_confirmed


func begin_bite() -> bool:
	await until(func(): return guard.combat.stage == guard.combat.Stage.READY \
		and guard.bite._driver.clock.alias == &"", 120)
	var id: int = guard.combat.attack_id
	tap(KEY_SPACE)
	return await until(func(): return guard.combat.attack_id > id, 50)


func commit(target: Node3D) -> bool:
	# Fixture supplies contact geometry. Resolver commit and target health perform all eligibility checks.
	var source: Node3D = guard.bite.actor
	return guard.combat._commit_contact(target, source, {
		"attack_id": guard.combat.attack_id, "attacker_id": source.get_instance_id(),
		"world_position": source.global_position, "hit_position": target.global_position,
		"strength": 1.0, "grade": "normal"})


func place_cat(cat: Node3D, point: Vector3, yaw: float) -> void:
	var body: AnimalActor = cat.main_motor.body
	point.y = body.global_position.y
	body.motor.reset_pose(body, Transform3D(Basis(Vector3.UP, yaw), point))
	cat.motion.sync_proxy()


func place_mother(point: Vector3, yaw: float) -> void:
	var motor = guard.mother._motor
	point.y = motor._water_probe.settings.float_center_y(guard.map.water_plane.global_position.y, motor.body.profile.body_size_m.y)
	motor.reset_main_at(Transform3D(Basis(Vector3.UP, yaw), point))


func distance(point: Vector3) -> float:
	return (point - guard.tegu_pack.center()).slide(Vector3.UP).length()


func until(condition: Callable, maximum: int) -> bool:
	for frame in maximum:
		if condition.call():
			return true
		await physics_frame
	return condition.call()


func frames(count: int) -> void:
	for frame in count:
		await physics_frame


func tap(code: Key) -> void:
	for down in [true, false]:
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
