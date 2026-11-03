extends SceneTree
## Real F5 scene/physics; teleports isolate semantic triggers, not route navigation.

var checks := 0
var failures := 0
var game
var zones
var mother: Node3D
var events: Array = []


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func settle(frames: int = 6) -> void:
	for i in frames:
		await physics_frame
	await process_frame


func go(point: Vector3, expected: String) -> void:
	mother.global_position = point
	await settle()
	check(zones.current_zone == expected, "zone at %s: expected %s, got %s" % [
		point, expected, zones.current_zone])
	check(zones.get_node("MotherProbe").global_transform.is_equal_approx(
		mother.global_transform), "probe follows actual mother transform")


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	mother = game.get_node("MotherPlaceholder")
	zones = game.get_node("GameplayZones")
	zones.zone_entered.connect(func(id: String, actor: Node3D): events.append(["in", id, actor]))
	zones.zone_exited.connect(func(id: String, actor: Node3D): events.append(["out", id, actor]))
	zones.current_zone_changed.connect(func(old: String, next: String): events.append([old, next]))
	await settle()
	check(zones.current_zone == "A", "spawn is Nest A")
	check(zones._zones.size() == 7, "exactly seven reusable semantic Areas")
	var landmarks: Node3D = game.get_node("TerrainRoot/Landmarks")
	var names := ["A_Nest", "B_Reserved", "C_Reserved", "D_Reserved", "E_Mud", "F_Rock", "G_Shallow"]
	for i in names.size():
		var point: Vector3 = landmarks.get_node(names[i]).global_position
		point.y += 0.35
		await go(point, "ABCDEFG"[i])
	await go(landmarks.get_node("E_WaterApproach").global_position + Vector3.UP * 0.35, "E")
	await go(Vector3(20, 0.35, -44), "F")
	await go(Vector3(-27, 0.35, 0), "G")
	check(zones._active.has("B") and zones._active.has("G"), "real B/G overlap")
	var count := events.size()
	var transitions: int = zones.transition_count
	await settle(120)
	check(events.size() == count and zones.transition_count == transitions,
		"standing in overlap emits no repeated entry/exit/change")
	# Tie-break remains alphabetical, even when traversal order reverses.
	var refuge = zones.get_node("LeafRefugeZone")
	refuge.zone_priority = 10
	await settle()
	check(zones.current_zone == "B", "equal priorities resolve by stable ID")
	count = events.size()
	zones._zones.reverse()
	await settle(60)
	check(zones.current_zone == "B" and events.size() == count, "ordering cannot oscillate zone")
	refuge.zone_priority = 30
	await settle()
	await go(Vector3(-20, 0.35, -29), "D")
	check(zones._active.has("B") and zones._active.has("D"), "real B/D overlap")
	await go(Vector3(70, 0.35, 70), "NONE")
	check(zones._active.is_empty(), "leaving all volumes clears current and overlaps")
	# A non-mother Area and body on the SAME layer must never produce semantic events.
	var decoy := Area3D.new()
	decoy.collision_layer = zones.probe_layer
	decoy.collision_mask = 0
	decoy.monitoring = false
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	decoy.add_child(shape)
	game.add_child(decoy)
	decoy.global_position = Vector3(-0.5, 0.35, 5)
	var body := StaticBody3D.new()
	body.collision_layer = zones.probe_layer
	body.collision_mask = 0
	var body_shape := CollisionShape3D.new()
	body_shape.shape = BoxShape3D.new()
	body.add_child(body_shape)
	game.add_child(body)
	body.global_position = decoy.global_position
	await settle()
	count = events.size()
	await settle(60)
	check(zones.current_zone == "NONE" and events.size() == count, "non-mother cannot enter")
	await go(Vector3(-0.5, 0.35, 5), "A")
	await go(Vector3(70, 0.35, 70), "NONE")
	check(zones.get_node("NestZone").overlaps_area(decoy), "decoy genuinely overlaps A")
	check(zones.current_zone == "NONE", "mother exit survives decoy remaining inside")
	for event: Array in events:
		if event.size() == 3:
			check(event[2] == mother, "semantic event carries only actual mother")
	decoy.free()
	body.free()
	await go(Vector3(21, 0.35, -17), "C")
	var water: Area3D = zones.get_node("OpenWaterZone")
	water.collision_mask = 0
	await settle()
	check(zones.current_zone == "NONE", "Inspector mask excludes probe")
	water.collision_mask = zones.probe_layer
	await settle()
	check(zones.current_zone == "C", "Inspector mask re-enables probe")
	water.get_node("CollisionShape3D").disabled = true
	await settle()
	check(zones.current_zone == "NONE", "disabled shape does not trigger")
	water.get_node("CollisionShape3D").disabled = false
	zones.probe_layer = 4
	await settle()
	check(zones.current_zone == "NONE", "probe layer is configurable")
	water.collision_mask = 4
	await settle()
	check(zones.current_zone == "C", "configured zone mask matches new probe layer")
	zones.probe_layer = 2
	water.collision_mask = 2
	game.reset_loop()
	await settle()
	check(zones.current_zone == "A", "R reset semantics return to A without stale overlaps")
	zones.debug_volumes = true
	await settle()
	for zone in zones._zones:
		check(zone.get_node("DebugVolume_VisualOnly").visible, "optional debug volume enabled")
	var nest_shape: BoxShape3D = zones.get_node("NestZone/CollisionShape3D").shape
	nest_shape.size.x += 1.0
	check(zones.get_node("NestZone/DebugVolume_VisualOnly").mesh.size == nest_shape.size,
		"Inspector size updates visual debug extent")
	var key := InputEventKey.new()
	key.keycode = KEY_F1
	key.pressed = true
	game.get_node("DebugOverlay")._input(key)
	await process_frame
	check(not zones.get_node("ZoneDebug").visible, "existing F1 hides semantic debug")
	game.get_node("DebugOverlay")._input(key)
	await process_frame
	check(zones.get_node("ZoneDebug").visible, "existing F1 shows semantic debug")
	check("current_zone: A" in zones.get_node("ZoneDebug/Status").text, "current zone is displayed")
	game.free()
	print("ZONES_TEST: %d checks / %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)
