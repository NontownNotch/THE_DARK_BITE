extends RefCounted
## Same per-bone rest correction as P04 verified preview; source assets untouched.
const BUILD_SLICE_USEC := 8000

var errors: PackedStringArray = []
var skeleton: Skeleton3D
var model: Node3D
var player: AnimationPlayer
var missing: PackedStringArray = []
var unsupported: PackedStringArray = []

func compatible_set(source: AnimalAnimationSet) -> AnimalAnimationSet:
	var result := source.duplicate(true) as AnimalAnimationSet
	unsupported = PackedStringArray(result.gait_metadata.get("unsupported_aliases", []))
	# P09 native aliases share one authoring spec; resolve into instance metadata.
	if result.gait_metadata.has("native_clips"):
		result.gait_metadata["clips"] = {}
		for alias in result.clips:
			var native: String = str(result.clips[alias])
			if not result.gait_metadata.native_clips.has(native):
				errors.append("missing native specification " + native)
				continue
			var spec: Dictionary = result.gait_metadata.native_clips[native].duplicate(true)
			if spec.has("surface_pose_from"):
				spec.surface_pose = result.gait_metadata.native_clips[spec.surface_pose_from].surface_pose.duplicate(true)
			result.gait_metadata.clips[str(alias)] = spec
		if result.attack_profile != null:
			result.attack_profile.apply_timing(result.gait_metadata)
	if not result.gait_metadata.get("clips", {}).has("idle_breathe"):
		errors.append("missing compatible base metadata idle_breathe")
		return result
	for alias: String in ["idle_breathe", "start", "stop", "turn_L", "turn_R", "reverse", "low_walk", "high_walk", "burst", "crawl", "float_idle", "swim_slow", "swim_fast", "swim_turn_L", "swim_turn_R", "dive_enter", "dive_loop", "surface", "bank_enter", "bank_exit", "death", "hurt_L", "hurt_R"]:
		if not result.clips.has(StringName(alias)):
			result.clips[StringName(alias)] = &"MISSING"
			if not alias in unsupported:
				missing.append(alias)
	for alias in result.clips:
		if not result.gait_metadata.clips.has(str(alias)):
			result.gait_metadata.clips[str(alias)] = result.gait_metadata.clips.idle_breathe.duplicate(true)
			if not str(alias) in missing and not str(alias) in unsupported:
				missing.append(str(alias))
	return result

func has_clip(alias: StringName) -> bool:
	return player != null and player.has_animation(alias) and not str(alias) in missing and not str(alias) in unsupported

func find_type(node: Node, type: String) -> Node:
	if node.is_class(type):
		return node
	for child in node.get_children():
		var found := find_type(child, type)
		if found:
			return found
	return null

func build(visual: Node3D, set_resource: AnimalAnimationSet, rig: AnimalRigMap = null,
		prepared_clips: AnimationLibrary = null) -> bool:
	for step: Callable in _build_steps(visual, set_resource, rig, prepared_clips):
		step.call()
	return errors.is_empty()


func build_staged(visual: Node3D, set_resource: AnimalAnimationSet, rig: AnimalRigMap,
		prepared_clips: AnimationLibrary = null) -> bool:
	var frame_deadline := Time.get_ticks_usec() + BUILD_SLICE_USEC
	for step: Callable in _build_steps(visual, set_resource, rig, prepared_clips):
		if Time.get_ticks_usec() >= frame_deadline:
			await visual.get_tree().process_frame
			frame_deadline = Time.get_ticks_usec() + BUILD_SLICE_USEC
		step.call()
	return errors.is_empty()


func _build_steps(visual: Node3D, set_resource: AnimalAnimationSet, rig: AnimalRigMap,
		prepared_clips: AnimationLibrary) -> Array[Callable]:
	var metadata := set_resource.gait_metadata
	var model_scene: PackedScene = metadata.model if metadata.model is PackedScene else load("res://" + str(metadata.model))
	model = model_scene.instantiate()
	visual.add_child(model)
	skeleton = find_type(model, "Skeleton3D") as Skeleton3D
	for node in model.find_children("*", "AnimationPlayer", true, false):
		(node as AnimationPlayer).stop()
		(node as AnimationPlayer).active = false
	player = AnimationPlayer.new()
	model.add_child(player)
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	if prepared_clips != null:
		player.add_animation_library(&"", prepared_clips)
		return []
	var library := AnimationLibrary.new()
	var builder = load(metadata.clip_builder).new() if metadata.has("clip_builder") else null
	var native_player := find_type(model, "AnimationPlayer") as AnimationPlayer
	var steps: Array[Callable] = []
	for alias: StringName in set_resource.clips:
		steps.append(_add_clip.bind(alias, set_resource, rig, library, builder, native_player))
	steps.append(_finish_library.bind(metadata, library))
	return steps


func _add_clip(alias: StringName, set_resource: AnimalAnimationSet, rig: AnimalRigMap,
		library: AnimationLibrary, builder, native_player: AnimationPlayer) -> void:
	var metadata := set_resource.gait_metadata
	var spec: Dictionary = metadata.clips[String(alias)]
	var version: String = spec.get("output_version", metadata.output_version)
	var path := "res://assets/models/animals/animations/p04/%s_%s_%s.glb" % [metadata.role, alias, version]
	if spec.has("source_path"):
		path = "res://" + str(spec.source_path)
	if str(alias) in unsupported:
		return # Compatibility graph node only; cannot be requested or advertised.
	if builder != null and not str(alias) in missing:
		var built: Animation = builder.build(model, skeleton, native_player, rig, set_resource.clips[alias], spec)
		if built != null:
			library.add_animation(alias, built)
			return
	if str(alias) in missing or not ResourceLoader.exists(path):
		if not str(alias) in missing:
			missing.append(str(alias))
		push_warning("P06 missing usable mapping/metadata/clip %s; compatible rest fallback, action unavailable" % path)
		return
	var source := (load(path) as PackedScene).instantiate()
	var source_player := find_type(source, "AnimationPlayer") as AnimationPlayer
	var source_skeleton := find_type(source, "Skeleton3D") as Skeleton3D
	var clip: Animation
	for name in source_player.get_animation_list():
		if name != "RESET":
			clip = source_player.get_animation(name).duplicate(true)
	for track in range(clip.get_track_count() - 1, -1, -1):
		var old := clip.track_get_path(track)
		if old.get_subname_count() != 1 or skeleton.find_bone(old.get_subname(0)) < 0:
			clip.remove_track(track)
			continue
		var bone := old.get_subname(0)
		var correction := skeleton.get_bone_rest(skeleton.find_bone(bone)).affine_inverse() * source_skeleton.get_bone_rest(source_skeleton.find_bone(bone))
		for key in clip.track_get_key_count(track):
			var value: Variant = clip.track_get_key_value(track, key)
			if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
				clip.track_set_key_value(track, key, correction * (value as Vector3))
			elif clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
				clip.track_set_key_value(track, key, correction.basis.get_rotation_quaternion() * (value as Quaternion))
		clip.track_set_path(track, NodePath(str(model.get_path_to(skeleton)) + ":" + str(bone)))
	clip.loop_mode = Animation.LOOP_LINEAR if spec.loop else Animation.LOOP_NONE
	library.add_animation(alias, clip)
	source.free()


func _finish_library(metadata: Dictionary, library: AnimationLibrary) -> void:
	# Per-instance rest pose fallback, never substitute an attack and claim it valid.
	for alias in missing + unsupported:
		var fallback := Animation.new()
		fallback.length = float(metadata.clips[alias].duration_s)
		for bone in skeleton.get_bone_count():
			var path := NodePath(str(model.get_path_to(skeleton)) + ":" + skeleton.get_bone_name(bone))
			var rest := skeleton.get_bone_rest(bone)
			var track := fallback.add_track(Animation.TYPE_ROTATION_3D)
			fallback.track_set_path(track, path)
			fallback.track_insert_key(track, 0, rest.basis.get_rotation_quaternion())
			track = fallback.add_track(Animation.TYPE_POSITION_3D)
			fallback.track_set_path(track, path)
			fallback.track_insert_key(track, 0, rest.origin)
		library.add_animation(alias, fallback)
	player.add_animation_library(&"", library)
