extends SceneTree
var checks := 0
var failures := 0
var scene
var actor
var subject
var start := Vector3.ZERO
var losses := 0
const NoiseEvent = preload("res://scripts/level01/noise_event.gd")

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tick(count: int = 1) -> void:
	for i in count:
		scene.perception.observe(actor, scene.mother if scene.show_mother else null, 1.0 / 60, {"now": scene.investigation.now + 1.0 / 60})
		subject.advance(1.0 / 60)

func reset() -> void:
	subject.search.finish("NEW_TARGET")
	subject._engaged = false
	subject._lost = false
	subject._unseen = 0.0
	subject._stop()
	scene.perception.reset()
	scene.attack.reset()
	scene.investigation.state = "ROUTINE"
	actor.global_position = start
	actor.rotation.y = -PI * 0.5
	scene.mother.global_position = scene.fixture.motion.ground(start + Vector3.RIGHT * 4)
	scene.show_mother = true
	tick(43)

func _run() -> void:
	scene = load("res://scenes/tests/jaguar_search_test.tscn").instantiate()
	root.add_child(scene)
	while not scene.ready_for_encounter:
		await physics_frame
	scene.set_physics_process(false)
	actor = scene.fixture.probe
	subject = scene.encounter
	start = actor.global_position
	subject.lost_sight_requested.connect(func(_p): losses += 1)
	reset()
	check(subject.state == "CHASE", "real continuous confirmation precedes loss")
	var snapshot: Vector3 = subject.last_seen
	var stamp: float = subject.last_seen_time
	var fixed: Vector3 = actor.global_position
	var before := losses
	scene.show_mother = false
	tick(30)
	check(subject.state == "LOST_SIGHT" and actor.global_position == fixed, "short .5s loss immediately stops but does not search")
	check(losses == before, "no premature lost sight event")
	# A brief interruption followed by visible candidate cancels the loss timer.
	scene.show_mother = true
	tick(1)
	check(subject._unseen == 0, "brief true visibility resets continuous loss timer")
	scene.show_mother = false
	snapshot = subject.last_seen
	stamp = subject.last_seen_time
	scene.mother.global_position += Vector3.RIGHT * 12
	tick(37)
	check(subject.state == "SEARCH" and losses == before + 1, ".6s sustained loss starts search once")
	check(subject.search.last_known_position == snapshot and subject.search.last_seen_time == stamp, "frozen evidence includes last true visual time")
	check(subject.search.phase == "MOVE_TO_LAST_KNOWN", "first phase goes to last known position")
	var arrived := false
	var paused := false
	var turned := false
	var bounded := true
	var checked := PackedVector3Array()
	for i in 900:
		var position: Vector3 = actor.global_position
		var yaw: float = actor.rotation.y
		tick()
		bounded = bounded and position.distance_to(actor.global_position) <= scene.routine.travel_speed / 60 + .001
		if subject.search.phase == "OBSERVE" and subject.search.active:
			arrived = arrived or actor.global_position.distance_to(snapshot) < .1
			paused = paused or actor.global_position == position
			turned = turned or not is_equal_approx(yaw, actor.rotation.y)
		checked = subject.search.checked_positions.duplicate()
		if not subject.search.active:
			break
	check(arrived, "real path reaches frozen visual location")
	check(paused and turned, "search stops and checks facing between points")
	check(bounded, "search movement stays bounded")
	check(checked.size() >= 2 and checked.size() <= 3, "visits two or three finite search points")
	var reachable := true
	for point in checked:
		reachable = reachable and scene.routine.territory.request_path(snapshot, point).ok
	check(reachable, "visited points respect actual Map permission and collision paths")
	check(subject.last_seen == snapshot and subject.search.last_known_position == snapshot, "hidden mother never changes evidence throughout search")
	check(subject.search.search_end_reason == "TIMEOUT" and subject.state == "ROUTINE", "14s timeout returns routine")
	check(is_equal_approx(subject.search.elapsed, 14.0) or absf(subject.search.elapsed - 14) < .02, "overall deadline includes approach")
	check(scene.perception.memory.seen_confidence == 0, "failed search lowers visual alert")
	check(scene.investigation.state == "ROUTINE" and scene.routine.state != "STALK", "utility routine owns next destination")
	var completed: int = scene.routine.completed
	tick(3600)
	check(scene.routine.completed > completed, "routine continues activity completion after search failure")
	reset()
	scene.show_mother = false
	tick(37)
	scene.mother.global_position = actor.global_position + Vector3.RIGHT * 4
	actor.rotation.y = -PI * .5
	scene.show_mother = true
	tick(20)
	check(subject.search.active and not scene.perception.target_confirmed, "unconfirmed candidate cannot interrupt search")
	tick(23)
	check(not subject.search.active and subject.search.search_end_reason == "NEW_TARGET", "true continuous reconfirmation ends search")
	check(subject.state == "CHASE", "reconfirmed mother resumes chase")
	reset()
	scene.show_mother = false
	tick(37)
	snapshot = subject.search.last_known_position
	var clue: Vector3 = scene.fixture.motion.ground(start + Vector3.RIGHT * 2)
	var event := NoiseEvent.create("search-new", "ENVIRONMENT_DISTURBANCE", clue, 80, scene.investigation.now)
	check(scene.perception.receive_noise(event, actor, scene.investigation.now), "new audible clue accepted by real perception")
	check(subject.state == "INVESTIGATE" and not subject.search.active and subject.search.search_end_reason == "NEW_TARGET", "new sound transfers search to investigation")
	check(not scene.perception.target_confirmed and subject.search.last_known_position == snapshot, "sound never confirms mother or replaces visual evidence")
	check(scene.investigation.target == clue and not scene.routine.motion.points.is_empty(), "accepted heard snapshot keeps new investigation path")
	for ending in ["KILLED", "ENCOUNTER_BYPASSED"]:
		reset()
		scene.show_mother = false
		tick(37)
		subject.end_search(ending)
		check(subject.search.search_end_reason == ending and scene.routine.motion.points.is_empty(), "lifecycle hook records " + ending)
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j07_search_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"context": "J07_ISOLATED_REAL_TERRAIN_NOT_MAIN", "defaults": {"lost_sight_seconds": subject.lost_sight_seconds, "search_seconds": subject.search.search_seconds, "check_seconds": subject.search.check_seconds}, "checks": checks, "failures": failures}, "  ") + "\n")
	file.close()
	print("J07_CHECKS ", checks, " FAILURES ", failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
