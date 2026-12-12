extends RefCounted
## Derives local skeletal clips from the existing skin. No method or world-root tracks.
const SAMPLES := 48

func build(model: Node3D, skeleton: Skeleton3D, player: AnimationPlayer, rig: AnimalRigMap, alias: StringName, spec: Dictionary) -> Animation:
	if not player.has_animation(spec.source_clip):
		return null
	var source := player.get_animation(spec.source_clip)
	var idle := player.get_animation(&"Armature|idle")
	var clip := Animation.new()
	clip.length = spec.duration_s
	clip.loop_mode = Animation.LOOP_LINEAR if spec.loop else Animation.LOOP_NONE
	var local_axes: Dictionary = {}
	var model_from_skeleton := model.global_basis.inverse() * skeleton.global_basis
	for semantic in rig.bones:
		var bone := skeleton.find_bone(rig.bones[semantic])
		if bone >= 0:
			local_axes[rig.bones[semantic]] = (model_from_skeleton * skeleton.get_bone_global_rest(bone).basis).orthonormalized().inverse()
	var idle_tracks: Dictionary = {}
	for index in idle.get_track_count():
		idle_tracks[idle.track_get_path(index)] = index
	var key_times := PackedFloat64Array()
	var source_times := PackedFloat64Array()
	var walk_weights := PackedFloat64Array()
	for sample in range(SAMPLES + 1):
		var phase := float(sample) / SAMPLES
		var cycle := 0.0 if spec.loop and sample == SAMPLES else phase
		key_times.append(phase * clip.length)
		source_times.append(_source_phase(alias, cycle) * source.length)
		walk_weights.append(_walk_weight(alias, cycle))
	var skeleton_path := str(model.get_path_to(skeleton))
	for index in source.get_track_count():
		var path := source.track_get_path(index)
		var type := source.track_get_type(index)
		if path.get_subname_count() != 1 or skeleton.find_bone(path.get_subname(0)) < 0:
			continue
		if type not in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D]:
			continue
		var bone := path.get_subname(0)
		var track := clip.add_track(type)
		clip.track_set_path(track, NodePath(skeleton_path + ":" + str(bone)))
		var idle_track: int = idle_tracks.get(path, -1)
		# Rotation and translation can share a path but need their own idle track.
		if idle_track >= 0 and idle.track_get_type(idle_track) != type:
			idle_track = idle.find_track(path, type)
		var idle_position := Vector3.ZERO
		var idle_rotation := Quaternion.IDENTITY
		if idle_track >= 0:
			if type == Animation.TYPE_POSITION_3D:
				idle_position = idle.position_track_interpolate(idle_track, 0)
			elif type == Animation.TYPE_ROTATION_3D:
				idle_rotation = idle.rotation_track_interpolate(idle_track, 0)
		var has_local_axes := local_axes.has(bone)
		var semantic: StringName = rig.bones.find_key(bone) if has_local_axes else &""
		var axes: Basis = local_axes.get(bone, Basis.IDENTITY)
		for sample in range(SAMPLES + 1):
			var phase := float(sample) / SAMPLES
			var cycle := 0.0 if spec.loop and sample == SAMPLES else phase
			var source_time := source_times[sample]
			var blend := walk_weights[sample]
			match type:
				Animation.TYPE_POSITION_3D:
					var position := source.position_track_interpolate(index, source_time)
					if idle_track >= 0:
						position = idle_position.lerp(position, blend)
					clip.track_insert_key(track, key_times[sample], position)
				Animation.TYPE_ROTATION_3D:
					var pose := source.rotation_track_interpolate(index, source_time)
					if idle_track >= 0:
						pose = idle_rotation.slerp(pose, blend)
					if has_local_axes:
						var angles := _angles(alias, cycle, semantic, spec)
						pose = pose * Quaternion(axes * Vector3.UP, angles.y) * Quaternion(axes * Vector3.RIGHT, angles.x) * Quaternion(axes * Vector3.BACK, angles.z)
					clip.track_insert_key(track, key_times[sample], pose.normalized())
				Animation.TYPE_SCALE_3D:
					clip.track_insert_key(track, key_times[sample], source.scale_track_interpolate(index, source_time))
	return clip

func _source_phase(alias: StringName, phase: float) -> float:
	match alias:
		&"reverse": return 1 - phase
		&"idle", &"walk", &"quick_walk", &"run", &"crawl", &"wade", &"turn_L", &"turn_R": return phase
		&"start": return 0.5 + phase * 0.5
		&"bank_enter", &"bank_exit", &"stop": return phase * 0.5
	return 0.0

func _walk_weight(alias: StringName, phase: float) -> float:
	match alias:
		&"start": return smoothstep(0, 1, phase)
		&"stop": return 1 - smoothstep(0, 1, phase)
		&"bank_enter", &"bank_exit": return sin(PI * phase)
		&"turn_L", &"turn_R": return 0.35
		&"wade": return 0.75
		&"float_idle", &"swim", &"swim_turn_L", &"swim_turn_R", &"swim_lunge_short": return 0.0
	return 1.0

func _angles(alias: StringName, phase: float, bone: StringName, spec: Dictionary) -> Vector3:
	var cycle := TAU * phase
	var pulse := sin(PI * phase)
	var tail := str(bone).begins_with("tail_")
	var spine := bone in [&"spine_01", &"chest"]
	var fore := str(bone).begins_with("upperarm")
	var hind := str(bone).begins_with("thigh")
	var head := bone in [&"neck_01", &"neck_02", &"neck_03", &"head"]
	var side := -1.0 if str(bone).ends_with(".L") else 1.0
	var tail_delay := float(str(bone).get_slice("_", 1)) * 0.55 if tail else 0.0
	match alias:
		&"run":
			if spine or tail: return Vector3(0, sin(cycle - tail_delay) * 0.13, 0)
			if fore or hind: return Vector3(sin(cycle + side * PI / 2) * (0.13 if fore else -0.13), 0, 0)
		&"turn_L", &"turn_R":
			var direction := 1.0 if alias == &"turn_L" else -1.0
			if spine or head or tail: return Vector3(0, direction * (0.09 + 0.035 * sin(cycle - tail_delay)), 0)
		&"crawl", &"wade":
			if spine or head: return Vector3(-0.075 if alias == &"crawl" else 0.055, 0, 0)
		&"alert", &"freeze":
			if head: return Vector3(0.17 * (1.0 if alias == &"alert" else pulse), sin(cycle) * 0.045, 0)
		&"tongue_flick":
			if bone == &"jaw": return Vector3(-0.13 * pulse, 0, 0)
			if str(bone).begins_with("tongue"): return Vector3(0.4 * pulse * (0.8 + sin(cycle * 3) * 0.2), 0, 0)
		&"swim_lunge_short":
			# One action phase starts and ends in a compatible paddling pose.
			return _angles(&"swim", phase, bone, spec) + _angles(&"lunge_short", phase, bone, spec)
		&"bite", &"lunge_short":
			var open_end := float(spec.get("charge_s", spec.duration_s * 0.23)) / float(spec.duration_s)
			var close_end := float(spec.get("close_s", spec.duration_s * 0.40)) / float(spec.duration_s)
			var jaw := smoothstep(0, open_end, phase) * (1 - smoothstep(open_end, close_end, phase))
			if bone == &"jaw": return Vector3(-0.57 * jaw, 0, 0)
			if head or spine: return Vector3(0.14 * jaw - 0.10 * pulse, 0, 0)
		&"hurt_L", &"hurt_R":
			if spine or head or tail: return Vector3(-0.12 * pulse, pulse * (0.22 if alias == &"hurt_L" else -0.22), 0)
		&"death":
			var collapse := smoothstep(0, 0.7, phase)
			if bone == &"pelvis": return Vector3(0, 0, 0.68 * collapse)
			if head or spine or fore or hind: return Vector3(-0.20 * collapse, 0, 0)
		&"struggle":
			if spine or head or tail: return Vector3(0.09 * sin(2 * cycle), 0.22 * sin(cycle - tail_delay), 0)
			if fore or hind: return Vector3(0.18 * side * sin(cycle), 0, 0)
		&"float_idle", &"swim", &"swim_turn_L", &"swim_turn_R":
			var water: Dictionary = spec.surface_pose
			var amplitude := 0.2 if alias != &"float_idle" else 0.035
			var bias := 0.10 if alias == &"swim_turn_L" else (-0.10 if alias == &"swim_turn_R" else 0.0)
			if tail or spine:
				return Vector3(0, bias + sin(cycle - tail_delay) * amplitude, 0)
			if head:
				# Lift from the neck base and counter the stroke at the head.
				var joint := 0 if bone == &"neck_01" else (1 if bone == &"neck_02" else 2)
				var pitch: Vector3 = water.pitch_rad
				var bob: Vector3 = water.stroke_pitch_rad
				var yaw: Vector3 = water.turn_yaw_rad
				return Vector3(pitch[joint] + sin(cycle) * bob[joint], signf(bias) * yaw[joint], 0)
			if fore or hind:
				var drive := amplitude + float(water.outer_stroke_rad) * side * signf(bias)
				return Vector3(0.28 + drive * side * sin(cycle + (0.0 if fore else PI)), 0, -side * 0.18)
		&"bank_enter", &"bank_exit":
			if spine or head: return Vector3(pulse * (0.16 if alias == &"bank_exit" else -0.10), 0, 0)
	return Vector3.ZERO
