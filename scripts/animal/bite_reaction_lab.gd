extends "res://scripts/animal/water_lab.gd"
## Standalone P11 pairing fixture. P14 owns the production adapter.
const Pairing = preload("res://scripts/animal/bite_reaction_coordinator.gd")
const Participant = preload("res://scripts/animal/bite_reaction_participant.gd")
const BitePort = preload("res://scripts/animal/bite_adapter.gd")
const MATCH_TARGETS := [4, 2, 0, 4, 2, 0]
@export var reaction_settings: AnimalInteractionProfile
@export var collision_fit: Resource
var pairs := Pairing.new()
var ports: Dictionary = {}
var results: Dictionary = {}
var target_stamp: Array = []
var attack_requested := false
var matchup := 0
var rejection: StringName = &""
var stage_floor_y := 0.0
var settle_spawns := false
var settling_water_target: AnimalActor
var _jaguar_surface_attack: AnimalAttackProfile

func _ready() -> void:
	pairs.settings = reaction_settings
	add_child(pairs)
	super._ready()
	setup_match(0)
	var camera: Camera3D = gateway.camera
	camera.position = config.camera_target_m + config.camera_position_m.normalized() * (
		actors[0].profile.body_length_m + actors[0].profile.tail_length_m) * 2.5
	camera.look_at(config.camera_target_m)

func build_fixtures() -> void:
	super.build_fixtures()
	# Use a level deck so attack/landing tests do not depend on P07's ramp.
	var deck := StaticBody3D.new()
	deck.collision_layer = config.world_layer
	add_child(deck)
	var size: Vector3 = layout.fixture_sizes_m[1]
	size.x = layout.fixture_sizes_m[-1].x
	stage_floor_y = layout.surface_position_m.y + size.y
	deck.position.y = stage_floor_y - size.y / 2
	add_box(deck, size, Color(0.12, 0.2, 0.22), true)

func spawn_actor(index: int) -> void:
	var old: AnimalActor = actors[index] if index < actors.size() else null
	if is_instance_valid(old):
		pairs.participants.erase(str(old.actor_id))
		ports.erase(str(old.actor_id))
		results.erase(str(old.actor_id))
	super.spawn_actor(index)
	var actor := actors[index]
	var peer_core: StaticBody3D = collision_fit.install(actor, config.actor_layer)
	actor.platform_floor_layers = config.world_layer
	actor.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	if actor.profile.species_id == &"caiman":
		actor.profile.attack_profile = actor.profile.animation_set.attack_profile
	var key := str(actor.actor_id)
	var participant := actor.get_node("InteractionParticipant")
	participant.set_script(Participant)
	participant.configure(actor, pairs, config.target_layer)
	participant.peer_core = peer_core
	pairs.participants[key] = participant
	var species := actor.profile.species_id
	if species == &"tegu":
		return
	actor.motor.attack_contact_bodies = _attack_contact_bodies.bind(actor)
	var port := BitePort.new()
	port.name = "BiteReactionCombat"
	if species == &"jaguar":
		port.settings = preload("res://resources/animal/p09_bite_settings.tres")
	actor.add_child(port)
	port.configure(actor)
	port.resolver.obstacle_mask = config.world_layer
	var bridge = preload("res://scripts/animal/bite_event_bridge.gd").new()
	port.resolver.attack_resolved.connect(func(result): bridge.consume(result, port.identity))
	results[key] = bridge
	ports[key] = port

func _attack_contact_bodies(source: AnimalActor) -> Array[RID]:
	var bodies: Array[RID] = []
	for part in pairs.participants.values():
		if is_instance_valid(part) and not part.actor.is_queued_for_deletion() and part.actor.state.life == &"Alive" and pairs.can_attack(source, part.actor):
			bodies.append(part.peer_core.get_rid())
	return bodies

func match_source_index() -> int:
	return 2 if matchup in [2, 5] else 0

func _use_jaguar_attack(surface: bool) -> void:
	var jaguar := actors[2]
	var animation := jaguar.profile.animation_set
	if surface and _jaguar_surface_attack == null:
		var profile := animation.attack_profile.duplicate() as AnimalAttackProfile
		profile.action_id = &"None"
		profile.water_action_id = &"swim_bite"
		profile.hit_rules = profile.hit_rules.duplicate()
		profile.hit_rules.erase("requires_landing")
		var clip: Dictionary = animation.gait_metadata.native_clips[profile.water_action_id]
		var markers: Dictionary = clip.markers_s
		profile.phases_seconds = PackedFloat32Array([markers.load, markers.close - markers.load,
			clip.duration_s - markers.close])
		profile.water_trajectory_meters = PackedVector3Array()
		for point in profile.trajectory_meters:
			profile.water_trajectory_meters.append(point.slide(Vector3.UP))
		_jaguar_surface_attack = profile
	jaguar.profile.attack_profile = _jaguar_surface_attack if surface else animation.attack_profile
	ports[str(jaguar.actor_id)].use_attack_profile(jaguar.profile.attack_profile)

func setup_match(index: int) -> void:
	matchup = index
	var surface := index >= 3
	volume.enabled = surface
	_water_mesh.visible = surface
	attack_requested = false
	for slot in actors.size():
		var actor := actors[slot]
		actor.spawn_pose = Transform3D(Basis.IDENTITY, config.spawn_points_m[slot])
	var source_index := match_source_index()
	var target_index: int = MATCH_TARGETS[index]
	_use_jaguar_attack(index == 5)
	select_actor(source_index)
	var source := actors[source_index]
	var victim := actors[target_index]
	settling_water_target = victim if surface else null
	var attack := source.profile.attack_profile
	var source_hull: AABB = collision_fit.hull_bounds(source.profile.species_id)
	var target_hull: AABB = collision_fit.hull_bounds(victim.profile.species_id)
	var distance := absf(attack.trajectory_for(surface)[-1].z) - source_hull.position.z + source.safe_margin * 4
	source.spawn_pose.origin = Vector3(0, stage_floor_y - source_hull.position.y + source.safe_margin, distance)
	victim.spawn_pose = Transform3D(Basis(Vector3.UP, PI / 2),
		Vector3(0, stage_floor_y - target_hull.position.y + victim.safe_margin, target_hull.position.x))
	if index == 2:
		# The cat passes beside the muzzle. Its existing landing path keeps full
		# body clearance while its jaw can reach the facing caiman.
		var port = ports[str(source.actor_id)]
		victim.spawn_pose.origin.x = -target_hull.position.z + source_hull.end.x + source.safe_margin * 4
		victim.spawn_pose.origin.z = distance + attack.trajectory_meters[-1].z + port.settings.mouth_offset_m.z
	elif index == 5:
		# Start nose-to-nose so the cat closes around the caiman's snout.
		victim.spawn_pose.basis = Basis(Vector3.UP, PI)
		victim.spawn_pose.origin.z = 0.0
	var stage := Vector3(0, stage_floor_y, 0)
	if surface:
		var pool_size: Vector2 = layout.surface_size_m
		stage = layout.surface_position_m + Vector3(pool_size.x, 0, pool_size.y) / 4.0
		for actor in [source, victim]:
			actor.spawn_pose.origin.x += stage.x
			actor.spawn_pose.origin.z += stage.z
			actor.spawn_pose.origin.y = stage.y + actor.profile.body_size_m.y * (0.5 - water_settings.float_fraction)
	var camera: Camera3D = gateway.camera
	camera.position += stage - config.camera_target_m
	config.camera_target_m = stage
	for actor in actors:
		actor.reset_actor()
		actor.force_update_transform()
	# Let the physics space publish all six teleports before running floor
	# recovery against any of their old body locations.
	settle_spawns = true

func request_attack(actor: AnimalActor) -> bool:
	rejection = &""
	var port = ports.get(str(actor.actor_id))
	var participant = pairs.participants[str(actor.actor_id)]
	var driver = participant.driver
	if port == null or pairs.locked(participant) or driver.clock.alias != &"":
		return false
	if actor == actors[match_source_index()] and is_instance_valid(settling_water_target):
		rejection = &"water_settling"
		return false
	var profile := actor.profile.attack_profile
	var mode: StringName = actor.state.locomotion
	var alias := profile.water_action_id if mode == &"SurfaceSwim" else profile.action_id
	if alias == &"None" or mode not in [&"Ground", &"Wade", &"SurfaceSwim"]:
		rejection = &"attack_medium"
		return false
	if not port.request(actor.identity()):
		return false
	if not driver.request(alias):
		port.clear()
		rejection = actor.last_rejection
		return false
	actor.state.attack_id = port.resolver.attack_id
	driver.clock.identity["attack_id"] = port.resolver.attack_id
	driver.motion.identity["attack_id"] = port.resolver.attack_id
	results[str(actor.actor_id)].bind_identity(actor.identity())
	return true

func select_actor(index: int) -> void:
	attack_requested = false
	super.select_actor(index)

func _physics_process(delta: float) -> void:
	if settle_spawns:
		settle_spawns = false
		return
	if not paused and not actors.is_empty():
		tick += 1
		if attack_requested:
			request_attack(actors[selected])
			# Keep one press through the preset's existing buoyancy gate.
			attack_requested = rejection == &"water_settling"
		for actor in actors:
			if not is_instance_valid(actor) or actor.is_queued_for_deletion():
				continue
			var participant = pairs.participants[str(actor.actor_id)]
			var locked := pairs.locked(participant)
			var intent := read_actor_intent(actor, locked)
			actor.adapter.submit(intent)
			actor.advance(delta, tick, locked)
		_sync_targets()
		for port in ports.values():
			if is_instance_valid(port) and not port.actor.is_queued_for_deletion():
				port.sample(port.actor, delta)
		pairs.advance(tick, delta)
		post_pose(delta)
		_update_water_setup()
	update_panel()

func post_pose(_delta: float) -> void:
	pass

func read_actor_intent(actor: AnimalActor, locked: bool) -> AnimalIntent:
	return gateway.read_intent() if actor.adapter.owner_mode == &"Player" and not locked else AnimalIntent.create(Vector2.ZERO, actor.adapter.owner_mode)

func _update_water_setup() -> void:
	var source := actors[match_source_index()]
	if not is_instance_valid(settling_water_target) or settling_water_target.is_queued_for_deletion() \
			or volume.surface_at(source.global_position).is_empty() \
			or volume.surface_at(settling_water_target.global_position).is_empty():
		if rejection == &"water_settling":
			attack_requested = false
	elif not (_at_float_line(source) and _at_float_line(settling_water_target)):
		return
	settling_water_target = null
	if rejection == &"water_settling":
		rejection = &""

func _at_float_line(actor: AnimalActor) -> bool:
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	if probe.mode != &"SurfaceSwim" or probe.snapshot.get("surface_m") == null:
		return false
	var equilibrium: float = probe.snapshot.surface_m + actor.profile.body_size_m.y * (0.5 - water_settings.float_fraction)
	return absf(actor.global_position.y - equilibrium) <= actor.safe_margin

func _sync_targets() -> void:
	var stamp: Array = []
	for participant in pairs.participants.values():
		if not is_instance_valid(participant) or participant.actor.is_queued_for_deletion():
			continue
		participant.refresh()
		stamp.append([participant.actor.actor_id, participant.actor.spawn_generation])
	if stamp == target_stamp:
		return
	target_stamp = stamp
	for port in ports.values():
		if not is_instance_valid(port):
			continue
		port.sweep.bindings.clear()
		for participant in pairs.participants.values():
			if is_instance_valid(participant) and not participant.actor.is_queued_for_deletion() and pairs.can_attack(port.actor, participant.actor):
				port.register_target(participant.receiver, participant.areas, participant.actor.actor_id,
					participant.actor.spawn_generation)

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		super._unhandled_input(event)
		return
	match event.physical_keycode:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			setup_match(event.physical_keycode - KEY_1)
		KEY_SPACE:
			attack_requested = true
		KEY_R:
			setup_match(matchup)
		_:
			super._unhandled_input(event)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		attack_requested = false

func update_panel() -> void:
	if actors.is_empty():
		return
	var actor := actors[selected]
	if not is_instance_valid(actor):
		return
	var bridge = results.get(str(actor.actor_id))
	var water_status := ""
	if is_instance_valid(settling_water_target):
		water_status = " | attack queued while floating" if attack_requested else " | waiting for waterline"
	panel.text = "Land  1 Caiman → Tegu   2 Caiman → Jaguar   3 Jaguar → Caiman\nWater  4 Caiman → Tegu   5 Caiman → Jaguar   6 Jaguar → Caiman\nSpace attack | WASD move | R reset pair | RMB orbit | V toggle water\n%s / %s | %s | %s%s" % [
		actor.profile.species_id, actor.state.locomotion, actor.state.action,
		"hits: %s | reaction: %s" % [bridge.last.get("hits", 0) if bridge != null else 0,
			"contact" if not pairs.active.is_empty() else (rejection if rejection != &"" else pairs.last_reason)], water_status]
