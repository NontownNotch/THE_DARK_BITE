extends SceneTree
## Legacy E04 actor regression only; current production uses jaguar_main_test.gd.
var game
var jaguar
var checks := 0
var failures := 0
var clears := 0
var contacts := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func ticks(count: int) -> void:
	for i in count:
		jaguar.advance(1.0/60.0)


func start_stage() -> void:
	game.director.start_level()
	game.director.finish_learning(true)
	game.director.report_weak_threat_resolved("tegu_01", "retreat")
	game.director.advance(game.director.first_resolved_seconds)


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	# Preserve old behavior coverage explicitly, independent of the production actor.
	game.jaguar.free()
	game.jaguar = load("res://scripts/behavior/jaguar.gd").new()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.jaguar.strong_encounter_cleared.connect(game.director.report_strong_encounter_cleared)
	game.set_physics_process(false)
	game.feedback.audio_gain = 0.0 # Simulated seconds run faster than audio mixing.
	jaguar = game.jaguar
	jaguar.strong_encounter_cleared.connect(func(): clears += 1)
	jaguar.mother_struck.connect(func(): contacts += 1)
	for i in 4:
		await physics_frame
	check(jaguar.behavior == jaguar.Behavior.REST and jaguar.global_position == jaguar.motion.home, "single actor rests on authored F shoulder")
	check(jaguar.perception.sight_distance == 18.0 and jaguar.perception.occluder_mask == 5, "shared vision includes solids and authored occluders")
	check(jaguar.mesh.radius == jaguar.motion._body.radius, "visible body fits exact swept sphere")
	check(not game.director.report_strong_encounter_cleared(), "out-of-phase completion rejected")
	game.director.start_level()
	game.director.finish_learning(true)
	game.director.report_weak_threat_resolved("tegu_01", "retreat")
	game._try_attack()
	check(game.combat.stage == game.combat.Stage.WINDUP, "brief first-resolved transition preserves defense against an already active jaguar")
	game.reset_loop()
	# No teleport within F -> D -> G -> F; validate all actual steps with real shape.
	for zone in ["D", "G", "F"]:
		var destination: Vector3 = game.mother.routes.anchor(zone, "jaguar")
		var planned: bool = jaguar.motion.plan(destination)
		check(planned, "reachable actual jaguar route F/D/G: " + zone + " / " + jaguar.motion.reason)
		var arrived := false
		var safe_steps := true
		if planned:
			for i in 9000:
				var before: Vector3 = jaguar.global_position
				arrived = jaguar.motion.walk(3.0, 1.0/60.0)
				safe_steps = safe_steps and jaguar.global_position.distance_to(before) <= 0.0501 and jaguar.motion.in_bounds(jaguar.global_position)
				if arrived or jaguar.motion.points.is_empty():
					break
		check(arrived and jaguar.global_position.distance_to(destination) < 0.05 and safe_steps, "bounded swept traversal reaches " + zone)
	check(not jaguar.motion.plan(game.offspring) and jaguar.motion.reason == "activity_boundary", "never follows target into nest center")
	check(not jaguar.motion.plan(jaguar.motion.home+Vector3(100,0,0)), "territory limits long pursuit")
	game.reset_loop()
	start_stage()
	check(jaguar.behavior == jaguar.Behavior.REST and not jaguar._introduced, "stage arms at A without spending the encounter")
	ticks(3600)
	check(not jaguar.cleared and jaguar.active_in_level and clears == 0 and game.director.phase == game.director.Phase.SEARCH_ENCOUNTER, "60 seconds waiting at A cannot silently clear or disable jaguar")
	game.mother.global_position = Vector3(17,0.35,-44)
	ticks(120)
	check(jaguar._introduced and not jaguar.cleared and jaguar.behavior == jaguar.Behavior.CHASE, "late arrival at F still triggers actual perception and chase")
	game.reset_loop()
	start_stage()
	game.mother.global_position = Vector3(-19,0.35,-29) # Northern B approach, outside Jaguar sight.
	ticks(1)
	check(jaguar._introduced and jaguar.behavior == jaguar.Behavior.NOTICE and not jaguar.perception.target_confirmed, "unseen northern approach starts authored D investigation, not player tracking")
	check(jaguar._goal == game.mother.routes.anchor("D"), "stage introduction points toward D instead of a short F-water lap")
	game.mother.global_position = Vector3(-27,0.35,0) # Bypass back through G after entering the encounter.
	var saw_search := false
	var max_checks := 0
	for i in 6000:
		jaguar.advance(1.0/60.0)
		saw_search = saw_search or jaguar.behavior == jaguar.Behavior.SEARCH
		max_checks = maxi(max_checks, jaguar._check_index)
		if jaguar.cleared:
			break
	check(jaguar.cleared and clears == 1 and saw_search and max_checks >= 2 and max_checks <= 3, "unseen bypass investigates, checks 2-3 points, clears once")
	check(game.director.phase == game.director.Phase.THREAT_FADING and jaguar.global_position.distance_to(jaguar.motion.home) < 0.05, "semantic completion at F advances only to task boundary")
	ticks(300)
	check(clears == 1 and not game.director.report_strong_encounter_cleared(), "duplicate completion cannot advance again")
	# Isolated test starts below; no teleport is performed by production behavior.
	game.reset_loop()
	jaguar.global_position = game.mother.routes.anchor("D", "jaguar")
	var source := Vector3(-3,0.35,-37)
	var event := {"world_position":source, "radius":15.0, "intensity":1.0,
		"kind":"fast_swim", "emitter_id":123, "timestamp":1.0}
	jaguar.receive_noise(event)
	check(jaguar.behavior == jaguar.Behavior.NOTICE and not jaguar.perception.target_confirmed, "water sound produces NOTICE without chase")
	game.mother.global_position = Vector3(-27,0.35,0)
	ticks(50)
	check(jaguar.behavior == jaguar.Behavior.INVESTIGATE and jaguar.motion.destination.is_equal_approx(jaguar.motion.ground(source)), "investigation goes to event snapshot, not moved emitter")
	check(jaguar.perception.last_heard_position == source and jaguar._goal == source, "unseen target motion does not replace heard evidence")
	# Real line of sight along the previously verified EF waterway.
	game.reset_loop()
	start_stage()
	jaguar.global_position = game.mother.routes.anchor("F", "jaguar")
	jaguar.global_position = jaguar.motion.ground(Vector3(20,0,-44))
	game.mother.global_position = Vector3(17,0.35,-44)
	jaguar.look_at(Vector3(17,jaguar.global_position.y,-44))
	jaguar.chase_speed = 0.0
	ticks(1)
	check(not jaguar.perception.target_confirmed, "sight cannot lock on a single frame")
	ticks(65)
	check(jaguar.perception.visible_now and jaguar.behavior == jaguar.Behavior.CHASE, "actual clear sight gradually acquires mother")
	var last_seen: Vector3 = jaguar.perception.last_seen_position
	game.mother.global_position = Vector3(-27,0.35,0)
	ticks(1)
	check(jaguar.behavior == jaguar.Behavior.LOSE_TARGET and jaguar._goal == last_seen, "first occluded/out-of-range frame uses last seen snapshot")
	game.mother.global_position = Vector3(-25,0.35,-4)
	ticks(90)
	check(jaguar._goal == last_seen and jaguar.perception.last_seen_position == last_seen, "hidden movement never retargets chase path")
	jaguar.chase_speed = 3.1
	game.mother.global_position = game.mother.home
	for i in 9000:
		jaguar.advance(1.0/60.0)
		if jaguar.cleared:
			break
	check(jaguar.cleared and clears == 2, "lost sight produces finite search and return without a kill")
	# A new solid after planning must block both body rays and the actual sweep.
	game.reset_loop()
	jaguar.global_position = jaguar.motion.ground(Vector3(20,0,-44))
	game.mother.global_position = Vector3(17,0.35,-44)
	jaguar.look_at(Vector3(17,jaguar.global_position.y,-44))
	check(jaguar.motion.plan(game.mother.global_position), "pre-obstacle water path is clear")
	var blocker := StaticBody3D.new()
	blocker.collision_layer = 5
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.4,3,4)
	collision.shape = box
	blocker.add_child(collision)
	game.add_child(blocker)
	blocker.global_position = Vector3(18.5,1,-44)
	for i in 4:
		await physics_frame
	for i in 120:
		jaguar.perception.observe(jaguar, game.mother, 1.0/60.0)
		jaguar.motion.walk(2.4, 1.0/60.0)
	check(not jaguar.perception.visible_now and not jaguar.perception.target_confirmed and jaguar.perception.reason == "occluded", "solid blocks both sight samples without target confirmation")
	check(jaguar.global_position.x > 19.1 and jaguar.motion.reason.contains("actual step blocked"), "late obstruction stops real actor safely without crossing")
	blocker.queue_free()
	for i in 4:
		await physics_frame
	# Accepted E03 attack follows the actual game-loop target list and noise wiring.
	game.reset_loop()
	start_stage()
	jaguar.global_position = jaguar.motion.ground(Vector3(20,0,-44))
	game.mother.global_position = Vector3(18.5,0.35,-44)
	game.mother.rotation.y = -PI/2.0
	game._try_attack()
	for i in 24:
		game._physics_process(1.0/60.0)
	check(game.combat.last_result.get("hits", 0) == 1 and jaguar._hit_ids.has(game.mother.get_instance_id()), "SEARCH permits real normalized mother attack against jaguar")
	check(jaguar._escape > 0.0 and not jaguar.cleared and game.noise.last_event.get("kind") == "attack_impact", "real impact recoils and emits shared water noise without resolving encounter")
	# Stationary contact fixture isolates windup, cooldown and escape timing.
	game.reset_loop()
	start_stage()
	jaguar.global_position = jaguar.motion.ground(Vector3(20,0,-44))
	game.mother.global_position = Vector3(18.5,0.35,-44)
	jaguar.look_at(Vector3(18.5,jaguar.global_position.y,-44))
	jaguar.chase_speed = 0.0
	jaguar.investigate_speed = 0.0
	ticks(30)
	check(contacts == 0, "no contact before gradual discovery and windup")
	ticks(75)
	check(contacts == 1 and game.feedback.history.any(func(value): return value.contains("attack_weak")), "single contact emits through existing feedback manager")
	var contact_position: Vector3 = jaguar.global_position
	ticks(30)
	check(contacts == 1 and jaguar.global_position == contact_position, "escape window prevents movement and repeated contacts")
	ticks(300)
	check(contacts >= 2 and contacts <= 3, "sustained proximity obeys attack cooldown")
	var hit := {"attack_id":10, "attacker_id":999, "world_position":game.mother.global_position}
	check(jaguar.receive_attack(hit) and not jaguar.receive_attack(hit), "mother strike deduplicates per attack/source")
	check(not jaguar.cleared and jaguar.active_in_level, "strike cannot instantly clear/kill strong enemy")
	# Windup miss: leave after an attack begins, no delayed homing hit.
	game.reset_loop()
	start_stage()
	jaguar.global_position = jaguar.motion.ground(Vector3(20,0,-44))
	game.mother.global_position = Vector3(18.5,0.35,-44)
	jaguar.look_at(Vector3(18.5,jaguar.global_position.y,-44))
	for i in 120:
		jaguar.advance(1.0/60.0)
		if jaguar._windup > 0.0:
			break
	var before_contacts := contacts
	game.mother.global_position = game.mother.home
	ticks(45)
	check(contacts == before_contacts, "moving out of windup cancels impact")
	game.reset_loop()
	check(not jaguar.cleared and jaguar.behavior == jaguar.Behavior.REST and jaguar._windup < 0.0 and jaguar._checks.is_empty(), "R resets timers, evidence, pending attacks and search")
	check(game.director.phase == game.director.Phase.INTRO and not jaguar._requested, "reset has no delayed completion or duplicated actor")
	check(game.get_node("Jaguar") == jaguar and jaguar.strong_encounter_cleared.get_connections().size() == 2, "only one actor and one director subscription")
	game.queue_free()
	await process_frame
	print("JAGUAR: %d checks / %d failures" % [checks, failures])
	quit(1 if failures else 0)
