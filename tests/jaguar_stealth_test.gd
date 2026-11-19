extends SceneTree
const DT := 1.0 / 60
var game
var actor
var checks := 0
var failures := 0
var killed := 0
var hurt := 0
var spot := Vector3.ZERO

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
		actor.advance(DT)
		game.combat.advance(DT, game.mother, [actor])

func place(restart: bool = true) -> void:
	if restart:
		game.reset_loop()
	actor.global_position = spot
	actor.rotation = Vector3.ZERO
	if actor.main_motor != null:
		var motor = actor.main_motor
		motor.body.global_position = spot - Vector3.UP * motor._height_offset
		motor.body.global_rotation = Vector3.ZERO
		motor.clear_request()
		motor.sync_proxy()
	actor.encounter._stop()
	game.mother.global_position = spot + Vector3(0, 0, 2)
	game.mother.rotation = Vector3.ZERO

func strike() -> void:
	check(game.combat.request_attack("strong"), "semantic attack accepts ready press")
	# Advance real resolver through windup without advancing AI during this controlled impact fixture.
	game.combat.advance(.16, game.mother, [actor])

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.use_mother_motor = false
	game.use_mother_p06 = false
	game.use_mother_p07_water = false
	game.use_mother_p13_pose = false
	game.use_jaguar_p09 = "--p09-test" in OS.get_cmdline_user_args()
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	actor = game.jaguar
	actor.jaguar_killed.connect(func(): killed += 1)
	actor.stealth_hit_received.connect(func(_count): hurt += 1)
	await physics_frame
	await physics_frame
	spot = actor.motion.home
	place()
	check(actor.health.required_hits == 2 and actor.health.stagger_seconds == 1.2, "J09 timing and two-hit defaults")
	check(actor.territory.allowed(spot), "real terrain fixture allows Jaguar")
	strike()
	check(actor.health.stealth_hit_count == 1 and actor.encounter.state == "HURT", "rear semantic impact gives 1/2 and stagger")
	check(hurt == 1 and killed == 0, "one first-hit event")
	if actor.main_motor != null:
		check(actor.main_motor._driver.clock.alias == &"hurt_L", "P09 starts a skeletal hurt after the accepted ambush")
	check(not game.combat.request_attack(), "cooldown prevents immediate attack")
	check(not actor.receive_attack({"attack_id": game.combat.attack_id, "attacker_id": game.mother.get_instance_id()}), "same impact cannot replay")
	check(not actor.receive_splash(game.mother.global_position, Vector3.FORWARD, 2.5), "splash cannot override hurt state")
	var frozen: Vector3 = game.mother.global_position
	tick(60)
	check(actor.encounter.state == "HURT" and actor.global_position == spot, "stagger stops movement for first second")
	strike()
	check(actor.health.stealth_hit_count == 1, "ready new attack during hard stagger is rejected")
	tick(14)
	check(actor.encounter.state == "SEARCH" and actor.encounter.search.last_known_position == frozen, "1.2s then search frozen contact clue")
	check(is_equal_approx(actor.encounter.search.check_seconds, .5), "wounded search checks twice as frequently")
	game.combat.advance(1, game.mother, [])
	strike()
	check(actor.health.stealth_hit_count == 1, "stationary repeat cannot count even while unseen")
	# Move unseen outside melee distance; deliberately hold AI pose to isolate the reapproach gate.
	game.mother.global_position = spot + Vector3(0, 0, 5)
	actor.perception.visible_now = true
	actor.health.advance(DT)
	check(not actor.health.rearmed, "leaving range while still seen does not rearm")
	actor.perception.observe(actor, game.mother, DT, {})
	actor.health.advance(DT)
	check(actor.health.rearmed, "unseen departure outside melee rearms fresh approach")
	game.combat.advance(1, game.mother, [])
	place(false)
	check(actor.encounter.search.active, "second ambush does not require patrol")
	strike()
	check(actor.health.stealth_hit_count == 2 and not actor.active_in_level and actor.encounter.state == "DEAD", "second valid search ambush kills")
	check(killed == 1 and hurt == 2 and not actor.is_chasing(), "death and hit signals emitted once; no active threat")
	var dead_position: Vector3 = actor.global_position
	actor.receive_noise({"type": "SPLASH_ESCAPE"})
	check(actor._noises.is_empty(), "dead actor ignores noise")
	tick(120)
	check(actor.global_position == dead_position and not actor.perception.visible_now and actor.receiver.accepted_hits == 0, "dead actor stops motion perception and attacks")
	if actor.main_motor != null:
		check(actor.main_motor._driver._base_name == "Dead", "P09 samples the final death pose")
	check(not actor.receive_splash(spot, Vector3.FORWARD, 2.5), "dead actor rejects splash")
	game.combat.advance(1, game.mother, [])
	strike()
	check(killed == 1 and actor.health.stealth_hit_count == 2, "dead repeat cannot emit twice")
	place()
	check(actor.health.stealth_hit_count == 0 and actor.active_in_level and actor.encounter.state == "ROUTINE", "R resets health and activity")
	check(not actor.receive_attack({"attack_id": game.combat.attack_id, "attacker_id": game.mother.get_instance_id()}), "old impact remains invalid after R")
	check(actor.encounter.search.check_seconds == 1 and actor.health.rearmed, "R restores alert and reapproach gates")
	# Frontal position while mother faces target: valid ordinary hit geometry, invalid stealth angle.
	game.mother.global_position = spot + Vector3(0, 0, -2)
	game.mother.rotation.y = PI
	strike()
	check(actor.health.stealth_hit_count == 0 and actor.active_in_level, "frontal hit never kills or counts")
	place()
	actor.perception.target_confirmed = true
	strike()
	check(actor.health.stealth_hit_count == 0, "confirmed mother cannot ambush")
	place()
	game.mother.global_position.z += 5
	strike()
	check(actor.health.stealth_hit_count == 0 and game.combat.last_result.reason == "out_of_range", "real resolver rejects range")
	place()
	game.mother.rotation.y = PI
	strike()
	check(actor.health.stealth_hit_count == 0 and game.combat.last_result.reason == "outside_arc", "mother attack arc still enforced")
	place()
	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4, 4, .3)
	collision.shape = box
	wall.add_child(collision)
	root.add_child(wall)
	wall.global_position = spot + Vector3(0, 0, 1)
	await physics_frame
	await physics_frame
	strike()
	check(actor.health.stealth_hit_count == 0 and game.combat.last_result.reason == "occluded", "real obstacle blocks ambush")
	wall.queue_free()
	await physics_frame
	await physics_frame
	place()
	strike()
	actor.perception.visible_now = false
	actor.perception.visual_interference = 2
	game.mother.global_position.z += 5
	actor.health.stagger_remaining = 0
	actor.encounter.state = "SEARCH"
	actor.health.advance(DT)
	check(not actor.health.rearmed, "artificial blindness alone cannot rearm")
	var evidence := {"checks": checks, "failures": failures, "scope": "real Main isolated keyboard/no hardware; controlled impact poses and AI ticks; manual WAITING_TEST", "defaults": {"required_hits": actor.health.required_hits, "stagger_seconds": actor.health.stagger_seconds, "ambush_angle": actor.health.ambush_angle, "alert_check_scale": actor.health.alert_check_scale}}
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j09_stealth_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(evidence, "\t") + "\n")
	print("J09 stealth: %d checks / %d failures" % [checks, failures])
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
