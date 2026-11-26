extends "res://scripts/animal/bite_reaction_coordinator.gd"
## Translate accepted production contacts to the existing P11 visual coordinator.
const Participant = preload("res://scripts/animal/bite_reaction_participant.gd")
const TerrainPose = preload("res://scripts/animal/terrain_pose.gd")
const DeathPose = preload("res://scripts/animal/death_pose.gd")
const Fit = preload("res://resources/animal/p11_collision_fit.tres")
const LabLayers = preload("res://resources/animal/lab_config.tres")
var _game
var _mother_part
var _jaguar_part
var _tegu_part
var _incoming: Dictionary = {}
var _tick := 0
var terrain_settings: Resource
var _jaguar_death: Node
var _tegu_death: Node
var _tegu_corpse: AnimalActor
var _guard_parts: Dictionary[Node3D, Node] = {}

func setup(game, pose_settings: Resource) -> void:
	_game = game
	settings = preload("res://resources/animal/p11_bite_reaction.tres")
	terrain_settings = pose_settings
	_mother_part = _bind(game._mother_bite.actor)
	_mother_part.cancel_attack = game._mother_bite.clear
	if game.jaguar.main_motor != null:
		_jaguar_part = _bind(game.jaguar.main_motor.body)
		_jaguar_part.encounter_resolver = game.jaguar.attack
		_jaguar_part.cancel_attack = game.jaguar.attack.advance.bind(0.0, game.jaguar, [], false)
		game.jaguar.receiver.accepted_hit.connect(_on_jaguar_hit)
		_bind_terrain(_jaguar_part)
		_jaguar_death = _bind_death(_jaguar_part)
	game.combat.contact_accepted.connect(_on_mother_hit)


func setup_guard(guard) -> void:
	settings = preload("res://resources/animal/p11_bite_reaction.tres")
	_mother_part = _bind(guard.bite.actor)
	_mother_part.actor.motor.avoidance.bind_head_to_peers(_mother_part.peer_core)
	_mother_part.cancel_attack = guard.bite.clear
	guard.combat.contact_accepted.connect(_on_guard_hit.bind(guard.feedback))


func bind_guard_target(receiver: Node3D, body: AnimalActor) -> void:
	var part = _bind(body, false)
	part.cancel_attack = body.get_node("CombatAdapter").clear
	_guard_parts[receiver] = part


func unbind_guard_target(receiver: Node3D) -> void:
	var part = _guard_parts.get(receiver)
	if is_instance_valid(part):
		cancel_actor(part)
		part.peer_core.collision_layer = 0
		participants.erase(str(part.actor.actor_id))
		_guard_parts.erase(receiver)


func has_guard_reaction(receiver: Node3D) -> bool:
	var part = _guard_parts.get(receiver)
	return part != null and (pending.get("victim") == part or active.get("victim") == part)


func sample_guard(delta: float) -> void:
	_tick += 1
	advance(_tick, delta)


func _on_guard_hit(receiver: Node3D, data: Dictionary, feedback) -> void:
	var victim = _guard_parts.get(receiver)
	if is_instance_valid(victim):
		confirm_contact(victim, {"attacker_id": _mother_part.actor.actor_id, "attack_id": data.attack_id})
	feedback.report_guard_event(&"bite_contact", &"normal")


func bind_tegu(body: AnimalActor) -> void:
	_tegu_part = _bind(body)
	_tegu_part.cancel_attack = body.get_node("CombatAdapter").clear
	_bind_terrain(_tegu_part)
	_tegu_death = _bind_death(_tegu_part)

func unbind_tegu(killed: bool) -> void:
	if is_instance_valid(_tegu_part):
		cancel_actor(_tegu_part)
		_tegu_part.peer_core.collision_layer = 0
		participants.erase(str(_tegu_part.actor.actor_id))
		if killed and is_instance_valid(_tegu_death) and terrain_settings.death_physics_enabled:
			# Director still removes the AI at the original event; only the
			# dead display stays in the world for P13 until R.
			_tegu_corpse = _tegu_part.actor
			_tegu_corpse.reparent(self, true)
		else:
			_tegu_death = null
		_tegu_part = null

func _bind(body: AnimalActor, collides_with_peers := true):
	var part := body.get_node("InteractionParticipant")
	part.set_script(Participant)
	part.configure_visual(body, self)
	var world_mask := body.collision_mask
	if collides_with_peers:
		body.collision_mask |= LabLayers.actor_layer
	body.platform_floor_layers = world_mask
	body.platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	part.peer_core = Fit.install_peer_core(body, LabLayers.actor_layer)
	body.motor.attack_contact_bodies = _attack_cores.bind(body)
	body.resetting.connect(part.peer_core.set_collision_layer.bind(LabLayers.actor_layer))
	participants[str(body.actor_id)] = part
	return part

func _attack_cores(source: AnimalActor) -> Array[RID]:
	var cores: Array[RID] = []
	for part in participants.values():
		if (is_instance_valid(part) and not part.actor.is_queued_for_deletion()
			and part.actor.state.life == &"Alive" and can_attack(source, part.actor)):
			cores.append(part.peer_core.get_rid())
	return cores

func _bind_terrain(part) -> void:
	if terrain_settings == null:
		return
	var terrain := TerrainPose.new()
	terrain.configure(part, terrain_settings, part.actor.motor.world_mask(part.actor))
	part.skeleton.add_child(terrain)
	part.skeleton.move_child(terrain, part.limp.get_index())
	part.terrain_pose = terrain

func _bind_death(part) -> Node:
	if terrain_settings == null:
		return null
	var death := DeathPose.new()
	part.add_child(death)
	var volume: AnimalWaterVolume = _game.get_node("TerrainRoot/Water/FloodWater_NoCollision/MotherWaterVolume")
	death.configure(part, terrain_settings, part.actor.motor.world_mask(part.actor), volume, 0)
	part.actor.resetting.connect(death.clear)
	part.actor.resetting.connect(part.skeleton.reset_bone_poses)
	return death

func _on_mother_hit(receiver: Node3D, data: Dictionary) -> void:
	var victim = _jaguar_part if receiver == _game.jaguar else _tegu_part
	if is_instance_valid(victim):
		confirm_contact(victim, {"attacker_id": _mother_part.actor.actor_id, "attack_id": data.attack_id})

func _on_jaguar_hit(data: Dictionary) -> void:
	if data.attacker_id == _game.jaguar.get_instance_id() and data.attack_id == _game.jaguar.attack.attack_id:
		_incoming = _jaguar_part.actor.identity()
		_incoming.attack_id = data.attack_id

func sample_main(delta: float, interrupted: bool) -> void:
	if interrupted:
		clear_main()
	elif not _incoming.is_empty():
		var source: AnimalActor = _jaguar_part.actor
		if source.accepts_identity(_incoming) and _game.jaguar.attack.attack_id == _incoming.attack_id:
			source.state.attack_id = _incoming.attack_id
			confirm_contact(_mother_part, {"attacker_id": source.actor_id, "attack_id": _incoming.attack_id})
		_incoming.clear()
	_tick += 1
	advance(_tick, delta)
	for part in [_jaguar_part, _tegu_part]:
		if not is_instance_valid(part) or not is_instance_valid(part.terrain_pose):
			continue
		var camera := get_viewport().get_camera_3d()
		var nearby: bool = camera != null and camera.global_position.distance_to(part.actor.global_position) <= terrain_settings.distant_tail_m
		var occupied: bool = (interrupted or active.get("victim") == part or active.get("source") == part
			or pending.get("victim") == part or pending.get("source") == part)
		part.terrain_pose.sample(part.actor, delta, occupied, nearby)
	if is_instance_valid(_jaguar_death):
		_jaguar_death.sample()
	if is_instance_valid(_jaguar_part) and _jaguar_part.actor.state.life != &"Alive":
		_jaguar_part.peer_core.collision_layer = 0
	if is_instance_valid(_tegu_corpse) and is_instance_valid(_tegu_death):
		_tegu_death.sample()

func reset_main() -> void:
	clear_main()
	if is_instance_valid(_tegu_corpse):
		_tegu_corpse.hide()
		_tegu_corpse.queue_free()
		_tegu_corpse = null
		_tegu_death = null

func clear_main() -> void:
	_incoming.clear()
	for part in participants.values():
		if is_instance_valid(part):
			cancel_actor(part)
