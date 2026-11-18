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
