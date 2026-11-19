extends SceneTree

var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func place_mother(game, point: Vector3) -> void:
	game.mother.global_position = point
	if game.use_mother_motor:
		game.mother._motor.body.global_transform = game.mother.global_transform


func run() -> void:
	var game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	game.use_mother_p06 = false
	game.use_mother_motor = "--main-mother-motor" in OS.get_cmdline_user_args()
	var anchors: Array[MeshInstance3D] = [game.get_node("Offspring1Placeholder"), game.get_node("Offspring2Placeholder")]
	var center := (anchors[0].position + anchors[1].position) / 2.0
	var transforms: Array[Transform3D] = [anchors[0].transform, anchors[1].transform]
	var material := anchors[0].material_override
	var original_layers: Array[int] = [anchors[0].layers, anchors[1].layers]
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	check(game.offspring == center and game.use_juvenile_visuals, "Default display uses original nest center")
	var displays: Array[Node3D] = game._juvenile_visuals.duplicate()
	check(displays.size() == 2, "Two display instances")
	for index in 2:
		var display = displays[index]
		var driver: AnimationPlayer = display._loader.player
		check(display.get_parent() == anchors[index] and anchors[index].layers == 0 and display.visible, "Display only replaces anchor rendering")
		check(is_equal_approx(display.position.y, anchors[index].get_aabb().position.y), "Display ground origin aligns to legacy base")
		check(display.scale.is_equal_approx(Vector3.ONE * 2.25), "Main uses the enlarged juvenile display in all three axes")
		check(driver.current_animation == &"idle" and driver.has_animation(&"alert"), "P04 clips bind and idle starts")
		check(display._loader.skeleton.get_bone_count() == 39 and driver.get_animation(&"alert").get_track_count() > 0, "P04 clips drive actual juvenile skeleton")
	check(displays[0]._loader.player != displays[1]._loader.player, "Display clocks belong to each instance")

	for enabled in [true, false]:
		game.use_juvenile_visuals = enabled
		game.reset_loop()
		var warnings: Array[String] = []
		var record := func(event: String):
			if event == "offspring_warning":
				warnings.append(event)
		game.director.semantic_event.connect(record)
		game.director.start_level()
		game.director.finish_learning(true)
		var idle_start: Vector3 = game.mother.position
		game.enemy.position = center + Vector3.RIGHT * game.enemy.nest_danger_radius * 0.5
		game._physics_process(1.0 / 60.0)
		check(game.warning.visible and warnings.size() == 1, "Real weak enemy danger emits one warning")
		check(displays[0]._loader.player.current_animation == (&"alert" if enabled else &""), "Only enabled presentation follows warning")
		game._physics_process(1.0 / 60.0)
		check(warnings.size() == 1, "Sustained alarm does not reemit the director edge")
		Input.action_press("intent_forward")
		var before_ticks: int = game.mother._motor.advance_count if game.use_mother_motor else 0
		for step in 12:
			game._physics_process(1.0 / 60.0)
		Input.action_release("intent_forward")
		check(game.mother.position.distance_to(idle_start) > 0.1, "Main moves the mother on the keyboard approach path")
		if game.use_mother_motor:
			var motor = game.mother._motor
			check(motor.advance_count == before_ticks + 12 and motor.body.global_transform.is_equal_approx(game.mother.global_transform), "One Motor advance per tick publishes its actual pose")
			check(is_equal_approx(motor.body.position.y, idle_start.y), "Authored Main plane height survives movement")
		var phase: int = game.director.phase
		var key := InputEventKey.new()
		key.keycode = KEY_T
		key.pressed = true
		game.gateway._unhandled_key_input(key)
		check(game.director.phase == phase and game.warning.visible, "T calibration preserves level and warning")
		game.gateway._await_neutral = false

		# Place the enemy in the current frontal arc to exercise the real
		# resolver, then let the original receiver finish the death transition.
		var enemy = game.enemy
		enemy.global_position = game.mother.global_position - game.mother.global_basis.z
		game._try_attack()
		game.combat.advance(game.combat.windup_seconds, game.mother, [enemy])
		check(game.combat.last_result.get("hits", 0) == 1, "Real Main resolver lands one attack")
		enemy.advance(center, enemy.hit_react_seconds + 0.01)
		check(game.weak_threat_cleared and game.enemy == null and game.weak_outcome.reason == "killed", "Actual weak death reaches Director")
		game.director.advance(game.director.first_resolved_seconds)
		# Use J10's real D visit and C exit gates with controlled placement.
		var jaguar = game.jaguar
		place_mother(game, jaguar.motion.ground(Vector3(-8, 0, -32)))
		jaguar.perception.observe(jaguar, game.mother, 0.02, {})
		jaguar.bypass.advance()
		place_mother(game, jaguar.motion.ground(Vector3(-27, 0, 0)))
		jaguar.perception.observe(jaguar, game.mother, 0.02, {})
		jaguar.bypass.advance()
		check(jaguar.bypass.completed and jaguar.active_in_level, "Real J10 safe route gates record a living bypass")
		# Run the audited B and B-branch starts with opposite visual settings.
		place_mother(game, Vector3(-25.65061, 0.35, -17.42114) if enabled else Vector3(-27.13574, 0.35, -12.82666))
		game.jaguar.position = Vector3(0, 0, -32)
		game.jaguar.encounter.state = "SEARCH"
		game.jaguar_integration.advance(1.0 / 60.0, {}, game.mother.position)
		check(game.mother.returning and game.mother._return_center == center and game.director.phase == game.director.Phase.RETURN, "Integration requests the original nest target")
		if game.use_mother_motor:
			var motor = game.mother._motor
			var before: Transform3D = motor.body.global_transform
			game.combat.reset()
			game.combat.request_attack()
			var interrupted_id: int = game.combat.attack_id
			game.splash.pending = true
			game.gateway._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			game._physics_process(1.0 / 60.0)
			check(motor.body.global_transform.is_equal_approx(before) and game.mother.returning, "Focus interruption pauses an in-progress Motor return")
			check(game.combat.stage == game.combat.Stage.RECOVERY and game.combat.attack_id == interrupted_id and game.combat.last_result.is_empty() and not game.splash.pending, "Focus cancels pending attack and splash without recycling the attack ID")
			game.gateway._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		for step in 1800:
			game._physics_process(1.0 / 60.0)
			if game.director.phase == game.director.Phase.COMPLETE:
				break
		check(game.completed_cycles == 1 and game.mother.distance_to_offspring(center) <= game.return_home_radius and game.director.phase == game.director.Phase.COMPLETE, "Actual movement closes the return")
		game.director.semantic_event.disconnect(record)
		key.keycode = KEY_R
		var generation: int = game.mother.spawn_generation
		for reset in 3:
			game.gateway._unhandled_key_input(key)
		check(game.mother.spawn_generation == generation + 3, "Each R advances the mother generation once")
		check(game.completed_cycles == 0 and not game.warning.visible and game._juvenile_visuals == displays, "Repeated R reuses displays and clears alarm")
		for index in 2:
			check(anchors[index].get_child_count() == 1 and anchors[index].transform == transforms[index] and anchors[index].material_override == material, "R preserves anchor scene data and unique display")
			check(anchors[index].layers == (0 if enabled else original_layers[index]), "Independent rollback restores authored render layers")
			check(displays[index].scale.is_equal_approx(Vector3.ONE * 2.25), "R preserves the enlarged display")
			check(displays[index]._loader.player.current_animation == (&"idle" if enabled else &""), "R restores idle for the enabled appearance")
	game.queue_free()
	await process_frame
	print("P14_JUVENILE checks=%d failures=%d" % [checks, failures])
	quit(0 if failures == 0 else 1)
