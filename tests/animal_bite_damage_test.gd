extends SceneTree

const DT := 1.0 / 60.0
var lab
var checks := 0
var failures := 0
var starts := 0
var releases := 0
var impacts := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	lab = preload("res://scenes/tests/animal_bite_damage_lab.tscn").instantiate()
	root.add_child(lab)
	lab.pairs.reaction_started.connect(func(_event): starts += 1)
	lab.pairs.reaction_released.connect(func(_event): releases += 1)
	lab.level.noise.noise_emitted.connect(func(event):
		if event.get("kind") == "attack_impact":
			impacts += 1)
	var mother: AnimalActor = lab.actors[0]
	var jaguar: AnimalActor = lab.actors[2]
	var ai = lab.level.jaguar
	var port = lab.ports[str(mother.actor_id)]
	var receiver = jaguar.get_node("InteractionParticipant").receiver

	lab.front = true
	lab.setup_match(1)
	await _frames(ceili(ai.perception.confirmation_seconds / DT) + 6)
	_check(ai.perception.target_confirmed, "real rays confirm the frontal mother")
	_check(not ai.health.receive_contact({"attack_id": 1, "attacker_id": mother.get_instance_id()},
		port.resolver, receiver, mother), "contact policy rejects calls outside a resolver commit")
	await _attack(mother)
	_check(port.resolver.last_result.get("reason") == "target_rejected" and ai.health.stealth_hit_count == 0,
		"alert frontal geometry reaches policy but does not count")
	_check(starts == 0 and impacts == 0, "rejected contact emits no reaction or hit noise")

	lab.front = false
	lab.setup_match(1)
	var wall := StaticBody3D.new()
	wall.collision_layer = lab.config.world_layer
	lab.add_child(wall)
	wall.position = Vector3(0, mother.position.y, 0.5)
	lab.add_box(wall, Vector3(2.0, 2.0, 0.1), Color.GRAY, true)
	await _frames(5)
	await _attack(mother)
	_check(ai.health.stealth_hit_count == 0 and starts == 0 and port.resolver.last_result.get("hits", 0) == 0,
		"rear attack through a wall is blocked")
	wall.queue_free()
	await _frames(2)

	lab.setup_match(1)
	await _frames(5)
	ai.perception.visual_interference = mother.profile.attack_profile.duration_seconds()
	await _attack(mother)
	_check(ai.health.stealth_hit_count == 0 and starts == 0, "interference cannot grant an ambush")

	lab.setup_match(1)
	await _frames(5)
	var initial := mother.global_transform
	await _attack(mother)
	_check(ai.health.stealth_hit_count == 1 and starts == 1 and releases == 1,
		"real rear contact counts and reacts once")
	_check(impacts == 1, "accepted contact emits one impact noise")
	await _frames(ceili(ai.health.stagger_seconds / DT) + 6)
	_check(ai.encounter.search.active and not ai.health.rearmed, "stagger leaves a frozen clue and close attacker cannot rearm")
	var close := initial
	close.origin.z = jaguar.global_position.z + lab.level.combat.attack_radius * 0.9
	mother.motor.reset_pose(mother, close)
	await _frames(4)
	await _attack(mother)
	_check(port.resolver.last_result.get("reason") == "target_rejected" and ai.health.stealth_hit_count == 1
		and starts == 1, "second close contact cannot count without reapproach")
	ai.encounter.search.finish("TIMEOUT")
	lab.level.director.report_jaguar_search_ended(ai.encounter.search.search_end_reason)
	_check(lab.level.director.strong_outcome.is_empty(), "search end remains diagnostic")
	var far := close
	far.origin.z = jaguar.global_position.z + lab.level.combat.attack_radius * 1.2
	mother.motor.reset_pose(mother, far)
	await _frames(5)
	_check(ai.health.rearmed, "true unseen exit from melee rearms")
	mother.motor.reset_pose(mother, initial)
	await _frames(4)
	await _attack(mother)
	_check(not ai.active_in_level and jaguar.state.life == &"Dead" and lab.level.director.strong_outcome == "strong_encounter_killed",
		"fresh second ambush records the existing killed result")

	lab.setup_match(2)
	await _frames(5)
	var before := starts
	await _attack(jaguar)
	_check(ai.receiver.accepted_hits == 1 and starts == before + 1 and mother.state.life == &"Alive",
		"accepted pounce plays the bitten reaction without changing mother life")
	_check(lab.level.director.phase == lab.level.director.Phase.GUARD, "diagnostic contact does not create a defeat")

	lab.setup_match(0)
	await _frames(5)
	before = starts
	await _attack(mother)
	_check(starts == before + 1, "the real weak enemy receiver accepts the bite and reacts")
	await _frames(90)
	_check(lab.level.director.weak_resolution.get("method") == "killed" and lab.actors[4].state.life == &"Dead",
		"weak enemy death completes through its original removal event")
	lab.free()
	print("P12 checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)

func _attack(source: AnimalActor) -> void:
	_check(lab.request_attack(source), "attack request uses the original animation (%s)" % lab.rejection)
	await _frames(ceili(source.profile.attack_profile.duration_seconds() / DT) + 5)

func _frames(count: int) -> void:
	for frame in count:
		await physics_frame

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)
