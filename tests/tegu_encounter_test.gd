extends SceneTree
## Task C: semantic completion, bounded retries, actual removal and R restore.
const DT := 1.0 / 60.0
var game
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var original_mesh: Mesh = game.enemy.mesh
	var original_material: Material = game.enemy.material_override
	begin()
	var actor = game.enemy
	actor.global_position = Vector3(game.offspring.x + 6, actor.spawn.y, game.offspring.z)
	actor.start_approach(true)
	actor._begin_evade()
	actor.weak_threat_resolved.emit() # Legacy event without exit proof is ignored.
	check(game.weak_events.has("enemy_evaded") and not game.weak_threat_cleared, "local EVADE is an event, never completion")
	actor._enter_reposition()
	actor._enter_reposition()
	check(game.weak_events.count("enemy_repositioned") == 1 and not game.weak_threat_cleared,
		"REPOSITION differs from repulsion and does not spam while staying in state")
	actor.max_approach_attempts = 2
	actor.attempt_count = 2
	actor._pause = 0.0
	actor.flee_speed = 0.0
	game.mother.global_position = Vector3(80, 0.35, 50)
	game._physics_process(DT)
	check(actor.has_abandoned_target and actor.abandon_reason == "attempt_limit" and actor.attempt_count == 2,
		"retry limit abandons instead of starting attempt three")
	check(game.weak_events.count("enemy_repelled") == 1 and not game.weak_threat_cleared,
		"repelled intent alone cannot advance phase")
	actor._abandon_target("duplicate")
	ticks(240)
	check(not actor.resolved and game.enemy == actor and game.completed_cycles == 0,
		"abandoned live actor still inside danger cannot complete or disappear")
	actor.global_position = game.mother.routes.anchor("D")
	actor.global_position.y = actor.spawn.y
	game.mother.reset_actor()
	ticks(240)
	check(actor._outside >= actor.resolved_seconds and not actor.exit_confirmed and not actor.resolved and game.enemy == actor,
		"outside dwell before reaching exit is not confirmed retreat")
	check(not game.weak_threat_cleared and game.completed_cycles == 0, "safe-looking retreat cannot finish legacy cycle early")
	game._on_weak_resolved(actor, "repelled")
	check(not game.weak_threat_cleared, "completion callback rejects unconfirmed exit even for current actor")
	actor.global_position = Vector3(game.offspring.x + 5, actor.spawn.y, game.offspring.z)
	game._physics_process(DT)
	check(actor._outside == 0.0, "danger re-entry resets continuous outside dwell")
	actor.global_position = game.mother.routes.anchor("D")
	actor.global_position.y = actor.spawn.y
	actor.flee_speed = 4.0
	actor._plan(actor._routes.anchor("E"))
	drive_exit()
	check(game.enemy == null and actor.exit_confirmed and actor.resolved and actor.get_parent() == null and not actor.visible,
		"real exit plus continuous outside dwell removes actor from map immediately")
	check(game.director.phase == game.director.Phase.FIRST_RESOLVED and game.director.weak_resolution.get("method") == "repelled",
		"only confirmed live exit advances director")
	check(game.weak_events.count("enemy_exited_threat_zone") == 1 and game.weak_events.count("enemy_removed:exited") == 1,
		"exit and cleanup are distinct single events")
	check(game.weak_outcome.exit_confirmed and game.weak_outcome.abandoned and actor.is_queued_for_deletion(),
		"cached exit proof survives queued actual deletion")
	# Reset before the deletion queue flushes; stale callbacks must not affect it.
	game.reset_loop()
	var replacement = game.enemy
	game._on_weak_resolved(actor, "repelled")
	game._on_enemy_removed("exited", actor)
	check(replacement != actor and game.enemy == replacement and not game.weak_threat_cleared and game.director.phase == game.director.Phase.INTRO,
		"same-frame R restores a new actor and rejects stale completion/removal")
	check(replacement.name == "EnemyPlaceholder" and replacement.get_child_count() == 2 and replacement.get_node("PerceptionComponent") == replacement.perception,
		"packed original actor restores one perception component, VisualRoot and original name")
	var visual = replacement.get_node("VisualRoot")
	check(visual.get_child_count() == 1 and visual.get_node("AnimalModel").scene_file_path.ends_with("tegu_placeholder.glb")
		and is_equal_approx(visual.model_scale, 0.000955) and is_equal_approx(visual.height_offset, -0.325) and replacement.layers == 0,
		"R restores the GLB, authored scale/height and hidden collision proxy")
	check(replacement.mesh == original_mesh and replacement.material_override == original_material,
		"R preserves authored mesh and material")
	await physics_frame
	await process_frame
	check(not is_instance_valid(actor), "exited node is actually freed after queue flush")
	check(game.noise.noise_emitted.get_connections().size() == 2, "replacement has one noise subscription alongside jaguar")
	# Actual observed pressure, without any accepted hit, is sufficient.
	game.reset_loop()
	begin()
	actor = game.enemy
	actor.global_position = Vector3(5, actor.spawn.y, 0)
	game.mother.global_position = Vector3(5, 0.35, 2.8)
	actor.start_approach(true)
	actor.approach_speed = 0.0
	actor.flee_speed = 0.0
	actor.look_at(game.mother.global_position)
	for i in 600:
		game._physics_process(DT)
		if actor.behavior == actor.Behavior.EVADE:
			break
	for i in 240:
		game.mother.global_position.z -= 0.006
		game._physics_process(DT)
		if actor.has_abandoned_target:
			break
	check(actor.has_abandoned_target and actor.abandon_reason == "sustained_pressure" and actor.last_hit.is_empty(),
		"sustained observed blocking pressure repels without attack")
	check(not game.weak_threat_cleared and game.weak_events.has("enemy_repelled"), "nonlethal pressure still waits for actual exit")
	actor.flee_speed = 4.0
	drive_exit()
	check(game.enemy == null and game.weak_outcome.reason == "exited" and game.weak_outcome.last_hit.is_empty(),
		"nonlethal route reaches physical exit and completes with no kill")
	await physics_frame
	await process_frame
	check(not is_instance_valid(actor), "nonlethal exit also frees the actual node")
	# Real CombatResolver windup -> impact -> short lethal reaction -> removal.
	game.reset_loop()
	begin()
	actor = game.enemy
	actor.global_position = Vector3(0, actor.spawn.y, 0.3)
	game.mother.global_position = Vector3(0, 0.35, 2.3)
	game.mother.rotation = Vector3.ZERO
	actor.start_approach(true)
	actor.approach_speed = 0.0
	actor.perception.sight_gain = 0.0
	actor.perception.near_gain = 0.0
	game._try_attack()
	ticks(8)
	check(actor.last_hit.is_empty() and game.enemy == actor, "original keyboard attack windup preserved")
	ticks(2)
	check(actor.behavior == actor.Behavior.HIT_REACT and game.enemy == actor, "lethal reaction remains briefly visible before cleanup")
	ticks(20)
	check(game.enemy == null and actor.get_parent() == null and not actor.visible and game.weak_outcome.reason == "killed",
		"dead actor is removed promptly after hit reaction")
	check(game.director.weak_resolution.get("method") == "killed" and not game.weak_outcome.exit_confirmed,
		"death completes separately without inventing an exit")
	check(not game.weak_events.has("enemy_repelled") and not game.weak_events.has("enemy_exited_threat_zone")
		and game.weak_events.count("enemy_removed:killed") == 1, "death emits no false repulsion or exit event")
	await physics_frame
	await process_frame
	check(not is_instance_valid(actor), "dead node is actually freed")
	check(game.debug_text().contains("REMOVED") and game.noise.noise_emitted.get_connections().size() == 1,
		"F1 and noise safely handle absent enemy")
	ticks(200)
	game._debug_flee()
	game._try_attack()
	Input.action_press("intent_forward")
	var before: Vector3 = game.mother.global_position
	ticks(20)
	Input.action_release("intent_forward")
	check(game.enemy == null and game.mother.global_position != before and not game.pursuit_return_enabled,
		"post-removal keyboard/control works and deferred guardian boundary remains off")
	game.reset_loop()
	check(game.enemy != null and game.enemy.active_in_level and game.weak_outcome.is_empty() and game.weak_events.is_empty()
		and not game.enemy.has_abandoned_target and game.enemy.attempt_count == 0,
		"R starts a clean encounter after death")
	game.free()
	OS.delay_msec(150)
	print("TEGU_ENCOUNTER_TEST: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)


func begin() -> void:
	game.director.start_level()
	game.director.finish_learning(true)
	game.guard_seconds = 1000.0


func ticks(count: int) -> void:
	for i in count:
		game._physics_process(DT)


func drive_exit() -> void:
	for i in 6000:
		game._physics_process(DT)
		if game.enemy == null:
			return
	check(false, "actual exit must remain reachable")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("TEGU_ENCOUNTER_TEST: " + label)
