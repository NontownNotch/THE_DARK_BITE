extends RefCounted
## Authored side approaches share the lead's model and swim/land speeds.

const Tegu = preload("res://scripts/opening/opening_tegu.gd")

class Flank:
	var actor: Tegu
	var points: Array[Marker3D] = []
	var water_entry := 0
	var next_point := 1
	var alarmed := false

var members: Array[Flank] = []
var _rescue: Node3D


func bind(rescue: Node3D, routes: Node3D, lead: Tegu, combat: Node, mother: Node3D,
		staged := false) -> AnimationLibrary:
	_rescue = rescue
	var prepared_clips: AnimationLibrary
	for route in routes.get_children():
		var flank := Flank.new()
		flank.points.assign(route.get_children())
		var entry := route.get_node_or_null("WaterEntry")
		flank.water_entry = entry.get_index() if entry != null else 0
		flank.actor = lead.duplicate(Node.DUPLICATE_SCRIPTS) as Tegu
		flank.actor.name = StringName("Tegu%s" % route.name)
		flank.actor.get_node("Hurtbox").free()
		rescue.add_child(flank.actor)
		flank.actor.global_transform = flank.points[0].global_transform
		prepared_clips = await flank.actor.bind(combat, mother, prepared_clips, staged)
		members.append(flank)
	return prepared_clips


func reset() -> void:
	for flank in members:
		flank.actor.reset_encounter()
		flank.actor.hide()
		flank.next_point = 1
		flank.alarmed = false


func show_approach() -> void:
	for flank in members:
		flank.actor.show()


func stage_at_pressure() -> void:
	for flank in members:
		var point := flank.points[-1].global_position
		flank.actor.show()
		flank.actor.global_position = point
		flank.actor.swim_to(point, _rescue.dropout.global_position, 0.0)
		flank.actor.hold(0.0)
		flank.next_point = flank.points.size()
		_report_alarm(flank, true)


func advance_approach(delta: float, alarm_started: bool) -> void:
	for flank in members:
		if not flank.actor.visible:
			continue
		if flank.next_point < flank.points.size():
			var point := flank.points[flank.next_point].global_position
			var arrived := flank.actor.swim_to(point, _rescue.dropout.global_position, delta) if flank.next_point > flank.water_entry \
				else flank.actor.approach(point, delta)
			flank.next_point += int(arrived)
		else:
			flank.actor.hold(delta)
		if alarm_started and flank.next_point > flank.water_entry:
			_report_alarm(flank, true)


func is_ready() -> bool:
	for flank in members:
		if flank.next_point < flank.points.size():
			return false
	return true


func begin_withdrawal() -> void:
	for flank in members:
		flank.next_point = flank.points.size() - 2


func advance_withdrawal(delta: float, origin: Vector3, alarm_distance_m: float) -> bool:
	var all_exited := true
	for flank in members:
		if flank.next_point >= 0:
			var point := flank.points[flank.next_point].global_position
			if flank.actor.retreat(point, delta, flank.next_point >= flank.water_entry):
				flank.next_point -= 1
		if flank.next_point < 0 and (flank.actor.global_position - origin).slide(Vector3.UP).length() > alarm_distance_m:
			_report_alarm(flank, false)
			flank.actor.hide()
		else:
			all_exited = false
	return all_exited


func _report_alarm(flank: Flank, active: bool) -> void:
	if flank.alarmed == active:
		return
	var edge := "approach" if active else "exit"
	var id := StringName("whitewood/flank/%s/%s" % [flank.actor.name, edge])
	if _rescue.report_tegu_alarm(flank.actor, id, active):
		flank.alarmed = active
