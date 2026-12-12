extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const DT := 1.0 / 60.0
const FAR_APPROACH_FRAMES := 2200
const FAR_WARNING_FRAMES := 2900
const TERRAIN_APPROACH_FRAMES := 7200

var guard
var jaguar
var checks := 0
var failures := 0
var events: Array = []
var elapsed := 0.0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if "--g05-ranges" in args:
		await verify_ranges()
		print("G05 jaguar ranges: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-far-spawns" in args:
		await verify_far_spawns()
		print("G05 far spawns: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-teleport-alarm" in args:
		await verify_teleport_alarm()
		print("G05 teleport alarm: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-terrain" in args:
		await verify_terrain_approach()
		print("G05 terrain approach: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-juvenile-pause" in args:
		await verify_juvenile_pause()
		print("G05 juvenile pause: %d/%d passed" % [checks - failures, checks])
		unload_current_scene()
		await process_frame
		quit(int(failures > 0))
		return
	if "--g05-immediate-last-seen" in args:
		await verify_immediate_last_seen()
		print("G05 immediate last seen: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-splash-search-stall" in args:
		await verify_splash_search_stall()
		print("G05 splash search stall: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-f1-status" in args:
		await verify_f1_status()
		print("G05 F1 status: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-mother-priority" in args:
		await verify_mother_priority()
		print("G05 mother priority: %d/%d passed" % [checks - failures, checks])
		quit(int(failures > 0))
		return
	if "--g05-shore" in args:
		await verify_shore_routes()
		print("G05 shore routes: %d/%d passed" % [checks - failures, checks])
		unload_current_scene()
		await process_frame
		quit(int(failures > 0))
		return
	if "--g05-retreat-ring" in args:
		await verify_retreat_by_ring()
		print("G05 retreat by ring: %d/%d passed" % [checks - failures, checks])
		unload_current_scene()
		await process_frame
		quit(int(failures > 0))
		return
	if "--g05-alarm-boundary" in args:
		await verify_alarm_boundary()
		print("G05 alarm boundary: %d/%d passed" % [checks - failures, checks])
		unload_current_scene()
		await process_frame
		quit(int(failures > 0))
		return
	await open_guard(false)
	tap(KEY_Y)
	await until(func(): return false, 12)
	check(guard.guard_status().jaguar == 0, "quiet startup and Y with the menu closed leave the map empty")
	tap(KEY_M)
	tap(KEY_Y)
	tap(KEY_Y)
	check(await until(func(): return is_instance_valid(guard.jaguar.actor), 15), "M then Y spawns a real leopard")
	jaguar = guard.jaguar.actor
	var original_id: int = jaguar.get_instance_id()
	tap(KEY_Y)
	await physics_frame
	await physics_frame
	check(guard.guard_status().jaguar == 1 and guard.jaguar.actor.get_instance_id() == original_id,
		"repeated Y leaves the existing leopard in place")
	var first_position: Vector3 = jaguar.global_position
	check(distance() > guard.jaguar.spawn_min_radius_m, "one live leopard spawns outside the minimum")
	check(await until(func(): return jaguar.encounter.state == "APPROACH_JUVENILES", FAR_APPROACH_FRAMES), "patrol turns toward juveniles")
	check(guard.alarm.species == &"" and distance() <= guard.jaguar.juvenile_detection_radius_m
		and distance() > guard.tegu_pack.danger_radius()
		and first_position.distance_to(jaguar.global_position) > 1.0, "real patrol movement and approach precede warning")
	var motor = jaguar.main_motor
	var driver = motor._driver
	check(driver.base.get_current_node() == &"SurfaceSwim" and driver.swim_phase > 0.0,
		"natural patrol samples the native swim cycle")
	check(is_equal_approx(driver.loader.model.position.y, -motor.body.profile.body_size_m.y * 0.5),
		"guard swim model retains its fitted waterline")
	check(await until(func(): return guard.alarm.species == Alarm.JAGUAR, 640), "strong warning after approach")
	check(distance() <= guard.tegu_pack.danger_radius() and juvenile_hp() == 3, "real boundary crossing is harmless")
	check(not guard.tegu_pack.can_request_spawn(), "strong warning blocks N admission")
	place_mother(Vector3(33, guard.mother.global_position.y, 5), Vector3.ZERO)
	check(await until(func(): return jaguar.encounter.state == "ATTACK_JUVENILE", 1600), "leopard reaches juvenile windup")
	check(juvenile_hp() == 3, "juvenile windup is harmless")
	check(driver.tree.get("parameters/EncounterSwimBite/blend_amount") > 0.0
		and is_zero_approx(driver.tree.get("parameters/EncounterLandBite/blend_amount")),
		"juvenile windup uses the swim bite layer")
	check(await until(func(): return not guard.life.active, 90), "uninterrupted real juvenile contact applies 3")
	check(juvenile_hp() == 0 and mother_hp() == 9, "only contacted juvenile group loses life")

	await open_guard()
	check(await until(func(): return guard.alarm.species == Alarm.JAGUAR, FAR_WARNING_FRAMES), "second run reaches strong warning")
	place_mother(Vector3(33, guard.mother.global_position.y, 5), Vector3.ZERO)
	check(await until(func(): return distance() < jaguar.attack.attack_radius + 1.5, 1400), "leopard nears the juveniles")
	var reveal: Vector3 = jaguar.global_position - jaguar.global_basis.z * (jaguar.attack.attack_radius + 0.2)
	place_mother(reveal, jaguar.global_position)
	check(await until(func(): return jaguar.perception.target_confirmed, 65), "raised exposure genuinely confirms mother")
	check(jaguar.encounter._engaged and guard.jaguar._juvenile_target == null and juvenile_hp() == 3,
		"mother priority leaves juvenile HP intact")
	var cover := add_cover(jaguar.global_position.lerp(guard.mother.global_position, 0.5))
	check(await until(func(): return jaguar.encounter.search.active, 240), "occluded mother is lost and searched for")
	cover.queue_free()

	await open_guard()
	await until(func(): return guard.alarm.species == Alarm.JAGUAR, FAR_WARNING_FRAMES)
	var id: int = jaguar.get_instance_id()
	var prior_spawn: Vector3 = guard.jaguar.spawn_point
	# The frontal contact fixture needs an open approach for the mother.
	place_leopard_in_open_water()
	await bite_from(4.2, false)
	check(jaguar.health.stealth_hit_count == 0 and guard.combat.last_result.get("reason") == "target_rejected",
		"real frontal contact rejected")
	var hurt: Array[Dictionary] = []
	jaguar.stealth_hit_received.connect(func(_count):
		var animation = jaguar.main_motor._driver
		hurt.append({"base": animation.base.get_current_node(), "action": animation.clock.alias,
			"local_hurt": animation.light_hurt_time_s >= 0.0}))
	place_leopard_in_open_water(-13.0)
	await bite_from(3.0, true)
	check(jaguar.health.stealth_hit_count == 1, "real keyboard rear bite accepted")
	check(hurt == [{"base": &"SurfaceSwim", "action": &"", "local_hurt": true}],
		"real water bite keeps swim base and applies only the local hurt layer")
	check(not jaguar.receive_attack({"attack_id": guard.combat.attack_id}), "stale contact cannot add a hit")
	place_mother(Vector3(10, guard.mother.global_position.y, 7), Vector3.ZERO)
	check(await until(func(): return events.size() == 1, 4500), "in-ring first hit reaches far destination")
	check(distance() > guard.jaguar.spawn_min_radius_m, "safe retreat clears the 36 m boundary")
	check(events == [[id, Alarm.Disposition.SAFE_RETREAT, true]], "same living ID reports safe retreat")
	check(await until(func(): return jaguar.encounter.state == "GUARD_PATROL", 90), "same leopard resumes patrol")
	check(jaguar.health.stealth_hit_count == 1 and jaguar.health.rearmed, "injury retained and rearmed only after separation")
	place_leopard_in_open_water(-19.0)
	await bite_from(3.0, true)
	check(events.size() == 2 and events.back() == [id, Alarm.Disposition.DEAD, false], "second eligible bite reports death")
	await physics_frame
	await physics_frame
	check(not jaguar.active_in_level and guard.jaguar.actor == jaguar,
		"the automatic delay keeps the fallen leopard in place")
	elapsed += guard.alarm.respite_remaining() + DT
	await physics_frame
	check(guard.jaguar.actor == jaguar, "respite ending does not shorten the automatic delay")
	elapsed = maxf(elapsed, guard.jaguar._replacement_at)
	check(await until(func(): return guard.guard_status().jaguar == 1, 15), "defeat delay automatically admits a replacement")
	check(guard.jaguar.actor.get_instance_id() != id and guard.jaguar.actor.health.stealth_hit_count == 0,
		"replacement has a fresh identity and no injuries")
	check(not guard.jaguar.spawn_point.is_equal_approx(prior_spawn), "same round resamples after defeat")

	await open_guard()
	id = jaguar.get_instance_id()
	check(await until(func(): return guard.sortie.candidate == jaguar, 10), "stationary query offers the actual patrol leopard")
	var front: Vector3 = jaguar.global_position - jaguar.global_basis.z * 3.2
	place_mother(front, jaguar.global_position)
	check(await until(func(): return jaguar.perception.target_confirmed, 65), "selected patrol leopard can detect mother")
	tap(KEY_Q)
	check(await until(func(): return jaguar.encounter.disruption.active, 55), "keyboard Q in water blinds the actual leopard")
	check(jaguar.perception.visual_interference > 0 and not jaguar.perception.target_confirmed,
		"visual interference clears current visual confirmation")
	place_mother(Vector3(28, guard.mother.global_position.y, 5), Vector3.ZERO)
	check(await until(func(): return not jaguar.encounter.disruption.active and not jaguar.perception.visible_now, 420),
		"mother escapes visibility after water splash")

	# Reuse the proven open-water contact approach to isolate the exit outcome.
	await open_guard()
	id = jaguar.get_instance_id()
	await until(func(): return guard.alarm.species == Alarm.JAGUAR, FAR_WARNING_FRAMES)
	place_leopard_in_open_water(-19.0)
	await bite_from(3.0, true)
	check(jaguar.health.stealth_hit_count == 1, "outside first rear bite is accepted")
	place_mother(Vector3(17, guard.mother.global_position.y, 6), Vector3.ZERO)
	check(await until(func(): return events.size() == 1, 4500), "active leopard walks its reachable exit")
	if events.is_empty():
		print("G05 missing exit: position ", jaguar.global_position, " destination ", guard.jaguar._destination,
			" native rejection ", jaguar.main_motor.body.motor.last_rejection)
	check(events == [[id, Alarm.Disposition.LEFT_MAP, true]], "leopard is alive at the exit")
	await physics_frame
	check(not is_instance_valid(jaguar), "leopard absent after leaving")
	var automatic_due: float = guard.jaguar._replacement_at
	tap(KEY_Y)
	check(await until(func(): return guard.guard_status().jaguar == 1, 15) and not guard.jaguar.active_hunt,
		"Y admits a fresh leopard after live exit and clears active hunt")
	check(elapsed < automatic_due, "Y replaces the live exit before its automatic deadline")
	print("G05 guard jaguar: %d/%d passed" % [checks - failures, checks])
	quit(int(failures > 0))


func verify_ranges() -> void:
	await open_guard(false)
	var preview: Node3D = guard.get_node("GuardRangePreview")
	var ring: MeshInstance3D = preview.get_node("JaguarDetectionRange")
	var spawn_ring: MeshInstance3D = preview.get_node("JaguarSpawnMinimum")
	var marker: MeshInstance3D = preview.get_node("JaguarSpawnPoint")
	var mesh := ring.mesh as TorusMesh
	var label: Label3D = ring.get_node("RangeLabel")
	var radius: float = guard.jaguar.juvenile_detection_radius_m
	var minimum: float = guard.jaguar.spawn_min_radius_m
	var spawn_mesh := spawn_ring.mesh as TorusMesh
	check(not preview.visible and not preview.is_physics_processing(), "B overlay starts hidden and idle")
	tap(KEY_B)
	check(await until(func(): return marker.is_visible_in_tree(), 12), "B shows a reachable marker before Y")
	check(ring.is_visible_in_tree() and guard.guard_status().jaguar == 0
		and radius == 30.0 and is_equal_approx((mesh.inner_radius + mesh.outer_radius) * 0.5, radius)
		and label.text.ends_with("%.1f m" % radius), "detection ring and label match the gameplay radius")
	check(spawn_ring.is_visible_in_tree() and minimum == 36.0
		and is_equal_approx((spawn_mesh.inner_radius + spawn_mesh.outer_radius) * 0.5, minimum),
		"spawn ring draws the 36 m boundary independently")
	check((marker.global_position - guard.jaguar.center()).slide(Vector3.UP).length() > minimum,
		"the marker lies strictly outside the spawn boundary")
	var previous := ring.global_position
	guard.juvenile_group.set_alarm_frozen(true)
	for juvenile: Node3D in guard.map.juvenile_anchors():
		juvenile.global_position += Vector3.RIGHT
	await process_frame
	await process_frame
	check((ring.global_position - previous).slide(Vector3.UP).length() > 0.5
		and (ring.global_position - guard.jaguar.center()).slide(Vector3.UP).is_zero_approx(),
		"the circle follows the live juvenile group")
	guard.jaguar.spawn_min_radius_m = minimum * 4.0
	check(await until(func(): return not marker.is_visible_in_tree(), 12), "the marker clears when the map has no eligible area")
	check(is_equal_approx((spawn_mesh.inner_radius + spawn_mesh.outer_radius) * 0.5, minimum * 4.0),
		"the circle tracks the live spawn radius")
	tap(KEY_M)
	tap(KEY_Y)
	await until(func(): return false, 3)
	check(not is_instance_valid(guard.jaguar.actor) and not guard.jaguar.spawn_point.is_finite(),
		"Y finds no spawn where the overlay shows no marker")
	guard.jaguar.spawn_min_radius_m = minimum
	check(await until(func(): return marker.is_visible_in_tree(), 12), "eligible marker returns")
	var previewed_point := marker.global_position
	tap(KEY_Y)
	check(await until(func(): return is_instance_valid(guard.jaguar.actor), 15)
		and (guard.jaguar.spawn_point - previewed_point).slide(Vector3.UP).is_zero_approx(),
		"the real Y spawn projects to the marked point")
	tap(KEY_B)
	check(not ring.is_visible_in_tree() and not spawn_ring.is_visible_in_tree() and not marker.is_visible_in_tree()
		and not preview.is_physics_processing(),
		"B hides the jaguar overlay and stops its updates")


func verify_far_spawns() -> void:
	var used := PackedVector3Array()
	for seed_value in [112, 8, 1, 3]:
		await open_guard(false, seed_value)
		var center: Vector3 = guard.jaguar.center()
		var minimum: float = guard.jaguar.spawn_min_radius_m
		var sampler = guard.jaguar._spawn_sampler
		check(not sampler._outside(Vector3.RIGHT * minimum, Vector3.ZERO, minimum), "exactly 36 m is excluded")
		tap(KEY_M)
		tap(KEY_Y)
		check(await until(func(): return is_instance_valid(guard.jaguar.actor), 15), "normal Y recruits a sampled actor")
		jaguar = guard.jaguar.actor
		var spawn: Vector3 = guard.jaguar.spawn_point
		var radius := (spawn - center).slide(Vector3.UP).length()
		check(radius > minimum and not spawn in used and guard.map.surface_at(spawn).get("medium") == &"water",
			"spawn is distinct, in water and beyond 36 m")
		used.append(spawn)
		check(await until(func(): return (jaguar.global_position - spawn).slide(Vector3.UP).length() > 1.0, 240),
			"native leopard swims away from the sampled point")
		print("G05 far sample seed=", seed_value, " position=", spawn, " radius=", radius,
			" reached=", jaguar.global_position)
	check(used[0].x < -26.0 and used[1].x > 26.0 and used[2].z < -32.0,
		"normal start can draw the west basin, east basin and downstream")
	var downstream := Vector3(used[2].x, 0.22, used[2].z)
	for relocated: Vector3 in [Vector3(-31, 0.22, -8), Vector3(32, 0.22, -16), downstream]:
		await open_guard(false, 8)
		check(guard.map.surface_at(relocated).get("medium") == &"water", "relocated center is an actual water position")
		var shift: Vector3 = relocated - guard.jaguar.center()
		guard.juvenile_group.set_alarm_frozen(true)
		for juvenile: Node3D in guard.map.juvenile_anchors():
			juvenile.global_position += shift
		tap(KEY_B)
		var marker: MeshInstance3D = guard.get_node("GuardRangePreview/JaguarSpawnPoint")
		check(await until(func(): return marker.is_visible_in_tree(), 12), "B finds a valid region after juveniles relocate")
		var marked := marker.global_position
		tap(KEY_M)
		tap(KEY_Y)
		check(await until(func(): return is_instance_valid(guard.jaguar.actor), 15), "Y works after juveniles relocate")
		var spawn: Vector3 = guard.jaguar.spawn_point
		var distance_now: float = (spawn - guard.jaguar.center()).slide(Vector3.UP).length()
		check(distance_now > 36.0 and guard.map.surface_at(spawn).get("medium") == &"water"
			and (spawn - marked).slide(Vector3.UP).is_zero_approx(), "relocated Y uses valid previewed water beyond 36 m")
		print("G05 relocated center=", relocated, " point=", spawn, " radius=", distance_now)


func verify_teleport_alarm() -> void:
	await open_guard()
	if not is_instance_valid(jaguar):
		check(false, "Y spawns the real leopard")
		return
	await until(func(): return false, 30)
	var alarms: Array[StringName] = []
	guard.alarm.alarm_started.connect(func(species: StringName): alarms.append(species))
	check(distance() > guard.jaguar.juvenile_detection_radius_m and guard.alarm.species == &"",
		"real leopard patrols outside the juvenile circle")
	var front: Vector3 = -jaguar.global_basis.z.slide(Vector3.UP).normalized()
	var point: Vector3 = jaguar.global_position + front * 6.0
	place_mother(point, point + front)
	check(await until(func(): return jaguar.perception.target_confirmed and jaguar.encounter._engaged, 90),
		"leopard genuinely confirms the mother before relocation")
	check(guard.alarm.species == &"" and distance() > guard.tegu_pack.danger_radius(),
		"confirming the mother outside the warning circle is quiet")
	var button: Button = guard.get_node("PlaytestMenu").find_child("TeleportJuveniles", true, false)
	check(button.is_visible_in_tree() and not button.disabled, "normal playtest menu has the relocation button")
	button.pressed.emit()
	check(await until(func(): return guard.alarm.has_source(jaguar), 24),
		"relocation raises the strong alarm through the real leopard")
	check(distance() <= guard.tegu_pack.danger_radius() and guard.alarm.species == Alarm.JAGUAR,
		"strong alarm uses the current juvenile position")
	check(guard._outline.visible and guard.juvenile_group.is_alarm_frozen(),
		"the live alarm enables juvenile outlines and huddling")
	check(jaguar.encounter._engaged and guard.jaguar._juvenile_target == null and juvenile_hp() == 3,
		"the leopard keeps pursuing the mother and relocation alone does no damage")
	await until(func(): return false, 8)
	check(alarms == [Alarm.JAGUAR] and not guard.tegu_pack.can_request_spawn(),
		"strong alarm fires once and blocks tegu admission")


func verify_terrain_approach() -> void:
	for seed_value in [1, 3]:
		await open_guard(true, seed_value)
		if not is_instance_valid(jaguar):
			check(false, "Y spawns the real leopard for seed %d" % seed_value)
			continue
		check(distance() > guard.jaguar.spawn_min_radius_m, "spawn remains outside the radius for seed %d" % seed_value)
		var began := elapsed
		var approached := await until(func(): return jaguar.encounter.state == "APPROACH_JUVENILES", TERRAIN_APPROACH_FRAMES)
		check(approached and guard.alarm.species == &"", "leopard swims past the terrain and turns first for seed %d" % seed_value)
		if not approached:
			continue
		var warned := await until(func(): return guard.alarm.has_source(jaguar), 1800)
		check(warned and juvenile_hp() == 3, "leopard reaches strong warning before damage for seed %d" % seed_value)
		print("G05 terrain seed=", seed_value, " alarm=", warned, " elapsed_s=", elapsed - began, " gap_m=", distance())
		if not warned:
			continue
		# Keep the mother out of sight to isolate the remaining swim to the young.
		place_mother(Vector3(33, guard.mother.global_position.y, 5), Vector3.ZERO)
		check(await until(func(): return jaguar.encounter.state == "ATTACK_JUVENILE", 2000)
			and juvenile_hp() == 3, "leopard reaches the juveniles before biting for seed %d" % seed_value)
		check(await until(func(): return not guard.life.active, 90) and juvenile_hp() == 0 and mother_hp() == 9,
			"actual juvenile contact resolves for seed %d" % seed_value)


func verify_juvenile_pause() -> void:
	await open_guard()
	check(guard.jaguar.juvenile_attack_pause_seconds == 6.0, "the normal guard scene uses a six-second pause")
	guard.jaguar.juvenile_attack_pause_seconds = 1.0
	check(guard.jaguar.juvenile_attack_pause_seconds == 6.0, "a shorter override is clamped to six seconds")
	check(await until(func(): return guard.alarm.has_source(jaguar), FAR_WARNING_FRAMES), "real leopard raises strong alarm")
	place_mother(Vector3(33, guard.mother.global_position.y, 5), Vector3.ZERO)
	check(guard.unguarded_juvenile_attack_delay() == 5.0, "a mother more than eight meters away adds five seconds")
	var arrived := await until(func(): return jaguar.encounter.state == "PAUSE_BEFORE_JUVENILE_ATTACK", 1600)
	check(arrived and juvenile_hp() == 3 and jaguar.attack.stage == jaguar.attack.Stage.READY,
		"arrival at the juvenile starts a pause before the attack windup")
	if not arrived:
		return
	await until(func(): return false, 659)
	check(jaguar.attack.stage == jaguar.attack.Stage.READY and juvenile_hp() == 3,
		"an uninterrupted 659 frames cannot start an unguarded attack at 60 Hz")
	var target: Node3D = guard.jaguar._juvenile_pause_target
	if not is_instance_valid(target):
		check(false, "the leopard still has a pause target")
		return
	var midpoint: Vector3 = jaguar.global_position.lerp(target.global_position, 0.5)
	var cover := add_cover(midpoint)
	cover.look_at(Vector3(target.global_position.x, cover.global_position.y, target.global_position.z))
	cover.get_child(0).shape.size = Vector3(4.0, 4.0, 0.15)
	check(await until(func(): return guard.jaguar._juvenile_pause_target == null, 5)
		and jaguar.attack.stage == jaguar.attack.Stage.READY, "terrain occlusion cancels an almost-complete pause")
	cover.queue_free()
	var returned := await until(func(): return jaguar.encounter.state == "PAUSE_BEFORE_JUVENILE_ATTACK", 120)
	check(returned, "a valid nearby juvenile starts a new pause")
	if not returned:
		return
	var start_frame := Engine.get_physics_frames()
	await until(func(): return false, 659)
	check(jaguar.attack.stage == jaguar.attack.Stage.READY and juvenile_hp() == 3,
		"the interrupted time does not count toward the new eleven seconds")
	var attacks := await until(func(): return jaguar.encounter.state == "ATTACK_JUVENILE", 90)
	var pause_frames := Engine.get_physics_frames() - start_frame
	print("G05 juvenile measured pause frames=", pause_frames, " seconds=", pause_frames * DT)
	check(attacks and pause_frames >= 660 and juvenile_hp() == 3, "attack windup starts after eleven seconds without applying early damage")
	check(await until(func(): return not guard.life.active, 90) and juvenile_hp() == 0 and mother_hp() == 9,
		"the real bite still resolves against the juvenile group")

	await open_guard()
	check(await until(func(): return guard.alarm.has_source(jaguar), FAR_WARNING_FRAMES), "second round reaches strong alarm")
	place_mother(Vector3(33, guard.mother.global_position.y, 5), Vector3.ZERO)
	check(await until(func(): return jaguar.encounter.state == "PAUSE_BEFORE_JUVENILE_ATTACK", 1600),
		"second round reaches the pause")
	await until(func(): return false, 120)
	var reveal: Vector3 = jaguar.global_position - jaguar.global_basis.z * (jaguar.attack.attack_radius + 0.2)
	place_mother(reveal, jaguar.global_position)
	check(await until(func(): return jaguar.perception.target_confirmed and jaguar.encounter._engaged, 90),
		"the leopard can genuinely confirm the mother during the pause")
	check(guard.jaguar._juvenile_pause_target == null and guard.jaguar._juvenile_target == null and juvenile_hp() == 3,
		"mother confirmation cancels the juvenile pause without damage")


func verify_immediate_last_seen() -> void:
	for attack_pending: bool in [false, true]:
		await open_guard()
		await until(func(): return false, 30)
		var front: Vector3 = (-jaguar.global_basis.z).slide(Vector3.UP).normalized()
		var gap: float = jaguar.attack.attack_radius * 0.8 if attack_pending else 6.0
		place_mother(jaguar.global_position + front * gap, jaguar.global_position)
		var ready := await until(func():
			return jaguar.perception.target_confirmed and (
				jaguar.attack.stage == jaguar.attack.Stage.WINDUP if attack_pending
				else jaguar.encounter.state == "CHASE" and jaguar.main_motor.actual_progress_squared() > 0.0), 100)
		check(ready, "real mother confirmation precedes loss, windup=%s" % attack_pending)
		if not ready:
			continue
		var seen: Vector3 = jaguar.encounter.last_seen
		var stamp: float = jaguar.encounter.last_seen_time
		var lost_positions := PackedVector3Array()
		jaguar.encounter.lost_sight_requested.connect(func(point: Vector3): lost_positions.append(point))
		var speed: float = jaguar.routine.speed
		if attack_pending:
			place_mother(jaguar.global_position - front * 4.0, jaguar.global_position)
		else:
			# Hide the mother beyond the snapshot, leaving the route to it open.
			var cover := add_cover(seen + front * 1.5)
			cover.look_at(cover.global_position + front)
			cover.get_child(0).shape.size = Vector3(4.0, 4.0, 0.15)
			place_mother(seen + front * 3.0, jaguar.global_position)
		await until(func(): return false, 1)
		var search = jaguar.encounter.search
		if not attack_pending:
			check(guard.map.sight_blocked(jaguar.global_position, guard.mother.global_position),
				"real terrain blocks the new mother position")
		check(not jaguar.perception.visible_now and search.active and search.phase == "MOVE_TO_LAST_KNOWN",
			"the first hidden tick begins travel to the last sighting")
		check(search.last_known_position == seen and search.last_seen_time == stamp
			and lost_positions == PackedVector3Array([seen]), "the loss freezes the true sample and emits once")
		check(is_equal_approx(search.elapsed, DT) and jaguar.main_motor._submitted,
			"the search submits real motor movement during the loss tick")
		var body: AnimalActor = jaguar.main_motor.body
		var settings: AnimalWaterSettings = body.motor.settings
		var swim_y: float = settings.float_center_y(guard.map.water_plane.global_position.y, body.profile.body_size_m.y)
		check(not jaguar.motion.points.is_empty() and is_equal_approx(jaguar.motion.points[-1].y, swim_y),
			"search route uses the swimmer's collision height")
		if attack_pending:
			check(jaguar.attack.stage == jaguar.attack.Stage.RECOVERY and jaguar.attack.remaining > 0.0,
				"the pending bite is cancelled while its cooldown continues")
		else:
			check(jaguar.routine.speed > 0.0 and jaguar.routine.speed >= speed - jaguar.routine.acceleration * DT
				and jaguar.main_motor.actual_progress_squared() > 0.0, "a moving leopard continues without a speed reset")
			check(await until(func(): return search.phase == "OBSERVE", 500)
				and (jaguar.global_position - seen).slide(Vector3.UP).length() <= jaguar.motion.waypoint_tolerance,
				"the leopard reaches the recorded water position before observing")
		check(mother_hp() == 9, "loss and search do not apply a hidden hit")


func verify_splash_search_stall() -> void:
	for inside: bool in [true, false]:
		await open_guard()
		if inside:
			place_leopard_in_open_water()
		await until(func(): return false, 25)
		var front: Vector3 = (-jaguar.global_basis.z).slide(Vector3.UP).normalized()
		place_mother(jaguar.global_position + front * 3.2, jaguar.global_position)
		var confirmed := await until(func(): return jaguar.perception.target_confirmed and jaguar.encounter._engaged, 90)
		check(confirmed, "real leopard confirms the mother, inside=%s" % inside)
		if not confirmed:
			continue
		check((distance() <= guard.jaguar.juvenile_detection_radius_m) == inside, "fixture uses the intended juvenile boundary")
		tap(KEY_Q)
		var blinded := await until(func(): return jaguar.encounter.disruption.active, 55)
		check(blinded and not jaguar.perception.target_confirmed, "actual Q interrupts the confirmed pursuit")
		if not blinded:
			continue
		var snapshot: Vector3 = jaguar.encounter.last_seen
		var cover := add_cover(snapshot)
		cover.collision_layer |= guard.mother.routes.obstacle_mask
		cover.get_child(0).shape.size = Vector3(1.8, 16.0, 1.8)
		place_mother(Vector3(28, guard.mother.global_position.y, 5), Vector3.ZERO)
		check(await until(func(): return not jaguar.encounter.disruption.active, 330),
			"the standard blindness and recovery finish")
		check(not jaguar.territory.request_path(jaguar.global_position, snapshot).ok,
			"the original visual point is physically unreachable")
		var start: Vector3 = jaguar.global_position
		var moved := await until(func():
			return (jaguar.global_position - start).slide(Vector3.UP).length() > jaguar.motion._body.radius, 390)
		print("G05 splash recovery inside=", inside, " moved=", moved, " state=", jaguar.encounter.state,
			" phase=", jaguar.encounter.search.phase, " from=", start, " now=", jaguar.global_position,
			" reason=", jaguar.routine.reason)
		check(moved and jaguar.encounter.search.phase == "SEARCH_POINT"
			and jaguar.encounter.search.last_known_position == snapshot and juvenile_hp() == 3,
			"leopard leaves the recovery position toward a different reachable search point")
		check(await until(func(): return not jaguar.encounter.search.checked_positions.is_empty(), 840),
			"the leopard physically reaches a replacement search point")


func verify_f1_status() -> void:
	await open_guard(false)
	var overlay: CanvasLayer = guard.get_node("DebugOverlay")
	var label: Label = overlay.find_child("StatusLabel", true, false)
	var objective = guard.get_node("ObjectiveUI")
	var menu = guard.get_node("PlaytestMenu")
	await until(func(): return false, 2)
	check(not overlay.visible and not objective._panel.visible and not menu.visible, "guard starts with its UI hidden")
	tap(KEY_F1)
	check(overlay.visible and objective._panel.visible and menu.visible and label.text.contains("美洲豹：未出现"),
		"F1 shows guard UI and the existing status panel")
	tap(KEY_M)
	await until(func(): return false, 2)
	check(menu._mother_health_label.visible and menu._juvenile_health_label.visible, "M opens the menu and health labels")
	tap(KEY_F1)
	check(not overlay.visible and not objective._panel.visible and not menu.visible
		and not menu._mother_health_label.visible and not menu._juvenile_health_label.visible,
		"F1 hides guard UI and world-space health labels")
	tap(KEY_F1)
	check(menu._panel.visible and menu._mother_health_label.visible, "F1 restores the open playtest menu")
	tap(KEY_Y)
	var spawned := await until(func(): return is_instance_valid(guard.jaguar.actor), 20)
	check(spawned, "Y spawns a real leopard")
	if not spawned:
		return
	jaguar = guard.jaguar.actor
	await until(func(): return false, 6)
	var menu_label: Label = guard.get_node("PlaytestMenu").find_child("GuardStatus", true, false)
	var patrol_line: String = guard.jaguar.playtest_status()
	check(patrol_line.contains("美洲豹：巡逻") and label.text.contains(patrol_line)
		and menu_label.text.contains(patrol_line), "the real patrol appears in both displays")
	tap(KEY_M)
	var point: Vector3 = jaguar.global_position - jaguar.global_basis.z * 6.0
	place_mother(point, jaguar.global_position)
	var chased := await until(func(): return jaguar.encounter.state == "CHASE", 100)
	check(chased and jaguar.perception.target_confirmed, "real sight changes the leopard to chase")
	check(await until(func(): return label.text.contains("美洲豹：追击母鳄"), 6) and overlay.visible,
		"visible F1 text updates when the playtest menu is closed")


func verify_mother_priority() -> void:
	await open_guard()
	place_mother(Vector3(28.0, guard.mother.global_position.y, 5.0), Vector3.ZERO)
	place_leopard_in_open_water()
	var approached := await until(func():
		return jaguar.encounter.state == "APPROACH_JUVENILES" and guard.alarm.has_source(jaguar), 125)
	check(approached and distance() <= guard.jaguar.juvenile_detection_radius_m,
		"real leopard approaches the juveniles inside their detection radius")
	if not approached:
		return
	var front: Vector3 = (-jaguar.global_basis.z).slide(Vector3.UP).normalized()
	place_mother(jaguar.global_position + front * 6.0, jaguar.global_position)
	var chased := await until(func():
		return jaguar.perception.target_confirmed and jaguar.encounter.state == "CHASE", 125)
	check(chased and guard.jaguar._juvenile_target == null,
		"real confirmation hands the leopard over to the mother chase")
	if not chased:
		return
	var seen: Vector3 = jaguar.encounter.last_seen
	place_mother(Vector3(28.0, guard.mother.global_position.y, 5.0), Vector3.ZERO)
	var searching := await until(func(): return jaguar.encounter.search.active, 12)
	check(searching and jaguar.encounter.search.last_known_position == seen
		and distance() <= guard.jaguar.juvenile_detection_radius_m,
		"loss follows the frozen mother sighting even inside the juvenile circle")
	if not searching:
		return
	# Feed a heard splash through the real noise bus. It is a clue, not a blindness hit.
	var clue: Vector3 = jaguar.global_position + front * 2.0
	guard.noise.emit_splash(clue, guard.splash.noise_radius, guard.mother.get_instance_id())
	var heard := await until(func(): return jaguar.investigation.state == "INVESTIGATE", 15)
	check(heard and not jaguar.encounter.search.active and jaguar.investigation.target == clue,
		"an audible clue legitimately turns the search into investigation")
	if not heard:
		return
	await until(func(): return false, 16)
	var investigating: bool = jaguar.encounter.state == "INVESTIGATE" and jaguar.investigation.elapsed > 0.0
	check(investigating and guard.jaguar._juvenile_target == null and juvenile_hp() == 3,
		"the investigation advances the mother encounter before the juveniles regain priority")
	if not investigating:
		return
	check(await until(func(): return jaguar.investigation.state == "ROUTINE", 3800),
		"the existing investigation reaches its ordinary return-to-patrol condition")
	check(distance() <= guard.jaguar.juvenile_detection_radius_m and guard.alarm.allows_entry(Alarm.JAGUAR),
		"juveniles are still a legal nearby target")
	check(await until(func(): return jaguar.encounter.state in [
		"APPROACH_JUVENILES", "PAUSE_BEFORE_JUVENILE_ATTACK"], 20),
		"juvenile approach resumes after the mother encounter releases")


func verify_alarm_boundary() -> void:
	await open_guard()
	check(is_instance_valid(jaguar), "Y spawns the real leopard")
	if not is_instance_valid(jaguar):
		return
	guard.set_physics_process(false)
	guard.alarm.set_physics_process(false)
	var alarm = guard.alarm
	var first = guard.jaguar
	var radius: float = guard.tegu_pack.danger_radius()
	var transitions: Array[StringName] = []
	alarm.alarm_started.connect(func(_kind): transitions.append(&"start"))
	alarm.alarm_ended.connect(func(_kind): transitions.append(&"end"))
	check(radius > 0.0 and radius + 0.5 < first.juvenile_detection_radius_m, "warning ring lies inside detection")
	first._entry_granted = true
	first._tracking = true
	place_at_ring(first, radius + 0.5)
	alarm._physics_process(0.0)
	check(transitions.is_empty() and not guard._outline.visible and first._tracking,
		"tracking immediately outside the visible ring is quiet")
	place_at_ring(first, radius - 0.5)
	alarm._physics_process(0.0)
	check(alarm.has_source(jaguar) and guard._outline.visible, "crossing inside raises the actual juvenile outline")
	place_at_ring(first, radius + 0.5)
	alarm.request_entry(jaguar, Alarm.JAGUAR, false)
	alarm._physics_process(0.0)
	check(transitions == [&"start", &"end"] and not guard._outline.visible and first._tracking
		and alarm.respite_remaining() > 0.0, "circling out clears on that frame despite a detection-only request")
	elapsed += alarm.strong_respite_seconds
	first.unlock_slots(2)
	first.try_special_spawn()
	var second = first.slots().back()
	check(is_instance_valid(second.actor), "real extra slot spawns a second leopard")
	if not is_instance_valid(second.actor):
		return
	place_at_ring(first, radius - 0.5)
	alarm._physics_process(0.0)
	first._on_stealth_hit(1)
	place_at_ring(first, radius - 0.5)
	alarm._physics_process(0.0)
	check(alarm.has_source(jaguar) and first._retreat == Alarm.Disposition.SAFE_RETREAT,
		"a wounded leopard still in the ring remains a source")
	second._tracking = true
	place_at_ring(first, radius + 0.5)
	place_at_ring(second, radius - 0.5)
	alarm._physics_process(0.0)
	check(first._retreat == Alarm.Disposition.SAFE_RETREAT and not alarm.has_source(jaguar)
		and alarm.has_source(second.actor) and guard._outline.visible and alarm.respite_remaining() == 0.0
		and transitions == [&"start", &"end", &"start"], "same-frame handoff keeps the outline on without starting respite")
	place_at_ring(second, radius + 0.5)
	alarm._physics_process(0.0)
	check(transitions == [&"start", &"end", &"start", &"end"] and not guard._outline.visible
		and alarm.source_count(Alarm.JAGUAR) == 0, "last source leaving the visible ring clears the outline")


func place_at_ring(slot, radius: float) -> void:
	var body: AnimalActor = slot.actor.main_motor.body
	var point: Vector3 = slot.center() + Vector3.LEFT * radius
	point.y = body.global_position.y
	body.motor.reset_pose(body, Transform3D(body.global_basis, point))
	slot.actor.motion.sync_proxy()
	# Simulate the position just after locomotion to isolate the production alarm check.
	slot.advance(0.0)


func verify_shore_routes() -> void:
	# Real shoreline samples: missing endpoint attachment and disconnected links.
	for sample in [26, 19]:
		await open_guard()
		guard.set_physics_process(false)
		var slot = guard.jaguar
		slot._spawn_sampler.rng.seed = sample
		var choice: Dictionary = slot._spawn_sampler._sample(slot.center(), slot.spawn_min_radius_m)
		var body: AnimalActor = jaguar.main_motor.body
		var start: Vector3 = choice.point
		start.y = body.motor.settings.float_center_y(guard.map.water_plane.global_position.y, body.profile.body_size_m.y)
		var heading: Vector3 = choice.patrol - start
		var pose := Transform3D(Basis(Vector3.UP, atan2(-heading.x, -heading.z)), start)
		body.motor.reset_pose(body, pose)
		jaguar.motion.sync_proxy()
		jaguar.encounter._stop()
		slot._destination = Vector3.INF
		for tick in TERRAIN_APPROACH_FRAMES:
			jaguar.main_motor.start_step(jaguar)
			slot._advance_regional_patrol(DT, true)
			jaguar.main_motor.finish_step(jaguar, DT)
			if distance() <= slot.juvenile_detection_radius_m:
				break
		check(distance() <= slot.juvenile_detection_radius_m, "shore patrol reaches the approach circle %d" % sample)
		body.motor.reset_pose(body, pose)
		jaguar.motion.sync_proxy()
		var id: int = jaguar.get_instance_id()
		slot._on_stealth_hit(1)
		for tick in 4500:
			slot.advance(DT)
			if not events.is_empty():
				break
		var outlet: Vector3 = guard.get_node("JaguarWestExit").global_position
		check(events == [[id, Alarm.Disposition.LEFT_MAP, true]], "one live exit from shore %d" % sample)
		check((jaguar.global_position - outlet).slide(Vector3.UP).length() <= jaguar.motion._body.radius,
			"shore detour ends at the actual outlet %d" % sample)
		await process_frame
		await process_frame
		check(not is_instance_valid(jaguar), "exiting leopard is freed %d" % sample)


func verify_retreat_by_ring() -> void:
	for inside: bool in [true, false]:
		await open_guard()
		# Establish the juvenile threat without sending the mother out to intercept it.
		check(await until(func(): return guard.alarm.species == Alarm.JAGUAR, FAR_WARNING_FRAMES),
			"fixture reaches the strong alert with the real leopard")
		var id: int = jaguar.get_instance_id()
		var impact := {}
		jaguar.stealth_hit_received.connect(func(hits: int):
			if hits == 1:
				impact.merge({"r": distance(), "state": jaguar.encounter.state,
					"retreat": guard.jaguar._retreat, "stagger": jaguar.health.stagger_remaining}))
		var finished := {}
		guard.jaguar.disposition_changed.connect(func(leopard, _outcome):
			if leopard.get_instance_id() == id:
				finished.merge({"r": distance(), "position": leopard.global_position}))
		place_leopard_in_open_water(-13.0 if inside else -19.0)
		await bite_from(3.0, true)
		print("RETREAT impact inside=", inside, " ", impact, " active_hunt=", guard.jaguar.active_hunt)
		check(not impact.is_empty() and (impact.r <= guard.tegu_pack.danger_radius()) == inside,
			"real rear contact lands on its intended side of the orange ring")
		if impact.is_empty():
			continue
		var expected := Alarm.Disposition.SAFE_RETREAT if inside else Alarm.Disposition.LEFT_MAP
		check(impact.state == "GUARD_WITHDRAW" and impact.stagger == 0.0 and impact.retreat == expected,
			"the first contact commits the position-based withdrawal immediately")
		place_mother(Vector3(10, guard.mother.global_position.y, 7), Vector3.ZERO)
		var sample := {"previous": jaguar.global_position, "peak_mps": 0.0}
		var completed := await until(func():
			if is_instance_valid(jaguar) and jaguar.encounter.state == "GUARD_WITHDRAW":
				var position: Vector3 = jaguar.global_position
				var step: Vector3 = position - sample.previous
				sample.peak_mps = maxf(sample.peak_mps, step.slide(Vector3.UP).length() / DT)
				sample.previous = position
			return events.size() == 1, 4500)
		check(completed, "actual movement completes the withdrawal")
		var mother_speed: float = guard.mother.continuous_speed_limit_mps()
		print("RETREAT speed inside=", inside, " peak_mps=", sample.peak_mps, " mother_mps=", mother_speed)
		check(sample.peak_mps > mother_speed, "actual withdrawal exceeds the mother's sustained speed")
		check(events == [[id, expected, true]], "one result is emitted for the original living ID")
		print("RETREAT finished inside=", inside, " ", finished)
		if inside:
			check(float(finished.get("r", 0.0)) > guard.jaguar.spawn_min_radius_m,
				"safe retreat only finishes strictly outside the 36 meter circle")
			check(jaguar.health.stealth_hit_count == 1 and jaguar.health.rearmed
				and await until(func(): return jaguar.encounter.state == "GUARD_PATROL", 90),
				"the living leopard keeps its injury and resumes the original patrol")
			place_leopard_in_open_water(-19.0)
			await bite_from(3.0, true)
			check(events.size() == 2 and events.back() == [id, Alarm.Disposition.DEAD, false],
				"second eligible rear bite on the same leopard is fatal even outside the ring")
		else:
			var exit: Vector3 = guard.get_node("JaguarWestExit").global_position
			check(finished.has("position") and (finished.position - exit).slide(Vector3.UP).length() <= 0.4,
				"live exit is committed at the reachable map outlet")
			await physics_frame
			check(not is_instance_valid(jaguar), "the live exiting leopard leaves the map")


func open_guard(spawn := true, spawn_seed := 112) -> void:
	check(change_scene_to_file(SCENE) == OK, "normal guard entry loads")
	await scene_changed
	guard = current_scene
	guard.juvenile_group._rng.seed = 37
	guard.jaguar._spawn_sampler.rng.seed = spawn_seed
	# These leopard fixtures isolate it from the separate G06 tegu scheduler.
	guard.encounter_clock.leave_radius_m = INF
	guard.encounter_clock.guard_wait_seconds = INF
	guard.alarm.clock = func() -> float: return elapsed
	guard.noise.movement_muted = true
	events.clear()
	guard.jaguar.disposition_changed.connect(func(actor, disposition):
		events.append([actor.get_instance_id(), disposition, actor.active_in_level])
		print("G05 disposition ", disposition, " @ ", actor.global_position))
	if not spawn:
		return
	tap(KEY_M)
	tap(KEY_Y)
	await until(func(): return is_instance_valid(guard.jaguar.actor), 15)
	jaguar = guard.jaguar.actor


func until(predicate: Callable, limit: int) -> bool:
	for index in limit:
		await physics_frame
		elapsed += DT
		if predicate.call():
			return true
	return false


func distance() -> float:
	return (jaguar.global_position - guard.jaguar.center()).slide(Vector3.UP).length()


func juvenile_hp() -> int:
	return guard.life.receiver_for(guard.map.juvenile_anchors()[0]).health.hp


func mother_hp() -> int:
	return guard.life.receiver_for(guard.mother).health.hp


func place_mother(point: Vector3, aim: Vector3, at_waterline := false) -> void:
	var pose: Transform3D = guard.mother.global_transform
	pose.origin = Vector3(point.x, pose.origin.y, point.z)
	if at_waterline:
		var motor = guard.mother._motor
		var surface: float = guard.map.water_plane.global_position.y
		pose.origin.y = motor._water_probe.settings.float_center_y(surface, motor.body.profile.body_size_m.y)
	var offset := aim - pose.origin
	pose.basis = Basis(Vector3.UP, atan2(-offset.x, -offset.z))
	guard.mother._motor.reset_main_at(pose)


func bite_from(distance_m: float, rear: bool) -> void:
	var side: Vector3 = jaguar.global_basis.z * (1.0 if rear else -1.0)
	place_mother(jaguar.global_position + side * distance_m, jaguar.global_position, true)
	var id: int = guard.combat.attack_id
	tap(KEY_SPACE)
	await until(func(): return guard.combat.attack_id > id and guard.combat.stage == guard.combat.Stage.READY, 100)
	print("G05 bite ", rear, " ", guard.combat.last_result, " damage ", jaguar.health.stealth_hit_count,
		" rearmed ", jaguar.health.rearmed, " at ", jaguar.global_position)


func place_leopard_in_open_water(x: float = -16.7) -> void:
	# Fix only location and heading for the keyboard contact reproduction.
	# The same loaded actor keeps its injury, encounter origin and receiver gates.
	var body: AnimalActor = jaguar.main_motor.body
	var pose := Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, body.global_position.y, 2.1))
	body.motor.reset_pose(body, pose)
	jaguar.motion.sync_proxy()


func add_cover(point: Vector3) -> StaticBody3D:
	var cover := StaticBody3D.new()
	cover.position = point + Vector3.UP
	cover.collision_layer = 4
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.0, 4.0, 4.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	cover.add_child(collider)
	guard.add_child(cover)
	return cover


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
