extends SceneTree
## F01 integration against the real F5 scene; no physical hardware claims.

var game
var failures := 0
var checks := 0
var phases := 0
var objectives := 0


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
	var ui = game.get_node("ObjectiveUI")
	_check(ui._label.text == director.objective_text, "initial objective seeded without emission")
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
	await _key(KEY_ENTER, true)
	_check(director.phase == director.Phase.LEARN, "key repeat cannot skip learning")
	Input.action_press("intent_forward")
	await _step(40)
	Input.action_release("intent_forward")
	_check(director.phase == director.Phase.GUARD, "actual safe movement finishes minimal learning")
	_check(phases == 2 and objectives == 2, "one phase/objective event per transition")
	for i in range(1200):
		if director.phase == director.Phase.WARNING:
			break
		await _step(1)
	_check(director.phase == director.Phase.WARNING and game.warning.visible, "existing threat raises WARNING")
	_check(ui._label.text == director.objective_text, "subscriber tracks warning objective")
	await _step(120)
	_check(phases == 3 and objectives == 3, "sustained warning does not spam events")
	_check(game.debug_text().contains("phase: WARNING"), "F1 data contains phase")
	var overlay = game.get_node("DebugOverlay")
	await _key(KEY_F1)
	_check(not overlay.visible and ui.visible, "F1 hides debug independently of objective")
	await _key(KEY_F1)
	_check(overlay.visible, "F1 restores debug")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(director.snapshot()))
	await _key(KEY_R)
	await _step(2)
	_check(director.phase == director.Phase.INTRO and game.mother.position == spawn, "R resets level and actors")
	_check(director.restore_snapshot(saved), "JSON phase/objective snapshot restores")
	_check(director.phase == director.Phase.WARNING and ui._label.text == director.objective_text, "restore publishes coherent objective")
	var count := phases
	_check(director.restore_snapshot(saved) and phases == count, "same snapshot emits no duplicate phase")
	_check(objectives == phases, "one objective signal per changed phase")
	for invalid in [
		{"phase": 4, "objective_id": "approach"},
		{"phase": 1.5, "objective_id": "learn"},
		{"phase": 1, "objective_id": "warning"},
		{"phase": 1, "objective_id": "learn", "learn_travel": -1},
	]:
		_check(not director.restore_snapshot(invalid) and director.phase == director.Phase.WARNING, "invalid snapshot rejected atomically")
	for retry in range(3):
		await _key(KEY_R)
		count = phases
		await _key(KEY_R)
		_check(phases == count and objectives == count, "repeated R does not duplicate signals")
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
