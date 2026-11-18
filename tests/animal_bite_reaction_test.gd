extends SceneTree

var lab
var started: Array[Dictionary] = []
var released: Array[Dictionary] = []
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	lab = preload("res://scenes/tests/animal_bite_reaction_lab.tscn").instantiate()
	root.add_child(lab)
	lab.pairs.reaction_started.connect(func(event): started.append(event))
	lab.pairs.reaction_released.connect(func(event): released.append(event))
	_check_fitted_shapes()
	for index in 3:
		await _match(index)
	for index in 3:
		await _close_match(index)
	await _walks_into_peer_shell()
	await _retreats_from_peer_core()
	await _turns_away_from_peer_core()
	await _peer_escape_still_blocks_a_wall()
	await _cancels_visual_before_close()
	await _terminal_hit_moves_visual_once()
	await _wall_blocks_contact(0)
	await _wall_blocks_contact(2)
	await _interrupted(&"reset", func(victim): victim.reset_actor())
	await _interrupted(&"death", func(victim): victim.state.life = &"Dead")
	await _interrupted(&"switch", func(_victim): lab.select_actor(2))
	await _interrupted(&"focus", func(_victim): lab.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT))
	await _interrupted(&"medium", func(victim): victim.get_node("WaterProbe").transition_to(&"BankTransition"))
	await _interrupted(&"despawn", func(victim): victim.queue_free())
	print("P11 checks=%s passed=%s failures=%s" % [checks, checks - failures, failures])
	quit(1 if failures else 0)

func _check_fitted_shapes() -> void:
	for index in [0, 2, 4]:
		var actor: AnimalActor = lab.actors[index]
		var hulls: Array = lab.collision_fit.hulls[actor.profile.species_id]
		var parts := [&"BodyCollision", &"HeadCollision", &"TailCollision"]
		var fitted := true
		for slot in parts.size():
			var shape: CollisionShape3D = actor.get_node(NodePath(parts[slot]))
			fitted = fitted and shape.position.is_equal_approx(hulls[slot].get_center()) and shape.shape.size.is_equal_approx(hulls[slot].size)
		_check(fitted, "%s uses all three fit bounds in world queries" % actor.profile.species_id)
		var core: StaticBody3D = actor.get_node("PeerCore")
		var core_shape: CollisionShape3D = core.get_child(0)
		var torso: Vector3 = hulls[0].size
		var ratio: float = lab.collision_fit.peer_core_horizontal_ratio
		_check(actor.collision_layer == 0 and core.collision_layer == lab.config.actor_layer
			and core_shape.shape.size.is_equal_approx(torso * Vector3(ratio, 1, ratio)),
			"%s exposes only the smaller torso core to peers" % actor.profile.species_id)

func _match(index: int) -> void:
	lab.setup_match(index)
	await _frames(5)
	var source: AnimalActor = lab.actors[lab.selected]
	var victim: AnimalActor = lab.actors[[4, 2, 0][index]]
	var victim_port = victim.get_node("InteractionParticipant")
	var bridge = lab.results[str(source.actor_id)]
	var original_parent := victim.get_parent()
	var original_mask := victim.collision_mask
	var original_pose := victim.global_transform
	var initial_hits: int = victim_port.receiver.accepted_hits
	var initial_results: int = bridge.results
	var initial_starts := started.size()
	var initial_releases := released.size()
	var samples := [0]
	var on_limp := func():
		if victim_port.limp.envelope > 0.75:
			samples[0] += 1
	victim_port.limp.modification_processed.connect(on_limp)
	_check(lab.request_attack(source), "match %s starts its existing attack [%s]" % [index, lab.rejection])
	var bindings: Array = lab.ports[str(source.actor_id)].sweep.bindings
	_check(bindings.size() == (2 if index == 2 else 4), "match %s only registers allowed species" % index)
	var biggest_offset := 0.0
	var peak_limp := 0.0
	var least_gap := INF
	var locked_root := true
	var last_action_s := 0.0
	var first_hit_sampled := false
	var moved_on_hit := false
	var follows_mouth := true
	var preclose_frames := 0
	var preclose_path := 0.0
	var last_offset := Vector3.ZERO
	for frame in 85:
		await physics_frame
		if not first_hit_sampled and victim_port.receiver.accepted_hits > initial_hits:
			first_hit_sampled = true
			moved_on_hit = not victim_port.visual.position.is_zero_approx()
		if not lab.pairs.pending.is_empty():
			var pending: Dictionary = lab.pairs.pending
			var applied: Vector3 = victim.global_basis * victim_port.visual.position
			var toward: Vector3 = pending.source.mouth_position() - victim_port.grip_position(pending.grip)
			toward.y = maxf(0.0, toward.y)
			preclose_frames += 1
			preclose_path += applied.distance_to(last_offset)
			last_offset = applied
			if not applied.is_zero_approx():
				follows_mouth = follows_mouth and applied.normalized().distance_to(toward.normalized()) < 0.001
			follows_mouth = follows_mouth and applied.length() <= lab.reaction_settings.bite_visual_reach_m
		if not lab.pairs.active.is_empty():
			var active: Dictionary = lab.pairs.active
			biggest_offset = maxf(biggest_offset, victim_port.visual.position.length())
			peak_limp = maxf(peak_limp, victim_port.limp.envelope)
			var grip: Vector3 = victim_port.grip_position(active.grip) + victim_port.visual.global_position - victim.global_position
			least_gap = minf(least_gap, active.source.mouth_position().distance_to(grip))
			locked_root = locked_root and victim.global_transform.is_equal_approx(original_pose)
			last_action_s = active.source.driver.clock.time_s
	print("match=%s hit=%s reaction=%s release=%s max_offset=%.3f gap=%.3f time=%.3f limp=%.3f" % [index, bridge.last, started.size() - initial_starts, lab.pairs.last_reason, biggest_offset, least_gap, last_action_s, peak_limp])
	_check(victim_port.receiver.accepted_hits == initial_hits + 1 and bridge.results == initial_results + 1, "match %s confirms one hit/result" % index)
	_check(started.size() == initial_starts + 1 and released.size() == initial_releases + 1, "match %s begins and releases once" % index)
	_check(peak_limp > 0.75 and biggest_offset > 0.01 and least_gap < (0.10 if index == 2 else 0.04), "match %s moves toward jaw with limp phase" % index)
	victim_port.limp.modification_processed.disconnect(on_limp)
	_check(samples[0] > 0 and not victim_port.limp.segments.is_empty(), "match %s evaluates the skeleton modifier" % index)
	_check(locked_root and victim.get_parent() == original_parent and victim.collision_mask == original_mask, "match %s leaves movement and collision ownership intact" % index)
	_check(victim_port.visual.position.is_zero_approx() and victim.state.interaction_peer == null and source.state.interaction_peer == null, "match %s cleans up after action" % index)
	if index == 0:
		_check(moved_on_hit and preclose_frames > 1, "model translation begins on the confirmed hit tick before closure")
		_check(follows_mouth and preclose_path > 0.01, "pre-close visual translation follows the changing mouth within reach")

func _cancels_visual_before_close() -> void:
	lab.setup_match(0)
	await _frames(5)
	var source: AnimalActor = lab.actors[0]
	var victim: AnimalActor = lab.actors[4]
	var participant = victim.get_node("InteractionParticipant")
	lab.request_attack(source)
	for frame in 40:
		await physics_frame
		if not lab.pairs.pending.is_empty():
			break
	_check(not participant.visual.position.is_zero_approx(), "pending hit displaces the model before closure")
	source.reset_actor()
	_check(lab.pairs.pending.is_empty() and participant.visual.position.is_zero_approx(),
		"reset between hit and closure immediately restores the visual model")

func _terminal_hit_moves_visual_once() -> void:
	lab.setup_match(0)
	await _frames(5)
	var source: AnimalActor = lab.actors[0]
	var victim: AnimalActor = lab.actors[4]
	var participant = victim.get_node("InteractionParticipant")
	var port = lab.ports[str(source.actor_id)]
	var clock = source.get_node("AnimationDriver").clock
	var saved: Array[Dictionary] = port.sweep.bindings.duplicate()
	var hits: int = participant.receiver.accepted_hits
	var begins := started.size()
	port.sweep.bindings.clear()
	lab.request_attack(source)
	for frame in 80:
		if clock.time_s + 1.0 / Engine.physics_ticks_per_second >= clock.spec.duration_s:
			break
		await physics_frame
	port.sweep.bindings.assign(saved)
	await physics_frame
	_check(participant.receiver.accepted_hits == hits + 1 and not participant.visual.position.is_zero_approx()
		and started.size() == begins, "a final-frame hit moves the visual without extending the bite")
	await _frames(2)
	_check(participant.visual.position.is_zero_approx() and lab.pairs.pending.is_empty(),
		"final-frame visual movement ends on the next tick")

func _close_match(index: int) -> void:
	var actors := _stage_close_match(index)
	var source: AnimalActor = actors[0]
	var victim: AnimalActor = actors[1]
	await _frames(5)
	var hits: int = victim.get_node("InteractionParticipant").receiver.accepted_hits
	var begins := started.size()
	var ends := released.size()
	var victim_origin := victim.global_position
	_check(lab.request_attack(source), "close match %s can start [%s]" % [index, lab.rejection])
	await _frames(80)
	var bridge = lab.results[str(source.actor_id)]
	print("close match=", index, " hit=", bridge.last, " reactions=", started.size() - begins,
		" release=", lab.pairs.last_reason, " roots=", source.position, "/", victim.position)
	_check(victim.get_node("InteractionParticipant").receiver.accepted_hits == hits + 1, "close match %s hits once" % index)
	_check(started.size() == begins + 1 and released.size() == ends + 1, "close match %s completes bite reaction" % index)
	_check(_shell_overlaps_without_crossing(source, victim), "close match %s overlaps the fitted shell and stops at core" % index)
	_check(victim.global_position.distance_to(victim_origin) < victim.safe_margin, "close match %s does not displace the target" % index)

func _stage_close_match(index: int) -> Array[AnimalActor]:
	lab.setup_match(index)
	var source: AnimalActor = lab.actors[lab.selected]
	var victim: AnimalActor = lab.actors[[4, 2, 0][index]]
	var source_hull: AABB = lab.collision_fit.hull_bounds(source.profile.species_id)
	var target_hull: AABB = lab.collision_fit.hull_bounds(victim.profile.species_id)
	victim.spawn_pose.origin.x = 0.0
	victim.spawn_pose.origin.z = target_hull.position.x
	source.spawn_pose.origin.z = -source_hull.position.z + source.profile.floor_snap_m / 2
	for actor in [source, victim]:
		actor.reset_actor()
		actor.force_update_transform()
	return [source, victim]

func _shell_overlaps_without_crossing(source: AnimalActor, victim: AnimalActor) -> bool:
	var victim_shell: AABB = victim.global_transform * lab.collision_fit.hull_bounds(victim.profile.species_id)
	var peer_core: StaticBody3D = victim.get_node("PeerCore")
	var core_shape: CollisionShape3D = peer_core.get_child(0)
	var size: Vector3 = core_shape.shape.size
	var core := (core_shape.global_transform * AABB(-size / 2, size)).grow(-source.safe_margin)
	var overlaps_shell := false
	for part: AABB in lab.collision_fit.hulls[source.profile.species_id]:
		var world_part := source.global_transform * part
		if world_part.intersects(core):
			return false
		overlaps_shell = overlaps_shell or world_part.intersects(victim_shell)
	return overlaps_shell and source.global_position.z > victim.global_position.z

func _walks_into_peer_shell() -> void:
	var actors := _stage_close_match(0)
	await _frames(5)
	lab.gateway._keys[KEY_W] = true
	var entered_shell := false
	for frame in 35:
		await physics_frame
		if _shell_overlaps_without_crossing(actors[0], actors[1]):
			entered_shell = true
			break
	lab.gateway.release_input()
	_check(entered_shell, "walking can enter the outer shell before touching the core")

func _touch_peer_core() -> AnimalActor:
	var actors := _stage_close_match(0)
	await _frames(5)
	lab.request_attack(actors[0])
	await _frames(80)
	return actors[0]

func _retreats_from_peer_core() -> void:
	var source := await _touch_peer_core()
	var z := source.global_position.z
	var solver = source.motor.avoidance
	solver.sync_pose()
	_check(not solver._is_clear_from(source.rotation.y, Vector3.FORWARD * source.profile.floor_snap_m, Vector3.ZERO),
		"peer escape cannot move deeper into the same core")
	lab.gateway._keys[KEY_S] = true
	await _frames(6)
	lab.gateway.release_input()
	print("peer retreat: ", source.global_position.z - z)
	_check(source.global_position.z - z > source.safe_margin, "reverse input escapes peer core contact")

func _turns_away_from_peer_core() -> void:
	var source := await _touch_peer_core()
	var yaw := source.rotation.y
	lab.gateway._keys[KEY_D] = true
	await _frames(30)
	lab.gateway.release_input()
	print("peer turn: ", angle_difference(yaw, source.rotation.y))
	_check(absf(angle_difference(yaw, source.rotation.y)) > 0.10,
		"turn input can rotate away from a peer core")

func _peer_escape_still_blocks_a_wall() -> void:
	var source := await _touch_peer_core()
	var solver = source.motor.avoidance
	var reverse := Vector3.BACK * source.profile.floor_snap_m
	solver.sync_pose()
	_check(solver._is_clear_from(source.rotation.y, reverse, Vector3.ZERO), "open path permits peer retreat")
	var wall := StaticBody3D.new()
	wall.collision_layer = lab.config.world_layer
	lab.add_child(wall)
	var size := Vector3(2.0, 2.0, 0.1)
	var hull: AABB = source.global_transform * lab.collision_fit.hull_bounds(source.profile.species_id)
	wall.position = Vector3(source.position.x, source.position.y, hull.end.z + size.z / 2 + source.safe_margin * 2)
	lab.add_box(wall, size, Color.GRAY, true)
	await _frames(3)
	solver.sync_pose()
	_check(not solver._is_clear_from(source.rotation.y, reverse, Vector3.ZERO), "an existing peer contact does not exempt a wall")
	wall.queue_free()

func _wall_blocks_contact(index: int) -> void:
	lab.setup_match(index)
	await _frames(5)
	var source: AnimalActor = lab.actors[lab.selected]
	var victim: AnimalActor = lab.actors[[4, 2, 0][index]]
	var wall := StaticBody3D.new()
	wall.collision_layer = lab.config.world_layer
	lab.add_child(wall)
	wall.position = Vector3(0, source.position.y, 1.9 if index == 2 else 0.5)
	lab.add_box(wall, Vector3(2.0, 2.0, 0.1), Color.GRAY, true)
	await _frames(3)
	var before := started.size()
	var hits: int = victim.get_node("InteractionParticipant").receiver.accepted_hits
	var requested: bool = lab.request_attack(source)
	if index == 2:
		_check(not requested and lab.rejection == &"pounce_trajectory_blocked", "pounce still rejects a wall at preflight")
	await _frames(75)
	_check(started.size() == before and victim.get_node("InteractionParticipant").receiver.accepted_hits == hits,
		"wall separates the actors and blocks any bite reaction")
	wall.queue_free()

func _interrupted(reason: StringName, interrupt: Callable) -> void:
	lab.setup_match(0)
	await _frames(5)
	var source: AnimalActor = lab.actors[0]
	var victim: AnimalActor = lab.actors[4]
	var before := released.size()
	lab.request_attack(source)
	for frame in 65:
		await physics_frame
		if not lab.pairs.active.is_empty():
			break
	_check(not lab.pairs.active.is_empty(), "%s obtains active reaction" % reason)
	interrupt.call(victim)
	await _frames(3)
	_check(lab.pairs.active.is_empty() and lab.pairs.pending.is_empty() and source.state.interaction_peer == null and released.size() == before + 1, "%s releases once and clears both references" % reason)

func _frames(count: int) -> void:
	for frame in count:
		await physics_frame

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)
