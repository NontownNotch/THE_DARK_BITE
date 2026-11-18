extends "res://scripts/animal/animation_lab.gd"
## P08 uses the P06 land/surface attack profile with one uniform attack.
var ports: Array = []
var events: Array = []
var target: Node3D

func _ready() -> void:
	super._ready()
	target = preload("res://scripts/animal/bite_target.gd").new()
	add_child(target)
	var settings: Resource = load("res://resources/animal/p08_bite_settings.tres")
	target.position = actors[0].position + settings.mouth_offset_m
	var layout: AnimalLabConfig = load("res://resources/animal/lab_config.tres")
	target.position.y = layout.fixture_positions_m[0].y + layout.fixture_sizes_m[0].y / 2 + actors[0].profile.body_size_m.y / 2 + settings.mouth_offset_m.y
	var areas: Array = []
	for offset in [-settings.target_radius_m, settings.target_radius_m]:
		var area := Area3D.new()
		area.collision_layer = settings.hurtbox_mask
		area.collision_mask = 0
		target.add_child(area)
		area.position.x = offset
		var shape := CollisionShape3D.new()
		shape.shape = SphereShape3D.new()
		shape.shape.radius = settings.target_radius_m
		area.add_child(shape)
		var mesh := MeshInstance3D.new()
		mesh.mesh = SphereMesh.new()
		mesh.mesh.radius = settings.target_radius_m
		mesh.mesh.height = settings.target_radius_m * 2
		var material := StandardMaterial3D.new()
		material.albedo_color = Color.ORANGE_RED
		mesh.material_override = material
		area.add_child(mesh)
		areas.append(area)
	for actor in actors:
		var port := actor.get_node("CombatAdapter")
		port.set_script(preload("res://scripts/animal/bite_adapter.gd"))
		port.configure(actor)
		port.register_target(target, areas, target.actor_id, target.spawn_generation)
		ports.append(port)
		var bridge = preload("res://scripts/animal/bite_event_bridge.gd").new()
		bridge.bind_identity(actor.identity())
		port.resolver.attack_resolved.connect(func(result): bridge.consume(result, port.identity))
		events.append(bridge)

func _physics_process(delta: float) -> void:
	if not paused and _bite:
		var port = ports[selected]
		var animation = driver()
		if animation.clock.alias == &"" and actors[selected].state.life == &"Alive":
			var payload := actors[selected].identity()
			if port.request(payload):
				var profile: AnimalAttackProfile = actors[selected].profile.attack_profile
				var alias := profile.water_action_id if animation.simulated_water == &"SurfaceSwim" else profile.action_id
				if not animation.request(alias):
					port.clear()
				actors[selected].state.attack_id = port.resolver.attack_id
				animation.clock.identity["attack_id"] = port.resolver.attack_id
				animation.motion.identity["attack_id"] = port.resolver.attack_id
	# Parent advances every actor exactly once; this port owns the attack request.
	_bite = false
	for index in range(actors.size()):
		events[index].bind_identity(actors[index].identity())
	super._physics_process(delta)
	label.text = "P08 | Space attack (P06 land/surface) | WASD approach / TAB switch / R reset\nFull-action swept mouth + front assist; one target/result per attack.\n%s\nresolver=%s id=%s target_hits=%s\nresults/noise/feedback/major=%s/%s/%s/%s" % [ports[selected].snapshot,
		ports[selected].resolver.stage, ports[selected].resolver.attack_id, target.accepted_hits,
		events[selected].results, events[selected].noise, events[selected].feedback, events[selected].major_feedback]

func driver_for(index: int):
	return actors[index].get_node("AnimationDriver")
