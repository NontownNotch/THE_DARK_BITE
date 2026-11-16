extends SceneTree
var checks := 0
var failures := 0
var scene
var subject
var actor
var start := Vector3.ZERO
var losses := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tick(dt: float = 1.0 / 60.0) -> void:
	scene.perception.observe(actor, scene.mother if scene.show_mother else null, dt, {"now": scene.investigation.now + dt})
	subject.advance(dt)

func reset_at(distance: float) -> void:
	actor.global_position = start
	actor.rotation = Vector3(0, -PI * 0.5, 0)
	scene.mother.global_position = scene.fixture.motion.ground(start + Vector3.RIGHT * distance)
	scene.show_mother = true
	scene.perception.reset()
	scene.attack.reset()
	scene.mother.protection_remaining = 0
	scene.investigation.state = "ROUTINE"
	subject._engaged = false
	subject._lost = false
	subject._impact = false
	subject._stop()
	subject.search.finish("NEW_TARGET")
	subject._unseen = 0.0

func _run() -> void:
	scene = load("res://scenes/tests/jaguar_encounter_test.tscn").instantiate()
	root.add_child(scene)
	while not scene.ready_for_encounter:
		await physics_frame
	scene.set_physics_process(false)
	subject = scene.encounter
	actor = scene.fixture.probe
	start = actor.global_position
	subject.lost_sight_requested.connect(func(_position): losses += 1)
	var defaults := {"chase_distance": subject.chase_distance, "repath_seconds": subject.repath_seconds,
		"protection_seconds": scene.mother.protection_seconds}
	for key in ["attack_radius", "arc_degrees", "windup_seconds", "active_seconds", "recovery_seconds", "attack_cooldown", "strong_strength", "obstacle_mask"]:
		defaults[key] = scene.attack.get(key)
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j06_encounter_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"context": "J06_ISOLATED_REAL_TERRAIN_NOT_MAIN", "defaults": defaults}, "  ") + "\n")
	file.close()
	reset_at(6)
	check(scene.routine.territory.request_path(start, scene.mother.global_position).ok, "fixture six-unit target reachable")
	for i in 40:
		tick()
	check(subject.state == "DETECT_CONFIRM" and actor.global_position == start, "confirmation holds still before .7s")
	check(scene.attack.attack_id == 0, "no attack before confirmation")
	for i in 3:
		tick()
	check(scene.perception.target_confirmed and subject.state == "CHASE", "continuous vision confirms then chase")
	var bounded := true
	for i in 400:
		var before: Vector3 = actor.global_position
		tick()
		bounded = bounded and before.distance_to(actor.global_position) <= scene.routine.travel_speed / 60 + 0.001
		if subject.state == "ATTACK_WINDUP":
			break
	check(bounded and actor.global_position.distance_to(start) > 1, "real chase bounded movement")
	check(subject.state == "ATTACK_WINDUP", "reachable target starts windup")
	var hits: int = scene.mother.accepted_hits
	var id: int = scene.attack.attack_id
	var fixed: Vector3 = actor.global_position
	for i in 40:
		tick()
	check(subject.state == "ATTACK_WINDUP" and scene.mother.accepted_hits == hits, ".666s windup cannot hit")
	check(actor.global_position == fixed, "windup stationary")
	for i in 3:
		tick()
	check(scene.mother.accepted_hits == hits + 1, "one hit at active entry")
	check(subject.state in ["ATTACK", "ATTACK_RECOVERY"], "impact exposed then recovery")
	check(scene.mother.protection_remaining > 0, "hit protection active")
	for i in 100:
		tick()
	check(scene.attack.attack_id == id and scene.mother.accepted_hits == hits + 1, "no repeated contact damage during recovery")
	check(not scene.attack.request_attack(), "cannot bypass recovery")
	# Receiver deduplicates even after protection expires; different attacks during protection consumed.
	var data := {"attacker_id": 999, "attack_id": 1, "strength": 1.0}
	scene.mother.protection_remaining = 0
	check(scene.mother.receive_attack(data), "new unique impact accepted")
	check(not scene.mother.receive_attack(data), "duplicate impact rejected")
	data.attack_id = 2
	check(not scene.mother.receive_attack(data), "new impact rejected during protection")
	scene.mother.advance(1.1)
	check(not scene.mother.receive_attack(data), "protected impact cannot replay later")
	data.attack_id = 3
	check(scene.mother.receive_attack(data), "new impact accepted after protection")
	# Loss freezes snapshot and position; moving hidden target cannot change them.
	reset_at(6)
	for i in 43:
		tick()
	var frozen: Vector3 = subject.last_seen
	fixed = actor.global_position
	scene.show_mother = false
	scene.mother.global_position += Vector3.RIGHT * 10
	var lost_before := losses
	for i in 60:
		tick()
	check(subject.state == "SEARCH", "sustained loss enters J07 search")
	check(subject.last_seen == frozen and subject.search.last_known_position == frozen, "hidden transform never followed")
	check(losses == lost_before + 1, "loss emits once after threshold")
	# Real root copy blocks rays and cancels a committed attack.
	reset_at(2)
	for i in 43:
		tick()
	check(subject.state == "ATTACK_WINDUP", "close confirmed mother starts windup")
	hits = scene.mother.accepted_hits
	scene.toggle_blocker()
	await physics_frame
	await physics_frame
	for i in 60:
		tick()
	check(not scene.perception.visible_now, "real root collision blocks current sight")
	check(scene.mother.accepted_hits == hits, "occluded windup canceled without hit")
	check(actor.global_position == start, "root cannot be crossed during attack")
	check(scene.attack.remaining > 0, "cancel preserves recovery")
	scene.toggle_blocker()
	await physics_frame
	# Dodge out of committed direction still visible but outside attack arc/range.
	reset_at(2)
	for i in 43:
		tick()
	hits = scene.mother.accepted_hits
	scene.mother.global_position = start + Vector3(2, 0, 3)
	for i in 45:
		tick()
	check(scene.mother.accepted_hits == hits, "dodge out of range avoids committed impact")
	check(scene.attack.stage == scene.attack.Stage.RECOVERY, "dodge resolves or cancels into recovery")
	# Invalid path remains stationary; mother within excluded nest never attacked.
	reset_at(6)
	scene.mother.global_position = scene.fixture.motion.ground(scene.fixture.motion.nest)
	check(not scene.routine.territory.request_path(start, scene.mother.global_position).ok, "nest route rejected")
	# Trusted already-confirmed snapshot exercises route guard independently of FOV.
	subject._confirmed(scene.mother.global_position)
	scene.perception.visible_now = true
	scene.perception.target_confirmed = true
	scene.perception.last_seen_position = scene.mother.global_position
	for i in 60:
		subject.advance(1.0 / 60)
	check(actor.global_position == start and scene.attack.stage == scene.attack.Stage.READY, "excluded nest never approached or attacked")
	check(not actor.has_method("receive_attack"), "ordinary player combat cannot kill this J06 actor")
	# Distant confirmed target uses cautious stalk, using real allowed route.
	reset_at(6)
	subject.chase_distance = 2.0
	for i in 43:
		tick()
	check(subject.state == "STALK_MOTHER", "outside configured chase distance uses stalk")
	subject.chase_distance = 12.0
	print("J06_CHECKS ", checks, " FAILURES ", failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
