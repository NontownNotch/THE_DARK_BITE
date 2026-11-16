extends SceneTree
var checks := 0
var failures := 0
var scene
var p
const Event = preload("res://scripts/level01/noise_event.gd")
func _initialize() -> void:
	call_deferred("_run")
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func observe(dt: float) -> void:
	scene.clock += dt
	p.observe(scene.observer, scene.target, dt, {"now": scene.clock})
func noise(id: String, point: Vector3, stamp: float = INF) -> Dictionary:
	return Event.create(id, "SPLASH_ESCAPE", point, 15, scene.clock if stamp == INF else stamp)
func _run() -> void:
	scene = load("res://scenes/tests/jaguar_perception_test.tscn").instantiate()
	root.add_child(scene)
	while not scene.ready_for_test:
		await physics_frame
	scene.set_physics_process(false)
	p = scene.perception
	var defaults := {}
	for key in ["sight_distance", "fov_degrees", "occluder_mask", "confirmation_seconds", "confidence_decay", "noise_lifetime", "sound_occlusion", "splash_range", "splash_angle"]:
		defaults[key] = p.get(key)
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j04_perception_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"context": "J04_ISOLATED_COLLISION_COPIES_NOT_MAIN", "defaults": defaults}, "  ") + "\n")
	file.close()
	observe(0.35)
	check(p.visible_now and not p.target_confirmed, "visible before continuous threshold")
	observe(0.35)
	check(p.target_confirmed, "0.7 continuous confirmation")
	var seen: Vector3 = p.last_seen_position
	for mode in [1, 2]:
		scene.set_mode(mode)
		await physics_frame
		await physics_frame
		observe(1)
		check(not p.visible_now and p.reason == "occluded", "real log/root blocks mode %d" % mode)
		check(not p.target_confirmed and p.continuous_visible == 0, "occlusion resets continuity")
		check(p.last_seen_position == Vector3.ZERO, "occlusion never updates seen")
		scene.observer.position.x = 8
		scene.target.position.x = 8
		observe(0.35)
		check(p.visible_now and not p.target_confirmed, "same distance clear needs reconfirm")
		observe(0.35)
		check(p.target_confirmed, "clear confirms again")
	scene.set_mode(0)
	await physics_frame
	await physics_frame
	observe(0.4)
	scene.target.position.z = 8
	observe(0.1)
	check(not p.visible_now and p.reason == "outside_fov", "behind observer excluded")
	scene.target.position.z = -4
	observe(0.4)
	check(not p.target_confirmed, "interrupted confirmation cannot accumulate")
	observe(0.3)
	check(p.target_confirmed, "fresh continuity succeeds")
	scene.target.position.z = -30
	observe(0.1)
	check(not p.visible_now and p.last_seen_position.z == -4, "range and last visible snapshot")
	var event := noise("snapshot", Vector3(0, 0.3, -2))
	check(p.receive_noise(event, scene.observer, scene.clock), "hear spatial event")
	event.position = Vector3(99, 0, 99)
	check(p.memory.last_heard_position == Vector3(0, 0.3, -2), "event deep snapshot")
	check(p.last_seen_position.z == -4 and not p.target_confirmed, "hearing cannot confirm or overwrite sight")
	check(not p.receive_noise(noise("snapshot", Vector3.ZERO), scene.observer, scene.clock), "deduplicate event id")
	check(not p.receive_noise(noise("old", Vector3.ZERO, scene.clock - 10), scene.observer, scene.clock), "reject stale")
	check(not p.receive_noise(noise("future", Vector3.ZERO, scene.clock + 1), scene.observer, scene.clock), "reject future")
	var confidence: float = p.memory.heard_confidence
	observe(1)
	check(p.memory.heard_confidence < confidence, "hearing decays without target visibility")
	observe(10)
	check(p.memory.last_known_confidence == 0, "all confidence expires")
	var slow: Dictionary = scene.emitter.sample(Vector3(0, 0, -4), 1, false, 1)
	var fast: Dictionary = scene.emitter.sample(Vector3(0, 0, -4), 5, false, 1)
	check(fast.loudness > slow.loudness and fast.confidence > slow.confidence, "fast louder than slow")
	check(slow.type == "SLOW_MOVEMENT_WATER" and fast.type == "FAST_SWIM", "canonical movement types")
	check(fast.has("radius") and fast.has("kind"), "legacy schema preserved")
	scene.set_mode(0)
	await physics_frame
	await physics_frame
	var point := Vector3(0, 0.3, -2)
	p.receive_noise(noise("clear", point), scene.observer, scene.clock)
	var clear: float = p.memory.heard_confidence
	p.receive_noise(noise("zone", point), scene.observer, scene.clock, {"noise_multiplier": 0.6})
	check(p.memory.heard_confidence < clear, "environment attenuation")
	scene.set_mode(1)
	await physics_frame
	await physics_frame
	p.receive_noise(noise("blocked", point), scene.observer, scene.clock)
	check(p.last_sound.blocked and p.memory.heard_confidence < clear, "physical sound attenuation")
	check(not p.apply_visual_interference(scene.observer, point, Vector3.BACK, 2.5), "occlusion blocks visual splash")
	scene.set_mode(0)
	await physics_frame
	await physics_frame
	check(not p.apply_visual_interference(scene.observer, point, Vector3.FORWARD, 2.5), "splash wrong direction")
	check(not p.apply_visual_interference(scene.observer, Vector3(0, 0.3, -10), Vector3.BACK, 2.5), "splash out of range")
	point = Vector3(0, 0.3, 2)
	check(p.apply_visual_interference(scene.observer, point, Vector3.BACK, 2.5), "near visible splash effective")
	seen = p.last_seen_position
	observe(1)
	check(p.reason == "visual_interference" and p.last_seen_position == seen, "visual interference freezes sight")
	check(p.memory.heard_event.is_empty(), "visual splash emits no sound")
	p.receive_noise(noise("independent", point), scene.observer, scene.clock)
	check(p.memory.last_heard_position == point and p.last_seen_position == seen, "independent splash sound channel")
	observe(1.5)
	observe(0.35)
	check(not p.target_confirmed, "recovery requires continuous confirmation")
	observe(0.35)
	check(p.target_confirmed, "recovery reconfirms")
	# Physical self/target colliders and an irrelevant layer must not block rays.
	for actor in [scene.observer, scene.target]:
		var body := StaticBody3D.new()
		body.collision_layer = 5
		var collision := CollisionShape3D.new()
		collision.shape = SphereShape3D.new()
		body.add_child(collision)
		actor.add_child(body)
	var irrelevant := StaticBody3D.new()
	irrelevant.collision_layer = 2
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2
	shape.shape = sphere
	irrelevant.add_child(shape)
	scene.add_child(irrelevant)
	await physics_frame
	await physics_frame
	observe(0.1)
	check(p.visible_now, "self/target excluded and irrelevant layer ignored")
	var own := noise("own", point)
	own.source_id = 42
	check(not p.receive_noise(own, scene.observer, scene.clock, {}, 42), "self noise excluded")
	for kind in ["SPLASH_ESCAPE", "ATTACK_MISS", "ENVIRONMENT_DISTURBANCE"]:
		var e := Event.create(kind, kind, point, 15, scene.clock)
		check(p.receive_noise(e, scene.observer, scene.clock), "explicit semantic event " + kind)
	print("J04_CHECKS ", checks, " FAILURES ", failures)
	scene.free()
	quit(1 if failures else 0)
