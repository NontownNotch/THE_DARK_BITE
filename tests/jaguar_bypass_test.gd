extends SceneTree
var game
var actor
var checks := 0
var failures := 0
var bypasses := 0
var kills := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func observe() -> void:
	actor.perception.observe(actor, game.mother, .02, {})
	actor.bypass.advance()

func enter_encounter() -> void:
	game.director.start_level()
	game.director.finish_learning(true)
	game.director.report_weak_threat_resolved("tegu_01", "repelled")
	game.director.advance(game.director.first_resolved_seconds)

func visit() -> void:
	game.mother.global_position = actor.motion.ground(Vector3(-8, 0, -32))
	observe()

func safe() -> void:
	game.mother.global_position = actor.motion.ground(Vector3(-27, 0, 0))
	observe()

func strike() -> void:
	check(game.combat.request_attack("strong"), "real resolver accepts attack")
	game.combat.advance(.16, game.mother, [actor])

func place_ambush(spot: Vector3) -> void:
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

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	# This fixture advances the legacy Resolver directly, without the P06 action clock.
	game.use_mother_motor = false
	game.use_mother_p06 = false
	game.use_mother_p07_water = false
	game.use_mother_p13_pose = false
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	actor = game.jaguar
	actor.strong_encounter_bypassed.connect(func(): bypasses += 1)
	actor.jaguar_killed.connect(func(): kills += 1)
	await physics_frame
	await physics_frame
	safe()
	check(not actor.bypass.completed and game.director.strong_outcome == "", "intro/spawn cannot complete encounter")
	enter_encounter()
	safe()
	check(not actor.bypass.completed and actor.bypass.reason == "visit_encounter_first", "safe zone alone without route proof rejects")
	visit()
	check(actor.bypass.visited_encounter and not actor.bypass.completed, "D arms traversal but cannot finish")
	# Outside the northern volumes, but not at a goal: timeout alone is insufficient.
	game.mother.global_position = actor.motion.ground(Vector3(-25, 0, -17))
	observe()
	check(not actor.bypass.completed and actor.bypass.reason == "reach_safe_zone", "B corridor not an exit goal")
	check(not game.director.report_strong_encounter_cleared(), "legacy search-cleared report cannot fabricate outcome")
	game.mother.global_position = actor.motion.ground(Vector3(-27, 0, 0))
	game._physics_process(.02)
	check(actor.bypass.completed and bypasses == 1 and kills == 0, "production loop emits bypass once without attacks")
	check(actor.active_in_level and actor.health.stealth_hit_count == 0, "bypass leaves Jaguar alive and unharmed")
	check(game.director.phase == game.director.Phase.THREAT_FADING and game.director.strong_outcome == "strong_encounter_bypassed", "production signal advances distinct bypass outcome")
	check(game.director.objective_text.contains("仍存活") and game.debug_text().contains("strong_encounter_bypassed"), "objective and F1 distinguish living bypass")
	for i in 5:
		safe()
	check(bypasses == 1 and not game.director.report_jaguar_killed(), "repeated exit or other outcome cannot overwrite resolution")
	var old: Vector3 = actor.global_position
	for i in 1000:
		actor.advance(1.0 / 60)
	check(actor.active_in_level and actor.global_position.distance_to(old) > .1, "living bypass keeps autonomous territory behavior")
	# Independent negative gates: hold pose/state to exercise each boundary.
	game.reset_loop()
	enter_encounter()
	visit()
	game.mother.global_position = actor.motion.ground(Vector3(-27, 0, 0))
	for state in ["CHASE", "STALK_MOTHER", "ATTACK_WINDUP", "ATTACK", "ATTACK_RECOVERY", "LOST_SIGHT", "HURT"]:
		actor.encounter.state = state
		observe()
		check(not actor.bypass.completed, "unsafe state rejects: " + state)
	actor.encounter.state = "ROUTINE"
	actor.perception.target_confirmed = true
	actor.bypass.advance()
	check(not actor.bypass.completed, "confirmed target rejects even with routine state")
	actor.perception.reset()
	actor.encounter.disruption.active = true
	actor.bypass.advance()
	check(not actor.bypass.completed, "temporary water blindness is not bypass")
	actor.encounter.disruption.reset()
	# A safe volume overlaps the south B corridor; geometric near check still wins.
	actor.global_position = game.mother.global_position + Vector3(0, 0, actor.encounter.chase_distance)
	actor.bypass.advance()
	check(not actor.bypass.completed and actor.bypass.reason == "too_close", "exact chase distance rejects despite safe goal")
	actor.perception.visible_now = true
	actor.global_position.z += 1
	actor.bypass.advance()
	check(not actor.bypass.completed, "visible pre-confirm target rejects")
	actor.global_position = actor.motion.home
	actor.perception.reset()
	# SEARCH may finish the encounter at a real exit, without freezing or cancelling AI.
	actor.encounter._confirmed(actor.motion.home)
	actor.encounter.search.begin(actor.routine, actor.motion.home, 0)
	actor.encounter.state = "SEARCH"
	actor.bypass.advance()
	check(actor.bypass.completed and actor.encounter.search.active, "far hidden SEARCH may bypass; search lifecycle preserved")
	for i in 1000:
		actor.advance(1.0 / 60)
	check(actor.encounter.state == "ROUTINE" and not actor.encounter.search.active, "search after bypass naturally returns to routine")
	game.reset_loop()
	check(not actor.bypass.completed and not actor.bypass.visited_encounter and game.director.strong_outcome == "", "R clears route and outcome")
	enter_encounter()
	visit()
	game.mother.global_position = game.mother.routes.anchor("A")
	observe()
	check(actor.bypass.completed, "existing C to A goal also eligible")
	# Real two-hit death before director request is latched, then advances at strong phase.
	game.reset_loop()
	game.director.start_level()
	game.director.finish_learning(true)
	var spot: Vector3 = actor.motion.home
	place_ambush(spot)
	strike()
	game.mother.global_position = game.mother.routes.anchor("A")
	for i in 80:
		actor.advance(1.0 / 60)
	check(actor.health.rearmed, "real unseen departure after stagger rearms")
	place_ambush(spot)
	game.combat.advance(2, game.mother, [])
	strike()
	check(kills == 1 and game.director.strong_outcome == "strong_encounter_killed", "real two-hit death records separate killed outcome")
	game.director.report_weak_threat_resolved("tegu_01", "repelled")
	game.director.advance(game.director.first_resolved_seconds)
	check(game.director.phase == game.director.Phase.THREAT_FADING and game.director.objective_text.contains("已死亡"), "early death advances once strong phase is reached")
	var count := bypasses
	safe()
	check(bypasses == count and not actor.bypass.completed, "dead Jaguar cannot emit bypass")
	var evidence := {"checks": checks, "failures": failures, "chase_distance": actor.encounter.chase_distance, "jaguar_attack_radius": actor.attack.attack_radius, "encounter_zones": actor.bypass.encounter_zones, "safe_zones": actor.bypass.safe_zones, "scope": "Controlled real Main/region/vision/resolver checks; manual traversal and hardware UNVERIFIED"}
	var file := FileAccess.open("res://PROJECT_KNOWLEDGE/parameters/evidence/j10_bypass_runtime.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(evidence, "  ") + "\n")
	file.close()
	print("JAGUAR_BYPASS_CHECKS ", checks, " FAILURES ", failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
