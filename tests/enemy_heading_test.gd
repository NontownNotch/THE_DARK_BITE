extends SceneTree
## Reproduce EVADE's walk -> vigilance sequence on the real scene.
var failures := 0
var checks := 0
const DT := 1.0 / 60.0


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	await physics_frame
	var enemy = game.enemy
	enemy.global_position = Vector3(21, enemy.spawn.y, -18)
	enemy.rotation = Vector3.ZERO
	enemy.behavior = enemy.Behavior.EVADE
	enemy._evade_arrived = false
	enemy._plan_failed = false
	enemy.perception.has_last_known = true
	enemy.perception.last_known_position = enemy.global_position + Vector3(0, 0, -6)
	enemy._path = PackedVector3Array([enemy.global_position + Vector3(0, 0, 2)])
	enemy._index = 0
	var start: Vector3 = enemy.global_position
	enemy._walk(enemy.flee_speed, DT)
	enemy._watch_evidence()
	check(enemy.global_position.is_equal_approx(start), "rearward route turns before translation")
	var safe := true
	var gradual := true
	var moved := false
	for i in 150:
		var before: Vector3 = enemy.global_position
		var yaw: float = enemy.global_rotation.y
		enemy._evade_arrived = enemy._walk(enemy.flee_speed, DT) or enemy._evade_arrived
		enemy._watch_evidence()
		var step: Vector3 = enemy.global_position - before
		if step.length() > 0.0001:
			moved = true
			safe = safe and (-enemy.global_basis.z).dot(step.normalized()) > 0.9
		# Arrival may turn to evidence while stationary; travel turns stay bounded.
		if not enemy._evade_arrived:
			gradual = gradual and absf(angle_difference(yaw, enemy.global_rotation.y)) <= deg_to_rad(180.0) * DT + 0.001
		if enemy._evade_arrived:
			break
	check(moved and enemy._evade_arrived, "turning actor completes the retreat route")
	check(safe, "moving EVADE always faces travel, never fast backwards sliding")
	check(gradual, "travel heading turns gradually rather than snapping")
	var evidence: Vector3 = enemy.perception.last_known_position - enemy.global_position
	check((-enemy.global_basis.z).dot(evidence.normalized()) > 0.99, "settled actor can watch remembered evidence")
	game.queue_free()
	await process_frame
	print("ENEMY_HEADING_TEST: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("ENEMY_HEADING_TEST: " + label)
