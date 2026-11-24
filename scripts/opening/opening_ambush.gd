extends Node3D
## Beat 8 owns the search route and the live-exit outcome.

const Flow = preload("res://scripts/opening/opening_flow.gd")
const StealthHealth = preload("res://scripts/level01/jaguar_stealth_health.gd")
const RefugeThreat = preload("res://scripts/opening/opening_refuge_threat.gd")
const MotherEncounter = preload("res://scripts/opening/opening_jaguar_encounter.gd")
const MOTHER_STRUCK := "mother_struck"

@export_range(0.0, 1.0) var refuge_approach_speed_ratio := 0.7

@onready var _mouth: Marker3D = $"../Bay/Marks/CaveMainMouth"
@onready var _cave_center: Marker3D = $"../Bay/Marks/CaveCenter"
@onready var _search: Node3D = $Search
@onready var _coast: Path3D = $"../Bay/Routes/Coast"
@onready var _bypass: Path3D = $"../Bay/Routes/MudBypass"
@onready var _downstream: Path3D = $"../Bay/Routes/Downstream"

var _opening
var _jaguar
var _mother: Node3D
var _joining_search := false
var _search_index := 0
var _look_elapsed := 0.0
var _coast_route: PackedVector3Array
var _bay_route: PackedVector3Array
var _refuge_return: PackedVector3Array
var _bay_index := -1
var _entered_cave_from_east := false
var _returned_through_cave := false
var _hit_id := 0
var _withdrawing := false
var _retreat_index := 0
var _exit_route: PackedVector3Array
var refuge_threat := RefugeThreat.new()
var mother_encounter := MotherEncounter.new()


func bind(opening) -> void:
	_opening = opening
	_mother = opening.mother
	_jaguar = opening.counter.jaguar
	add_child(refuge_threat)
	refuge_threat.bind(opening, _jaguar)
	_jaguar.receiver.accepted_hit.connect(_on_mother_struck)
	var launch: Vector3 = _jaguar.launch
	for index in _coast.curve.point_count:
		var point := _waterline(_coast.to_global(_coast.curve.get_point_position(index)))
		_coast_route.append(point)
		if point.z >= launch.z:
			_bay_route.append(point)
	# The first downstream waypoint past the refuge is on the playable side of the wall.
	_bay_route.append(_waterline(_downstream.to_global(_downstream.curve.get_point_position(1))))
	add_child(mother_encounter)
	mother_encounter.bind(_jaguar, _mother, opening.water, _bay_route)
	mother_encounter.resumed_bay_routine.connect(_resume_refuge_approach)


func reset() -> void:
	refuge_threat.reset()
	mother_encounter.reset()
	_jaguar.ambush_contact = Callable()
	_joining_search = false
	_search_index = 0
	_look_elapsed = 0.0
	_bay_index = -1
	_entered_cave_from_east = false
	_returned_through_cave = false
	_hit_id = 0
	_withdrawing = false
	_retreat_index = 0
	_exit_route.clear()
	_refuge_return.clear()


func advance(delta: float, lookback := false) -> void:
	if _opening.flow.beat != Flow.Beat.AMBUSH or not _jaguar.active_in_level:
		return
	if _hit_id != 0:
		_withdraw(delta)
		return
	if not _jaguar.ambush_contact.is_valid():
		_jaguar.ambush_contact = _receive_contact
		_joining_search = _jaguar.global_position.z > _mouth.global_position.z
	if _opening.escort.at_bypass_controls:
		_update_mother_detour()
	var senses = _jaguar.senses
	var now: float = _opening.noise.current_time()
	if senses.visual_interference > 0.0 or senses.reason == "visual_interference":
		refuge_threat.interrupt()
		_jaguar.watch_escort(_mouth.global_position, delta, now, false)
		return
	_jaguar.finish_splash_glance()
	_jaguar.observe_bay_mother(delta, now)
	if not lookback and _opening.escort.at_bypass_controls:
		if senses.target_confirmed:
			refuge_threat.interrupt()
		if mother_encounter.advance_bay(delta, now):
			return
	if not refuge_threat.pouncing:
		_jaguar.attack.advance(delta, _jaguar, [], false)
	if lookback:
		_move_to(_waterline(_mouth.global_position + Vector3.FORWARD * _jaguar.body_radius), delta)
	elif senses.target_confirmed:
		_jaguar.inspect_bay(senses.last_seen_position, delta)
	elif not _refuge_return.is_empty():
		if _move_to(_refuge_return[0], delta):
			_refuge_return.remove_at(0)
	elif _bay_index >= 0:
		_advance_toward_refuge(delta)
	elif _joining_search:
		_joining_search = not _move_to(_waterline(_mouth.global_position), delta)
	else:
		_search_bay(delta)


func _update_mother_detour() -> void:
	var position := _mother.global_position
	if _bay_index < 0:
		var inside := _bypass.to_global(_bypass.curve.get_point_position(1))
		if position.x < inside.x or position.z < _bay_route[-2].z:
			return
		_start_refuge_approach()
	var east_of_center := position.x > _cave_center.global_position.x
	if _opening.cave_cue.visible:
		_entered_cave_from_east = _entered_cave_from_east or east_of_center
	elif _entered_cave_from_east:
		_returned_through_cave = _returned_through_cave or not east_of_center
		_entered_cave_from_east = false


func _start_refuge_approach() -> void:
	_bay_index = _bay_route.size() - 2
	for index in range(_bay_index):
		if _bay_route[index].z >= _jaguar.global_position.z + _jaguar.body_radius:
			_bay_index = index
			return


func _resume_refuge_approach() -> void:
	refuge_threat.restart_pressure()
	_refuge_return = mother_encounter.navigation_to(_bay_route[-2])
	if _refuge_return.is_empty():
		_start_refuge_approach()
	else:
		_bay_index = _bay_route.size() - 1


func _advance_toward_refuge(delta: float) -> void:
	if _bay_index >= _bay_route.size() - 1 and refuge_threat.advance(delta):
		return
	var goal := _bay_route.size() - (1 if _returned_through_cave else 2)
	var speed_ratio := refuge_approach_speed_ratio if _bay_index < _bay_route.size() - 1 else 1.0
	if _bay_index > goal:
		var downstream := _bay_route[-1] - _bay_route[-2]
		_jaguar.inspect_bay(_jaguar.global_position + downstream, delta)
	elif _move_to(_bay_route[_bay_index], delta, speed_ratio):
		_bay_index += 1


func lookback_focus() -> Vector3:
	var eyes: Vector3 = _jaguar.to_global(_jaguar.senses.eye_offset)
	return eyes.lerp(Vector3(_mouth.global_position.x, eyes.y, _mouth.global_position.z), 0.5)


func _search_bay(delta: float) -> void:
	var anchor := _search.get_child(_search_index) as Marker3D
	var destination := _waterline(anchor.global_position)
	if _jaguar.global_position.distance_to(destination) > _jaguar.safe_margin:
		_move_to(destination, delta)
		return
	_jaguar.inspect_bay(anchor.global_position - anchor.global_basis.z, delta)
	_look_elapsed += delta
	if _look_elapsed >= _jaguar.routine.observe_seconds.x:
		_look_elapsed = 0.0
		_search_index = (_search_index + 1) % _search.get_child_count()


func _move_to(destination: Vector3, delta: float, speed_ratio := 1.0) -> bool:
	return _jaguar.travel_on_bay_route(destination, _jaguar.routine.stalk_speed * speed_ratio, &"stalk", delta)


func _waterline(point: Vector3) -> Vector3:
	return Vector3(point.x, _jaguar.launch.y, point.z)


func _receive_contact(data: Dictionary) -> bool:
	if _hit_id != 0 or _opening.flow.expected() != &"jaguar_ambush_hit":
		return false
	var senses = _jaguar.senses
	if senses.visual_interference > 0.0 or senses.reason == "visual_interference":
		return false
	# The mother may have moved during this physics frame. Recheck the actual pose
	# without adding a second tick of confirmation time.
	senses.observe(_jaguar, _mother, 0.0, {"now": _opening.noise.current_time()})
	if senses.target_confirmed or not StealthHealth.is_in_ambush_arc(_jaguar, _mother.global_position):
		return false
	refuge_threat.interrupt()
	mother_encounter.cancel_for_ambush()
	_jaguar.attack.advance(0.0, _jaguar, [], false)
	_hit_id = int(data.attack_id)
	return true


func publish_hit() -> void:
	var flow = _opening.flow
	if _hit_id != 0 and flow.expected() == &"jaguar_ambush_hit":
		flow.report(flow.ticket(), &"jaguar_ambush_hit", StringName("ambush/bite/%d" % _hit_id))


func is_withdrawing() -> bool:
	return _withdrawing and _jaguar.active_in_level


func has_started_withdrawal() -> bool:
	return _withdrawing


func _withdraw(delta: float) -> void:
	if not _withdrawing:
		if not _opening.mother_attack_finished():
			return
		_exit_route = _upstream_exit_path()
		if _exit_route.is_empty():
			return
		_withdrawing = true
	if not _jaguar.travel_on_bay_route(_exit_route[_retreat_index], _jaguar.routine.travel_speed, &"swim", delta):
		return
	_retreat_index += 1
	if _retreat_index < _exit_route.size():
		return
	_jaguar.active_in_level = false
	_jaguar.senses.reset()
	_jaguar.hide()
	refuge_threat.clear_alarm()
	var flow = _opening.flow
	flow.report(flow.ticket(), &"jaguar_exited_alive", &"ambush/upstream_exit")


func _upstream_exit_path() -> PackedVector3Array:
	# Join the closest upstream stretch through the same collision-checked waterway used by the encounter.
	for index in range(_coast_route.size() - 1, -1, -1):
		var point := _coast_route[index]
		if index > 0 and point.z >= _jaguar.global_position.z:
			continue
		var path := mother_encounter.navigation_to(point)
		if path.is_empty():
			continue
		for upstream in range(index - 1, -1, -1):
			path.append(_coast_route[upstream])
		return path
	return PackedVector3Array()


func _on_mother_struck(data: Dictionary) -> void:
	if _opening.flow.beat != Flow.Beat.AMBUSH:
		return
	if _opening._bite_available:
		_opening.bite.show_jaguar_contact(data.world_position, true)
	_opening.feedback.emit_event(MOTHER_STRUCK)


func mother_hit_visible() -> bool:
	if _opening._bite_available:
		return _opening.bite._driver.hurt_over_action
	return _opening.feedback.active_event == MOTHER_STRUCK


func keyboard_hint() -> String:
	if _hit_id != 0:
		return "美洲豹正沿水路游向上游"
	if _opening._jaguar_shot.current:
		return "" if _opening._skip_lookback_requested else "Enter 略过"
	if not _opening.escort.at_bypass_controls:
		return "松开 W · 按 A/D 接管，在开口向东转"
	if _jaguar.senses.target_confirmed:
		return "已被发现 · Q 甩水 · 退到泥岸后再试"
	return "W/S 前后 · A/D 转向 · Space 咬合 · Q 甩水 · 出洞先看豹的朝向"
