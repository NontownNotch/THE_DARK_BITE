extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Shoal = preload("res://scripts/guard_loop/juvenile_shoal.gd")
const DT := 1.0 / 30.0
const MOTHER_STOPS := [Vector3(23.5, 0.0, -16.0), Vector3(16.5, 0.0, -45.0)]

class Reach:
	var samples := 0
	var compact := 0
	var mixed := 0
	var reshaped := 0

var _failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	for seed_value in [314159, 17]:
		if change_scene_to_file(SCENE) != OK:
			quit(1)
			return
		await scene_changed
		await _replay(seed_value)
	print("JUVENILE_ROAMING replays=2 failures=", _failures)
	quit(int(_failures > 0))


func _replay(seed_value: int) -> void:
	var guard = current_scene
	var group = guard.juvenile_group
	guard.set_physics_process(false)
	group._rng.seed = seed_value
	await physics_frame
	await physics_frame
	var east := Reach.new()
	var downstream := Reach.new()
	var prior: PackedVector3Array = guard.juvenile_positions()
	var saw_compact := false
	var reopened := false
	var safe := true
	var mother_on_path := true
	var initial_gap := 0.0
	var recent_gap := 0.0
	var near_checks := 0
	for tick in 27000:
		if tick in [1800, 12600]:
			# Place the mother at deterministic stops on the real waterway.
			var stop: Vector3 = MOTHER_STOPS[near_checks]
			stop.y = guard.mother.global_position.y
			guard.mother.global_position = stop
			mother_on_path = mother_on_path and guard.map.surface_at(stop).get("medium") == &"water"
			initial_gap = _gap(group._center(), stop)
			recent_gap = 0.0
		group.advance(DT)
		var points: PackedVector3Array = guard.juvenile_positions()
		var center: Vector3 = group._travel_center
		var compact: bool = group._shoal.compact
		saw_compact = saw_compact or compact
		reopened = reopened or (saw_compact and not compact and center.z < -30.0)
		if tick % 30 == 0:
			for point in points:
				safe = safe and guard.map.surface_at(point).get("medium") == &"water"
			if center.z < -30.0:
				_sample(downstream, group._shoal, points, prior)
			elif center.x > 10.0 and center.z < -10.0:
				_sample(east, group._shoal, points, prior)
			prior = points
			if tick >= (10800 if near_checks == 0 else 25200):
				recent_gap += _gap(group._center(), guard.mother.global_position)
		if tick in [12599, 26999]:
			var mean_gap := recent_gap / 60.0
			print("MOTHER seed=", seed_value, " stop=", near_checks, " start_gap=", initial_gap, " last_minute_mean=", mean_gap)
			if initial_gap < 15.0 or mean_gap > 8.0 or mean_gap >= initial_gap * 0.5:
				_failures += 1
				printerr("FAIL shoal does not approach and linger near the mother")
			near_checks += 1
		if tick % 1024 == 0:
			await physics_frame
	_check_reach(seed_value, "eastern channel", east)
	_check_reach(seed_value, "downstream", downstream)
	if not safe or not reopened or not mother_on_path:
		_failures += 1
		printerr("FAIL seed=", seed_value, " in_water=", safe, " narrowed_and_reopened=", reopened,
			" mother_stops_in_water=", mother_on_path)


func _gap(group_center: Vector3, mother: Vector3) -> float:
	return (group_center - mother).slide(Vector3.UP).length()


func _sample(reach: Reach, shoal: Shoal, points: PackedVector3Array, prior: PackedVector3Array) -> void:
	reach.samples += 1
	if shoal.compact:
		reach.compact += 1
		return
	var rested := false
	var swam := false
	var changed := false
	for index in points.size():
		var motion := points[index] - prior[index]
		rested = rested or (shoal.members[index].state == Shoal.State.REST and motion.length() < 0.02)
		swam = swam or motion.length() > 0.10
		for peer in range(index + 1, points.size()):
			var prior_gap := prior[index].distance_to(prior[peer])
			changed = changed or absf(points[index].distance_to(points[peer]) - prior_gap) > 0.10
	reach.mixed += int(rested and swam)
	reach.reshaped += int(changed)


func _check_reach(seed_value: int, location: String, reach: Reach) -> void:
	print("REACH seed=", seed_value, " ", location, " samples=", reach.samples,
		" compact=", reach.compact, " mixed=", reach.mixed, " reshaped=", reach.reshaped)
	# Following the mother can take the group through longer narrow stretches.
	# Check for recurring free activity in each reach.
	if reach.mixed < 15 or reach.reshaped < 30:
		_failures += 1
		printerr("FAIL independent movement in ", location)
