extends RefCounted
## Same per-bone rest correction as P04 verified preview; source assets untouched.
var errors: PackedStringArray = []
var skeleton: Skeleton3D
var model: Node3D
var player: AnimationPlayer

func find_type(node: Node, type: String) -> Node:
	if node.is_class(type):
		return node
	for child in node.get_children():
		var found := find_type(child, type)
		if found:
			return found
	return null

func build(visual: Node3D, set_resource: AnimalAnimationSet) -> bool:
	var metadata := set_resource.gait_metadata
	model = (load("res://" + str(metadata.model)) as PackedScene).instantiate()
	visual.add_child(model)
	skeleton = find_type(model, "Skeleton3D") as Skeleton3D
	for node in model.find_children("*", "AnimationPlayer", true, false):
		(node as AnimationPlayer).stop()
		(node as AnimationPlayer).active = false
	player = AnimationPlayer.new()
	model.add_child(player)
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var library := AnimationLibrary.new()
	for alias in set_resource.clips:
		var spec: Dictionary = metadata.clips[String(alias)]
		var version: String = spec.get("output_version", metadata.output_version)
		var path := "res://assets/models/animals/animations/p04/%s_%s_%s.glb" % [metadata.role, alias, version]
		if not ResourceLoader.exists(path):
			errors.append("missing clip " + path)
			continue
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
	player.add_animation_library(&"", library)
	return errors.is_empty()
