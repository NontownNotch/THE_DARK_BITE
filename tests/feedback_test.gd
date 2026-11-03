extends SceneTree
## Semantic scheduling + real scene wiring. No physical hardware claims.

class OutputProbe extends Node:
	var connected := true
	var pulses: Array[Vector3] = []
	var stops := 0
	func request_rumble(weak: float, strong: float, seconds: float) -> bool:
		if not connected:
			return false
		pulses.append(Vector3(weak, strong, seconds))
		return true
	func stop_feedback() -> void:
		stops += 1

var failures := 0
var checks := 0
var events: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var manager = game.feedback
	manager.set_process(false)
	manager.event_reported.connect(func(event, _strength, _played): events.append(event))
	manager.emit_event("offspring_warning")
	_check(manager.debug_text().contains("audio/UI (no rumble request)"), "keyboard reports semantic events without hardware")
	_check(game.gateway.debug_text().contains("HD Haptics=UNVERIFIED"), "advanced capability remains explicit")
	await process_frame
	var overlay: Node
	for child in game.get_children():
		if child.get_script() == load("res://scripts/ui/debug_overlay.gd"):
			overlay = child
	if overlay != null:
		overlay._refresh()
	_check(overlay != null and overlay._label.text.contains("offspring_warning"), "actual F1 label observes event")

	var probe := OutputProbe.new()
	root.add_child(probe)
	manager.adapter = probe
	manager.reset()
	manager.emit_event("attack_weak")
	var weak: Vector3 = probe.pulses.back()
	var weak_audio: PackedByteArray = manager._player.stream.data
	manager.emit_event("attack_strong")
	_check(probe.pulses.back().y > weak.y and manager._player.stream.data != weak_audio, "weak/strong impact differ in rumble and audio")
	manager.emit_event("offspring_warning")
	var warning_audio: PackedByteArray = manager._player.stream.data
	var count := probe.pulses.size()
	_check(not manager.emit_event("water_ripple") and probe.pulses.size() == count, "warning preempts ripple without stacking")
	_check(not manager.emit_event("attack_weak"), "warning has priority over impact")
	_check(warning_audio != weak_audio, "warning tone differs from attack")
	manager._process(1.0)
	_check(manager.active_event.is_empty() and manager._remaining == 0.0, "finite pulse expires to idle")
	manager.emit_event("threat_fade", 0.8)
	var high_danger: Vector3 = probe.pulses.back()
	manager._process(1.0)
	manager.emit_event("threat_fade", 0.2)
	_check(probe.pulses.back().x < high_danger.x and probe.pulses.back().y > high_danger.y,
		"falling threat reduces enemy motor and raises offspring motor")
	_check(is_equal_approx(manager.enemy_weight, 0.2) and is_equal_approx(manager.offspring_weight, 0.8), "UI exposes crossfade weights")
	manager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	count = probe.pulses.size()
	_check(not manager._player.playing and manager.active_event.is_empty(), "focus loss stops audio and rumble")
	manager.emit_event("attack_strong")
	_check(probe.pulses.size() == count, "unfocused semantic events cannot restart hardware")
	manager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	_check(probe.pulses.size() == count, "focus return does not replay old output")
	manager.emit_event("attack_strong")
	probe.connected = false
	manager._process(1.0)
	_check(manager.emit_event("return_home") and manager.history[0].contains("no rumble request"), "disconnect mid-pulse degrades safely to audio/UI")
	_check(not manager.emit_event("unknown") and not manager.emit_event("attack_weak", NAN), "invalid events rejected")
	manager.reset()
	_check(manager.history.is_empty() and not manager._player.playing, "reset clears output and history")

	# Drive the existing loop synchronously, using its keyboard/default adapter path.
	manager.adapter = game.gateway.controller
	game.reset_loop()
	game.guard_seconds = 0.0
	game.enemy.position = game.offspring + Vector3(0, 0, 6)
	events.clear()
	game._physics_process(0.1)
	_check("offspring_warning" in events, "loop emits offspring alarm")
	game._try_attack()
	_check(not "attack_weak" in events, "out-of-range attack has no impact event")
	game._cooldown = 0.0
	game.mother.position = game.enemy.position + Vector3(0, 0, 1)
	manager._process(1.0)
	game._try_attack("strong")
	_check("attack_strong" in events and game.state == game.State.DISENGAGE, "accepted strong attack reaches feedback")
	for i in range(5):
		manager._process(0.4)
		game._physics_process(0.4)
	_check("threat_fade" in events and manager.enemy_weight == 0.0 and manager.offspring_weight == 1.0, "loop completes danger-to-offspring crossfade")
	manager._process(1.0)
	game.state = game.State.RETURN
	game._update_feedback(0.1, game.mother.position)
	_check("return_home" in events, "RETURN transition emits home cue")
	manager._process(1.0)
	game._update_feedback(1.0, game.mother.position - Vector3(1, 0, 0))
	_check("water_ripple" in events, "actual displacement emits bounded ripple")
	game.reset_loop()
	game.enemy.start_approach()
	game.mother.position = game.enemy.position + Vector3(0, 0, 1)
	game._try_attack()
	_check("attack_weak" in events, "keyboard default produces weak impact")
	_check(not game.gateway.controller.request_rumble(1.0, 1.0, 0.2), "native adapter without selected device rejects output")
	print("FEEDBACK_TEST: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	game.free()
	probe.free()
	# Allow the audio mix thread to release stopped playbacks before tree shutdown.
	await create_timer(0.15).timeout
	quit(0 if failures == 0 else 1)


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FEEDBACK_TEST: " + message)
