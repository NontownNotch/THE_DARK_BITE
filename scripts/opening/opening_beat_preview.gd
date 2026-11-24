extends RefCounted
## Debug staging only. A selected beat still owns its usual gameplay checks.

const Flow = preload("res://scripts/opening/opening_flow.gd")


static func arrange(opening, beat: int) -> void:
	if beat == Flow.Beat.STRAGGLER:
		return
	if beat == Flow.Beat.RESCUE:
		opening.rescue.stage_rescue_preview()
		return

	var pose: Transform3D = opening.rescue.stage_regrouped_preview()
	var counter = opening.counter
	if beat > Flow.Beat.SECOND_THREAT:
		counter.stage_counter_preview(beat == Flow.Beat.COUNTER, beat != Flow.Beat.APPROACH)
	var jaguar = counter.jaguar
	var launch: Vector3 = jaguar.launch
	var marks: Node3D = opening.get_node("Bay/Marks")
	var refuge: Vector3 = marks.get_node("Refuge").global_position
	match beat:
		Flow.Beat.APPROACH:
			pose = _face_from(pose, pose.origin, launch)
		Flow.Beat.COUNTER:
			var toward := (launch - pose.origin).slide(Vector3.UP).normalized()
			var distance: float = jaguar.reach_to_mother_root() + opening.mother._body_shape.size.z
			var origin := launch - toward * distance
			pose = _face_from(pose, origin, launch)
		Flow.Beat.SPLASH, Flow.Beat.ESCORT:
			var origin: Vector3 = counter.get_node("Shallows").global_position
			pose = _face_from(pose, origin, launch if beat == Flow.Beat.SPLASH else refuge)
		Flow.Beat.AMBUSH:
			_move_group_to_refuge(opening.rescue.regrouped_juveniles(), refuge)
			pose = _face_from(pose, refuge, marks.get_node("BypassEntrance").global_position)
		Flow.Beat.REUNION:
			opening.escort.stage_at_refuge()
			pose = _face_from(pose, counter.get_node("Shallows").global_position, refuge)
			jaguar.active_in_level = false
			jaguar.hide()
	opening.mother._motor.reset_main_at(pose)
	opening.camera_rig._snap()
	opening.camera_rig.camera.make_current()


static func _face_from(pose: Transform3D, origin: Vector3, target: Vector3) -> Transform3D:
	origin.y = pose.origin.y
	return Transform3D(Basis.looking_at((target - origin).slide(Vector3.UP)), origin)


static func _move_group_to_refuge(juveniles: Array[MeshInstance3D], refuge: Vector3) -> void:
	var center := Vector3.ZERO
	for juvenile in juveniles:
		center += juvenile.global_position
	var offset := refuge - center / juveniles.size()
	offset.y = 0.0
	for juvenile in juveniles:
		juvenile.global_position += offset
		juvenile.get_node("JuvenileVisual").show_alarm(false)
