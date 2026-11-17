extends Node3D
## P03 isolated inspection. No Motor, AI, combat query or hardware connection.
var config: Dictionary
var model: Node3D
var skeleton: Skeleton3D
var camera: Camera3D
var label: Label
var asset_index := 0
var pose_index := 0
var view_index := 0
var detail_mode := false
var poses := ["closed", "jaw", "jaw.max", "leg.L", "leg.R", "neck.L", "neck.R", "tail.L", "tail.R"]

func _ready() -> void:
	var config_path := "res://tools/animal_assets/tripo_fitted_preview.json"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--rig-config="):
			config_path = argument.trim_prefix("--rig-config=")
	config = JSON.parse_string(FileAccess.get_file_as_string(config_path))
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	add_child(camera)
	camera.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -25, 0)
	add_child(sun)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = 0.7
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.18, 0.18, 0.18)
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
	canvas.add_child(label)
	if "--rig-check" in OS.get_cmdline_user_args():
		for i in config.assets.size():
			asset_index = i
			_show_asset()
			_check_and_map("--write-rig-maps" in OS.get_cmdline_user_args())
		print("P03_GODOT_RIG_MAPS_OK")
		get_tree().quit()
	else:
		_show_asset()

func _show_asset() -> void:
	if model:
		remove_child(model)
		model.queue_free()
	var item: Dictionary = config.assets[asset_index]
	model = (load("res://" + item.output_stem + ".glb") as PackedScene).instantiate()
	add_child(model)
	skeleton = _find_skeleton(model)
	assert(skeleton != null)
	_apply_pose()

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found:
			return found
	return null

func _check_and_map(write_map: bool) -> void:
	var item: Dictionary = config.assets[asset_index]
	var path: String = "res://" + item.output_stem + ".rig.tres"
	var map := AnimalRigMap.new() if write_map else load(path) as AnimalRigMap
	assert(map != null)
	assert(skeleton.get_bone_count() == 39)
	for i in skeleton.get_bone_count():
		var name := skeleton.get_bone_name(i)
		if write_map:
			map.bones[name] = name
		assert(map.bones.get(name) == name)
		assert(skeleton.get_bone_rest(i).basis.get_scale().is_equal_approx(Vector3.ONE))
	var p: Dictionary = item.points
	var sockets := {"Mouth": ["head", _vec(p.jaw_tip).lerp(_vec(p.nose), 0.5)],
		"Grab": ["head", _vec(p.jaw_tip).lerp(_vec(p.nose), 0.5)],
		"JawTip": ["head", _vec(p.jaw_tip)], "BodyCenter": ["pelvis", _vec(p.pelvis)]}
	for side in ["L", "R"]:
		sockets["front_contact." + side] = ["hand." + side, _vec(p["front." + side][4])]
		sockets["back_contact." + side] = ["toe_base." + side, _vec(p["back." + side][4])]
	for key: String in sockets:
		var bone_name := StringName(sockets[key][0])
		var idx := skeleton.find_bone(bone_name)
		var world_point: Vector3 = sockets[key][1]
		var offset := skeleton.get_bone_global_rest(idx).affine_inverse() * skeleton.global_transform.affine_inverse() * Transform3D(Basis.IDENTITY, world_point)
		if write_map:
			map.socket_bones[key] = bone_name
			map.socket_offsets[key] = offset
		assert(map.socket_bones[key] == bone_name)
		assert((skeleton.global_transform * skeleton.get_bone_global_rest(idx) * map.socket_offsets[key]).origin.distance_to(world_point) < 0.00001)
	var regions: Dictionary = item.hurtbox_size_m.duplicate()
	# P03 requires head/chest/hip; C additionally requires neck. Reuse proposed
	# neck envelope for head until anatomical acceptance, not a second default.
	regions["head"] = regions.neck
	for key: String in regions:
		var bone_name := {"head": "head", "neck": "neck_01", "chest": "chest", "hip": "pelvis"}[key] as String
		if write_map:
			map.hurtbox_bones[key] = bone_name
			map.hurtbox_offsets[key] = Transform3D.IDENTITY
			map.hurtbox_sizes_m[key] = _vec(regions[key])
		assert(skeleton.find_bone(map.hurtbox_bones[key]) >= 0)
		assert(map.hurtbox_sizes_m[key].is_equal_approx(_vec(regions[key])))
	if write_map:
		assert(not FileAccess.file_exists(path), "Never overwrite manually edited map")
		assert(ResourceSaver.save(map, path) == OK)
	print("P03_ASSET_OK ", item.asset_id, " bones=", map.bones.size(), " sockets=", map.socket_bones.size(), " hurtboxes=", map.hurtbox_bones.size())

func _vec(value: Array) -> Vector3:
	return Vector3(value[0], value[1], value[2])

func _apply_pose() -> void:
	skeleton.reset_bone_poses()
	var pose: String = poses[pose_index]
	if pose.begins_with("jaw"):
		_rotate("jaw", Vector3.RIGHT, -45 if pose == "jaw.max" else -25)
	elif pose.begins_with("leg"):
		_rotate("upperarm." + pose.get_slice(".", 1), Vector3.FORWARD, 30)
	elif pose.begins_with("neck"):
		var angle := 12.0 if pose.ends_with("L") else -12.0
		_rotate("neck_01", Vector3.UP, angle)
		_rotate("neck_02", Vector3.UP, angle)
	elif pose.begins_with("tail"):
		for i in range(1, 13):
			_rotate("tail_%02d" % i, Vector3.UP, 5 if pose.ends_with("L") else -5)
	skeleton.force_update_all_bone_transforms()
	var juvenile := asset_index == 1
	var target := Vector3(0, 0.1 if juvenile else 0.2, 0)
	var jaw: Dictionary = config.assets[asset_index].jaw_plane
	var mouth_length: float = abs(jaw.tip_z_m - jaw.hinge_z_m)
	if detail_mode:
		target = Vector3(config.assets[asset_index].mouth_geometry.head_center_x_m,
			(jaw.tip_y_m + jaw.hinge_y_m) / 2.0 - mouth_length * 0.07,
			(jaw.tip_z_m + jaw.hinge_z_m) / 2.0)
	var directions := [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)]
	camera.position = target + directions[view_index] * 5
	camera.look_at(target, Vector3.FORWARD if view_index == 2 else Vector3.UP)
	camera.size = 1.5 if juvenile else 3.6
	if detail_mode:
		camera.size = mouth_length * 1.7
	label.text = "%s | %s | TAB mother/juvenile | SPACE pose | 1/2/3 view | V mouth detail\nWhite rod = 1 m | Original oral geometry / WAITING_USER_VISUAL" % [config.assets[asset_index].asset_id, pose]

func _rotate(name: String, world_axis: Vector3, degrees: float) -> void:
	var index := skeleton.find_bone(name)
	var rest := skeleton.get_bone_global_rest(index)
	var local_axis := rest.basis.inverse() * skeleton.global_basis.inverse() * world_axis
	skeleton.set_bone_pose_rotation(index, Quaternion(local_axis.normalized(), deg_to_rad(degrees)))

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_TAB:
		asset_index = 1 - asset_index
		_show_asset()
	elif event.keycode == KEY_SPACE:
		pose_index = (pose_index + 1) % poses.size()
		_apply_pose()
	elif event.keycode == KEY_V:
		detail_mode = not detail_mode
		_apply_pose()
	elif event.keycode in [KEY_1, KEY_2, KEY_3]:
		view_index = event.keycode - KEY_1
		_apply_pose()
