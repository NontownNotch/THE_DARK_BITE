extends SceneTree
## Real F5 composition and authored terrain, with isolated actor starting poses.
const DT := 1.0 / 60.0
var game
var checks := 0
var failures := 0
var impacts := 0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	game.combat.attack_resolved.connect(func(_result): impacts += 1)
	await physics_frame
	await physics_frame
	setup_case()
	game._try_attack()
	ticks(8)
	check(game.enemy.last_hit.is_empty() and game.combat.stage == game.combat.Stage.WINDUP, "no hit before windup")
	ticks(2)
	check(game.enemy.behavior == game.enemy.Behavior.HIT_REACT and impacts == 1, "one frontal impact at active entry")
	var hit: Dictionary = game.enemy.last_hit.duplicate()
	check(hit.attack_id == game.combat.attack_id and hit.strength == game.combat.weak_strength, "shared ID and exported weak strength")
	check(not game.enemy.receive_attack(hit), "receiver rejects replay")
	game.combat._resolve(game.mother, [game.enemy, game.enemy])
	check(game.combat.last_result.hits == 1 and game.enemy.last_hit == hit and impacts == 1, "same ID never settles same target or emits impact twice")
	ticks(20)
	check(game.enemy == null and game.weak_outcome.reason == "killed", "one accepted hit kills and removes weak enemy after reaction")
	var id: int = game.combat.attack_id
	game._try_attack("strong")
	check(game.combat.attack_id == id and game.combat.stage == game.combat.Stage.RECOVERY, "attack cooldown rejects another press")
	ticks(25)
	check(game.combat.stage == game.combat.Stage.READY, "cooldown returns ready")
	# R keeps IDs monotonic; a fresh hit after reset is not blocked as stale.
	setup_case()
	game._try_attack("strong")
	ticks(10)
	check(game.enemy.last_hit.attack_id > id and game.enemy.last_hit.strength == game.combat.strong_strength, "R and strong semantic grade preserve hit contract")
	setup_case()
	game.mother.rotation.y = PI
	await miss_case("outside_arc")
	setup_case()
	game.enemy.position.z = -2.0
	await miss_case("out_of_range")
	setup_case()
	game._try_attack()
	ticks(5)
	game.enemy.position.z = -2.0
	ticks(6)
	check(game.combat.last_result.reason == "out_of_range" and game.enemy.last_hit.is_empty(), "range sampled at impact, no delayed teleport hit")
	setup_case()
	game._try_attack()
	ticks(5)
	game.mother.rotation.y = PI
	ticks(6)
	check(game.combat.last_result.reason == "outside_arc", "heading sampled at impact")
	# Actual authored root/wood occluder, selected by physics rather than fake wall.
	setup_case()
	var wood: Node3D = game.get_node("TerrainRoot/Logs/D_WestFallenTrunk")
	var centre: Vector3 = wood.global_position
	game.mother.global_position = centre + Vector3(-1.2, 0, 0)
	game.enemy.global_position = centre + Vector3(1.2, 0, 0)
	game.mother.rotation.y = -PI / 2.0
	await miss_case("occluded")
	# Held keyboard uses InputGateway's real rising edge, not resolver test calls.
	setup_case()
	Input.action_press("intent_attack")
	await step(1)
	var held_id: int = game.combat.attack_id
	await step(120)
	check(game.combat.attack_id == held_id and game.weak_outcome.last_hit.attack_id == held_id, "held Space stays one attack across cooldown")
	Input.action_release("intent_attack")
	await step(2)
	Input.action_press("intent_attack")
	await step(1)
	check(game.combat.attack_id == held_id + 1, "release then repress allows a fresh attack")
	Input.action_release("intent_attack")
	# Mode changes and forbidden phases cancel impact while retaining cooldown.
	setup_case()
	game._try_attack()
	game.director.phase = game.director.Phase.COMPLETE
	ticks(15)
	check(game.enemy.last_hit.is_empty() and game.combat.remaining > 0.0, "completion cancels windup without cooldown bypass")
	var cancelled_id: int = game.combat.attack_id
	game._try_attack()
	check(game.combat.attack_id == cancelled_id, "completed phase rejects attack")
	setup_case()
	game.state = game.State.RETURN
	game._try_attack()
	check(game.combat.stage == game.combat.Stage.READY, "autonomous return rejects attack")
	game.free()
	OS.delay_msec(150)
	print("COMBAT_TEST: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)


func setup_case() -> void:
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	game.guard_seconds = 1000.0
	game.mother.global_position = Vector3(0, 0.35, 2.3)
	game.enemy.global_position = Vector3(0, game.enemy.spawn.y, 0.3)
	game.enemy.start_approach(true)
	game.enemy.approach_speed = 0.0
	game.enemy.flee_speed = 0.0
	game.enemy.perception.sight_gain = 0.0
	game.enemy.perception.near_gain = 0.0
	game.feedback.audio_gain = 0.0


func miss_case(reason: String) -> void:
	var count: int = game.noise.emitted_count
	game._try_attack()
	ticks(11)
	check(game.enemy.last_hit.is_empty() and game.combat.last_result.reason == reason, "miss: " + reason)
	check(game.attack_message.contains("MISS") and game.noise.emitted_count == count + 1 and game.noise.last_event.kind == "attack_impact", "miss gives feedback and one noise: " + reason)
	check(game.enemy.perception.last_heard_position == game.mother.global_position and not game.enemy.perception.target_confirmed, "miss noise gives snapshot, not confirmed target: " + reason)


func ticks(count: int) -> void:
	for i in count:
		game._physics_process(DT)


func step(count: int) -> void:
	for i in count:
		await physics_frame
		game._physics_process(DT)
		await process_frame


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("COMBAT_TEST: " + label)
