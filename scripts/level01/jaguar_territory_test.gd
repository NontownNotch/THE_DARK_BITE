extends Node3D
## Isolated F6 fixture: frozen original world, keyboard only, no enemy decisions.

@export var probe_speed := 3.0
@onready var territory = $JaguarTerritory
@onready var debug = $JaguarTerritory/TerritoryDebug
var world
var probe := MeshInstance3D.new()
var motion = preload("res://scripts/level01/jaguar_motion.gd").new()
var ready_for_input := false
var selected := "F"
var message := ""
var failures := 0
var checks := 0
var _wall: StaticBody3D


func _ready() -> void:
	world = preload("res://scenes/main.tscn").instantiate()
	world.name = "World"
	world.get_node("InputGateway").start_live = false
	world.get_node("InputGateway").pose.port = 0
	add_child(world)
	world.process_mode = Node.PROCESS_MODE_DISABLED
	world.mother.hide()
	world.enemy.hide()
	world.jaguar.hide()
	world.warning.hide()
	world.get_node("DebugOverlay").hide()
	world.get_node("ObjectiveUI").hide()
	$Overview.make_current()
	probe.name = "NavigationProbe"
	var sphere := SphereMesh.new()
	sphere.radius = world.mother.routes.jaguar_radius
	sphere.height = sphere.radius * 2.0
	probe.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 0.28, 0.05)
	probe.material_override = material
	add_child(probe)
	probe.add_child(motion)
	motion.setup(probe, world.mother.routes, world.offspring)
	probe.global_position = motion.home
	await get_tree().physics_frame
	await get_tree().physics_frame
	territory.setup(world.mother.routes, world.get_node("GameplayZones"), world.offspring)
	territory.validate()
	debug.refresh(territory)
	ready_for_input = true
	for id in territory.report:
		print("J01_ZONE ", id, " ", territory.report[id])
	for link in territory.connections:
		print("J01_LINK ", link.from, "->", link.to, " ok=", link.ok, " ", link.reason)
	if "--verify-territory" in OS.get_cmdline_user_args():
		await _verify()
	_update_status()


func _physics_process(delta: float) -> void:
	if not ready_for_input or motion.points.is_empty():
		return
	motion.walk(probe_speed, delta)
	_update_status()


func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_for_input or not event is InputEventKey or not event.pressed or event.echo:
		return
	var targets := {KEY_1: "F", KEY_2: "E", KEY_3: "D", KEY_4: "C", KEY_5: "B", KEY_6: "G"}
	if event.keycode in targets:
		selected = targets[event.keycode]
		var result: Dictionary = territory.path_to_zone(probe.global_position, selected)
		motion.points.clear()
		motion._index = 0
		if result.ok:
			motion.points = result.points
		message = selected + ": " + result.reason
	elif event.keycode == KEY_0:
		await _toggle_wall()
		territory.validate()
		debug.refresh(territory)
		message = "C blocker " + ("ON" if is_instance_valid(_wall) else "OFF")
	else:
		return
	_update_status()
	get_viewport().set_input_as_handled()


func _toggle_wall() -> void:
	if is_instance_valid(_wall):
		_wall.free()
		_wall = null
	else:
		_wall = StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3, 6, 3)
		shape.shape = box
		_wall.add_child(shape)
		var mesh := MeshInstance3D.new()
		var cube := BoxMesh.new()
		cube.size = box.size
		mesh.mesh = cube
		_wall.add_child(mesh)
		add_child(_wall)
		_wall.global_position = territory.ground(territory.get_zone("C").travel_anchor)
	await get_tree().physics_frame
	await get_tree().physics_frame


func _update_status() -> void:
	$UI/Status.text = "J01 territory fixture | F4: overlay | 1:F 2:E 3:D 4:C 5:B 6:G move probe | 0:C blocker\nA/G remain LOW_INTEREST; A has no routine anchor. No patrol or hardware.\n" + message + "\n" + motion.reason


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)


func _verify() -> void:
	set_physics_process(false)
	_check(territory.zones.size() == 7, "A-G data exists")
	var ids: Array[String] = []
	for zone in territory.zones:
		_check(zone.zone_id not in ids, "unique zone " + zone.zone_id)
		ids.append(zone.zone_id)
		_check(zone.habitat_suitability >= 0 and zone.habitat_suitability <= 1 and zone.observation_value >= 0 and zone.observation_value <= 1 and zone.nest_avoidance >= 0 and zone.nest_avoidance <= 1, "normalized data " + zone.zone_id)
		for anchor in territory.report[zone.zone_id].anchors:
			_check(anchor.ok, "valid anchor " + zone.zone_id + ":" + anchor.kind + ":" + anchor.reason)
	for id in ["A", "G"]:
		_check(territory.get_zone(id).zone_role == "LOW_INTEREST", id + " remains low interest")
	for link in territory.connections.slice(0, 3):
		_check(link.ok, "core network " + link.from + "->" + link.to + ":" + link.reason)
	_check(not territory.path_to_zone(probe.global_position, "A").ok, "nest not a routine destination")
	_check(not territory.path_to_zone(probe.global_position, "missing").ok, "unknown zone rejects")
	_check(not territory.allowed(Vector3(200, 0.9, 200)), "unconfigured water rejects")
	var c = territory.get_zone("C")
	var modes: int = c.allowed_movement_modes
	c.allowed_movement_modes = 0
	_check(not territory.path_to_zone(probe.global_position, "C").ok, "zero movement permissions reject water corridor")
	c.allowed_movement_modes = territory.LAND
	_check(not territory.path_to_zone(probe.global_position, "C").ok, "LAND permission alone cannot permit swimming")
	c.allowed_movement_modes = modes
	territory.routes.disabled_routes = ["c", "c_branch"]
	_check(not territory.path_to_zone(probe.global_position, "C").ok, "closed water corridor cannot be bypassed by a direct segment")
	territory.routes.disabled_routes = []
	var key := InputEventKey.new()
	key.keycode = KEY_F4
	key.pressed = true
	debug._unhandled_key_input(key)
	_check(not debug.visible, "F4 hides territory overlay")
	debug._unhandled_key_input(key)
	_check(debug.visible, "F4 restores territory overlay")
	# Replay actual swept motion through the core network; never position the probe to repair failure.
	for id in ["E", "D", "C", "F"]:
		var result: Dictionary = territory.path_to_zone(probe.global_position, id)
		_check(result.ok, "replay path " + id + ":" + result.reason)
		if not result.ok:
			continue
		motion.points = result.points
		motion._index = 0
		var arrived := false
		var continuous := true
		for tick in 12000:
			var before := probe.global_position
			arrived = motion.walk(probe_speed, 1.0 / 60.0)
			continuous = continuous and before.distance_to(probe.global_position) <= probe_speed / 60.0 + 0.001 and territory.allowed(probe.global_position)
			if arrived or motion.points.is_empty():
				break
		_check(arrived and continuous, "swept continuous arrival " + id + ":" + motion.reason)
	var before := probe.global_position
	await _toggle_wall()
	var blocked: Dictionary = territory.path_to_zone(before, "C")
	_check(not blocked.ok and blocked.points.is_empty(), "physical blocked anchor rejects without fallback")
	_check(probe.global_position == before, "failed query never moves probe")
	await _toggle_wall()
	_check(territory.path_to_zone(before, "C").ok, "removing fixture blocker restores path")
	print("JAGUAR_TERRITORY_TEST: ", checks, " checks / ", failures, " failures")
	get_tree().quit(1 if failures else 0)
