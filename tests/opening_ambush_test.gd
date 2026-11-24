extends SceneTree

const Opening = preload("res://scenes/opening/opening_sequence.tscn")
const Flow = preload("res://scripts/opening/opening_flow.gd")
const AMBUSH := &"jaguar_ambush_hit"
const EXIT := &"jaguar_exited_alive"

var bay
var jaguar
var _checks := 0
var _failures := 0
var _results: Array[StringName] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	bay = Opening.instantiate()
	root.add_child(bay)
	jaguar = bay.counter.jaguar
	bay.flow.lifecycle.connect(_record)
	await _frames(12)
	await _jump_to_ambush()
	_check(bay._bite_available and bay.combat.contact_candidates.is_valid(), "opening uses the production swept bite")
	await _keyboard_detour()
	_results.clear()
	await _test_mother_priority()
	await _vision_and_hits()
	print("O07 %d/%d passed" % [_checks - _failures, _checks])
	bay.queue_free()
	await process_frame
	quit(int(_failures > 0))


func _jump_to_ambush() -> void:
	_key(KEY_8, true, true)
	await _frames(3)
	_key(KEY_8, false, true)
	await _frames(8)


func _keyboard_detour() -> void:
	var spawn: Vector3 = jaguar.global_position
	for frame in 760:
		await physics_frame
		if bay._lookback_played and not bay._jaguar_shot.current:
			break
	await _frames(3)
	_check(jaguar.global_position.distance_to(spawn) > 2.0 and jaguar.active_in_level
		and jaguar.senses.visual_interference == 0.0, "a sighted jaguar moves to search outside the bay")
	_key(KEY_A, true)
	await _frames(3)
	_key(KEY_A, false)
	_check(bay.escort.at_bypass_controls, "fresh steering after release hands the junction over to the player")
	var before_detour: Vector3 = jaguar.global_position
	await _test_downstream_gate()
	for point: Vector3 in [Vector3(-4.5, 0, 74.75), Vector3(17.7, 0, 74.75),
			Vector3(15.3, 0, 68.7), Vector3(15.6, 0, 58.3), Vector3(15.95, 0, 54.6)]:
		await _swim_to(point)
	var ready_for_cave: bool = bay.mother.global_position.distance_to(Vector3(15.95, bay.mother.global_position.y, 54.6)) < 0.8
	_check(ready_for_cave, "keyboard steering reaches the return cave from the refuge")
	var refuge: Vector3 = bay.get_node("Bay/Marks/Refuge").global_position
	var ahead_of_cave: Vector3 = jaguar.global_position
	print("Jaguar advance before cave: start=", before_detour, " now=", ahead_of_cave)
	_check(ahead_of_cave.z > before_detour.z + 8.0 and ahead_of_cave.z <= refuge.z + jaguar.safe_margin
		and not bay.ambush._returned_through_cave, "the jaguar advances toward the juveniles while the mother is on the bypass")
	await _aim(Vector3(15.95, 0, 50.5))
	_key(KEY_W, true)
	var covered := false
	for frame in 1500:
		await physics_frame
		covered = covered or bay.cave_cue.visible
		if bay.mother.global_position.x < -4.5:
			break
	_key(KEY_W, false)
	await _frames(4)
	_check(covered and bay.mother.global_position.x < -4.5, "the production motor exits the covered tunnel with W")
	_check(bay.ambush._returned_through_cave, "the actual west exit releases the downstream leg")
	await _aim(jaguar.global_position)
	await _frames(45)
	var camera: Camera3D = bay.camera_rig.camera
	var eyes: Vector3 = jaguar.to_global(jaguar.senses.eye_offset)
	var lookout := PhysicsRayQueryParameters3D.create(camera.global_position, eyes, jaguar.senses.occluder_mask)
	_check(camera.is_position_in_frustum(eyes) and bay.get_world_3d().direct_space_state.intersect_ray(lookout).is_empty(),
		"the follow camera can frame the live jaguar from the observation mouth")
	await _test_downstream_ambush()


func _test_downstream_ambush() -> void:
	var route: Path3D = bay.get_node("Bay/Routes/Downstream")
	var downstream := route.to_global(route.curve.get_point_position(1))
	downstream.y = jaguar.launch.y
	for frame in 1100:
		await physics_frame
		if jaguar.global_position.distance_to(downstream) <= jaguar.safe_margin:
			break
	var gate: StaticBody3D = bay._downstream_gate
	print("Jaguar downstream point: expected=", downstream, " actual=", jaguar.global_position)
	_check(bay.ambush.refuge_threat.accepted_hits == 1 and jaguar.receiver.accepted_hits == 0,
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
	await _frames(95)
	print("Downstream rear bite: ", bay.combat.last_result, " mother=", bay.mother.global_position)
	_check(_results.count(AMBUSH) == 1 and bay.flow.expected() == EXIT,
		"a keyboard bite from behind the downstream jaguar triggers the real ambush")
	var destination := _upstream_exit()
	var stayed_in_water := true
	var threat_until_arrival := true
	for frame in 2300:
		await physics_frame
		if jaguar.visible:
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
	_check(not bay._alarm_letter.visible and bay.ambush.refuge_threat.accepted_hits == 1,
		"the actual live exit clears the refuge alarm")


func _test_mother_priority() -> void:
	await _jump_to_ambush()
	bay._finish_refuge_lookback()
	bay.escort.at_bypass_controls = true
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
		and bay._alarm_letter.visible, "arriving at the juveniles triggers a warning and a real waiting window")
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
		and bay.flow.expected() == AMBUSH, "real confirmation cancels the juvenile windup and the mother takes the hit")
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
	_check(jaguar.receiver.accepted_hits >= 2 and jaguar.attack.attack_id > before + 1,
		"the encounter pursues and bites the exposed mother again after recovery")
	var driver = bay.bite._driver
	_check(started_mother_bite and not driver.clock.alias.is_empty() and _mother_hit_visible() and hit_pulses == [true, true],
		"a second confirmed hit shows the recoil while the mother's keyboard bite is still running")
	_log_rejected_contact(hit_pulses)
	await _lose_mother_and_return(refuge)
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
	await _lose_mother_and_return(refuge)
	_check(threat.accepted_hits == prior_juvenile_hits + 1 and prior_juvenile_hits == 1,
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


func _lose_mother_and_return(refuge: Vector3) -> void:
	var ambush = bay.ambush
	var encounter = ambush.mother_encounter
	var threat = ambush.refuge_threat
	var prior_mother_hits: int = jaguar.receiver.accepted_hits
	var prior_juvenile_hits: int = threat.accepted_hits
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
		if threat.accepted_hits > prior_juvenile_hits:
			break
	print("Refuge return: loss setting=", encounter.lost_sight_seconds, " search setting=", encounter.search.search_seconds,
		" elapsed=", encounter.search.elapsed, " juvenile hits=", threat.accepted_hits)
	_check(not encounter.search.active and encounter.search.search_end_reason == "TIMEOUT"
		and waited_at_refuge and threat.accepted_hits == prior_juvenile_hits + 1
		and jaguar.receiver.accepted_hits == prior_mother_hits,
		"search expires without hidden hits and routine returns to wait before biting a juvenile")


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
	var gate: StaticBody3D = bay._downstream_gate
	var shape := (gate.get_node("Shape") as CollisionShape3D).shape as BoxShape3D
	var center := Vector3(gate.global_position.x + offset, 0.0, gate.global_position.z)
	var extent := Vector3.BACK * shape.size.z
	var ray := PhysicsRayQueryParameters3D.create(center - extent, center + extent, bay.mother.obstacle_mask)
	return bay.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == gate


func _vision_and_hits() -> void:
	# Freeze only the stage clock for repeatable geometry. The full keyboard,
	# perception, jaw sweep, resolver and withdrawal still run on real frames.
	await _jump_to_ambush()
	bay._finish_refuge_lookback()
	bay.set_physics_process(false)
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
	bay.set_physics_process(true)
	var swam_upstream := false
	for frame in 1600:
		await physics_frame
		swam_upstream = swam_upstream or (jaguar.visible and jaguar._clip == &"swim" and jaguar._touching_water()
			and jaguar.global_position.z < hit_position.z - 12.0)
		if bay.flow.beat == Flow.Beat.REUNION:
			break
	_check(swam_upstream, "the same live jaguar swims farther upstream after the repeated bite")
	_check(bay.flow.beat == Flow.Beat.REUNION and not jaguar.visible and not jaguar.active_in_level
		and jaguar.global_position.distance_to(_upstream_exit()) <= jaguar.safe_margin
		and _results.count(EXIT) == 1, "only physical arrival at the exit clears the threat once")
	_check(_gate_blocks_at(0.0), "the downstream gate stays closed during reunion")
	bay.flow.report(bay.flow.ticket(), &"mother_reunited", &"test/reunion")
	await _frames(3)
	_check(bay.flow.beat == Flow.Beat.COMPLETE and not _gate_blocks_at(0.0),
		"the completion event opens the downstream gate")
	_key(KEY_R, true)
	await _frames(3)
	_key(KEY_R, false)
	await _frames(3)
	_check(bay.flow.beat == Flow.Beat.STRAGGLER and ambush._hit_id == 0 and not jaguar.visible
		and _gate_blocks_at(0.0), "R clears the ambush state and closes the downstream gate")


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
