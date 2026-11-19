extends Resource
## Actor-local, measured standing-pose boxes. Spine orientation is -Z forward.
@export var hulls: Dictionary[StringName, Array] = {}
@export_range(0.1, 1.0, 0.01) var peer_core_horizontal_ratio := 1.0

func install(actor: CharacterBody3D, peer_layer: int) -> StaticBody3D:
	var parts: Array = hulls[actor.profile.species_id]
	var names := [&"BodyCollision", &"HeadCollision", &"TailCollision"]
	for index in names.size():
		var part: CollisionShape3D = actor.get_node(NodePath(names[index]))
		var bounds: AABB = parts[index]
		part.position = bounds.get_center()
		part.shape.size = bounds.size
		part.get_node("CollisionPreview").mesh.size = bounds.size
	return install_peer_core(actor, peer_layer)

func install_peer_core(actor: CharacterBody3D, peer_layer: int) -> StaticBody3D:
	var torso: CollisionShape3D = actor.get_node("BodyCollision")
	var core := StaticBody3D.new()
	core.name = "PeerCore"
	core.collision_layer = peer_layer
	core.collision_mask = 0
	actor.add_child(core)
	core.transform = torso.transform
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = torso.shape.size * Vector3(peer_core_horizontal_ratio, 1.0, peer_core_horizontal_ratio)
	core.add_child(shape)
	actor.collision_layer = 0
	actor.add_collision_exception_with(core)
	actor.motor.avoidance.peer_layer = peer_layer
	return core

func hull_bounds(species: StringName) -> AABB:
	var parts: Array = hulls[species]
	return parts[0].merge(parts[1]).merge(parts[2])
