extends "res://scripts/animal/bite_reaction_lab.gd"
## P12 pairing fixture using the level's real receiver instances in a private world.
var level
var front := false
var _delta := 0.0
var _mother: AnimalActor
var _jaguar: AnimalActor
var _tegu: AnimalActor

func _ready() -> void:
	var host := SubViewport.new()
	host.world_3d = World3D.new()
	host.render_target_update_mode = SubViewport.UPDATE_DISABLED
	host.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(host)
	level = load("res://scenes/main.tscn").instantiate()
	# The private world drives the original receivers and its own actor bodies.
	level.use_jaguar_p09 = false
	level.use_tegu_p10 = false
	level.use_mother_motor = false
	level.use_mother_p06 = false
	level.use_mother_p07_water = false
	level.use_mother_p13_pose = false
	var input = level.get_node("InputGateway")
	input.start_live = false
	input.pose.port = 0
	host.add_child(level)
	level.feedback.adapter = null
	super._ready()

func spawn_actor(index: int) -> void:
	super.spawn_actor(index)
	var actor := actors[index]
	var receiver = pairs.participants[str(actor.actor_id)].receiver
	receiver.damage_policy = _receive_contact.bind(actor, receiver)
	var port = ports.get(str(actor.actor_id))
	if port != null and actor.profile.species_id == &"caiman":
		port.resolver.attack_resolved.connect(_on_mother_result)

func setup_match(index: int) -> void:
	level.reset_loop()
	level.director.start_level()
	level.director.finish_learning(true)
	super.setup_match(index)
	_mother = actors[0]
	_jaguar = actors[2]
	_tegu = actors[4]
	level.jaguar.perception.occluder_mask = config.world_layer
	if index in [1, 4]:
		var facing := (_mother.spawn_pose.origin - _jaguar.spawn_pose.origin).slide(Vector3.UP).normalized()
		_jaguar.spawn_pose.basis = Basis.looking_at(facing if front else -facing)
		_jaguar.reset_actor()
		_jaguar.force_update_transform()

func _physics_process(delta: float) -> void:
	_delta = delta
	super._physics_process(delta)

func _sync_targets() -> void:
	super._sync_targets()
	var ai = level.jaguar
	level.mother.global_transform = _mother.global_transform
	ai.global_transform = _jaguar.global_transform
	ai.receiver.global_transform = _mother.global_transform
	ai.receiver.advance(_delta)
	level.noise.sample(_mother.global_position, _mother.motor.actual_velocity_mps.slide(Vector3.UP).length(),
		false, _delta, 1.0, _mother.get_instance_id())
	if ai.active_in_level:
		var now: float = level.noise.current_time()
		ai.perception.observe(_jaguar, _mother, _delta, {"now": now})
		for event in ai._noises:
			ai.perception.receive_noise(event, _jaguar, now, {}, _jaguar.get_instance_id())
		ai._noises.clear()
		ai.health.advance(_delta)
	if is_instance_valid(level.enemy):
		level.enemy.global_transform = _tegu.global_transform
		if level.enemy.behavior == level.enemy.Behavior.HIT_REACT:
			level.enemy.advance(level.offspring, _delta)
	if level.weak_outcome.get("reason") == "killed":
		mark_victim_dead(_tegu)

func _receive_contact(data: Dictionary, victim: AnimalActor, receiver: Node3D) -> bool:
	var source := actors[match_source_index()]
	var target := actors[MATCH_TARGETS[matchup]]
	if victim != target:
		return false
	var port = ports[str(source.actor_id)]
	if not port.resolver.is_committing_contact(receiver, source, data):
		return false
	if victim == _mother:
		return level.jaguar.receiver.receive_attack(data)
	if victim == _tegu:
		return is_instance_valid(level.enemy) and level.enemy.receive_attack(data)
	var ai = level.jaguar
	if not ai.health.receive_contact(data, port.resolver, receiver, source):
		return false
	if not ai.active_in_level:
		mark_victim_dead(victim)
	return true

func mark_victim_dead(victim: AnimalActor) -> void:
	victim.state.life = &"Dead"

func _on_mother_result(result: Dictionary) -> void:
	if result.hits > 0:
		level._on_attack_resolved(result)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F and matchup in [1, 4]:
			front = not front
			setup_match(matchup)
			return
		if event.physical_keycode == KEY_TAB:
			return
	super._unhandled_input(event)

func update_panel() -> void:
	super.update_panel()
	var ai = level.jaguar
	var bridge = results.get(str(actors[selected].actor_id))
	panel.text += "\nP12 | F front/rear | %s | stealth %s | mother contacts %s | %s" % [
		"front" if front else "rear", ai.health.stealth_hit_count, ai.receiver.accepted_hits,
		bridge.last.get("reason", "") if bridge != null else ""]
