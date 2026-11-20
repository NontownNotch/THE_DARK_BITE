extends SceneTree
const DT := 1.0 / 60
var game
var actor
var ability
var checks := 0
var failures := 0
var wet := Vector3.ZERO

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func tick(count: int) -> void:
	for i in count:
		game.noise.sample(game.mother.global_position, 0, false, DT)
		ability.advance({}, DT)
		actor.advance(DT)

func place() -> void:
	game.reset_loop()
	game.mother.global_position = wet
	game.mother.rotation.y = -PI * .5
	actor.global_position = actor.territory.ground(wet + Vector3.RIGHT * 3)
	actor.rotation.y = PI * .5
	actor.routine.motion.points.clear()

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	actor = game.jaguar
	ability = game.splash
	await physics_frame
	await physics_frame
	# Find actual water and a reachable nearby Jaguar using existing terrain surfaces.
	var found := false
	for x in [20, 16, 12, 24, 28]:
		for z in [-44, -40, -36, -32]:
			game.mother.global_position = Vector3(x, .45, z)
			var point: Vector3 = actor.territory.ground(game.mother.global_position + Vector3.RIGHT * 3)
			if ability.water_allowed() and actor.territory.allowed(point):
				wet = game.mother.global_position
				found = true
				break
		if found:
			break
	check(found, "fixture uses real water and legal Jaguar ground")
	print("J08 water fixture ", wet)
	place()
	check(InputMap.has_action("splash_escape") and InputMap.action_get_events("splash_escape")[0].physical_keycode == KEY_Q, "semantic action defaults to Q")
	game.gateway._focused = true
	await process_frame
	Input.action_press("splash_escape")
	check(game.gateway.read_intent().get("splash_escape", false), "gateway normalizes splash press")
	Input.action_release("splash_escape")
	game.gateway._focused = false
	check(not game.gateway.read_intent().get("splash_escape", false), "focus loss suppresses splash")
	game.gateway._focused = true
	check(is_equal_approx(ability.windup_seconds, .2) and is_equal_approx(ability.cooldown_seconds, 9), "ability timing defaults")
	check(is_equal_approx(actor.encounter.disruption.retreat_seconds, .4) and is_equal_approx(actor.encounter.disruption.recovery_seconds, 1), "reaction timing defaults")
	check(ability.request(), "water accepts first press")
	check(not ability.request(), "windup cannot be stacked")
	var model := game.mother.get_node("VisualRoot/AnimalModel") as Node3D
	var rest := model.transform
	var actor_pose: Transform3D = game.mother.global_transform
	var release_phases: Array[float] = []
	ability.splashed.connect(func(_point): release_phases.append(ability.visual_phase))
	tick(6)
	check(not model.transform.is_equal_approx(rest) and ability.visual_phase > 0.0 and ability.visual_phase < 1.0, "Main model moves during accepted windup")
	check(game.mother.global_transform.is_equal_approx(actor_pose), "splash pose preserves actor root")
	tick(5)
	check(ability.last_noise.is_empty(), "no early release before .2 seconds")
	var before: Vector3 = actor.global_position
	tick(2)
	check(release_phases == [1.0] and not model.transform.is_equal_approx(rest), "single release coincides with the impact pose")
	check(is_equal_approx(ability.get_child(0).global_position.y, ability.water_height), "spray originates on the existing waterline")
	check(ability.hit_target == "Jaguar" and actor.encounter.state == "DISORIENTED", "near frontal hit disorients only target")
	check(not actor.perception.target_confirmed and not actor.perception.visible_now, "hit immediately clears visual lock")
	check(ability.last_noise.type == "SPLASH_ESCAPE" and ability.last_noise.position == wet, "noise stores emission position")
	check(is_equal_approx(ability.last_noise.loudness, ability.noise_radius * game.get_node("GameplayZones").get_exposure_at(wet).noise_multiplier), "propagation multiplier applied once")
	check(ability.get_child(0).get_child(0).emitting, "release starts particle burst")
	check(not ability.request(), "cooldown rejects repeated press")
	var frozen: Vector3 = actor.encounter.last_seen
	game.mother.global_position = actor.motion.ground(game.mother.routes.anchor("A"))
	tick(30)
	check(actor.global_position.distance_to(before) > .01, "short retreat actually moves over swept legal path")
	check(actor.encounter.last_seen == frozen, "blindness does not read moving mother")
	var retreated: Vector3 = actor.global_position
	tick(110)
	check(model.transform.is_equal_approx(rest) and ability.visual_phase < 0.0, "recovery restores the original model placement")
	check(actor.global_position == retreated, "retreat ends after short reaction")
	tick(12)
	check(actor.encounter.state == "RECOVERING", "blindness transitions to recovery observation")
	tick(65)
	check(actor.encounter.state == "INVESTIGATE" and actor.investigation.target == wet, "recovery investigates heard splash snapshot")
	check(actor.perception.last_seen_position != game.mother.global_position, "sound is not hidden mother position")
	check(actor.receiver.accepted_hits == 0 and actor.health.stealth_hit_count == 0, "splash neither damages mother nor adds J09 stealth hits")
	check(game.debug_text().contains("splash cooldown") and actor.debug_text().contains("disoriented"), "F1 exposes ability/noise and reaction timers")
	# Stationary mother can be continuously reconfirmed after recovery.
	place()
	ability.request()
	tick(13)
	tick(150)
	check(actor.encounter.state == "RECOVERING" and not actor.perception.target_confirmed, "no instant lock at recovery start")
	tick(70)
	check(actor.encounter.state in ["STALK_MOTHER", "CHASE", "ATTACK_WINDUP"], "stationary mother can be pursued again")
	# Same shared bus reaches other animals; only Jaguar receives interference.
	check(not game.enemy.has_method("receive_splash"), "weak animal has no forced blindness interface")
	place()
	ability.request()
	tick(13)
	tick(550)
	check(ability.cooldown == 0 and ability.request(), "a new press is accepted after nine seconds")
	# Direct hit contract: real ray geometry, distance and direction, no global timer.
	place()
	var origin: Vector3 = game.mother.global_position
	check(not actor.receive_splash(origin, Vector3.LEFT, 2.5), "behind caster fails")
	check(not actor.receive_splash(origin - Vector3.RIGHT * 5, Vector3.RIGHT, 2.5), "out of range fails")
	var obstacle := StaticBody3D.new()
	obstacle.collision_layer = 5
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(.3, 4, 4)
	obstacle.add_child(shape)
	game.add_child(obstacle)
	obstacle.global_position = origin + Vector3.RIGHT * 1.5
	await physics_frame
	await physics_frame
	check(not actor.receive_splash(origin, Vector3.RIGHT, 2.5), "actual solid blocks splash")
	check(actor.perception.visual_interference == 0, "all misses leave vision unaffected")
	obstacle.queue_free()
	await physics_frame
	place()
	ability.allowed_zones = PackedStringArray()
	check(not ability.request(), "disallowed zone rejects ability")
	ability.allowed_zones = PackedStringArray(["A", "B", "C", "D", "E", "F", "G"])
	var land_found := false
	for x in [20, 25, 30, 35, 40]:
		for z in [-44, -48, -52, -56, -60]:
			game.mother.global_position = Vector3(x, .45, z)
			if game.mother.routes._surface(game.mother.global_position).y > game.mother.routes.jaguar_height:
				land_found = true
				break
		if land_found:
			break
	check(land_found and not ability.request(), "raised actual land is not splash water")
	place()
	ability.request()
	tick(6)
	ability.advance({}, DT, false)
	check(not ability.pending and ability.cooldown > 0, "pause cancels windup without cooldown bypass")
	check(model.transform.is_equal_approx(rest) and ability.last_noise.is_empty(), "cancel restores the original model without a splash")
	game.reset_loop()
	check(ability.cooldown == 0 and not actor.encounter.disruption.active and actor.perception.visual_interference == 0, "R clears cooldown and reaction")
	place()
	_test_head_shake()
	var samples: Array = []
	for item in [[ability, "scripts/level01/splash_escape.gd", ["windup_seconds", "interference_seconds", "cooldown_seconds", "noise_radius", "water_height", "allowed_zones"]], [actor.encounter.disruption, "scripts/level01/jaguar_disruption.gd", ["retreat_seconds", "recovery_seconds"]], [game.gateway, "scripts/core/input_gateway.gd", ["splash_key"]]]:
		for property in item[2]:
			samples.append({"file": item[1], "property": property, "value": item[0].get(property)})
	var output := FileAccess.open("res://logs/agent_workflow/j08-defaults.json", FileAccess.WRITE)
	output.store_string(JSON.stringify({"samples": samples, "checks": checks, "failures": failures, "water_fixture": wet}, "\t"))
	output.close()
	print("J08 checks: %d failures: %d" % [checks, failures])
	game.free()
	quit(1 if failures else 0)


func _test_head_shake() -> void:
	var prior_failures := failures
	var gateway: Node = game.gateway
	gateway.mode = "live_hardware" # Exercise UDP input without starting a camera.
	_send_yaw_frames([-12.0, 12.0, -12.0], [0, 140, 280])
	var intent: Dictionary = gateway.read_intent()
	check(intent.splash_escape and is_zero_approx(intent.turn) and is_zero_approx(intent.forward), "fast yaw reversal emits splash without steering")
	check(not gateway.read_intent().splash_escape, "camera splash edge is consumed once")
	ability.advance(intent, DT)
	tick(15)
	check(ability.reason == "released" and not ability.last_noise.is_empty(), "camera edge releases the existing water splash")
	_send_yaw_frames([12.0, -12.0, 12.0], [0, 140, 280])
	check(gateway.read_intent().splash_escape, "opposite starting direction also works")
	_send_yaw_frames([0.0, 18.0, 0.0], [0, 225, 450])
	check(gateway.read_intent().splash_escape, "sweep and time boundaries are inclusive")
	_send_yaw_frames([-12.0, 0.0, 12.0, 24.0], [0, 80, 160, 240])
	check(not gateway.read_intent().splash_escape, "single-direction turning cannot trigger")
	_send_yaw_frames([-12.0, 12.0, -12.0], [0, 260, 520])
	check(not gateway.read_intent().splash_escape, "slow head reversal cannot trigger")
	_send_yaw_frames([0.0, 0.0, 0.0], [0, 140, 280], [0.4, 0.0, -0.4])
	check(not gateway.read_intent().splash_escape, "pitch-only movement cannot trigger")
	_send_yaw_frames([-12.0, 12.0, null, -12.0], [0, 120, 180, 280])
	check(not gateway.read_intent().splash_escape, "missing face with valid shoulders clears the gesture")
	_send_yaw_frames([-12.0, 12.0, -12.0], [0, 140, 140])
	check(not gateway.read_intent().splash_escape, "duplicate capture cannot finish a gesture")
	_send_yaw_frames([-12.0, 12.0, -12.0], [0, 140, 280])
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not gateway.read_intent().splash_escape, "refocus discards a pending gesture")
	_send_yaw_frames([-12.0, 12.0, -12.0], [0, 140, 280])
	gateway.pose._last_valid_ms -= 400
	check(not gateway.read_intent().splash_escape, "timeout discards a pending gesture")
	gateway.set_live(false)
	print("HEAD_SHAKE failures: %d" % (failures - prior_failures))


func _send_yaw_frames(values: Array, offsets_ms: Array, pitches: Array = []) -> void:
	var pose: Node = game.gateway.pose
	pose.stop_bridge()
	for index in values.size():
		var packet := {"v": 3, "seq": index, "quality": 1.0, "valid": true, "side": 0,
			"x": 0.0, "forward": 0.0 if pitches.is_empty() else pitches[index],
			"capture_id": offsets_ms[index] * 1000000, "capture_age_ms": 0.0,
			"sent_unix_ms": Time.get_unix_time_from_system() * 1000.0, "session": "splash-test",
			"revision": 0, "calibrated": true, "paused": false}
		if values[index] != null:
			packet.head_yaw_deg = values[index]
		pose._accept(packet, Time.get_ticks_msec())
