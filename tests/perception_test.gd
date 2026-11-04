extends SceneTree
## E01 targeted evidence checks, using actual authored terrain and existing input.

var checks := 0
var failures := 0
var fixture
var sensor
var emitter


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func settle() -> void:
	for i in 3:
		await physics_frame


func see(seconds: float, context: Dictionary = {}) -> void:
	for i in roundi(seconds * 60):
		sensor.observe(fixture.observer, fixture.mother, 1.0 / 60.0, context)


func run() -> void:
	fixture = load("res://scenes/tests/perception_test.tscn").instantiate()
	fixture.get_node("InputGateway").pose.port = 0
	root.add_child(fixture)
	fixture.set_physics_process(false)
	sensor = fixture.perception
	emitter = fixture.noise
	await settle()
	see(1.0)
	check(not sensor.visible_now and sensor.reason == "occluded", "D authored log blocks body and head")
	check(sensor.suspicion == 0.0 and not sensor.has_last_known, "occlusion does not leak target coordinates")
	check(sensor.rays.size() == 2 and sensor.rays[0].blocked, "two real body rays expose blocking reason")
	fixture.reset_case(2)
	await settle()
	check(is_equal_approx(fixture.observer.position.distance_to(fixture.mother.position), 8.0), "open comparison at same 8m")
	see(0.1)
	check(sensor.visible_now and not sensor.target_confirmed, "self collider filtered; no single-frame confirmation")
	see(0.6)
	check(sensor.target_confirmed and sensor.state == sensor.Awareness.DETECTED, "clear sight gradually confirms")
	var remembered: Vector3 = sensor.last_seen_position
	fixture.mother.position = fixture.observer.position + Vector3(0, 0, -8)
	await settle()
	see(0.5)
	check(not sensor.visible_now and sensor.reason == "outside_fov", "behind observer is outside FOV")
	check(not sensor.target_confirmed and sensor.last_known_position == remembered, "lost sight holds snapshot, drops confirmation")
	fixture.mother.position.x += 1.0
	await settle()
	see(2.0)
	check(sensor.last_known_position == remembered and sensor.last_seen_position == remembered, "unseen motion never updates memory")
	see(5.0)
	check(not sensor.has_last_known and sensor.state == sensor.Awareness.CALM, "finite memory and decay permit disengagement")
	fixture.reset_case(2)
	await settle()
	see(0.5, {"cover_multiplier": 0.55})
	var covered: float = sensor.suspicion
	sensor.reset()
	see(0.5, {"cover_multiplier": 1.35})
	check(sensor.suspicion > covered and not is_zero_approx(covered), "cover slows accumulation without invisibility")
	sensor.reset()
	see(1.0, {"cover_multiplier": 0.0})
	check(sensor.visible_now and sensor.suspicion > 0.0, "invalid zero cover still accumulates sight evidence")
	fixture.mother.position = fixture.observer.position + Vector3(0, 0, 14)
	await settle()
	see(0.1)
	check(not sensor.visible_now and sensor.reason == "out_of_range", "sight range limit")
	await noise_checks()
	for speed in [1.0, 6.0]:
		fixture.reset_case(3)
		await settle()
		fixture.mother.move_speed = speed
		Input.action_press("intent_forward")
		for i in 60:
			fixture._physics_process(1.0 / 60.0)
		Input.action_release("intent_forward")
		check(not sensor.visible_now and not sensor.target_confirmed, "hearing fixture stays outside sight")
		check(sensor.state == (sensor.Awareness.CALM if speed == 1.0 else sensor.Awareness.INVESTIGATE),
			"real measured swim speed controls investigation %s" % speed)
	sensor.reset()
	sensor.suspicion = 51.0
	sensor._update_state()
	sensor.suspicion = 49.0
	sensor._update_state()
	check(sensor.state == sensor.Awareness.INVESTIGATE, "investigate hysteresis holds below entry")
	sensor.suspicion = 37.0
	sensor._update_state()
	check(sensor.state == sensor.Awareness.SUSPICIOUS, "investigate lower exit threshold")
	sensor.suspicion = 19.0
	sensor._update_state()
	check(sensor.state == sensor.Awareness.SUSPICIOUS, "suspicious hysteresis holds")
	sensor.suspicion = 11.0
	sensor._update_state()
	check(sensor.state == sensor.Awareness.CALM, "suspicious lower exit threshold")
	fixture.reset_case(2)
	await settle()
	var before: Vector3 = fixture.mother.position
	Input.action_press("intent_forward")
	for i in 20:
		fixture._physics_process(1.0 / 60.0)
	Input.action_release("intent_forward")
	check(fixture.mother.position.distance_to(before) > 0.5, "original gateway and mother advance move fixture")
	fixture._physics_process(1.0 / 60.0)
	check(is_zero_approx(fixture.measured_speed), "released input stops, no phantom swim")
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_F1
	fixture._unhandled_key_input(key)
	check(not fixture.get_node("DebugOverlay").visible, "F1 hides read-only fixture HUD")
	key.keycode = KEY_F3
	fixture.zones._input(key)
	fixture._refresh(fixture.zones.get_exposure_at(fixture.mother.position))
	check(fixture._lines.visible and fixture._lines.mesh.get_surface_count() == 1, "F3 renders FOV/rays/noise/memory")
	fixture.reset_case(1)
	check(sensor.suspicion == 0.0 and not sensor.has_last_known and emitter.emitted_count == 0, "R/case reset clears evidence and emission history")
	fixture.free()
	print("PERCEPTION_TEST: %d checks / %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func noise_checks() -> void:
	var source := Vector3.ZERO
	for speed in [1.0, 3.0, 6.0]:
		emitter.reset()
		sensor.reset()
		var event: Dictionary = emitter.sample(source, speed, false, 0.5, 1.0, 100)
		check(event.radius == {1.0: 3.0, 3.0: 8.0, 6.0: 15.0}[speed], "speed tier radius %s" % speed)
		check(event.has("world_position") and event.has("timestamp"), "NoiseEvent contract")
		var heard: bool = sensor.hear_noise(event, Vector3(10, 0, 0))
		check(heard == (speed == 6.0), "at 10m only fast swimming is heard")
		check(not sensor.hear_noise(event, Vector3.ZERO, 100), "emitter cannot hear itself")
	emitter.reset()
	var event: Dictionary = emitter.sample(source, 0.0, true, 0.5, 1.0, 100)
	check(event.kind == "attack_impact" and event.radius == 12.0, "attack noise contract")
	check(emitter.sample(source, 0.0, true, 0.01).is_empty(), "attack event cooldown")
	sensor.reset()
	check(sensor.hear_noise(event, Vector3.ZERO), "new event heard")
	check(not sensor.hear_noise(event, Vector3.ZERO), "replaying same event is ignored")
	for i in 12:
		event = emitter.sample(source, 6.0, false, 0.41, 1.0, 100)
		sensor.hear_noise(event, Vector3.ZERO)
	check(sensor.state == sensor.Awareness.INVESTIGATE and not sensor.target_confirmed and sensor.suspicion < 80.0,
		"hearing alone can investigate but never confirm")
	var heard_position: Vector3 = sensor.last_heard_position
	source.x = 20.0
	check(sensor.last_known_position == heard_position, "hearing saves event position, not emitter live position")
	emitter.reset()
	for i in 120:
		emitter.sample(source, 6.0, false, 1.0 / 60.0, 1.0, 100)
	check(emitter.emitted_count <= 5 and emitter.emitted_count >= 4, "fast swim max one event per 0.4s")
	emitter.reset()
	event = emitter.sample(source, 6.0, false, 0.5, 0.5, 100)
	check(event.radius == 7.5, "cover noise multiplier attenuates radius")
	emitter.reset()
	check(emitter.sample(source, 0.0, false, 0.5).is_empty(), "stationary target emits no swimming event")
