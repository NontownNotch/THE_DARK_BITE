extends SceneTree
## Production F5 composition, real terrain; no camera, hardware or layout edits.
const DT := 1.0 / 60
var game
var actor
var checks := 0
var failures := 0
var contacts := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tick(count: int) -> void:
	for i in count:
		game._physics_process(DT)

func place(distance: float) -> void:
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	actor.global_position = actor.motion.ground(Vector3(20, 0, -44))
	actor.rotation.y = -PI * .5
	actor.routine.motion.points.clear()
	game.mother.global_position = actor.motion.ground(Vector3(20 + distance, 0, -44))
	game.mother.clear_motion()
	game.enemy.set_physics_process(false)
	game.enemy.global_position = game.enemy.spawn

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	game.feedback.audio_gain = 0.0
	actor = game.jaguar
	actor.mother_struck.connect(func(): contacts += 1)
	await physics_frame
	await physics_frame
	check(actor.scene_file_path == "res://scenes/level01/jaguar_actor.tscn", "Main creates the production composed actor")
	check(game.get_node("Jaguar") == actor and game.find_children("Jaguar", "MeshInstance3D", false, false).size() == 1, "one Jaguar, no old AI actor")
	check(actor.routine.actor == actor and actor.territory.routes == game.mother.routes, "real mother routes and territory bound")
	check(actor.encounter.receiver == actor.receiver and actor.receiver.top_level, "combat uses mother pose receiver")
	check(actor.mesh.radius == actor.motion._body.radius, "visible orange body fits swept collision")
	check(actor.has_method("receive_attack") and actor.health.stealth_hit_count == 0, "J09 receiver starts with no stealth damage")
	var home: Vector3 = actor.global_position
	tick(30)
	check(actor.global_position == home and actor.investigation.now == game.noise.current_time(), "intro freezes AI and clock stays aligned")
	game.director.start_level()
	game.director.finish_learning(true)
	var moved := false
	# A valid initial REST lasts up to12s; movement must follow without any input.
	for i in 1200:
		tick(1)
		moved = moved or actor.global_position.distance_to(home) > .1
	check(moved, "normal gameplay autonomously moves after initial activity on real F territory")
	check(absf(actor.investigation.now - game.noise.current_time()) < .000001, "production noise and perception share one monotonic clock")
	place(6)
	tick(43)
	check(actor.encounter.state == "CHASE", "real mother continuously confirmed and chased")
	check(actor.receiver.global_transform == game.mother.global_transform, "receiver follows real mother, not Jaguar")
	var snapshot: Vector3 = actor.encounter.last_seen
	var frozen_time: float = actor.encounter.last_seen_time
	# Move mother outside real sight range. No perception/AI flag is forced.
	game.mother.global_position = actor.motion.ground(game.mother.routes.anchor("A"))
	tick(37)
	check(actor.encounter.state == "SEARCH", "actual production sight loss starts search")
	check(actor.encounter.search.last_known_position == snapshot and actor.encounter.search.last_seen_time == frozen_time, "frozen production visual evidence")
	check(actor.is_chasing(), "search is not treated as safe for autonomous return")
	tick(900)
	check(actor.encounter.search.search_end_reason == "TIMEOUT" and not actor.encounter.search.active, "production search expires")
	check(actor.investigation.state == "ROUTINE", "failed search restores autonomous routine")
	check(game.director.phase != game.director.Phase.THREAT_FADING, "search timeout does not fake encounter completion")
	place(6)
	game.mother.global_position = actor.motion.ground(game.mother.routes.anchor("A"))
	var clue: Vector3 = actor.motion.ground(Vector3(24, 0, -44))
	var event: Dictionary = game.noise.sample(clue, 0, true, 0, 1, game.mother.get_instance_id())
	tick(1)
	check(actor.investigation.state == "INVESTIGATE" and actor.investigation.target == clue, "real NoiseEmitter bus reaches Jaguar investigation")
	check(not actor.perception.target_confirmed, "sound never confirms hidden real mother")
	check(actor.perception.last_sound.event.event_id == event.event_id, "same emission snapshot preserved across queued bridge")
	var radius: float = actor.perception.last_sound.radius
	check(is_equal_approx(radius, event.loudness), "environment sound multiplier applied only once")
	place(2)
	tick(43)
	check(actor.encounter.state == "ATTACK_WINDUP", "real close mother starts readable committed windup")
	var before := contacts
	tick(43)
	check(contacts == before + 1 and actor.receiver.accepted_hits == 1, "accepted mother impact forwarded once to existing feedback")
	check(game.attack_message.contains("Jaguar"), "existing GameLoop mother-struck callback receives impact")
	tick(60)
	check(contacts == before + 1, "no repeated contact during recovery")
	var old_id: int = actor.attack.attack_id
	var connections: int = actor.perception.noise_event_received.get_connections().size()
	for i in 3:
		game.reset_loop()
	check(actor.attack.stage == actor.attack.Stage.READY and actor.attack.attack_id == old_id, "reset clears combat while preserving monotonic IDs")
	check(actor.receiver.accepted_hits == 0 and actor.receiver.protection_remaining == 0, "reset clears mother protection and diagnostics")
	check(not actor.encounter._engaged and not actor.encounter.search.active and actor.encounter.search.checked_positions.is_empty(), "reset clears chase/search paths and state")
	check(actor.investigation.clue.is_empty() and actor._noises.is_empty() and actor.perception.memory.seen_confidence == 0, "reset clears pending noises and evidence")
	check(actor.perception.noise_event_received.get_connections().size() == connections and actor.mother_struck.get_connections().size() == 2, "restarts never duplicate listeners")
	check(actor.global_position == actor.motion.home and actor.routine.zone_id == "F", "reset restores original authored F spawn")
	game.director.start_level()
	game.director.finish_learning(true)
	game.director.report_weak_threat_resolved("tegu_01", "repelled")
	game.director.advance(game.director.first_resolved_seconds)
	check(actor.encounter_requested and game.director.phase == game.director.Phase.SEARCH_ENCOUNTER, "existing level phase request remains connected")
	check(not game.debug_text().is_empty(), "F1 production debug text uses current AI states")
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/jaguar_main_runtime.json", FileAccess.WRITE)
	var defaults := {}
	for node in [actor.routine, actor.perception, actor.investigation, actor.encounter, actor.encounter.search, actor.attack, actor.receiver, actor.motion]:
		var properties := {}
		for property in node.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.usage & PROPERTY_USAGE_EDITOR:
				var value = node.get(property.name)
				if value is float or value is int or value is Vector2 or value is Vector3:
					properties[property.name] = value
		defaults[str(node.get_path())] = properties
	file.store_string(JSON.stringify({"context": "MAIN_COMPOSED_J01_J07_REAL_TERRAIN_KEYBOARD_NO_HARDWARE", "defaults": defaults, "checks": checks, "failures": failures}, "  ") + "\n")
	file.close()
	print("JAGUAR_MAIN_CHECKS ", checks, " FAILURES ", failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
