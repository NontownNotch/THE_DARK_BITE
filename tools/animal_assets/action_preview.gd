extends Node3D
## P04 display-only clip inspector; never emits gameplay markers or alarm signals.
var role := "mother"
var index := 0
var set_resource: AnimalAnimationSet
var metadata: Dictionary
var model: Node3D
var player: AnimationPlayer
var skeleton: Skeleton3D
var camera
var label: Label
var paused := false

func _ready() -> void:
	camera = $OrbitCamera
	camera.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -25, 0)
	add_child(sun)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_energy = 0.8
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.13, 0.15, 0.16)
	add_child(environment)
	var ruler := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1, 0.01, 0.01)
	ruler.mesh = box
	ruler.position = Vector3(-0.5, -0.02, 0.5)
	add_child(ruler)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	label = Label.new()
	label.position = Vector2(16, 16)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(label)
	_load_role()
	if "--action-check" in OS.get_cmdline_user_args():
		_check_all()

func _find(node: Node, type_name: String) -> Node:
	if node.is_class(type_name):
		return node
	for child in node.get_children():
		var found := _find(child, type_name)
		if found:
			return found
	return null

func _load_role() -> void:
	if model:
		remove_child(model)
		model.queue_free()
	set_resource = load("res://resources/animal/" + role + "_p04_v1.tres") as AnimalAnimationSet
	metadata = set_resource.gait_metadata
	model = (load("res://" + metadata.model) as PackedScene).instantiate()
	add_child(model)
	skeleton = _find(model, "Skeleton3D") as Skeleton3D
	assert(skeleton != null)
	player = AnimationPlayer.new()
	model.add_child(player)
	var library := AnimationLibrary.new()
	for alias: StringName in set_resource.clips:
		var version: String = metadata.clips[String(alias)].get("output_version", metadata.output_version)
		var path := "res://assets/models/animals/animations/p04/%s_%s_%s.glb" % [role, alias, version]
		var source := (load(path) as PackedScene).instantiate()
		var source_player := _find(source, "AnimationPlayer") as AnimationPlayer
		var source_skeleton := _find(source, "Skeleton3D") as Skeleton3D
		assert(source_player != null, path)
		var clip: Animation
		for name in source_player.get_animation_list():
			if name != "RESET":
				assert(clip == null, "One animation per file required")
				clip = source_player.get_animation(name).duplicate(true)
		assert(clip != null, path)
		for track in range(clip.get_track_count() - 1, -1, -1):
			var old := clip.track_get_path(track)
			if old.get_subname_count() != 1 or skeleton.find_bone(old.get_subname(0)) < 0:
				clip.remove_track(track)
			else:
				var bone_name := old.get_subname(0)
				var target_rest := skeleton.get_bone_rest(skeleton.find_bone(bone_name))
				var source_rest := source_skeleton.get_bone_rest(source_skeleton.find_bone(bone_name))
				var correction := target_rest.affine_inverse() * source_rest
				for key in clip.track_get_key_count(track):
					var value: Variant = clip.track_get_key_value(track, key)
					if clip.track_get_type(track) == Animation.TYPE_POSITION_3D:
						clip.track_set_key_value(track, key, correction * (value as Vector3))
					elif clip.track_get_type(track) == Animation.TYPE_ROTATION_3D:
						clip.track_set_key_value(track, key, correction.basis.get_rotation_quaternion() * (value as Quaternion))
				clip.track_set_path(track, NodePath(str(model.get_path_to(skeleton)) + ":" + str(old.get_subname(0))))
		assert(clip.get_track_count() > 0)
		clip.loop_mode = Animation.LOOP_LINEAR if metadata.clips[String(alias)].loop else Animation.LOOP_NONE
		library.add_animation(alias, clip)
		source.free()
	player.add_animation_library("", library)
	index = 0
	var focus := Vector3(0, 0.25, 0.35) if role == "mother" else Vector3(0, 0.07, 0.05)
	camera.frame_subject(focus, 4.4 if role == "mother" else 1.1)
	_play()

func _play() -> void:
	skeleton.reset_bone_poses()
	player.play(String(set_resource.clips.keys()[index]))
	player.advance(0)

func _process(_delta: float) -> void:
	if player:
		var time_s: float = player.current_animation_position if not player.current_animation.is_empty() else player.get_animation(player.assigned_animation).length
		label.text = "%s / %s  %.3fs\nTAB mother/juvenile | arrows clip | SPACE pause | R replay\nRMB drag orbit | MMB / Shift+RMB pan | wheel zoom | F side view\n1m ruler. Draft; no gameplay events." % [role, set_resource.clips.keys()[index], time_s]

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_TAB:
		role = "juvenile" if role == "mother" else "mother"
		_load_role()
	elif event.keycode in [KEY_LEFT, KEY_RIGHT]:
		index = posmod(index + (1 if event.keycode == KEY_RIGHT else -1), set_resource.clips.size())
		_play()
	elif event.keycode == KEY_SPACE:
		paused = not paused
		player.speed_scale = 0 if paused else 1
	elif event.keycode == KEY_R:
		_play()

func _check_all() -> void:
	var checked := 0
	var roundtrip_failed := 0
	for species in ["mother", "juvenile"]:
		role = species
		_load_role()
		for alias: StringName in set_resource.clips:
			skeleton.reset_bone_poses()
			var clip := player.get_animation(alias)
			var spec: Dictionary = metadata.clips[String(alias)]
			var version: String = spec.get("output_version", metadata.output_version)
			var report_path := "res://assets/models/animals/animations/p04/%s_%s_%s.json" % [role, alias, version]
			var report: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(report_path))
			assert(absf(clip.length - float(spec.duration_s)) < 0.001, "%s duration %s" % [alias, clip.length])
			player.play(alias)
			var samples: Array = []
			var max_roundtrip_error := 0.0
			var worst := ""
			for fraction in [0.0, 0.25, 0.5, 0.75, 1.0]:
				player.seek(clip.length * fraction, true)
				skeleton.force_update_all_bone_transforms()
				var pose_values: Array = []
				for b in skeleton.get_bone_count():
					var transform := skeleton.get_bone_pose(b)
					assert(transform.is_finite())
					pose_values.append(transform)
					var reference: Array = report.reference_heads_godot_m[samples.size()][skeleton.get_bone_name(b)]
					var expected := Vector3(reference[0], reference[1], reference[2])
					var actual := skeleton.global_transform * skeleton.get_bone_global_pose(b).origin
					if actual.distance_to(expected) > max_roundtrip_error:
						max_roundtrip_error = actual.distance_to(expected)
						worst = "%s phase=%s actual=%s expected=%s" % [skeleton.get_bone_name(b), fraction, actual, expected]
				assert(skeleton.get_bone_pose_position(skeleton.find_bone("root")).length() < 0.00001)
				samples.append(pose_values)
			assert(samples[0] != samples[1] or samples[1] != samples[2], "%s static clip" % alias)
			if spec.loop:
				for b in skeleton.get_bone_count():
					assert(samples[0][b].is_equal_approx(samples[4][b]), "%s loop bone %s" % [alias, b])
			checked += 1
			if max_roundtrip_error > 0.001:
				roundtrip_failed += 1
			print("P04_BASIC_CLIP_OK ", role, "/", alias, " duration=", clip.length, " tracks=", clip.get_track_count(), " max_roundtrip_error_m=", max_roundtrip_error, " ", worst)
	print("P04_BASIC_CHECK_OK count=", checked)
	print("P04_ROUNDTRIP_", "PASS" if roundtrip_failed == 0 else "FAILED", " clips=", roundtrip_failed, " tolerance_m=0.001")
	get_tree().quit(1 if roundtrip_failed else 0)
