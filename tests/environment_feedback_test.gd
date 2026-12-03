extends SceneTree
## Region semantics, speed scaling, additive layers and interruption wiring; fake output only.

class Probe extends Node:
	var commands: Array[Dictionary] = []
	var stops := 0
	func request_environment(command: Dictionary) -> bool:
		commands.append(command.duplicate(true))
		return true
	func stop_feedback(_keep: bool = false) -> void:
		stops += 1

var failures := 0
var checks := 0


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)


func _run() -> void:
	var open := {"zone_id": "C", "haptic_environment": "OpenWater"}
	var roots := {"zone_id": "B", "haptic_environment": "RootWater"}
	var water = load("res://scripts/feedback/water_feedback.gd").new()
	var probe := Probe.new()
	root.add_child(probe)
	check(water.is_root_water(roots), "root region property enables friction")
	check(not water.is_root_water(open), "open region property disables friction")
	check(not water.is_root_water({"environment_kind": "CoverZone"}), "cover alone never invents root water")
	water.update(.1, 2.25, 4.5, open, probe)
	var slow: Dictionary = probe.commands.back()
	water.update(.1, 4.5, 4.5, open, probe)
	var fast: Dictionary = probe.commands.back()
	check(fast.water > slow.water and fast.friction == 0.0, "actual speed raises flow; open water has no roots")
	water.update(.1, 4.5, 4.5, roots, probe)
	var narrow: Dictionary = probe.commands.back()
	check(narrow.water == fast.water and narrow.friction > 0, "narrow roots overlay without reducing water")
	water.update(.1, 0, 4.5, roots, probe)
	check(probe.commands.back().water == 0 and probe.commands.back().friction == 0, "no displacement releases both layers")
	var manager = load("res://scripts/feedback/feedback_manager.gd").new()
	manager.adapter = probe
	root.add_child(manager)
	manager.update_environment(.1, 4.5, 4.5, roots)
	var stops_before := probe.stops
	manager.update_environment(.1, 4.5, 4.5, roots, false)
	check(probe.stops > stops_before and not manager.water_feedback.is_active(), "paused context stops active environment immediately")
	manager.update_environment(.1, 4.5, 4.5, roots)
	var count := probe.commands.size()
	manager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(probe.stops > 0, "focus loss reaches adapter stop")
	manager.update_environment(.1, 4.5, 4.5, roots)
	check(probe.commands.size() == count, "unfocused environment cannot restart")
	manager._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	manager._remaining = .2
	manager._priority = 4
	manager.update_environment(.1, 4.5, 4.5, roots)
	check(probe.commands.size() == count, "alarm priority blocks environment")
	manager.reset()
	manager.use_movement_audio(preload("res://assets/audio/Output 1-2.wav"))
	manager.water_feedback.movement_loop = true
	manager.update_environment(.1, 4.5, 4.5, open)
	check(probe.commands.back().movement > 0 and manager._movement_player.playing, "the shared movement loop starts both outputs")
	stops_before = probe.stops
	manager._notification(Node.NOTIFICATION_PAUSED)
	check(probe.commands.back().movement == 0 and not manager.water_feedback.is_active()
		and not manager._movement_player.playing and probe.stops == stops_before,
		"pause releases the movement layer without stopping unrelated output")
	var game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	game.feedback.adapter = probe
	var zones: Node3D = game.get_node("GameplayZones")
	var root_area: Node3D = zones.get_node("RootChannelZone")
	check(zones.get_exposure_at(root_area.global_position).haptic_environment == "RootWater", "authored root Area exposes property")
	root_area.haptic_environment = "OpenWater"
	check(zones.get_exposure_at(root_area.global_position).haptic_environment == "OpenWater", "Inspector property changes context without changing dimensions")
	game.director.start_level()
	game.director.finish_learning(true)
	game._update_environment(.1, game.mother.position - Vector3(.45, 0, 0), true)
	check(probe.commands.back().water > 0, "main scene measures displacement through feedback manager")
	check(game.water_haptics == game.feedback.water_feedback, "main Inspector resource is the live environment configuration")
	game.gateway.motion_interrupted.emit()
	check(game.water_haptics.status == "water: idle", "input interruption clears environment state")
	game.free()
	manager.free()
	probe.free()
	print("ENVIRONMENT_FEEDBACK_TEST: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
