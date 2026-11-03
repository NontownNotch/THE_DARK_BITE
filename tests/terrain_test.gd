extends SceneTree
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	# Isolate the test from an already running F5 instance; production stays 5055.
	scene.get_node("InputGateway").pose.port = 0
	root.add_child(scene)
	scene.set_physics_process(false)
	await physics_frame
	await physics_frame
	var mother = scene.get_node("MotherPlaceholder")
	var terrain = scene.get_node("TerrainRoot")
	check(terrain.get_node("Boundary").get_child_count() == 32, "32 boundary sectors")
	check(terrain.get_node("Islands").get_child_count() == 3, "3 islands")
	check(terrain.get_node("Water").find_children("*", "CollisionObject3D", true, false).is_empty(), "Water has no blocking bodies")
	for i in 24:
		check(mother._is_clear(TAU * i / 24, Vector3.ZERO), "Spawn rotation %d" % i)
	check(mother._is_clear(0.0, Vector3(0, 0, -3)), "A forward sweep")
	check(mother._is_clear(0.0, Vector3(0, 0, 3)), "A reverse sweep")
	# Sample all sectors and seams with the real mother box at water-level Y.
	var space: PhysicsDirectSpaceState3D = mother.get_world_3d().direct_space_state
	for i in 256:
		var angle := TAU * i / 256
		var start := Vector3(-0.5 + cos(angle) * 78, 0.35, -52 + sin(angle) * 58)
		var end := Vector3(-0.5 + cos(angle) * 104, 0.35, -52 + sin(angle) * 84)
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = mother._body_shape
		query.collision_mask = 1
		query.transform = Transform3D(Basis(Vector3.UP, -angle), start)
		query.motion = end - start
		check(space.cast_motion(query)[0] < 0.999, "Perimeter sample %d" % i)
	# A large direct move cannot tunnel through an actual bank.
	mother.position = Vector3(-15.5, 0.35, -86)
	check(not mother._is_clear(0.0, Vector3(0, 0, -24)), "E bank blocks swept body")
	mother.reset_actor()
	for i in 60:
		mother.advance({"side": 0, "turn": 0.0, "forward": 1.0}, 1.0 / 60)
	check(mother.position.z < 0.0, "Actual mother advance from A")
	mother.reset_actor()
	check(mother.position.is_equal_approx(Vector3(0, 0.35, 2.3)), "R reset position preserved")
	print("S00A_CHECK: ", checks, " checks, ", failures, " failures")
	scene.free()
	quit(1 if failures else 0)
