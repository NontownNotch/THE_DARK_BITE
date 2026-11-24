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
	var full_run := "--full-run" in OS.get_cmdline_user_args()
	var guided_preview := "--guided-preview" in OS.get_cmdline_user_args()
	if full_run:
		await _play_opening_to_ambush()
	else:
		await _jump_to_ambush()
	_check(bay._bite_available and bay.combat.contact_candidates.is_valid(), "opening uses the production swept bite")
	await _keyboard_detour(full_run or guided_preview, guided_preview)
	if full_run:
		_check(bay.flow.beat == Flow.Beat.COMPLETE and _results.count(&"mother_reunited") == 1,
			"the keyboard reaches the single completion from the normal opening")
		await _tap(KEY_E)
		await _frames(45)
		await _swim_to(Vector3(-4.5, 0.0, 83.0))
		_check(bay.mother.global_position.z > bay._downstream_gate.global_position.z,
			"W can leave the completed tutorial through the original downstream water")
	elif not guided_preview:
		_results.clear()
		await _test_keyboard_splash()
		await _test_mother_priority()
		await _vision_and_hits()
		await _test_manual_reunion_during_withdrawal()
		await _test_manual_reunion_during_withdrawal(true)
	print("Opening %s %d/%d passed" % ["full keyboard" if full_run else "ambush", _checks - _failures, _checks])
	bay.queue_free()
	await process_frame
	quit(int(_failures > 0))


func _jump_to_ambush() -> void:
	_key(KEY_8, true, true)
	await _frames(3)
	_key(KEY_8, false, true)
	await _frames(8)


func _play_opening_to_ambush() -> void:
	await _tap(KEY_ENTER)
	await _wait_for(func() -> bool: return paused and bay.flow.expected() == &"tegu_approached", 1250)
	_key(KEY_W, true)
	await _wait_for(func() -> bool: return paused and bay.flow.expected() == &"tegu_hit", 730)
	_key(KEY_W, false)
	await _frames(6)
	await _tap(KEY_SPACE)
	await _wait_for(func() -> bool: return paused and bay.flow.expected() == &"turn_completed_facing_jaguar", 1250)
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
	_check(waited_for_exit, "neutral input keeps the original post-exit return timing")
	_check(not bay._alarm_letter.visible and pressure.accepted_hits == accepted_hits,
		"the actual live exit clears the refuge alarm")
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
	bay.escort.at_bypass_controls = true
	# Place the follower upstream of the bay on a straight approach, with room
	# to follow the retreat across the bend without overtaking the leopard.
	_mother_at(Vector3(-4.1, 0, 54.0), Vector3(-4.1, 0, 45.0))
	bay.set_physics_process(true)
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
	bay.set_physics_process(false)
	_jaguar_at(Vector3(-3.0, 0, 38.8), 0.0)
	_mother_at(Vector3(-3.0, 0, 43.1), Vector3(-3.0, 0, 38.8))
	await _step(3, false)
	await _bite(false)
	bay.set_physics_process(true)
	await _wait_for(func() -> bool: return bay.ambush.is_withdrawing(), 100)
	await _tap(KEY_E)
	await _frames(45)
	for point in [Vector3(-4.0, 0, 45.0), Vector3(-4.0, 0, 54.9), Vector3(-5.0, 0, 64.8)]:
		await _swim_to(point)
	_check(bay.reunion.met_juveniles and not bay.reunion._requested and bay.ambush.is_withdrawing()
		and not bay._alarm_letter.visible and not _gate_blocks_at(0.0),
		"swimming back with the keyboard reunites before the leopard exits while the gate stays open")
	if chase_again:
		await _test_pursuit_after_meeting()
		return
	await _swim_to(Vector3(-4.5, 0, 71.0))
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.REUNION, 1600)
	await _frames(15)
	_check(bay.flow.beat == Flow.Beat.REUNION and bay.reunion.met_juveniles
		and not bay.reunion._requested and not bay.mother.returning and not _gate_blocks_at(0.0),
		"leaving after an early meeting and waiting for exit does not trigger a second return")
	_key(KEY_S, true)
	await _wait_for(func() -> bool: return bay.flow.beat == Flow.Beat.COMPLETE, 260)
	_key(KEY_S, false)
	_check(_results.count(EXIT) == 1 and _results.count(&"mother_reunited") == 1
		and bay.flow.beat == Flow.Beat.COMPLETE and not bay.reunion._requested,
		"returning to the group manually keeps the single completion after physical departure")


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
