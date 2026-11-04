extends SceneTree
## Real terrain, real mother.advance; only independent test starts are positioned.
var failures := 0
var checks := 0
var game
var mother
var routes

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	mother = game.mother
	routes = mother.routes
	for closed in [PackedStringArray(), PackedStringArray(["c"]), PackedStringArray(["b", "home_g"])]:
		routes.disabled_routes = closed
		for zone in ["D","E","F","G"]:
			replay(zone)
	routes.disabled_routes = []
	for zones in [["F","D"],["D","F"]]:
		var from: Vector3 = routes.anchor(zones[0],"jaguar")
		var to: Vector3 = routes.anchor(zones[1],"jaguar")
		var result: Dictionary = routes.request_path(from,to,"jaguar")
		check(result.ok, "jaguar " + str(zones) + ": " + result.reason)
		if result.ok:
			check(result.points[0].distance_to(from)<0.01 and result.points[-1].distance_to(to)<0.01,"jaguar exact endpoints")
			print("JAGUAR ",zones," points=",result.points.size()," start=",from," end=",to)
	# A graph cut must terminate; no teleport/no automatic retry loop.
	routes.disabled_routes = ["home_west","home_east","home_g"]
	mother.reset_actor()
	mother.global_position = routes.anchor("D")
	var start: Vector3 = mother.global_position
	mother.begin_return(game.offspring,game.return_home_radius)
	for i in 900:
		mother.advance({"side":0,"forward":1.0},1.0/60)
	check(mother.return_path_reason.begins_with("path_unreachable"),"disconnected graph explains failure")
	check(mother.global_position == start and mother.returning,"unreachable stays still; does not falsely arrive")
	check(not routes.path_reachable(start,routes.anchor("A")),"path_reachable reports cut")
	routes.disabled_routes = []
	check(not routes.request_path(start,routes.anchor("A"),"unknown").ok,"unsupported role fails explicitly")
	check(not routes.request_path(Vector3(200,0.35,200),routes.anchor("A")).ok,"no clear source attachment fails")
	# New physical blockage after planning: swept movement, bounded one replan.
	mother.reset_actor()
	mother.global_position = routes.anchor("D")
	mother.begin_return(game.offspring,game.return_home_radius)
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = Vector3(6,4,6)
	wall.position = mother.global_position
	wall.add_child(collision)
	root.add_child(wall)
	await physics_frame
	await physics_frame
	start = mother.global_position
	for i in 1000:
		mother.advance({"side":0,"forward":1.0},1.0/60)
	check(mother.return_path_reason.begins_with("path_unreachable") and mother.global_position == start,"dynamic blocked start terminates without teleport")
	wall.free()
	# F3's existing owner remains the zone adapter; debug shortcuts use real handlers.
	var zones = game.get_node("GameplayZones")
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_F3
	zones._input(key)
	check(zones.debug_volumes,"F3 still toggles zone and navigation debug")
	var debug = routes.get_child(0)
	key.keycode = KEY_0
	debug._input(key)
	check(routes.disabled_routes == PackedStringArray(["b","home_g"]),"0 closes west route with typed config")
	debug._input(key)
	check(routes.disabled_routes == PackedStringArray(["c"]),"0 closes east route with typed config")
	debug._input(key)
	key.keycode = KEY_4
	debug._input(key)
	check(mother.return_path_reason.begins_with("path_unreachable"),"debug D test respects A cut")
	key.keycode = KEY_0
	debug._input(key)
	check(not mother._return_points.is_empty(),"debug restore replans reachable route")
	game.reset_loop()
	key.keycode = KEY_F3
	zones._input(key)
	check(not zones.debug_volumes and not mother.returning,"R/reset and F3 restore normal mode")
	game.free()
	print("WAYPOINTS_TEST: ", checks," checks / ",failures," failures")
	quit(1 if failures else 0)

func replay(zone: String) -> void:
	mother.reset_actor()
	mother.global_position = routes.anchor(zone)
	mother.rotation.y = 0.0
	mother.begin_return(game.offspring,game.return_home_radius)
	var label := zone+"->A closures="+str(routes.disabled_routes)
	check(not mother._return_points.is_empty(),label+" plan: "+mother.return_path_reason)
	if mother._return_points.is_empty():
		return
	var arrived := false
	var clear := true
	var continuous := true
	var ticks := 0
	for frame in 18000:
		var previous: Vector3 = mother.global_position
		arrived = mother.advance({"side":1,"turn":1.0,"forward":1.0},1.0/60)
		clear = clear and mother._is_clear(mother.rotation.y,Vector3.ZERO)
		continuous = continuous and mother.global_position.distance_to(previous)<0.1
		ticks += 1
		if arrived or mother._return_points.is_empty():
			break
	check(arrived,label+" arrives; "+mother.return_path_reason+" actual="+str(mother.position))
	check(clear and continuous,label+" no overlap or teleport")
	print("RETURN ",label," seconds=",ticks/60.0," index=",mother._return_index)
