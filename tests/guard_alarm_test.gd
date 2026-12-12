extends SceneTree

const SCENE := "res://scenes/guard_loop/main_guard.tscn"
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const Resolver = preload("res://scripts/level01/combat_resolver.gd")

var _guard
var _alarm: Alarm
var _now := 100.0
var _checks := 0
var _failures := 0
var _decisions: Array = []
var _feedback: Array = []
var _audio: Array = []
var _haptics: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check(change_scene_to_file(SCENE) == OK, "load normal guard entry")
	await scene_changed
	_bind_round()
	await _frames()
	await _weak_alarm()
	await _strong_alarm()
	await _preview_and_failure()
	await _preview_strong_huddle()
	await _preview_respite_orbit()
	await _preview_one_sided_approach()
	print("G03 guard alarm: %d/%d passed" % [_checks - _failures, _checks])
	unload_current_scene()
	await process_frame
	quit(0 if _failures == 0 else 1)


func _weak_alarm() -> void:
	var tegu := _source()
	var other_tegu := _source()
	var jaguar := _source()
	_alarm.request_entry(tegu, Alarm.TEGU)
	_alarm.request_entry(other_tegu, Alarm.TEGU)
	await _frames()
	_check(_alarm.source_count(Alarm.TEGU) == 2, "two actual source instances share weak alarm")
	_check(_alarm.can_spawn_tegu() and not _alarm.allows_entry(Alarm.JAGUAR), "weak policy blocks leopard perception")
	_alarm.request_entry(jaguar, Alarm.JAGUAR, false)
	var scattered: PackedVector3Array = _guard.juvenile_positions()
	var original_pose: Transform3D = _guard.mother.global_transform
	var far_pose := original_pose
	far_pose.origin.x += 10.0
	_guard.mother._motor.reset_main_at(far_pose)
	await _frames(540)
	var huddle: PackedVector3Array = _guard.juvenile_positions()
	_check(not _decision_for(jaguar), "weak alarm still denies leopard perception")
	_check(_spread(huddle) < _spread(scattered) - 0.15, "juveniles huddle while weak alarm remains active")
	_check(_center(huddle).distance_to(_center(scattered)) < 0.15, "huddle remains at the alarm site when mother moves away")
	_check(huddle != scattered, "juvenile body positions change during the alarm")
	await _check_huddle_activity(_center(scattered))
	_guard.mother._motor.reset_main_at(original_pose)
	_check_outlines(true)
	_alarm.report_disposition(tegu, Alarm.Disposition.SAFE_RETREAT)
	_alarm.report_disposition(other_tegu, Alarm.Disposition.CIRCLING)
	await _frames()
	_check(_feedback == [[&"alarm_started", &"weak"]] and _alarm.source_count(Alarm.TEGU) == 1,
		"retreat of one and circling of the last do not clear weak")

	var injured_juvenile: Node3D = _guard.map.juvenile_anchors()[0]
	var injured_mother: Node3D = _guard.mother
	_strike(Alarm.TEGU, injured_juvenile)
	_strike(Alarm.JAGUAR, injured_mother)
	var center := _center(_guard.juvenile_positions())
	var original: Transform3D = injured_mother.global_transform
	var far := original
	far.origin.x += 10.0
	_guard.mother._motor.reset_main_at(far)
	_check(_alarm.report_disposition(other_tegu, Alarm.Disposition.LEFT_MAP), "last source leaves the map")
	_check(not _alarm.report_disposition(other_tegu, Alarm.Disposition.DEAD), "repeat end is idempotent")
	await _frames()
	_check(_feedback == [[&"alarm_started", &"weak"], [&"alarm_ended", &"weak"]], "one weak end, no reunion at a distance")
	_check(_health() == [6, 2], "far mother and juvenile group still injured")
	_check_outlines(false)
	_check_respite(8.0)
	_now += 7.99
	_alarm.request_entry(tegu, Alarm.TEGU)
	_alarm.request_entry(jaguar, Alarm.JAGUAR, false)
	await _frames()
	_check(not _decision_for(tegu) and not _decision_for(jaguar), "actual weak respite denies both entry requests")
	_check_respite(0.01)
	_now = 108.0
	_check_open()
	_guard.mother._motor.reset_main_at(original)
	await _frames(5)
	_check(_health() == [9, 3] and _feedback.back() == [&"reunion", &"gentle"],
		"mother returns within actual group range, both pools refill")
	_check(_guard.juvenile_group._shoal.compact and center.distance_to(_center(_guard.juvenile_positions())) < 1.0,
		"nearby group takes the compact approach without teleporting")
	_strike(Alarm.TEGU, injured_juvenile)
	await _frames(5)
	_check(_health() == [9, 2] and _feedback.count([&"reunion", &"gentle"]) == 1, "no repeat healing or gentle event")
	var distance := _center(_guard.juvenile_positions()).slide(Vector3.UP).distance_to(original.origin.slide(Vector3.UP))
	# After a huddle members need time to reach their care formation before it can travel.
	await _frames(300)
	_check(_center(_guard.juvenile_positions()).slide(Vector3.UP).distance_to(original.origin.slide(Vector3.UP)) < distance - 0.05,
		"the compact group actually swims closer to the mother")


func _strong_alarm() -> void:
	for order in [[Alarm.TEGU, Alarm.JAGUAR], [Alarm.JAGUAR, Alarm.TEGU]]:
		var tegu := _source()
		var jaguar := _source()
		for kind in order:
			_alarm.request_entry(tegu if kind == Alarm.TEGU else jaguar, kind)
		await _frames()
		_check(_decision_for(jaguar) and not _decision_for(tegu) and _alarm.species == Alarm.JAGUAR,
			"same-frame leopard wins order %s" % str(order))
		_check(not _alarm.can_spawn_tegu() and not _alarm.allows_entry(Alarm.TEGU),
			"strong blocks lizard spawning and present lizard entry")
		_alarm.request_entry(tegu, Alarm.TEGU)
		await _frames()
		_check(not _decision_for(tegu), "present lizard's request is denied while strong is active")
		if order[0] == Alarm.TEGU:
			_alarm.report_disposition(jaguar, Alarm.Disposition.DEAD)
		else:
			jaguar.queue_free()
		await _frames()
		_check(_alarm.species == &"", "death or scene exit clears last strong source")
		_check_respite(15.0)
		_now += 14.99
		_check_respite(0.01)
		_now += 0.01
		_check_open()
	_check(_feedback.count([&"alarm_started", &"strong"]) == 2
		and _feedback.count([&"alarm_ended", &"strong"]) == 2, "strong events occur once per episode")
	_check(_feedback == _audio and _feedback == _haptics, "audio and haptic channels carry ordered weak/strong/gentle semantics")
	var observer := _source()
	_alarm.request_entry(observer, Alarm.JAGUAR, false)
	await _frames()
	_check(_decision_for(observer) and _alarm.species == &"", "open perception gate does not itself raise strong alarm")


func _preview_and_failure() -> void:
	_tap(KEY_M)
	_tap(KEY_J)
	await _frames()
	var label: Label = _guard.get_node("PlaytestMenu").find_child("AlarmStatus", true, false)
	_check(label.text == "弱警报", "normal menu and keyboard exercise weak authority")
	_tap(KEY_L)
	await _frames()
	_check(label.text.contains("弱警报已解除") and label.text.contains("轻柔团聚"), "retreat displays distinct end and reunion cues")
	_check(_guard.juvenile_group.get("_respite_circle") == true, "weak respite also starts circling when mother is nearby")
	_tap(KEY_U)
	await _frames()
	_check(_alarm.species == &"", "menu contest during respite cannot bypass the gates")
	_now += 8.0
	_tap(KEY_U)
	await _frames()
	_check(label.text == "强警报", "normal menu simultaneously submits both species and shows strong")
	_check(_guard.juvenile_group.get("_respite_circle") != true, "the next alarm cancels the weak-respite circle")
	_tap(KEY_L)
	_strike(Alarm.JAGUAR, _guard.map.juvenile_anchors()[0])
	var before := _feedback.size()
	await _frames()
	_check(not _guard.can_spawn() and not _alarm.can_spawn_tegu() and not _alarm.allows_entry(Alarm.JAGUAR),
		"same-frame lethal hit preempts clear and disables the gates")
	_check(_feedback.size() == before and _health()[1] == 0, "failure cannot emit reunion or heal")
	_check_outlines(false)
	_guard.request_restart()
	await _frames(4)
	_bind_round()
	_check(_alarm.species == &"" and _health() == [9, 3] and _alarm.can_spawn_tegu(), "normal restart resets the whole round")


func _preview_strong_huddle() -> void:
	var scattered: PackedVector3Array = _guard.juvenile_positions()
	_tap(KEY_M)
	_tap(KEY_K)
	await _frames(540)
	var huddle: PackedVector3Array = _guard.juvenile_positions()
	_check(_alarm.species == Alarm.JAGUAR and _spread(huddle) < _spread(scattered) - 0.15,
		"strong alarm from the normal menu also huddles the five juveniles")
	print("Strong huddle center shift=", _center(huddle).distance_to(_center(scattered)), " spread=", _spread(huddle))
	_check(_center(huddle).distance_to(_center(scattered)) < 0.15, "strong alarm huddle stays in the same place")
	await _check_huddle_activity(_center(scattered))


func _preview_respite_orbit() -> void:
	var mother_pose: Transform3D = _guard.mother.global_transform
	var start := _now
	_tap(KEY_L)
	await _frames(5)
	_check(_guard.juvenile_group.get("_respite_circle") == true,
		"nearby mother gets a surrounding group after the menu retreat")
	var starts: PackedVector3Array = _guard.juvenile_positions()
	var body: BoxShape3D = _guard.mother._body_shape
	var offset: Vector3 = _guard.mother._body_shape_offset
	var avoidance = _guard.mother._motor.avoidance
	var head: BoxShape3D = avoidance._head_body.get_child(0).shape
	var hull := AABB(offset - body.size * 0.5, body.size).merge(
		AABB(avoidance._head_offset - head.size * 0.5, head.size))
	var center := mother_pose * hull.get_center()
	var fewest_on_either_side := 5
	var short_respite_sides := Vector2i.ZERO
	for second in range(1, 14):
		_now = start + second
		await _frames(60)
		if second == 7:
			short_respite_sides = _circle_side_counts(mother_pose)
		if second >= 10:
			var sides := _circle_side_counts(mother_pose)
			fewest_on_either_side = mini(fewest_on_either_side, mini(sides.x, sides.y))
	var positions: PackedVector3Array = _guard.juvenile_positions()
	var nearest := INF
	var farthest := 0.0
	var turning := 0
	for index in positions.size():
		var from := (starts[index] - center).slide(Vector3.UP)
		var to := (positions[index] - center).slide(Vector3.UP)
		if absf(from.signed_angle_to(to, Vector3.UP)) > 0.15:
			turning += 1
		nearest = minf(nearest, to.length())
		farthest = maxf(farthest, to.length())
	print("Respite orbit moving around mother=", turning, " radial bounds=", Vector2(nearest, farthest))
	_check(turning >= 3 and farthest < 3.4 and nearest > 2.0,
		"actual juvenile positions follow arcs around the mother without cutting across her")
	print("Ordinary arrival left/right at 7 seconds=", short_respite_sides,
		" minimum on either side at 10-13 seconds=", fewest_on_either_side)
	_check(short_respite_sides.x > 0 and short_respite_sides.y > 0,
		"ordinary arrivals cover both sides within a weak respite window")
	_check(fewest_on_either_side >= 2, "both flanks stay occupied by at least two juveniles")
	var facing := _circle_facing(center)
	print("Respite circle minimum facing dots (body, head-to-pelvis)=", facing)
	_check(facing.x > cos(deg_to_rad(15.0)) and facing.y > cos(deg_to_rad(35.0)),
		"all five bodies and visible heads face the mother while following the arc")

	var turned := mother_pose
	turned.basis = turned.basis.rotated(Vector3.UP, PI / 6.0)
	_guard.mother._motor.reset_main_at(turned)
	_now = start + 14.0
	var anchors: Array[Node3D] = _guard.map.juvenile_anchors()
	var largest_turn := 0.0
	for frame in 60:
		var yaws := anchors.map(func(animal): return animal.global_rotation.y)
		await _frames(1)
		for index in anchors.size():
			largest_turn = maxf(largest_turn, absf(angle_difference(yaws[index], anchors[index].global_rotation.y)))
	var turned_facing := _circle_facing(turned * hull.get_center())
	_check(turned_facing.x > cos(deg_to_rad(15.0)),
		"all juveniles turn inward again when the mother turns")
	var turned_sides := _circle_side_counts(turned)
	_check(turned_sides.x > 0 and turned_sides.y > 0, "turning the mother keeps juveniles on both sides")
	var turn_cap := deg_to_rad(_guard.juvenile_group.turn_speed_degrees_per_sec) / 60.0
	_check(largest_turn > 0.0 and largest_turn <= turn_cap + 0.0001,
		"face tracking still respects the per-frame turn limit")

	var far := mother_pose
	far.origin.x += 10.0
	_guard.mother._motor.reset_main_at(far)
	await _frames(3)
	_check(_guard.juvenile_group.get("_respite_circle") != true, "leaving the group ends the circle")
	_guard.mother._motor.reset_main_at(mother_pose)
	await _frames(3)
	_check(_guard.juvenile_group.get("_respite_circle") == true, "return within the same respite resumes circling")
	_now = start + 15.0
	await _frames(3)
	_check(_guard.juvenile_group.get("_respite_circle") != true, "circling ends on the respite deadline")


func _preview_one_sided_approach() -> void:
	_guard.request_restart()
	await _frames(4)
	_bind_round()
	_tap(KEY_M)
	_tap(KEY_K)
	await _frames(360)
	var mother_pose: Transform3D = _guard.mother.global_transform
	mother_pose.basis = mother_pose.basis.rotated(Vector3.UP, PI * 0.5)
	_guard.mother._motor.reset_main_at(mother_pose)
	var initial := _circle_side_counts(mother_pose)
	_check(maxi(initial.x, initial.y) == 5, "one-sided fixture starts with all five on one flank")
	var start := _now
	_tap(KEY_L)
	for second in range(14):
		_now = start + second
		await _frames(60)
	var sides := _circle_side_counts(mother_pose)
	print("One-sided arrival left/right=", initial, " after respite movement=", sides)
	_check(sides.x >= 2 and sides.y >= 2, "one-sided arrivals distribute across both flanks")


func _circle_side_counts(pose: Transform3D) -> Vector2i:
	var sides := Vector2i.ZERO
	var right := pose.basis.x.slide(Vector3.UP).normalized()
	for position: Vector3 in _guard.juvenile_positions():
		var side := right.dot(position - pose.origin)
		if side < -0.2:
			sides.x += 1
		elif side > 0.2:
			sides.y += 1
	return sides


func _circle_facing(center: Vector3) -> Vector2:
	var closest := Vector2.ONE
	var anchors: Array[Node3D] = _guard.map.juvenile_anchors()
	for index in anchors.size():
		var body := anchors[index]
		var inward := (center - body.global_position).slide(Vector3.UP).normalized()
		var front := -body.global_basis.z.slide(Vector3.UP).normalized()
		closest.x = minf(closest.x, inward.dot(front))
		var skeleton: Skeleton3D = _guard._juvenile_displays[index]._loader.skeleton
		var head := skeleton.get_bone_global_pose(skeleton.find_bone("head")).origin
		var pelvis := skeleton.get_bone_global_pose(skeleton.find_bone("pelvis")).origin
		var muzzle := (skeleton.global_basis * (head - pelvis)).slide(Vector3.UP).normalized()
		closest.y = minf(closest.y, inward.dot(muzzle))
	return closest


func _check_huddle_activity(center: Vector3) -> void:
	var anchors: Array[Node3D] = _guard.map.juvenile_anchors()
	var previous: PackedVector3Array = _guard.juvenile_positions()
	var yaws: Array[float] = []
	var walk_distances := PackedFloat32Array()
	walk_distances.resize(anchors.size())
	for animal in anchors:
		yaws.append(animal.global_rotation.y)
	var turning := {}
	var center_drift := 0.0
	var local_excursion := 0.0
	var members: Array = _guard.juvenile_group._shoal.members
	for sample in 144:
		await _frames(5)
		var positions: PackedVector3Array = _guard.juvenile_positions()
		center_drift = maxf(center_drift, center.distance_to(_center(positions)))
		for index in anchors.size():
			walk_distances[index] += previous[index].distance_to(positions[index])
			local_excursion = maxf(local_excursion, members[index].alarm_home.distance_to(positions[index]))
			if absf(angle_difference(yaws[index], anchors[index].global_rotation.y)) > 0.1:
				turning[index] = true
		previous = positions
	print("Huddle activity ", _alarm.species, " distances=", walk_distances, " turning=", turning.keys(),
		" drift=", center_drift, " local excursion=", local_excursion)
	var all_moved := Array(walk_distances).all(func(distance): return distance > 0.03)
	_check(all_moved and turning.size() == anchors.size(),
		"all five juveniles keep moving and turning independently within the huddle")
	_check(center_drift < 0.15, "local activity never leads the huddle away from the alarm site")
	_check(local_excursion <= _guard.juvenile_group.alarm_wander_radius_m,
		"each juvenile stays within its small part of the huddle")


func _check_outlines(enabled: bool) -> void:
	var outline = _guard.get_node("JuvenileAlarmOutline")
	var forest := _guard.get_node("TerrainRoot/FloodedValleyArt") as Node3D
	var forest_geometry := forest.find_children("*", "GeometryInstance3D", true, false)
	_check(outline.visible == enabled and outline._masks.size() == 5, "one silhouette target per juvenile")
	for index in 5:
		var mode := SubViewport.UPDATE_ALWAYS if outline._outlines[index].visible else SubViewport.UPDATE_DISABLED
		var camera: Camera3D = outline._cameras[index]
		var display: Node3D = _guard._juvenile_displays[index]
		var meshes := display.find_children("*", "MeshInstance3D", true, false)
		var skinned := meshes.any(func(mesh: MeshInstance3D):
			return mesh.skin != null and (mesh.layers & camera.cull_mask) != 0)
		_check(outline._masks[index].render_target_update_mode == mode and skinned
			and bool(outline._selected[index]) == enabled,
			"outline %d uses live skinned geometry and tracks alarm state" % index)
		if enabled:
			_check(not forest_geometry.any(func(part: GeometryInstance3D):
				return (part.layers & camera.cull_mask) != 0),
				"outline %d excludes forest geometry" % index)


func _check_respite(expected: float) -> void:
	_check(is_equal_approx(_alarm.respite_remaining(), expected) and not _alarm.can_spawn_tegu()
		and not _alarm.allows_entry(Alarm.TEGU) and not _alarm.allows_entry(Alarm.JAGUAR),
		"all three gates closed with %.2f seconds left" % expected)


func _check_open() -> void:
	_check(_alarm.respite_remaining() == 0.0 and _alarm.can_spawn_tegu()
		and _alarm.allows_entry(Alarm.TEGU) and _alarm.allows_entry(Alarm.JAGUAR), "all three gates reopen on the deadline")


func _bind_round() -> void:
	_guard = current_scene
	_guard.juvenile_group._rng.seed = 314159
	_alarm = _guard.alarm
	_alarm.clock = func(): return _now
	_alarm.entry_resolved.connect(func(source, _kind, _raises, allowed): _decisions.append([source.get_instance_id(), allowed]))
	_guard.feedback.guard_event_reported.connect(func(event, quality): _feedback.append([event, quality]))
	_guard.feedback.guard_audio_requested.connect(func(event, quality): _audio.append([event, quality]))
	_guard.feedback.guard_haptic_requested.connect(func(event, quality): _haptics.append([event, quality]))


func _source() -> Node3D:
	var actor := Node3D.new()
	_guard.add_child(actor)
	return actor


func _strike(species: StringName, animal: Node3D) -> void:
	var actor := _source()
	var resolver := Resolver.new()
	actor.add_child(resolver)
	_guard.life.register_attacker(actor, resolver, species)
	var receiver: Node3D = _guard.life.receiver_for(animal)
	actor.global_position = receiver.global_position + Vector3.BACK * resolver.attack_radius * 0.5
	resolver.request_attack()
	resolver.advance(resolver.windup_seconds, actor, [receiver])
	actor.queue_free()


func _health() -> Array[int]:
	return [_guard.life.receiver_for(_guard.mother).health.hp,
		_guard.life.receiver_for(_guard.map.juvenile_anchors()[0]).health.hp]


func _decision_for(source: Node3D) -> bool:
	for index in range(_decisions.size() - 1, -1, -1):
		if _decisions[index][0] == source.get_instance_id():
			return _decisions[index][1]
	return false


func _center(positions: PackedVector3Array) -> Vector3:
	var center := Vector3.ZERO
	for point in positions:
		center += point
	return center / positions.size()


func _spread(positions: PackedVector3Array) -> float:
	var center := _center(positions)
	var sum := 0.0
	for point in positions:
		sum += point.distance_to(center)
	return sum / positions.size()


func _frames(count := 3) -> void:
	for index in count:
		await physics_frame


func _tap(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	var release := event.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)
	Input.flush_buffered_events()


func _check(condition: bool, description: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL ", description)
