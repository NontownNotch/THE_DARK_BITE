extends SceneTree
## F01/F02/F03 integration against the real F5 scene; no hardware claims.

var game
var failures := 0
var checks := 0
var phases := 0
var objectives := 0
var warnings := 0
var practice_attacks := 0
var searches := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Headless defaults to 64x64; use Godot's normal desktop viewport for UI bounds.
	root.size = Vector2i(1152, 648)
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	var director = game.director
	director.phase_changed.connect(_phase_changed)
	director.objective_changed.connect(_objective_changed)
	director.search_encounter_requested.connect(func(): searches += 1)
	game.feedback.event_reported.connect(_feedback_event)
	var ui = game.get_node("ObjectiveUI")
	_check(ui._label.text == director.objective_text, "initial objective seeded without emission")
	_check(ui._panel.visible and not game.get_node("DebugOverlay").visible, "startup keeps the teaching prompt visible")
	_check(director.phase == director.Phase.INTRO, "F5 starts at INTRO")
	var spawn: Vector3 = game.mother.position
	Input.action_press("intent_forward")
	await _step(150)
	Input.action_release("intent_forward")
	_check(game.mother.position == spawn and game.enemy.threat_level == 0.0, "INTRO gates motion and threat")
	var zone_label: Label = game.get_node("GameplayZones/ZoneDebug/Status")
	_check(ui._label.get_global_rect().end.y <= zone_label.get_global_rect().position.y,
		"objective reserves zone strip: objective=%s zone=%s viewport=%s" % [
			ui._label.get_global_rect(), zone_label.get_global_rect(), root.get_visible_rect()])
	await _key(KEY_ENTER)
	await _step(1)
	_check(director.phase == director.Phase.LEARN, "Enter starts LEARN")
	_check(ui._label.get_global_rect().end.y <= zone_label.get_global_rect().position.y,
		"full tutorial prompts fit above existing zone strip")
	await _key(KEY_ENTER, true)
	_check(director.phase == director.Phase.LEARN, "key repeat cannot skip learning")
	Input.action_press("intent_forward")
	await _step(40)
	Input.action_release("intent_forward")
	_check(director.phase == director.Phase.LEARN, "W alone leaves remaining tutorial prompts")
	for action in ["intent_back", "intent_left", "intent_right", "intent_attack"]:
		Input.action_press(action)
		await _step(8)
		Input.action_release(action)
		await _step(1)
	_check(director.phase == director.Phase.GUARD, "W/S/A/D/attack and departure finish learning")
	_check(phases == 2 and objectives > phases, "tutorial updates prompts without extra phase transitions")
	_check(practice_attacks == 1 and game.enemy.threat_level == 0.0, "practice attack is semantic placeholder only")
	# E02 now walks from the authored E shore through the actual waterway.
	for i in range(9000):
		if director.phase == director.Phase.WARNING:
			break
		await _step(1)
	_check(director.phase == director.Phase.WARNING and game.warning.visible, "existing threat raises WARNING")
	_check(ui._label.text == director.objective_text, "subscriber tracks warning objective")
	var warning_objectives := objectives
	await _step(240)
	_check(phases == 3 and objectives == warning_objectives and warnings == 1, "sustained warning emits one semantic event and objective")
	_check(game.debug_text().contains("phase: WARNING"), "F1 data contains phase")
	var overlay = game.get_node("DebugOverlay")
	_check(not ui._panel.visible and not game.warning.is_visible_in_tree(), "gameplay readouts start hidden")
	await _key(KEY_F1)
	_check(overlay.visible and ui._panel.visible and game.warning.is_visible_in_tree(), "F1 shows debug, objective and alert text")
	await _key(KEY_F1)
	_check(not overlay.visible and not ui._panel.visible and not game.warning.is_visible_in_tree(), "F1 hides gameplay readouts again")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(director.snapshot()))
	await _key(KEY_R)
	await _step(2)
	_check(director.phase == director.Phase.INTRO and game.mother.position == spawn, "R resets level and actors")
	_check(director.restore_snapshot(saved), "JSON phase/objective snapshot restores")
	_check(director.phase == director.Phase.WARNING and ui._label.text == director.objective_text, "restore publishes coherent objective")
	var count := phases
	_check(director.restore_snapshot(saved) and phases == count, "same snapshot emits no duplicate phase")
	_check(objectives > phases, "tutorial objective updates remain independent of phase")
	for invalid in [
		{"phase": 5, "objective_id": "first_resolved"},
		{"phase": 1.5, "objective_id": "learn"},
		{"phase": 1, "objective_id": "warning"},
		{"phase": 1, "objective_id": "learn", "learn_travel": -1},
		{"phase": 1, "objective_id": "learn", "learn_actions": 32},
		{"phase": 3, "objective_id": "warning", "near_threat": true},
	]:
		_check(not director.restore_snapshot(invalid) and director.phase == director.Phase.WARNING, "invalid snapshot rejected atomically")
	for retry in range(3):
		await _key(KEY_R)
		count = phases
		var objective_count := objectives
		await _key(KEY_R)
		_check(phases == count and objectives == objective_count, "repeated R does not duplicate signals")
		await _key(KEY_ENTER)
		await _key(KEY_ENTER)
		_check(director.phase == director.Phase.GUARD, "learning skip remains repeatable")
		_check(director.objective_changed.get_connections().size() == 2, "reset does not reconnect UI")
	await _key(KEY_J)
	_check(director.phase == director.Phase.LEARN and game.enemy.threat_level == 0, "debug restart initializes actors")
	await _key(KEY_K)
	await _key(KEY_L)
	_check(director.phase == director.Phase.WARNING and game.enemy.behavior == game.enemy.Behavior.APPROACH, "debug warning uses guarded event")
	count = phases
	await _key(KEY_L)
	_check(phases == count, "debug warning is idempotent")
	await _warning_boundary()
	await _routes()
	await _resolve_orders()
	await _key(KEY_J)
	Input.action_press("intent_left")
	await _step(2)
	Input.action_release("intent_left")
	saved = JSON.parse_string(JSON.stringify(director.snapshot()))
	await _key(KEY_R)
	_check(director.restore_snapshot(saved) and director._learn_actions == 4, "JSON restores tutorial progress")
	_check(ui._label.text.contains("✓ A"), "restored tutorial publishes prompt progress")
	game.free()
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	_check(game.director.phase == game.director.Phase.INTRO, "scene reload resets phase")
	_check(game.director.objective_changed.get_connections().size() == 1, "scene reload has one UI subscription")
	game.free()
	OS.delay_msec(150)
	print("DIRECTOR_TEST: %d checks / %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _warning_boundary() -> void:
	await _key(KEY_R)
	await _key(KEY_ENTER)
	await _key(KEY_ENTER)
	game.guard_seconds = 1000.0
	var count := warnings
	game.enemy.position = game.offspring + Vector3(0, 0, -game.enemy.nest_danger_radius - 1.0)
	game.enemy.start_approach(true)
	await _step(2)
	_check(game.director.phase == game.director.Phase.GUARD and warnings == count, "outside NestOuterZone has no warning")
	game.enemy.position = game.offspring + Vector3(0, 0, -game.enemy.nest_danger_radius + 0.1)
	await _step(2)
	_check(game.director.phase == game.director.Phase.WARNING and warnings == count + 1, "tegu crossing NestDangerZone raises one warning")
	await _step(240)
	_check(warnings == count + 1, "remaining in NestOuterZone never repeats warning feedback")


func _routes() -> void:
	var director = game.director
	var zones = game.get_node("GameplayZones")
	for route in ["RootChannelZone", "OpenWaterZone", "AmbushZone", "ThreatBankZone"]:
		await _key(KEY_J)
		await _key(KEY_K)
		await _key(KEY_L)
		var count := warnings
		game.mother.global_position = zones.get_node(route).global_position
		await _step(3)
		_check(director.phase == director.Phase.APPROACH, route + " equally advances WARNING without attack")
		game.mother.global_position = zones.get_node("AmbushZone").global_position
		await _step(3)
		_check(director.objective_id == "observe_threat", route + " reaches same D/E objective")
		var saved: Dictionary = JSON.parse_string(JSON.stringify(director.snapshot()))
		_check(director.restore_snapshot(saved), "APPROACH snapshot restores")
		var count_objectives := objectives
		game.mother.global_position = zones.get_node("OpenWaterZone").global_position
		await _step(3)
		_check(director.objective_id == "observe_threat" and objectives == count_objectives, "route switch does not regress target")
		_check(warnings == count, "route updates and snapshot do not replay warning")
		game.enemy.debug_flee() # Isolate phase behavior; actual hits use CombatResolver.
		await _step(240)
		_check(director.phase == director.Phase.FIRST_RESOLVED, "either route resolves without attacking")


func _resolve_orders() -> void:
	game.set_physics_process(false)
	var director = game.director
	var enemy = game.enemy
	# Each replay restores a removed actor, including early unseen retreat.
	# Confirmed exit is the only live-enemy completion input.
	for entry in [director.Phase.GUARD, director.Phase.WARNING, director.Phase.APPROACH]:
		game.reset_loop()
		enemy = game.enemy
		director.start_level()
		director.finish_learning(true)
		game.guard_seconds = 1000.0
		if entry != director.Phase.GUARD:
			director.report_offspring_danger()
		if entry == director.Phase.APPROACH:
			director.observe_zone("C")
		_check(not enemy.perception.target_confirmed, "replay starts without visual evidence")
		enemy.debug_flee()
		for i in 120:
			game._physics_process(1.0 / 60.0)
		_check(director.phase == entry and not enemy.resolved, "flee alone cannot skip continuous outside dwell")
		for i in 65:
			game._physics_process(1.0 / 60.0)
		_check(director.phase == director.Phase.FIRST_RESOLVED, "GUARD/WARNING/APPROACH accept unseen nonlethal retreat")
		_check(director.weak_resolution == {"enemy_id": enemy.enemy_id, "method": "repelled"}, "resolution records semantic source without a kill")
		_check(game.get_node("ObjectiveUI")._label.text == director.objective_text, "FIRST_RESOLVED prompt is observable")
		var before := searches
		var count := phases
		_check(not director.report_weak_threat_resolved(enemy.enemy_id, "duplicate") and phases == count, "repeated resolution cannot restart transition")
		director.advance(director.first_resolved_seconds * 0.5)
		_check(director.phase == director.Phase.FIRST_RESOLVED and searches == before, "short transition does not skip its prompt")
		director.advance(director.first_resolved_seconds)
		director.advance(10.0)
		_check(director.phase == director.Phase.SEARCH_ENCOUNTER and searches == before + 1, "one search interface event, no automatic future completion")
		_check(not director.report_offspring_danger(), "old warning cannot regress resolved encounter")
	# Re-entering danger resets the dwell; remaining outside while approaching
	# is not resolution. Pin movement to isolate semantic timing from navigation.
	game.reset_loop()
	enemy = game.enemy
	director.start_level()
	director.finish_learning(true)
	game.guard_seconds = 1000.0
	enemy.wander_speed = 0.0
	for i in 240:
		game._physics_process(1.0 / 60.0)
	_check(not enemy.resolved and director.phase == director.Phase.GUARD, "ordinary outside patrol never resolves encounter")
	enemy.flee_speed = 0.0
	enemy.debug_flee()
	for i in 120:
		game._physics_process(1.0 / 60.0)
	enemy.global_position = game.offspring + Vector3(5, 0, 0)
	game._physics_process(1.0 / 60.0)
	_check(enemy._outside == 0.0 and not enemy.resolved, "danger re-entry clears accumulated safe time")
	enemy.global_position = enemy.spawn
	enemy.flee_speed = 4.0
	for i in 120:
		game._physics_process(1.0 / 60.0)
	_check(not enemy.resolved, "safe intervals cannot be added across re-entry")
	for i in 65:
		game._physics_process(1.0 / 60.0)
	_check(director.phase == director.Phase.FIRST_RESOLVED, "fresh continuous dwell resolves after re-entry")
	var before := searches
	game.reset_loop()
	enemy = game.enemy
	director.advance(20.0)
	_check(director.phase == director.Phase.INTRO and searches == before and director.weak_resolution.is_empty(), "reset cancels transition and clears outcome")
	_check(not director.report_weak_threat_resolved(enemy.enemy_id, "stale"), "INTRO rejects stale outcome")
	# Task A: one actual impact kills the weak enemy; no escape is required for a corpse.
	director.start_level()
	director.finish_learning(true)
	director.report_offspring_danger()
	director.observe_zone("C")
	enemy.flee_speed = 4.0
	enemy.global_position = Vector3(0, 0.35, 0.3)
	game.mother.global_position = Vector3(0, 0.35, 2.3)
	game.mother.rotation = Vector3.ZERO
	game._try_attack()
	for i in 10:
		game._physics_process(1.0 / 60.0)
	_check(not enemy.last_hit.is_empty() and not enemy.resolved and director.phase == director.Phase.APPROACH, "windup and lethal reaction precede death resolution")
	for i in 30:
		game._physics_process(1.0 / 60.0)
		if enemy.resolved:
			break
	_check(enemy.resolved and enemy.behavior == enemy.Behavior.DEAD and director.phase == director.Phase.FIRST_RESOLVED and director.weak_resolution.get("method") == "killed", "lethal reaction reaches FIRST_RESOLVED through semantic event")
	game.reset_loop()
	enemy = game.enemy
	game.set_physics_process(true)


func _feedback_event(event: String, _strength: float, _played: bool) -> void:
	if event == "offspring_warning":
		warnings += 1
	elif event in ["attack_weak", "attack_strong"]:
		practice_attacks += 1


func _phase_changed(_old: int, _next: int, _reason: String) -> void:
	phases += 1


func _objective_changed(_id: String, _text: String) -> void:
	objectives += 1
	_check(game.director.objective_text == _text, "signal sees committed objective")


func _key(code: Key, echo: bool = false) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	key.echo = echo
	Input.parse_input_event(key)
	key = key.duplicate()
	key.pressed = false
	Input.parse_input_event(key)
	await _step(1)


func _step(frames: int) -> void:
	for frame in range(frames):
		await physics_frame
		await process_frame


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("DIRECTOR_TEST: " + message)
