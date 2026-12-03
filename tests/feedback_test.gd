extends SceneTree
## Semantic scheduling + real scene wiring. No physical hardware claims.

class OutputProbe extends Node:
	var connected := true
	var pulses: Array[Vector3] = []
	var stops := 0
	var trigger_ready := false
	var trigger_pulses: Array[bool] = []
	var trigger_drops := 0
	var released := false
	func request_rumble(weak: float, strong: float, seconds: float) -> bool:
		if not connected:
			return false
		pulses.append(Vector3(weak, strong, seconds))
		return true
	func stop_feedback(keep_triggers: bool = false) -> void:
		stops += 1
		if not keep_triggers:
			trigger_ready = false
	func update_attack_feedback(ready: bool, controls_released: bool = true) -> void:
		trigger_ready = ready and connected
		released = controls_released
	func request_attack_trigger(strong: bool, gain: float) -> bool:
		if not trigger_ready:
			return false
		trigger_drops += 1
		if gain <= 0.0:
			return false
		trigger_pulses.append(strong)
		return true

class TriggerProbe extends "res://scripts/input/dualsense_triggers.gd":
	var commands: Array[Dictionary] = []
	func _start() -> void:
		_attempted = true
	func _send(command: Dictionary) -> bool:
		commands.append(command.duplicate())
		return true

var failures := 0
var checks := 0
var events: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	_wall_checks()
	var game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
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
	manager.update_attack_controls(true)
	_check(probe.trigger_ready and manager.attack_triggered("weak"), "attack readiness enables weak trigger recoil")
	_check(manager.attack_triggered("strong") and probe.trigger_pulses.back(), "strong trigger grade forwarded")
	manager.emit_event("attack_weak")
	var weak: Vector3 = probe.pulses.back()
	var weak_audio: PackedByteArray = manager._player.stream.data
	manager.emit_event("attack_strong")
	_check(probe.pulses.back().y > weak.y and manager._player.stream.data != weak_audio, "weak/strong impact differ in rumble and audio")
	manager.emit_event("offspring_warning")
	_check(not probe.trigger_ready and not manager.attack_triggered("strong"), "warning preempts trigger recoil")
	manager.update_attack_controls(true, false)
	var drops := probe.trigger_drops
	_check(not manager.attack_triggered("strong") and probe.trigger_drops == drops + 1,
		"warning suppresses vibration but still requests immediate wall release")
	_check(not probe.released, "normalized release state reaches output adapter")
	var warning_audio: PackedByteArray = manager._player.stream.data
	var count := probe.pulses.size()
	_check(not manager.emit_event("water_ripple") and probe.pulses.size() == count, "warning preempts ripple without stacking")
	_check(not manager.emit_event("attack_weak"), "warning has priority over impact")
	_check(warning_audio != weak_audio, "warning tone differs from attack")
	manager._process(1.0)
	_check(manager.active_event.is_empty() and manager._remaining == 0.0, "finite pulse expires to idle")
	manager.update_attack_controls(true)
	manager.emit_event("water_ripple")
	manager._process(1.0)
	_check(probe.trigger_ready, "ripple and event expiry preserve trigger readiness")
	manager.emit_event("threat_fade", 0.8)
	var high_danger: Vector3 = probe.pulses.back()
	manager._process(1.0)
	manager.emit_event("threat_fade", 0.2)
	_check(probe.pulses.back().x < high_danger.x and probe.pulses.back().y > high_danger.y,
		"falling threat reduces enemy motor and raises offspring motor")
	_check(is_equal_approx(manager.enemy_weight, 0.2) and is_equal_approx(manager.offspring_weight, 0.8), "UI exposes crossfade weights")
	manager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	manager.update_attack_controls(true)
	_check(not probe.trigger_ready and not manager.attack_triggered("weak"), "focus loss gates resistance and recoil")
	count = probe.pulses.size()
	_check(not manager._player.playing and manager.active_event.is_empty(), "focus loss stops audio and rumble")
	manager.emit_event("attack_strong")
	_check(probe.pulses.size() == count, "unfocused semantic events cannot restart hardware")
	manager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	_check(probe.pulses.size() == count, "focus return does not replay old output")
	_check(manager.emit_event("return_home") and probe.pulses.size() == count + 1
		and not manager._player.playing, "return begins with its normal rumble and no tone")
	manager._process(1.0)
	_check(manager.emit_event("jaguar_lost_target") and manager._player.playing,
		"the jaguar event can still use the shared tone profile")
	manager._process(1.0)
	var guard_audio: Array[StringName] = []
	var guard_haptics: Array[StringName] = []
	manager.guard_audio_requested.connect(func(event, _quality): guard_audio.append(event))
	manager.guard_haptic_requested.connect(func(event, _quality): guard_haptics.append(event))
	manager.report_guard_event(&"forced_return", &"guard")
	manager.report_guard_event(&"reunion", &"gentle")
	_check(guard_audio == [&"reunion"] and guard_haptics == [&"forced_return", &"reunion"],
		"guard return suppresses only the return audio request")
	manager.emit_event("attack_strong")
	probe.connected = false
	manager._process(1.0)
	_check(manager.emit_event("return_home") and manager.history[0].contains("no audio or rumble request")
		and not manager._player.playing, "a disconnected adapter leaves a silent return event")
	_check(not manager.emit_event("unknown") and not manager.emit_event("attack_weak", NAN), "invalid events rejected")
	manager.reset()
	_check(manager.history.is_empty() and not manager._player.playing, "reset clears output and history")
	_check(not probe.trigger_ready, "reset clears trigger effects")
	manager.rumble_gain = 0.0
	manager.update_attack_controls(true)
	_check(not manager.attack_triggered("strong"), "zero gain suppresses trigger recoil")
	manager.rumble_gain = 0.7

	# Drive the existing loop synchronously, using its keyboard/default adapter path.
	manager.adapter = game.gateway.controller
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	events.clear()
	game.director.report_offspring_danger()
	_check("offspring_warning" in events, "director alarm reaches feedback")
	game._try_attack()
	game.combat.advance(0.2, game.mother, [])
	_check(not "attack_weak" in events, "miss has no hit impact event")
	game.combat.reset()
	game.mother.global_position = Vector3(0, 0.35, 2.3)
	game.mother.rotation = Vector3.ZERO
	game.enemy.global_position = Vector3(0, game.enemy.spawn.y, 0.3)
	game.enemy.start_approach(true)
	await physics_frame
	manager._process(1.0)
	game._try_attack("strong")
	game.combat.advance(0.2, game.mother, [game.enemy])
	_check("attack_strong" in events and game.state == game.State.DISENGAGE, "accepted strong attack reaches feedback")
	manager._process(1.0)
	game.state = game.State.RETURN
	game._update_feedback(0.1, game.mother.position)
	_check("return_home" in events and not manager._player.playing, "RETURN reports the transition without a tone")
	manager._process(1.0)
	game._update_feedback(1.0, game.mother.position - Vector3(1, 0, 0))
	_check("water_ripple" in events, "actual displacement emits bounded ripple")
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	game.enemy.start_approach(true)
	game.mother.global_position = Vector3(0, 0.35, 2.3)
	game.enemy.global_position = Vector3(0, game.enemy.spawn.y, 0.3)
	await physics_frame
	game._try_attack()
	game.combat.advance(0.2, game.mother, [game.enemy])
	_check("attack_weak" in events, "keyboard default produces weak impact")
	_check(not game.gateway.controller.request_rumble(1.0, 1.0, 0.2), "native adapter without selected device rejects output")
	# Accepted windup requests recoil even on a miss; cooldown/phase rejections do not.
	manager.adapter = probe
	probe.connected = true
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	manager.update_attack_controls(true)
	count = probe.trigger_pulses.size()
	game._try_attack("strong")
	_check(probe.trigger_pulses.size() == count + 1, "accepted windup triggers once before hit resolution")
	game._try_attack("strong")
	_check(probe.trigger_pulses.size() == count + 1, "cooldown/windup rejects repeated trigger recoil")
	game.gateway.recalibration_requested.emit()
	_check(not probe.trigger_ready, "T signal clears trigger output")
	manager.update_attack_controls(true)
	game.gateway.motion_interrupted.emit()
	_check(not probe.trigger_ready, "mode/disconnect interruption clears trigger output")
	game.state = game.State.RETURN
	game.combat.reset()
	game._try_attack("strong")
	_check(probe.trigger_pulses.size() == count + 1, "RETURN rejects trigger recoil")
	var native = game.gateway.controller
	native.update_attack_feedback(true)
	_check(not native.request_attack_trigger(true, 1.0) and native.adaptive_triggers._pid < 0,
		"no selected controller starts no HID process")
	print("FEEDBACK_TEST: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	game.free()
	probe.free()
	# Allow the audio mix thread to release stopped playbacks before tree shutdown.
	await create_timer(0.15).timeout
	quit(0 if failures == 0 else 1)


func _wall_checks() -> void:
	var trigger := TriggerProbe.new()
	trigger.set_ready(true, false)
	_check(trigger.commands.is_empty(), "held controls on entry cannot establish a wall")
	trigger.set_ready(true, true)
	_check(trigger.commands.back() == {"mode": "feedback", "start": 1, "force": 8},
		"early wall uses maximum supported force")
	trigger.set_ready(true, false)
	_check(trigger.attack(false, 0.7) and trigger.commands.back().mode == "off",
		"accepted trigger removes wall immediately before recoil")
	var count := trigger.commands.size()
	trigger.advance(0.02)
	_check(trigger.commands.size() == count, "wall release gap contains no vibration")
	trigger.set_ready(true, false)
	trigger.advance(0.021)
	_check(trigger.commands.back().mode == "vibration" and trigger.commands.back().force == 4,
		"enhanced weak recoil follows release gap")
	count = trigger.commands.size()
	trigger.advance(1.0)
	trigger.set_ready(true, false)
	_check(trigger.commands.size() == count and not trigger.attack(true, 0.7),
		"held controls neither rebuild wall nor replay recoil")
	trigger.set_ready(true, true)
	_check(trigger.commands.back().mode == "feedback", "both released reestablish wall")
	trigger.attack(true, 0.7)
	trigger.advance(0.041)
	_check(trigger.commands.back().force == 6 and trigger.commands.back().force < trigger.resistance_force,
		"enhanced strong recoil stays below wall force and distinct from weak")
	trigger.set_ready(true, true)
	trigger.attack(false, 0.7)
	trigger.stop()
	count = trigger.commands.size()
	trigger.advance(1.0)
	_check(trigger.commands.size() == count and trigger.commands.back().mode == "off",
		"focus/calibration stop cancels delayed recoil")
	trigger.set_ready(true, true)
	_check(not trigger.attack(false, 0.0) and trigger.commands.back().mode == "off",
		"muted recoil still drops wall")
	trigger.set_ready(true, false)
	_check(trigger.commands.back().mode == "off", "muted held trigger stays released")
	trigger.set_ready(true, true)
	trigger.attack(false, 0.7)
	trigger.set_ready(true, true)
	count = trigger.commands.size()
	trigger.advance(1.0)
	_check(trigger.commands.size() == count and trigger.commands.back().mode == "feedback",
		"release before delayed recoil cancels stale vibration")
	trigger.attack(false, 0.7)
	trigger.enabled = false
	trigger.advance(1.0)
	_check(trigger.commands.back().mode == "off" and trigger._pending_recoil.is_empty(),
		"disabling trigger output cancels pending recoil")


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FEEDBACK_TEST: " + message)
