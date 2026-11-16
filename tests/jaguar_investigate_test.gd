extends SceneTree
var checks := 0
var failures := 0
var scene
var subject
var fixture
var detections := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tick(dt: float = 1.0 / 60.0) -> void:
	subject.advance(dt)

func event_at(point: Vector3, age: float = 0.0, confidence: float = 1.0) -> Dictionary:
	scene.serial += 1
	return scene.NoiseEvent.create("test_%d" % scene.serial, "SPLASH_ESCAPE", point, 60, subject.now - age, confidence)

func hear(event: Dictionary) -> bool:
	return scene.perception.receive_noise(event, fixture.probe, subject.now)

func _run() -> void:
	scene = load("res://scenes/tests/jaguar_investigate_test.tscn").instantiate()
	root.add_child(scene)
	while not scene.ready_for_investigation:
		await physics_frame
	scene.set_physics_process(false)
	subject = scene.investigation
	fixture = scene.fixture
	subject.detect_requested.connect(func(_position): detections += 1)
	var defaults := {}
	for key in ["investigation_seconds", "check_seconds", "minimum_interest", "loudness_scale"]:
		defaults[key] = subject.get(key)
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j05_investigate_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"context": "J05_ISOLATED_REAL_TERRAIN_NOT_MAIN", "defaults": defaults}, "  ") + "\n")
	file.close()
	var point: Vector3 = scene.source.global_position
	var e := event_at(point)
	check(subject.score(e, 1, subject.now + 3) < subject.score(e, 1, subject.now), "age reduces interest")
	check(subject.score(e, 1, subject.now + 6) == 0, "expired clue has zero interest")
	var quiet := e.duplicate(true)
	quiet.loudness = 6
	check(subject.score(quiet, 1, subject.now) < subject.score(e, 1, subject.now), "loudness affects interest")
	check(subject.score(e, 0.2, subject.now) < subject.score(e, 1, subject.now), "confidence affects interest")
	check(hear(e) and subject.state == "INVESTIGATE", "heard water enters investigation")
	check(not scene.perception.target_confirmed and detections == 0, "sound never confirms mother")
	check(subject.target == point, "target is event snapshot")
	e.position += Vector3.RIGHT * 20
	scene.source.global_position += Vector3.LEFT * 5
	check(subject.target == point, "producer/marker movement cannot move target")
	var first_id: String = subject.clue.event_id
	check(not subject.accept_clue(subject.clue, 1), "duplicate cannot reset timer")
	check(not subject.accept_clue(event_at(point, 7), 1), "expired rejected")
	check(not subject.accept_clue(event_at(point, -1), 1), "future rejected")
	check(not subject.accept_clue(event_at(point, 0, 0), 0), "zero confidence rejected")
	check(not subject.accept_clue(event_at(Vector3(INF, 0, 0)), 1), "invalid position rejected")
	check(not subject.accept_clue(event_at(point + Vector3(1000, 0, 0)), 1), "unreachable rejected")
	check(subject.clue.event_id == first_id, "rejection preserves current target")
	var fresh := event_at(point + Vector3.RIGHT)
	check(subject.accept_clue(fresh, 1), "higher fresh interest retargets")
	check(subject.target == fresh.position and subject.elapsed == 0, "retarget resets bounded investigation")
	var stale := event_at(point, 5, 0.1)
	check(not subject.accept_clue(stale, 0.1), "weak old event cannot displace fresh clue")
	# Follow real paths with production defaults, sweep and slowdown.
	var bounded := true
	var slowed := false
	var stationary := true
	var actions := {}
	for frame in 18000:
		var before: Vector3 = fixture.probe.global_position
		var checking: bool = subject.phase in ["OBSERVE", "SCENT_CHECK", "WATER_CHECK"]
		if checking:
			actions[subject.phase] = true
		tick()
		var distance := before.distance_to(fixture.probe.global_position)
		bounded = bounded and distance <= scene.routine.stalk_speed / 60.0 + 0.001
		if checking and subject.phase != "APPROACH":
			stationary = stationary and distance < 0.00001
		if subject.phase == "APPROACH" and scene.routine.speed > 0 and scene.routine.speed < scene.routine.stalk_speed * 0.8 and subject.checked_positions.size() == 0 and fixture.probe.global_position.distance_to(fresh.position) < scene.routine.slowdown_distance:
			slowed = true
		if subject.state == "ROUTINE":
			break
	check(bounded and slowed, "bounded motion with approach slowdown")
	check(stationary and actions.size() == 3, "stops for observe scent and water checks")
	check(subject.checked_positions.size() >= 3 and subject.checked_positions.size() <= 4, "event plus 2-3 reachable nearby positions")
	check(subject.state == "ROUTINE" and subject.reason == "checks_complete", "no finding resumes territory routine")
	check(not scene.routine.motion.points.is_empty() or scene.routine.state == "OBSERVE", "routine replans from actual location")
	check(not scene.perception.target_confirmed and detections == 0, "whole sound investigation never detects")
	check(hear(event_at(fixture.probe.global_position)), "second hearing accepted")
	subject.investigation_seconds = 0.1
	tick(0.2)
	check(subject.state == "ROUTINE" and subject.reason == "investigation_timeout", "deadline restores routine")
	subject.investigation_seconds = defaults.investigation_seconds
	check(hear(event_at(fixture.probe.global_position)), "visual interrupt starts in investigation")
	scene.mother.global_position = fixture.probe.global_position - fixture.probe.global_basis.z * 3
	scene.perception.observe(fixture.probe, scene.mother, 0.35, {"now": subject.now})
	check(subject.state == "INVESTIGATE", "partial visual candidate cannot interrupt")
	scene.perception.observe(fixture.probe, scene.mother, 0.36, {"now": subject.now})
	check(subject.state == "DETECT" and detections == 1, "real continuous visual confirmation interrupts")
	check(scene.routine.speed == 0 and scene.routine.motion.points.is_empty(), "detect clears movement")
	check(not subject.accept_clue(event_at(point), 1), "hearing cannot override detect")
	var at: Vector3 = fixture.probe.global_position
	tick(10)
	check(subject.state == "DETECT" and fixture.probe.global_position == at, "detect hands off without implementing J06")
	print("J05_CHECKS ", checks, " FAILURES ", failures)
	scene.queue_free()
	await process_frame
	quit(1 if failures else 0)
