extends SceneTree
## Godot --headless --path . --script res://tests/opening_bay_test.gd

const Opening = preload("res://scenes/opening/opening_bay.tscn")
const JaguarPerception = preload("res://scripts/level01/jaguar_perception.gd")
const Rig = preload("res://assets/models/animals/rigged/caiman_tripo_v2.glb")

var opening: Node3D
var bay: Node3D
var probe: CharacterBody3D
var terrain: Node3D
var marks: Node3D
var water: AnimalWaterVolume
var checks := 0
var failures := 0


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	opening = Opening.instantiate()
	root.add_child(opening)
	bay = opening.get_node("Bay")
	probe = bay.get_node("MotherProbe")
	terrain = bay.get_node("Terrain")
	marks = bay.get_node("Marks")
	water = bay.get_node("Water")
	await frames(8)
	var spawn := probe.transform
	check(bay.get_node("InputGateway").mode == "keyboard_demo", "independent F6 entry starts on keyboard")
	var camera := bay.get_node("Camera") as Camera3D
	check(camera.current and camera.global_basis.y.dot(Vector3.FORWARD) > 0.999
		and camera.global_basis.z.dot(Vector3.UP) > 0.999, "overhead with north up")
	check_layout_scale(camera)
	check_footprint()
	check_landmarks()
	check_water()
	check_cover()
	check_cave()
	check_bypass_end()
	check_bypass_entrance()
	check_species_routes()

	probe.transform = spawn
	await hold("intent_back", 15)
	check(probe.position.z > spawn.origin.z + 0.75, "S physically moves astern via InputGateway")
	await reset()
	check(probe.transform.is_equal_approx(spawn), "R resets the same local spawn via InputGateway")

	check(await drive_to(global_xz(mark("QuickTurn"))), "keyboard reaches quick-turn water from spawn")
	check(await verify_half_turn(),
		"keyboard reverses heading in place at the turn pocket")
	check(await travel(route_points("Coast")), "keyboard reaches shallows and refuge by the coast")

	var outbound := route_points("MudBypass")
	var refuge_pose := probe.global_transform
	check(await travel(outbound.slice(0, 2)), "keyboard enters the guided detour from the main reach")
	var cave := route_points("CaveReturn")
	check(outbound[-1].is_equal_approx(cave[0]), "bypass ends exactly where the curved cave approach starts")
	# The production W-only replay covers both curved bends. The long graybox
	# probe can still swim the original straight covered reach in both directions.
	var cave_center := mark("CaveCenter") + Vector3.UP * probe.position.y
	probe.global_transform = Transform3D(Basis(Vector3.UP, PI / 2.0), cave_center)
	await frames(3)
	var cue: Label3D = probe.get_node("CaveCue")
	check(cue.visible and await travel(cave.slice(4), 0.32) and not cue.visible,
		"keyboard leaves the covered cave onto the main reach and removes the cue")
	probe.global_transform = Transform3D(Basis(Vector3.UP, -PI / 2.0),
		mark("CaveMainMouth") + Vector3.UP * probe.position.y)
	await frames(3)
	check(await drive_to(global_xz(cave_center), 0.32) and cue.visible,
		"keyboard enters the straight covered reach from the west")
	probe.global_transform = refuge_pose
	await frames(3)
	check(await travel(route_points("Downstream")), "keyboard reaches downstream from refuge")

	print("O01: %d/%d checks passed" % [checks - failures, checks])
	quit(1 if failures else 0)


func check_layout_scale(camera: Camera3D) -> void:
	check(water.size_m.is_equal_approx(Vector2(52, 130.7)), "water extent matches the shortened opening")
	var staging := ["Whitewood", "Shoal", "Refuge", "DownstreamExit"]
	for index in range(1, staging.size()):
		var distance := mark(staging[index - 1]).distance_to(mark(staging[index]))
		print("%s to %s: %.1f m" % [staging[index - 1], staging[index], distance])
		if staging[index] == "Refuge":
			check(absf(distance - 34.54) < 0.1, "shoal to refuge is approximately one third shorter than 51.72 m")
		else:
			check(distance >= 37.0, "%s to %s retains its swim distance" % [staging[index - 1], staging[index]])
	var all_framed := true
	for location: Marker3D in marks.get_children():
		all_framed = all_framed and camera.is_position_in_frustum(location.global_position)
	check(all_framed, "all staging locations remain within the F6 camera")
	var production_sizes := {
		"Dropout": Vector3(0.752062, 0.393516, 1.575),
		"SecondJuvenile": Vector3(0.752062, 0.393516, 1.575),
		"TeguEntrance": Vector3(0.592337, 0.366314, 1.57269),
		"JaguarBank": Vector3(0.862617, 1.750371, 3.54243),
	}
	for location: String in production_sizes:
		var size: Vector3 = bay.get_node("Blocking/" + location).mesh.size
		check(size.distance_to(production_sizes[location]) < 0.01,
			"%s proxy matches Main's sampled visible mesh within 1 cm" % location)


func check_footprint() -> void:
	var model := Rig.instantiate() as Node3D
	root.add_child(model)
	model.scale *= 2.5
	var bounds := AABB()
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		bounds = bounds.merge(mesh.global_transform * mesh.get_aabb())
	model.free()
	var hull := probe.get_node("Hull").shape as BoxShape3D
	print("Neutral model X/Z: %s / %s; O01 hull X/Z: %s / %s" % [bounds.size.x, bounds.size.z, hull.size.x, hull.size.z])
	check(hull.size.x >= bounds.size.x and hull.size.z >= bounds.size.z, "clearance hull contains production neutral mesh horizontally")
	check(hull.size.x >= 1.87003 and hull.size.z >= 6.997773,
		"clearance hull also contains the sampled Main waterline pose horizontally")
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = hull
	query.collision_mask = probe.collision_mask
	query.margin = probe.safe_margin
	for point_name in ["QuickTurn", "Refuge", "BypassEntrance", "CaveMainMouth"]:
		var clear := true
		var center := mark(point_name) + Vector3.UP * probe.position.y
		for degrees in range(0, 360, 2):
			query.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(degrees)), center)
			clear = clear and probe.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()
		check(clear, "%s clears whole hull for a complete sweep" % point_name)
	var sections := {
		"starting reach": [mark("Start"), 10.0],
		"quick-turn pocket": [mark("QuickTurn"), 12.5],
		"shoal": [mark("Shoal"), 12.0],
		"west reach": [Vector3(-4, 0, mark("CaveCenter").z + 5.3), 10.0],
		"east bypass": [Vector3(15.95, 0, route_points("CaveReturn")[0].y - 1.5), 2.9],
		"rear bypass south reach": [Vector3(15.25, 0, 66.7), 4.43],
		"rear bypass north reach": [Vector3(15.55, 0, mark("Refuge").z - 6.5), 4.1],
		"refuge": [mark("Refuge"), 11.7],
		"downstream": [mark("DownstreamExit"), 10.0],
	}
	for section: String in sections:
		var point: Vector3 = sections[section][0] + Vector3.UP * probe.position.y
		var left := hit(point, point + Vector3.LEFT * 20.0, probe.collision_mask)
		var right := hit(point, point + Vector3.RIGHT * 20.0, probe.collision_mask)
		var width: float = 0.0 if left.is_empty() or right.is_empty() else right.position.x - left.position.x
		print("%s cross-section: %.2f m" % [section, width])
		check(absf(width - sections[section][1]) < 0.15, "%s has the planned cross-section" % section)
	var lower := Vector3(8, probe.position.y, mark("BypassEntrance").z)
	var north := hit(lower, lower + Vector3.FORWARD * 10.0, probe.collision_mask)
	var south := hit(lower, lower + Vector3.BACK * 10.0, probe.collision_mask)
	var lower_width: float = 0.0 if north.is_empty() or south.is_empty() else south.position.z - north.position.z
	print("lower bypass cross-section: %.2f m" % lower_width)
	check(absf(lower_width - 4.1) < 0.15, "the crosswise stretch keeps its original width")
	var rear_center := mark("BypassBend") - Vector3(1, 0, 1).normalized() * 4.5
	var cave_center := mark("CaveBend") - Vector3(1, 0, -1).normalized() * 6.0
	for degrees in [15.0, 45.0, 75.0]:
		var angle := deg_to_rad(degrees)
		var rear_radial := Vector3(sin(angle), 0, cos(angle))
		var cave_radial := Vector3(cos(angle), 0, -sin(angle))
		check_bend_width(rear_center, rear_radial, 4.5, 4.1, "rear bend")
		check_bend_width(cave_center, cave_radial, 6.0, 3.2, "cave bend")
		check(bend_is_visible(rear_center, rear_radial, 4.5, 4.1), "rear bend shows a narrow open channel from above")
		check(bend_is_visible(cave_center, cave_radial, 6.0, 3.2), "cave approach shows the turn before the roof")


func bend_is_visible(center: Vector3, radial: Vector3, radius: float, width: float) -> bool:
	var waterline := center + radial * radius
	var land_offset := radial * (width / 2.0 + 0.15)
	var height := Vector3.UP * 4.0
	return (hit(waterline + height, waterline, probe.collision_mask).is_empty()
		and not hit(waterline - land_offset + height, waterline - land_offset, probe.collision_mask).is_empty()
		and not hit(waterline + land_offset + height, waterline + land_offset, probe.collision_mask).is_empty())


func check_bend_width(center: Vector3, radial: Vector3, radius: float, expected: float, section: String) -> void:
	var point := center + radial * radius + Vector3.UP * probe.position.y
	var inner := hit(point, point - radial * 4.0, probe.collision_mask)
	var outer := hit(point, point + radial * 4.0, probe.collision_mask)
	var width: float = 0.0 if inner.is_empty() or outer.is_empty() else outer.position.distance_to(inner.position)
	print("%s radial section: %.2f m" % [section, width])
	check(absf(width - expected) < 0.10, "%s keeps its adjoining channel width" % section)


func check_bypass_entrance() -> void:
	var entrance := mark("BypassEntrance")
	var bed := terrain.get_node("RefugeBed") as CSGPolygon3D
	var bay_end := -bed.polygon[0].y
	for vertex in bed.polygon:
		bay_end = maxf(bay_end, -vertex.y)
	var swim_height := Vector3.UP * probe.position.y
	var point := entrance + swim_height
	check(entrance.z > bay_end and global_xz(entrance).is_equal_approx(route_points("MudBypass")[0])
		and hit(point, point + Vector3.RIGHT * 16.0, probe.collision_mask).is_empty(),
		"the actual branch mouth is past the refuge and joins the main channel")
	var former := Vector3(-4.2, probe.position.y, mark("Refuge").z - 8.0)
	check(hit(former, former + Vector3.RIGHT * 16.0, probe.collision_mask).get("collider") == terrain.get_node("MudBank"),
		"solid mud closes the previous upstream connection")


func check_landmarks() -> void:
	var center := mark("QuickTurn")
	var tegu := (mark("TeguEntrance") - center).normalized()
	var jaguar := (mark("JaguarBank") - center).normalized()
	check(tegu.dot(jaguar) < -0.8, "opposite threat approaches from the turn pocket")
	var eye := center + Vector3.UP
	var whitewood := mark("Whitewood") + Vector3.UP * 0.28
	check(hit(eye, whitewood, probe.collision_mask).is_empty()
		and hit(eye, mark("TeguEntrance") + Vector3.UP, probe.collision_mask).is_empty()
		and hit(eye, mark("JaguarBank") + Vector3.UP, probe.collision_mask).is_empty(),
		"whitewood and both threat entrances have open sightlines from the turn pocket")


func check_water() -> void:
	var expected := {"Shoal": 0.25, "QuickTurn": 1.15, "Refuge": 0.65, "DownstreamExit": 1.15}
	var correct := true
	for location: String in expected:
		var sample := water.sample_at(mark(location))
		var depth := float(sample.get("depth_m", -1.0))
		print("%s depth: %.4f m" % [location, depth])
		correct = correct and sample.get("bottom_known", false) and absf(depth - expected[location]) < 0.001
	check(correct, "shared sampler distinguishes shallows, pool, refuge and outlet")


func check_cover() -> void:
	var jaguar := bay.get_node("Blocking/JaguarBank") as Node3D
	var perception = JaguarPerception.new()
	jaguar.add_child(perception)
	probe.global_position = mark("ShoalApproach") + Vector3.UP * probe.position.y
	var shoal_position := probe.global_position
	perception.observe(jaguar, probe, 1.0 / 60.0)
	check(perception.visible_now, "production leopard rays see the exposed shallows")
	probe.position = mark("MudCover") + Vector3.UP * 0.18
	probe.rotation.y = 0.0
	perception.observe(jaguar, probe, 1.0 / 60.0)
	var mud := terrain.get_node("MudBank")
	var blocked: bool = perception.rays.size() == 2 and not perception.visible_now
	for ray: Dictionary in perception.rays:
		var impact := hit(ray.from, ray.to, perception.occluder_mask)
		blocked = blocked and ray.blocked and impact.get("collider") == mud
	check(blocked, "actual mud collider blocks both production leopard rays")
	var entrance := mark("CaveBend") + Vector3.UP * 0.33
	check(not hit(jaguar.to_global(perception.eye_offset), entrance, perception.occluder_mask).is_empty(),
		"the shortened bypass stays screened from the leopard bank")
	check(absf(float(water.sample_at(shoal_position).get("depth_m", -1)) - 0.25) < 0.001
		and perception.apply_visual_interference(jaguar, shoal_position, Vector3.RIGHT, 1.0),
		"enlarged bay retains a shallow-water point within the existing splash sightline and range")


func check_cave() -> void:
	var mud := terrain.get_node("MudBank")
	var center := mark("CaveCenter") + Vector3.UP * probe.position.y
	var roof := hit(center, center + Vector3.UP * 4.0, probe.collision_mask)
	var ceiling: float = roof.get("position", Vector3.ZERO).y
	var north := hit(center, center + Vector3.FORWARD * 4.0, probe.collision_mask)
	var south := hit(center, center + Vector3.BACK * 4.0, probe.collision_mask)
	var width: float = 0.0 if north.is_empty() or south.is_empty() else south.position.z - north.position.z
	print("cave width: %.2f m, ceiling above water: %.2f m" % [width, ceiling])
	check(roof.get("collider") == mud and absf(ceiling - 1.15) < 0.01 and absf(width - 3.2) < 0.01,
		"cave has an actual low roof and the authored narrow collision width")
	var west := mark("CaveMainMouth") + Vector3.UP * probe.position.y
	var east := mark("CaveBend") + Vector3.UP * probe.position.y
	check(hit(west, east, probe.collision_mask).is_empty(), "both cave mouths connect at swim height")
	var eye_level := Vector3.UP * 1.3
	check(hit(west + eye_level, east + eye_level, probe.collision_mask).get("collider") == mud,
		"solid roof and bank conceal the crossing at eye height")
	check(absf(float(water.sample_at(center).get("depth_m", -1)) - 1.15) < 0.001,
		"the covered crossing is continuous water above the existing bed")


func check_species_routes() -> void:
	var juvenile_points := route_points("Juveniles")
	var leopard_points := route_points("JaguarRetreat")
	var juveniles_wet := true
	for point in juvenile_points:
		juveniles_wet = juveniles_wet and float(water.sample_at(Vector3(point.x, 0, point.y)).get("depth_m", 0)) > 0.0
	var leopard_dry := true
	for point in leopard_points:
		var support := hit(Vector3(point.x, 2, point.y), Vector3(point.x, -2, point.y), 1)
		leopard_dry = leopard_dry and not support.is_empty() and support.position.y > water.position.y
	check(juvenile_points.size() > 2 and leopard_points.size() > 2
		and juveniles_wet and leopard_dry, "juveniles have water waypoints and leopard has a separate dry retreat")


func check_bypass_end() -> void:
	var bank := terrain.get_node("EastBank")
	var mud := terrain.get_node("MudBank")
	var cave_z := mark("CaveCenter").z
	var sealed := true
	for lane_x in [15.4, 16.0, 16.6]:
		var point := Vector3(lane_x, probe.position.y, cave_z + 6.0)
		sealed = sealed and hit(point, point + Vector3.FORWARD * 10.0, probe.collision_mask).get("collider") == bank
	check(sealed, "the east bank closes the former northern continuation at swim height")
	var across := Vector3(22.2, probe.position.y, cave_z - 3.25)
	check(hit(across, across + Vector3.LEFT * 10.0, probe.collision_mask).get("collider") in [bank, mud],
		"the bank meets the mud island across the former route")


func reset() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_R
	event.physical_keycode = KEY_R
	event.pressed = true
	Input.parse_input_event(event)
	await frames(2)
	event = event.duplicate() as InputEventKey
	event.pressed = false
	Input.parse_input_event(event)


func verify_half_turn() -> bool:
	var origin := probe.position
	var heading := probe.rotation.y
	await hold("intent_right", 80)
	return probe.position.distance_to(origin) < 0.05 and absf(angle_difference(heading, probe.rotation.y)) > deg_to_rad(175)


func travel(points: PackedVector2Array, arrival_radius := 0.23) -> bool:
	for point in points:
		if not await drive_to(point, arrival_radius):
			return false
	return true


func drive_to(target: Vector2, arrival_radius := 0.23) -> bool:
	for _step in range(310):
		var direction := target - global_xz(probe.global_position)
		if direction.length() < arrival_radius:
			return true
		var angle := angle_difference(probe.rotation.y, atan2(-direction.x, -direction.y))
		var action := "intent_forward"
		if absf(angle) > 0.10:
			action = "intent_left" if angle > 0.0 else "intent_right"
		await hold(action, 1)
	print("Route blocked: target ", target, " from ", probe.position, " yaw ", probe.rotation.y)
	return false


func hold(action: StringName, ticks: int) -> void:
	Input.action_press(action)
	await frames(ticks)
	Input.action_release(action)


func frames(count: int) -> void:
	for _frame in range(count):
		await physics_frame


func route_points(name: String) -> PackedVector2Array:
	var route := bay.get_node("Routes/" + name) as Path3D
	var points := PackedVector2Array()
	for index in range(route.curve.point_count):
		points.append(global_xz(route.to_global(route.curve.get_point_position(index))))
	return points


func mark(name: String) -> Vector3:
	return (marks.get_node(name) as Marker3D).global_position


func global_xz(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)


func hit(from: Vector3, to: Vector3, mask: int) -> Dictionary:
	return probe.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, mask))


func check(passed: bool, label: String) -> void:
	checks += 1
	print("PASS " if passed else "FAIL ", label)
	if not passed:
		failures += 1
