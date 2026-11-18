extends Node
## P09 experiment only. Shared resolver and confirmed semantic bridge.
var actor: AnimalActor
var port
var target
var bridge = preload("res://scripts/animal/bite_event_bridge.gd").new()
var preflight = preload("res://scripts/animal/pounce_preflight.gd").new()
var rejection: StringName = &""

func configure(body: AnimalActor) -> void:
	actor = body
	port = actor.get_node("CombatAdapter")
	port.set_script(preload("res://scripts/animal/bite_adapter.gd"))
	port.settings = load("res://resources/animal/p09_bite_settings.tres")
	port.configure(actor)
	bridge.bind_identity(actor.identity())
	port.resolver.attack_resolved.connect(func(result): bridge.consume(result, port.identity))
	target = preload("res://scripts/animal/bite_target.gd").new()
	get_parent().add_child(target)
	var offset: Vector3 = actor.profile.attack_profile.trajectory_meters[-1] + port.settings.mouth_offset_m
	target.position = actor.position + offset
	var area := Area3D.new()
	area.collision_layer = port.settings.hurtbox_mask
	area.collision_mask = 0
	target.add_child(area)
	var shape := CollisionShape3D.new()
	shape.shape = SphereShape3D.new()
	shape.shape.radius = port.settings.target_radius_m
	area.add_child(shape)
	var mesh := MeshInstance3D.new()
	mesh.mesh = SphereMesh.new()
	mesh.mesh.radius = port.settings.target_radius_m
	mesh.mesh.height = port.settings.target_radius_m * 2
	area.add_child(mesh)
	port.register_target(target, [area], target.actor_id, target.spawn_generation)

func request() -> bool:
	var driver = actor.get_node("AnimationDriver")
	rejection = &""
	if driver.clock.alias != &"" or driver.simulated_water != &"Ground":
		return false
	if not preflight.check_space(actor, actor.profile.attack_profile):
		rejection = preflight.reason
		return false
	if not port.request(actor.identity()):
		return false
	if not driver.request(actor.profile.attack_profile.action_id):
		port.clear()
		return false
	actor.state.attack_id = port.resolver.attack_id
	driver.clock.identity["attack_id"] = port.resolver.attack_id
	driver.motion.identity["attack_id"] = port.resolver.attack_id
	bridge.bind_identity(actor.identity())
	return true
