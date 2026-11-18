extends SceneTree

var lab
var checks := 0
var failures := 0
var starts := 0
var releases := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	lab = preload("res://scenes/tests/animal_bite_reaction_lab.tscn").instantiate()
	root.add_child(lab)
	lab.pairs.reaction_started.connect(func(_event): starts += 1)
	lab.pairs.reaction_released.connect(func(_event): releases += 1)
	await _water_match(3, 4)
	await _water_match(4, 2)
	await _obstructed()
	await _water_removed()
	await _keyboard_and_retry()
	await _jaguar_surface_bite()
	print("P11 water checks=%s passed=%s failures=%s" % [checks, checks - failures, failures])
	quit(1 if failures else 0)

func _water_match(preset: int, target_index: int) -> void:
	lab.setup_match(preset)
	var source: AnimalActor = lab.actors[0]
	_check(not lab.request_attack(source) and lab.rejection == &"water_settling",
		"water preset waits for physical buoyancy before the first attack")
	await _settle()
	var target: AnimalActor = lab.actors[target_index]
	var participant = target.get_node("InteractionParticipant")
	var source_driver = source.get_node("AnimationDriver")
	var bridge = lab.results[str(source.actor_id)]
	var before_hits: int = participant.receiver.accepted_hits
	var before_starts := starts
	var before_releases := releases
	var before_results: int = bridge.results
	_check(lab.volume.enabled and lab.settling_water_target == null and source.state.locomotion == &"SurfaceSwim"
		and target.state.locomotion == &"SurfaceSwim", "preset %s starts with two physically floating actors" % preset)
	if target_index == 2:
		_check(not lab.request_attack(target) and lab.rejection == &"attack_medium",
			"the existing land-only pounce stays unavailable at the surface")
	_check(lab.request_attack(source) and source_driver.clock.alias == source.profile.attack_profile.water_action_id,
		"preset %s selects the original surface lunge" % preset)
	var start_y := source.global_position.y
	var highest_y := start_y
	var offset := 0.0
	var mouth_gap := INF
	for i in 95:
		await physics_frame
		highest_y = maxf(highest_y, source.global_position.y)
		offset = maxf(offset, participant.visual.position.length())
		if not lab.pairs.active.is_empty():
			var pair: Dictionary = lab.pairs.active
			mouth_gap = minf(mouth_gap, pair.source.mouth_position().distance_to(
				participant.grip_position(pair.grip) + target.global_basis * participant.visual.position))
	print("water preset=", preset, " result=", bridge.last, " rise=", highest_y - start_y,
		" offset=", offset, " gap=", mouth_gap, " reason=", lab.pairs.last_reason,
		" modes=", source.state.locomotion, "/", target.state.locomotion)
	_check(highest_y - start_y > source.safe_margin, "water lunge rises off its starting waterline")
	_check(bridge.results == before_results + 1 and participant.receiver.accepted_hits == before_hits + 1,
		"water lunge confirms exactly one hit and result")
	_check(starts == before_starts + 1 and releases == before_releases + 1 and lab.pairs.last_reason == &"action_release",
		"water bite completes and releases once")
	_check(offset > 0.01 and mouth_gap < 0.10, "water bite brings the target model toward the jaw")
	_check(participant.visual.position.is_zero_approx() and source.state.interaction_peer == null
		and target.state.interaction_peer == null, "water release restores the target presentation")
	_check(source.state.locomotion == &"SurfaceSwim" and target.state.locomotion == &"SurfaceSwim",
		"both actors return to surface swimming")

func _obstructed() -> void:
	lab.setup_match(3)
	await _settle()
	var source: AnimalActor = lab.actors[0]
	var target: AnimalActor = lab.actors[4]
	var participant = target.get_node("InteractionParticipant")
	var before_hits: int = participant.receiver.accepted_hits
	var before_starts := starts
	var bridge = lab.results[str(source.actor_id)]
	var before_results: int = bridge.results
	var wall := StaticBody3D.new()
	wall.collision_layer = lab.config.world_layer
	lab.add_child(wall)
	wall.position = (source.global_position + target.global_position) / 2
	var source_hull: AABB = lab.collision_fit.hull_bounds(source.profile.species_id)
	wall.position.z = source.global_position.z + source_hull.position.z - source.profile.floor_snap_m
	lab.add_box(wall, Vector3(2.0, 2.0, 0.10), Color.GRAY, true)
	await _frames(2)
	_check(lab.request_attack(source), "obstructed water bite still starts")
	var blocked := false
	for frame in 80:
		await physics_frame
		blocked = blocked or source.last_rejection == &"action_blocked"
	var rejected: bool = blocked or (bridge.results > before_results and int(bridge.last.get("hits", 0)) == 0)
	_check(rejected and participant.receiver.accepted_hits == before_hits and starts == before_starts,
		"a world obstruction blocks the water bite")
	wall.queue_free()

func _water_removed() -> void:
	lab.setup_match(3)
	await _settle()
	var source: AnimalActor = lab.actors[0]
	var target: AnimalActor = lab.actors[4]
	var participant = target.get_node("InteractionParticipant")
	var before_releases := releases
	lab.request_attack(source)
	for frame in 60:
		if not lab.pairs.active.is_empty():
			break
		await physics_frame
	_check(not lab.pairs.active.is_empty(), "water pairing reaches the reaction before medium loss")
	var toggle := InputEventKey.new()
	toggle.physical_keycode = KEY_V
	toggle.pressed = true
	lab._unhandled_input(toggle)
	await _frames(3)
	_check(not lab.volume.enabled and lab.pairs.active.is_empty() and releases == before_releases + 1
		and participant.visual.position.is_zero_approx(), "disabling the water releases the pairing exactly once")

func _keyboard_and_retry() -> void:
	lab.free()
	await physics_frame
	lab = preload("res://scenes/tests/animal_bite_damage_lab.tscn").instantiate()
	root.add_child(lab)
	var source: AnimalActor = lab.actors[0]
	var driver = source.get_node("AnimationDriver")
	var port = lab.ports[str(source.actor_id)]
	for preset in [3, 4]:
		lab.setup_match(preset)
		var before: int = port.resolver.attack_id
		_key(KEY_SPACE)
		_key(KEY_SPACE)
		await _settle()
		await _frames(2)
		_check(driver.clock.alias == source.profile.attack_profile.water_action_id,
			"P12 preset %s preserves a space press during buoyancy setup" % preset)
		var launched: int = port.resolver.attack_id
		await _frames(90)
		_check(launched > before and port.resolver.attack_id == launched and port.resolver.last_result.get("hits") == 1,
			"P12 preset %s produces one accepted attack even with repeated presses before settling" % preset)

	lab.setup_match(3)
	var before: int = port.resolver.attack_id
	_key(KEY_SPACE)
	await _frames(2)
	_key(KEY_R)
	await _settle()
	await _frames(2)
	_check(port.resolver.attack_id == before, "reset discards a buffered space press")
	_key(KEY_SPACE)
	for frame in 60:
		await physics_frame
		if source.motor.action_airborne:
			break
	_check(source.motor.action_airborne, "the water lunge is airborne when interrupted")
	lab.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	await _frames(90)
	_check(source.state.locomotion == &"SurfaceSwim" and not source.motor.action_airborne,
		"swimming clears the interrupted lunge's airborne state")
	before = port.resolver.attack_id
	_key(KEY_SPACE)
	await _frames(2)
	_check(port.resolver.attack_id > before and driver.clock.alias == source.profile.attack_profile.water_action_id,
		"space starts another water lunge after the interruption")

	lab.setup_match(3)
	before = port.resolver.attack_id
	_key(KEY_SPACE)
	await _frames(2)
	_key(KEY_V)
	await _frames(2)
	_key(KEY_V)
	await _frames(90)
	_check(port.resolver.attack_id == before, "removing water discards a buffered press")

func _jaguar_surface_bite() -> void:
	_key(KEY_6)
	var jaguar: AnimalActor = lab.actors[2]
	var mother: AnimalActor = lab.actors[0]
	var port = lab.ports[str(jaguar.actor_id)]
	var driver = jaguar.get_node("AnimationDriver")
	var victim = mother.get_node("InteractionParticipant")
	var events := {"starts": 0, "releases": 0}
	lab.pairs.reaction_started.connect(func(_event): events.starts += 1)
	lab.pairs.reaction_released.connect(func(_event): events.releases += 1)
	_key(KEY_SPACE)
	await _settle()
	await _frames(2)
	_check(lab.selected == 2 and driver.clock.alias == &"swim_bite" and driver.motion.water,
		"6 and Space select the authored Jaguar surface bite")
	_check(port.sweep.bindings.size() == 2 and port.attack_profile == jaguar.profile.attack_profile,
		"the surface attack uses the same profile in the resolver and Motor and only binds caimans")
	_check(is_equal_approx(port.resolver.contact_window_seconds, float(driver.clock.spec.duration_s))
		and is_equal_approx(port.resolver.windup_seconds + port.resolver.active_seconds, float(driver.clock.spec.markers_s.close)),
		"the resolver shares the authored closure and end times")
	var from := jaguar.global_position
	var max_offset := 0.0
	var peak_limp := 0.0
	var mouth_gap := INF
	for frame in 80:
		await physics_frame
		max_offset = maxf(max_offset, victim.visual.position.length())
		peak_limp = maxf(peak_limp, victim.limp.envelope)
		if not lab.pairs.active.is_empty():
			var pair: Dictionary = lab.pairs.active
			mouth_gap = minf(mouth_gap, pair.source.mouth_position().distance_to(
				victim.grip_position(pair.grip) + mother.global_basis * victim.visual.position))
	print("Jaguar surface result=", port.resolver.last_result, " offset=", max_offset,
		" events=", events, " travel=", jaguar.global_position.distance_to(from), " gap=", mouth_gap)
	_check(jaguar.global_position.z < from.z and jaguar.state.locomotion == &"SurfaceSwim",
		"Jaguar moves forward and returns to swimming")
	_check(port.resolver.last_result.get("hits") == 1 and lab.level.jaguar.receiver.accepted_hits == 1
		and mother.state.life == &"Alive", "the mother receiver accepts one bite without losing life")
	_check(events.starts == 1 and events.releases == 1 and max_offset > 0.0 and mouth_gap < 0.10 and peak_limp > 0.0
		and victim.visual.position.is_zero_approx(), "mother briefly follows the jaw, goes limp and releases")

	_key(KEY_R)
	await _settle()
	var wall := StaticBody3D.new()
	wall.collision_layer = lab.config.world_layer
	lab.add_child(wall)
	wall.global_position = (jaguar.global_position + mother.global_position) / 2
	var jaguar_hull: AABB = lab.collision_fit.hull_bounds(&"jaguar")
	var mother_hull: AABB = lab.collision_fit.hull_bounds(&"caiman")
	wall.global_position.z = lerpf(jaguar.global_position.z + jaguar_hull.position.z,
		mother.global_position.z - mother_hull.position.z, 0.5)
	lab.add_box(wall, Vector3(2.0, 2.0, 0.10), Color.GRAY, true)
	await _frames(2)
	_key(KEY_SPACE)
	await _frames(80)
	_check(lab.level.jaguar.receiver.accepted_hits == 0 and events.starts == 1,
		"a wall prevents damage and bite feedback from the swimming Jaguar")
	_key(KEY_3)
	await _frames(4)
	_key(KEY_SPACE)
	await _frames(2)
	_check(driver.clock.alias == &"pounce" and not driver.motion.water,
		"switching back restores the original ground pounce")
	lab.free()

func _key(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	lab._unhandled_input(event)

func _settle() -> void:
	for frame in 240:
		if lab.settling_water_target == null:
			break
		await physics_frame

func _frames(count: int) -> void:
	for frame in count:
		await physics_frame

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
