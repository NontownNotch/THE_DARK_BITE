extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Shoal = preload("res://scripts/guard_loop/juvenile_shoal.gd")
const JuvenileGroup = preload("res://scripts/guard_loop/juvenile_group.gd")
const DT := 1.0 / 60.0
const SCENARIO_FRAMES := 850

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	if change_scene_to_file(SCENE) != OK:
		quit(1)
		return
	await scene_changed
	var guard = current_scene
	var group: JuvenileGroup = guard.juvenile_group
	guard.set_physics_process(false)
	await physics_frame
	await physics_frame
	for scenario in ["resting peer", "head-on crossing", "occupied goal"]:
		_run_scenario(guard, group, scenario)
	print("JUVENILE_PEER cases=3 failures=", _failures)
	quit(int(_failures > 0))


func _run_scenario(guard, group: JuvenileGroup, scenario: String) -> void:
	var shoal := group._shoal
	var center := group._travel_center
	var crossing := scenario == "head-on crossing"
	var occupied := scenario == "occupied goal"
	var offsets: Array[Vector3] = [Vector3(-1.7, 0, 0),
		Vector3(1.5, 0, 0) if crossing else Vector3.ZERO,
		Vector3(-1.22, 0, -1.5), Vector3(0, 0, -1.7), Vector3(1.22, 0, -1.5)]
	for index in shoal.members.size():
		var member := shoal.members[index]
		member.body.global_position = center + offsets[index]
		member.body.global_rotation.y = -PI * 0.5 if index == 0 else PI * 0.5
		member.speed = 0.0
		member.state = Shoal.State.REST
		member.remaining = 60.0
		member.offset = offsets[index]
		member.passing_peer = 0
	shoal.members[0].state = Shoal.State.EXPLORE
	shoal.members[0].offset = Vector3.ZERO if occupied else Vector3(1.7, 0, 0)
	if crossing:
		shoal.members[1].state = Shoal.State.EXPLORE
		shoal.members[1].offset = Vector3(-1.7, 0, 0)
	var previous: PackedVector3Array = guard.juvenile_positions()
	var safe := true
	var limit := JuvenileGroup.SWIM_SPEED_LIMIT_MPS
	var radius := group.effective_member_radius()
	for frame in SCENARIO_FRAMES:
		shoal.advance(center, radius, limit, group.swim_accel_mps2, deg_to_rad(group.turn_speed_degrees_per_sec),
			group.member_activity_seconds, group.pause_seconds, DT)
		var points: PackedVector3Array = guard.juvenile_positions()
		var average := Vector3.ZERO
		for point in points:
			average += point
		average /= points.size()
		for index in points.size():
			safe = safe and points[index].distance_to(previous[index]) <= limit * DT + 0.00002
			safe = safe and points[index].distance_to(average) <= radius + 0.00002
			for other in range(index + 1, points.size()):
				var separation := shoal.members[index].shape.radius + shoal.members[other].shape.radius
				safe = safe and points[index].distance_to(points[other]) >= separation - 0.00002
		previous = points
	var passed := (previous[0] - center).x > 0.8
	if occupied:
		passed = shoal.members[0].remaining < 20.0
	elif crossing:
		passed = passed and (previous[1] - center).x < -0.8
	else:
		passed = passed and previous[1].is_equal_approx(center)
	if not safe or not passed:
		_failures += 1
		printerr("FAIL ", scenario, " passed=", passed, " safe=", safe, " final=", previous)
	else:
		print("PASS ", scenario)
