extends SceneTree

var checks := 0
var failures := 0
var scene
var routine
var fixture


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _run() -> void:
	scene = load("res://scenes/tests/jaguar_routine_test.tscn").instantiate()
	root.add_child(scene)
	while not scene.ready_for_routine:
		await physics_frame
	scene.set_physics_process(false)
	routine = scene.routine
	fixture = scene.fixture
	var defaults := {}
	for property in ["observe_seconds", "scent_seconds", "water_seconds", "rest_seconds", "travel_speed", "stalk_speed", "acceleration", "turn_speed", "slowdown_distance", "minimum_speed_ratio", "blocked_seconds", "glance_interval", "glance_angle", "random_seed"]:
		var value = routine.get(property)
		defaults[property] = [value.x, value.y] if value is Vector2 else value
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j03_routine_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"context": "J03_ISOLATED_REAL_TERRAIN_NOT_MAIN", "defaults": defaults}, "  ") + "\n")
	file.close()
	for pair in [["F", "REST"], ["E", "SCENT_CHECK"], ["D", "OBSERVE"], ["C", "WATER_CHECK"]]:
		var zone = fixture.territory.get_zone(pair[0])
		var backup := {}
		var keys := {"REST": "rest_anchors", "OBSERVE": "observation_anchors", "SCENT_CHECK": "scent_anchors", "WATER_CHECK": "water_check_anchors"}
		for key in keys:
			backup[key] = zone.get(keys[key])
			if key != pair[1]:
				zone.set(keys[key], PackedVector3Array())
		check(routine.begin_zone(pair[0]), "plan matching anchor " + pair[0])
		for key in keys:
			zone.set(keys[key], backup[key])
		var continuous := true
		var rotations := true
		var evaluations: int = scene.director.evaluation_count
		for tick in 20000:
			var before: Vector3 = fixture.probe.global_position
			var yaw: float = fixture.probe.rotation.y
			routine.advance(1.0 / 60.0)
			continuous = continuous and before.distance_to(fixture.probe.global_position) <= routine.travel_speed / 60.0 + 0.001 and fixture.territory.allowed(fixture.probe.global_position)
			rotations = rotations and absf(angle_difference(yaw, fixture.probe.rotation.y)) <= routine.turn_speed / 60.0 + 0.001
			if routine.state != "TRAVEL":
				break
		check(continuous and rotations, "continuous bounded travel/turn " + pair[0])
		check(routine.state == pair[1], "arrival action " + pair[0])
		check(scene.director.memory.current_zone == pair[0], "real arrival recorded " + pair[0])
		check(scene.director.evaluation_count == evaluations, "no mid-travel retarget " + pair[0])
		var bounds: Vector2 = {"REST": routine.rest_seconds, "OBSERVE": routine.observe_seconds, "SCENT_CHECK": routine.scent_seconds, "WATER_CHECK": routine.water_seconds}[pair[1]]
		check(routine.duration >= bounds.x and routine.duration <= bounds.y, "duration interval " + pair[1])
		var at: Vector3 = fixture.probe.global_position
		var left: float = routine.remaining
		routine.advance(left * 0.5)
		check(fixture.probe.global_position == at and routine.state == pair[1] and routine.speed == 0, "stationary timed activity " + pair[1])
		check(scene.director.evaluation_count == evaluations, "no early reselect " + pair[1])
		routine.advance(left * 0.5 + 0.001)
		check(scene.director.evaluation_count == evaluations + 1, "completion reselect " + pair[1])
		check(routine.state != "STALK", "no random stalk " + pair[1])
	# A real C blocker must reject its observation anchor without moving the actor.
	await fixture._toggle_wall()
	var c = fixture.territory.get_zone("C")
	var water: PackedVector3Array = c.water_check_anchors
	c.water_check_anchors = PackedVector3Array()
	var before: Vector3 = fixture.probe.global_position
	check(not routine.begin_zone("C"), "physical blocked activity rejected")
	check(fixture.probe.global_position == before and routine.state == "OBSERVE", "blocked hold never teleports")
	c.water_check_anchors = water
	await fixture._toggle_wall()
	scene.director.minimum_score = 1.0
	routine.advance(routine.remaining + 0.01)
	check(routine.state == "OBSERVE" and routine.remaining > 0, "no-goal bounded observation")
	var evaluations: int = scene.director.evaluation_count
	routine.advance(routine.remaining + 0.01)
	check(scene.director.evaluation_count == evaluations + 1, "no-goal retries after activity")
	check(not routine.request_stalk(Vector3(INF, 0, 0)), "invalid clue rejected")
	check(routine.request_stalk(fixture.territory.ground(c.water_check_anchors[0])), "explicit reachable clue accepted")
	check(routine.state == "STALK", "stalk requires explicit API call")
	# A collider introduced AFTER planning is caught by the per-step sweep.
	check(routine.begin_zone("E"), "plan before dynamic obstruction")
	var obstruction := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3, 6, 3)
	shape.shape = box
	obstruction.add_child(shape)
	scene.add_child(obstruction)
	obstruction.global_position = fixture.territory.ground(fixture.territory.get_zone("E").travel_anchor)
	await physics_frame
	await physics_frame
	var continuous := true
	for tick in 20000:
		var at: Vector3 = fixture.probe.global_position
		routine.advance(1.0 / 60.0)
		continuous = continuous and at.distance_to(fixture.probe.global_position) <= routine.travel_speed / 60.0 + 0.001
		if routine.state != "TRAVEL":
			break
	check(continuous and routine.state == "OBSERVE" and routine.reason.begins_with("blocked:"), "dynamic sweep blocks without teleport")
	check(scene.director.memory.current_zone != "E", "blocked trip does not record false arrival")
	obstruction.free()
	await physics_frame
	scene.director.minimum_score = 0.0
	# Let actual completion select and execute new journeys without test-selected zones.
	var count: int = routine.completed
	var seen: Array[String] = []
	for tick in 40000:
		var previous: String = routine.state
		routine.advance(1.0 / 60.0)
		if previous == "TRAVEL" and routine.state != "TRAVEL":
			seen.append(routine.zone_id)
		if routine.completed >= count + 4:
			break
	check(routine.completed >= count + 4 and seen.size() >= 3, "autonomous travel/action/reselect cycles")
	check(routine.state != "STALK", "autonomous routine never enters clue-free stalk")
	print("JAGUAR_ROUTINE_TEST: ", checks, " checks / ", failures, " failures")
	quit(1 if failures else 0)
