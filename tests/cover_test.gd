extends SceneTree
## S03: real scene environmental queries, actual root/log rays, F3 isolation.

var checks := 0
var failures := 0
var game
var zones


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func ray(from: Vector3, to: Vector3, excluded: Array[RID] = []) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, zones.occluder_mask, excluded)
	query.collide_with_areas = false
	return game.get_world_3d().direct_space_state.intersect_ray(query)


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	zones = game.get_node("GameplayZones")
	for i in 6:
		await physics_frame
	var points := {
		"B": Vector3(-25, 0.35, -17), "G": Vector3(-27, 0.35, 0),
		"D": Vector3(-1, 0.35, -32), "C": Vector3(21, 0.35, -17),
	}
	for id: String in points:
		var context: Dictionary = zones.get_exposure_at(points[id])
		check(context.zone_id == id, "environment at real %s anchor" % id)
		check(context.cover_multiplier > 0.0, "%s never grants absolute invisibility" % id)
		check(context.cover_multiplier < 1.0 if id != "C" else context.cover_multiplier > 1.0,
			"%s cover/exposure contrast" % id)
		check(context.noise_multiplier < 1.0 if id != "C" else context.noise_multiplier > 1.0,
			"%s water-noise contrast" % id)
		check(context.occluder_mask == 4, "dedicated sight layer")
	check(zones.current_zone == "A", "arbitrary query never changes mother zone")
	var snapshot: Dictionary = zones.get_exposure_at(points.B)
	snapshot.cover_multiplier = 0.0
	check(zones.get_exposure_at(points.B).cover_multiplier > 0.0, "query returns independent data")
	for point: Vector3 in [Vector3(0, 0.35, 2.3), Vector3(70, 0.35, 70), Vector3(-25, 10, -17)]:
		var neutral: Dictionary = zones.get_exposure_at(point)
		check(neutral.cover_multiplier == 1.0 and neutral.noise_multiplier == 1.0,
			"outside cover/exposure restores neutral context")
	var overlap: Dictionary = zones.get_exposure_at(Vector3(-20, 0.35, -29))
	zones._zones.reverse()
	check(zones.get_exposure_at(Vector3(-20, 0.35, -29)) == overlap and overlap.zone_id == "D",
		"overlap uses priority without multiplying stacked cover")
	var channel = zones.get_node("RootChannelZone")
	channel.cover_multiplier = 0.0
	check(zones.get_exposure_at(points.B).cover_multiplier == 0.05, "invalid zero remains nonzero")
	channel.cover_multiplier = 0.55
	var collision: CollisionShape3D = channel.get_node("CollisionShape3D")
	collision.disabled = true
	check(zones.get_exposure_at(points.B).cover_multiplier == 1.0, "disabled zone has no effect")
	collision.disabled = false
	var saved: Transform3D = channel.transform
	channel.position = Vector3(100, 0, 100)
	channel.rotation.y = 0.6
	channel.scale = Vector3(0.5, 1, 2)
	check(zones.get_exposure_at(channel.to_global(Vector3(1, 0, 1))).zone_id == "B",
		"query respects edited position/rotation/scale")
	check(zones.get_exposure_at(points.B).cover_multiplier == 1.0, "old position no longer covered")
	channel.transform = saved
	var terrain: Node3D = game.get_node("TerrainRoot")
	var bodies := terrain.find_children("*", "StaticBody3D", true, false)
	for body: StaticBody3D in bodies:
		if not body.find_children("*", "MeshInstance3D", false, false).is_empty():
			check(body.collision_layer == 5, "visible solid has movement+sight layers: %s" % body.name)
	for group: String in ["Roots", "Logs"]:
		for body: StaticBody3D in terrain.get_node(group).get_children():
			var excluded: Array[RID] = []
			for other: StaticBody3D in bodies:
				if other != body:
					excluded.append(other.get_rid())
			var shape: CollisionShape3D = body.get_node("SolidTrunk")
			var radius: float = shape.shape.radius
			for axis: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
				var hit := ray(shape.to_global(axis * (radius + 0.3)),
					shape.to_global(-axis * (radius + 0.3)), excluded)
				check(hit.get("collider") == body, "%s blocks actual ray from %s" % [body.name, axis])
			check(ray(shape.to_global(Vector3(radius + 0.3, 0, -radius)),
				shape.to_global(Vector3(radius + 0.3, 0, radius)), excluded).is_empty(),
				"%s ray bypass is genuinely open" % body.name)
	check(ray(Vector3(20, 0.65, -17), Vector3(23, 0.65, -17)).is_empty(), "C has open sightline")
	check(ray(Vector3(-25, 0.65, -16.5), Vector3(-25, 0.65, -17.5)).is_empty(),
		"B cover alone does not block an unobstructed ray")
	var key := InputEventKey.new()
	key.keycode = KEY_F3
	key.pressed = true
	zones._input(key)
	check(zones.debug_volumes and not zones._occluder_debug.is_empty(), "F3 enables occluder geometry")
	for zone in zones._zones:
		check(zone.debug_visible, "F3 shows zone %s" % zone.zone_id)
	check(zones.get_node("OpenWaterZone/DebugVolume_VisualOnly").material_override.albedo_color.r > 0.9,
		"exposure debug uses orange")
	check(channel.get_node("DebugVolume_VisualOnly").material_override.albedo_color.b > 0.7,
		"cover debug uses cyan")
	key.echo = true
	zones._input(key)
	check(zones.debug_volumes, "held F3 does not repeatedly toggle")
	key.echo = false
	zones._input(key)
	check(not zones.debug_volumes, "F3 hides zones")
	for mesh: MeshInstance3D in zones._occluder_debug:
		check(not mesh.visible, "F3 hides actual occluder debug")
	game.reset_loop()
	check(zones.get_exposure_at(game.mother.global_position).cover_multiplier == 1.0,
		"R reset immediately restores spawn context")
	game.free()
	print("COVER_TEST: %d checks / %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
