extends Node
## Owns a single actor's experimental receiver and visual response.
var actor: AnimalActor
var receiver: Node3D
var peer_core: StaticBody3D
var driver
var skeleton: Skeleton3D
var visual: Node3D
var limp
var terrain_pose: SkeletonModifier3D
var areas: Array[Area3D] = []
var coordinator
var encounter_resolver
var cancel_attack: Callable

func configure(body: AnimalActor, owner_coordinator, hurtbox_layer: int) -> void:
	configure_visual(body, owner_coordinator)
	receiver = preload("res://scripts/animal/bite_reaction_target.gd").new()
	receiver.actor_id = actor.actor_id
	receiver.on_accepted = func(data): coordinator.confirm_contact(self, data)
	actor.add_child(receiver)
	# Hurt Areas mirror the logical compound shape. Bone sampling is exclusively
	# for visual alignment and cannot manufacture a hit.
	for part in [&"BodyCollision", &"HeadCollision"]:
		var source: CollisionShape3D = actor.get_node(NodePath(part))
		var area := Area3D.new()
		area.collision_layer = hurtbox_layer
		area.collision_mask = 0
		area.monitoring = false
		receiver.add_child(area)
		area.transform = source.transform
		var shape := CollisionShape3D.new()
		shape.shape = source.shape
		area.add_child(shape)
		areas.append(area)
	refresh()

func configure_visual(body: AnimalActor, owner_coordinator) -> void:
	actor = body
	coordinator = owner_coordinator
	driver = actor.get_node("AnimationDriver")
	skeleton = driver.loader.skeleton
	visual = actor.get_node("VisualRoot")
	limp = preload("res://scripts/animal/bite_limp_pose.gd").new()
	limp.configure(skeleton, actor.profile.rig_map)
	skeleton.add_child(limp)

func locks_motion() -> bool:
	return coordinator.locked(self)

func refresh() -> void:
	receiver.spawn_generation = actor.spawn_generation
	receiver.active_in_level = actor.state.life == &"Alive" and not actor.is_queued_for_deletion()

func sample(_body: Node, _delta: float) -> Dictionary:
	return {}

func mouth_position() -> Vector3:
	var rig := actor.profile.rig_map
	var socket: StringName = &"Mouth" if rig.socket_bones.has(&"Mouth") else &"MouthSocket"
	var bone := skeleton.find_bone(rig.socket_bones.get(socket, &""))
	if bone < 0:
		return actor.global_position
	return skeleton.global_transform * skeleton.get_bone_global_pose(bone) * rig.socket_offsets.get(socket, Transform3D.IDENTITY).origin

func closest_grip(mouth: Vector3) -> Dictionary:
	var best := {}
	var closest := INF
	for semantic in [&"head", &"neck_01", &"chest", &"pelvis", &"forearm.L", &"forearm.R",
			&"hand.L", &"hand.R", &"shin.L", &"shin.R", &"foot.L", &"foot.R",
			&"toe_base.L", &"toe_base.R"]:
		var bone := skeleton.find_bone(actor.profile.rig_map.bones.get(semantic, &""))
		if bone < 0:
			continue
		var grip := {"bone": bone, "offset": Vector3.ZERO}
		var distance := _grip_cost(grip, mouth)
		if distance < closest:
			best = grip
			closest = distance
	var rig := actor.profile.rig_map
	var socket: StringName = &"Mouth" if rig.socket_bones.has(&"Mouth") else &"MouthSocket"
	var jaw := skeleton.find_bone(rig.socket_bones.get(socket, &""))
	if jaw >= 0:
		var grip := {"bone": jaw, "offset": rig.socket_offsets.get(socket, Transform3D.IDENTITY).origin}
		if _grip_cost(grip, mouth) < closest:
			best = grip
	return best

func _grip_cost(grip: Dictionary, mouth: Vector3) -> float:
	var point := grip_position(grip)
	if actor.state.locomotion in [&"Ground", &"Wade"] and point.y > mouth.y:
		# A lower anchor can reach the jaw without lowering the hull into ground.
		return point.distance_squared_to(mouth) + actor.profile.body_size_m.length_squared()
	return point.distance_squared_to(mouth)

func grip_position(grip: Dictionary) -> Vector3:
	return skeleton.global_transform * skeleton.get_bone_global_pose(grip.bone) * grip.offset - actor.global_basis * visual.position

func show_reaction(offset: Vector3, phase: float, envelope: float, angle: float) -> void:
	visual.position = actor.global_basis.inverse() * offset
	limp.phase = phase
	limp.envelope = envelope
	limp.angle_rad = angle

func clear() -> void:
	if is_instance_valid(terrain_pose):
		terrain_pose.clear()
	if is_instance_valid(coordinator):
		coordinator.cancel_actor(self)
		clear_attack()

func clear_attack() -> void:
	if cancel_attack.is_valid():
		cancel_attack.call()
	var port = actor.get_node_or_null("BiteReactionCombat")
	if is_instance_valid(port) and port.resolver.is_inside_tree():
		port.clear()

func _exit_tree() -> void:
	clear()
