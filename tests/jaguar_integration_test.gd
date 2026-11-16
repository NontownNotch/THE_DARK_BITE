extends SceneTree
var game
var actor
var integration
var checks := 0
var failures := 0
var events: Array[String] = []
var intent := {"source": "keyboard", "forward": 1.0}
var sampled := {}

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tick(delta: float = .1, movement := Vector3.ZERO) -> void:
	integration.advance(delta, intent, game.mother.position - movement)

func prepare() -> void:
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	game.director.report_weak_threat_resolved("tegu_01", "repelled")
	game.weak_threat_cleared = true
	game.director.advance(game.director.first_resolved_seconds)
	game.mother.position = Vector3(0, 0, -20)
	actor.position = Vector3(0, 0, -32)
	actor.perception.reset()
	game.state = game.State.DISENGAGE

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	actor = game.jaguar
	integration = game.jaguar_integration
	for property in ["return_distance", "return_home_radius", "pursuit_seconds", "pursuit_alignment"]:
		sampled["PAR-FLOW-GAME_LOOP-" + property.to_upper()] = game.get(property)
	for property in ["warning_interval", "fade_interval"]:
		sampled["PAR-FEEDBACK-FEEDBACK_MANAGER-" + property.to_upper()] = game.feedback.get(property)
	actor.semantic_event.connect(func(event): events.append(event))
	await physics_frame
	await physics_frame
	prepare()
	actor.encounter.state = "SEARCH"
	tick()
	check(not integration.nest_danger and not integration.direct_danger, "search away from nest is not direct danger")
	actor.encounter.search.search_end_reason = "TIMEOUT"
	tick()
	check(game.director.last_search_end == "TIMEOUT" and game.director.strong_outcome.is_empty() and game.director.phase == game.director.Phase.SEARCH_ENCOUNTER, "search end is diagnostic only")
	actor.position = game.offspring
	tick()
	check(integration.nest_danger and integration.direct_danger, "real A-volume intrusion creates nest danger")
	actor.position = Vector3(0, 0, -32)
	actor.encounter.state = "CHASE"
	for i in 4:
		tick(game.pursuit_seconds, Vector3(0, 0, -1))
	check(integration.excessive_pursuit_count == 0 and integration.pursuit_elapsed == 0, "defensive movement during chase never counts as pursuit")
	actor.encounter.state = "ATTACK_RECOVERY"
	tick(game.pursuit_seconds, Vector3(0, 0, -1))
	check(integration.excessive_pursuit_count == 0, "attack recovery remains defensive")
	actor.encounter.state = "SEARCH"
	tick(game.pursuit_seconds, Vector3(0, 0, -1))
	check(integration.excessive_pursuit_count == 0, "ongoing search has not abandoned target for pursuit assessment")
	check(game.mother.returning and game.director.strong_outcome.is_empty(), "deescalated chase permits return during search without fabricating outcome")
	prepare()
	actor.encounter.state = "ROUTINE"
	tick(game.pursuit_seconds / 2, Vector3(0, 0, -1))
	check(integration.excessive_pursuit_count == 0, "abandoned pursuit requires sustained duration")
	tick(game.pursuit_seconds / 2, Vector3(0, 0, -1))
	check(integration.excessive_pursuit_count == 1 and game.mother.returning, "abandoned outward pursuit requests existing autonomous return")
	tick(game.pursuit_seconds, Vector3(0, 0, -1))
	check(integration.excessive_pursuit_count == 1 and integration.pursuit_elapsed == 0, "autonomous return motion never counts as player pursuit")
	check(game.director.phase == game.director.Phase.SEARCH_ENCOUNTER, "pursuit boundary cannot fabricate encounter completion")
	prepare()
	actor.encounter.state = "ROUTINE"
	tick(game.pursuit_seconds * 2)
	check(integration.excessive_pursuit_count == 0, "standing far away does not count as pursuit")
	tick(game.pursuit_seconds * 2, Vector3(0, 0, 1))
	check(integration.excessive_pursuit_count == 0, "moving home does not count as pursuit")
	for state in ["CHASE", "LOST_SIGHT", "SEARCH", "DISORIENTED", "RECOVERING", "ROUTINE"]:
		actor.encounter.state = state
		actor._report_semantics()
		actor._report_semantics()
	actor.perception.target_confirmed = true
	actor._report_semantics()
	actor._report_semantics()
	for event in ["jaguar_chase", "jaguar_lost_target", "jaguar_search", "jaguar_splash", "jaguar_recovering", "jaguar_patrol", "jaguar_confirmed"]:
		check(events.count(event) == 1, "semantic edge once: " + event)
		check(game.feedback.JAGUAR_PROFILES.has(event), "feedback profile exists: " + event)
	for outcome in ["killed", "bypassed"]:
		prepare()
		actor.encounter.state = "CHASE"
		tick()
		check(game.feedback.enemy_weight == 1, "direct threat foregrounds enemy")
		actor.encounter.state = "SEARCH"
		if outcome == "killed":
			actor.active_in_level = false
			actor.jaguar_killed.emit()
		else:
			actor.strong_encounter_bypassed.emit()
		intent.motion_paused = true
		tick()
		check(not game.mother.returning, "calibration pause defers autonomous return")
		intent.motion_paused = false
		tick(game.feedback.fade_interval)
		check(game.state == game.State.RETURN and game.mother.returning and game.director.phase == game.director.Phase.RETURN, outcome + " requests return despite remote search")
		check(not game.director.report_mother_return_started(), "return event deduplicated")
		check(game.feedback.enemy_weight > 0 and game.feedback.enemy_weight < 1, "attention fades gradually")
		for i in 8:
			game.feedback.stop(true)
			tick(game.feedback.fade_interval)
		check(is_zero_approx(game.feedback.enemy_weight) and game.feedback.offspring_weight == 1, "attention finishes at offspring")
		check(game.director.strong_outcome == "strong_encounter_" + outcome, "result remains distinct while returning")
		game.mother.position = game.offspring
		game.feedback.stop(true)
		game._physics_process(.02)
		check(game.director.phase == game.director.Phase.COMPLETE and not game.mother.returning, "existing arrival closes return")
	prepare()
	actor.encounter.state = "CHASE"
	game.director.report_strong_encounter_bypassed()
	tick()
	check(not game.mother.returning, "renewed direct chase blocks resolved return")
	actor.encounter.state = "ROUTINE"
	actor.position = game.mother.position
	tick()
	check(not game.mother.returning, "nearby Jaguar blocks return without confirmation")
	game.reset_loop()
	check(integration.excessive_pursuit_count == 0 and not integration.nest_danger and not integration.direct_danger and game.director.strong_outcome.is_empty() and game.director.last_search_end.is_empty() and not game.mother.returning, "R clears guard/result/return/search diagnostics")
	check(actor.semantic_event.get_connections().size() == 2, "reset never duplicates semantic connections")
	print("J11_INTEGRATION checks=%d failures=%d" % [checks, failures])
	var evidence := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j11_integration_runtime.json", FileAccess.WRITE)
	evidence.store_string(JSON.stringify({"task": "J11", "checks": checks, "failures": failures, "sampled": sampled,
		"scope": "Controlled Main semantic/state/position fixtures; full traversal, audio feel and hardware UNVERIFIED"}, "\t") + "\n")
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
