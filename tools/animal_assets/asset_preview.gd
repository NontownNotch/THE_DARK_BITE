extends Node3D
## Offline visual calibration helper; never connected to AnimalActor or physics.
var config: Dictionary
var model: Node3D
var camera: Camera3D
var selected := 0
var view_index := 0
var checks: Array[Dictionary] = []
var view_center := Vector3.ZERO
var view_span := 10.0
var caption: Label
var pair_mode := false
var clip_index := 0

func _ready() -> void:
	config = JSON.parse_string(FileAccess.get_file_as_string("res://tools/animal_assets/pipeline.json"))
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 10.0 # View framing only, not model or collision dimensions.
	add_child(camera)
	camera.current = true
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, -30, 0)
	add_child(light)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.12, 0.14, 0.16)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color.WHITE
	environment.environment.ambient_light_energy = 0.6
	add_child(environment)
	var ruler := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.0, 0.025, 0.025) # Exactly one metre in world units.
	ruler.mesh = box
	ruler.position = Vector3(-0.9, 0.02, 1.7)
	add_child(ruler)
	var depth_ruler := ruler.duplicate() as MeshInstance3D
	depth_ruler.rotation_degrees.y = 90
	depth_ruler.position = Vector3(-1.0, 0.02, 0)
	add_child(depth_ruler)
	var label := Label3D.new()
	label.text = "1 m | TAB animal | 1 front / 2 side / 3 top\nUNVERIFIED orientation / species / calibration"
	label.position = Vector3(0, -1.4, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	caption = Label.new()
	caption.position = Vector2(16, 16)
	canvas.add_child(caption)
	_show_asset()
	if "--pair" in OS.get_cmdline_user_args():
		pair_mode = true
		_show_pair()
	if "--asset-check" in OS.get_cmdline_user_args():
		for i in config.assets.size():
			selected = i
			_show_asset()
			var info := {"asset_id": config.assets[i].asset_id, "skeleton_bones": 0, "clips": {}, "textures": 0}
			info["unit_root"] = model.get_child(0).scale.is_equal_approx(Vector3.ONE)
			_inspect(model, info)
			checks.append(info)
		var valid := true
		for i in checks.size():
			valid = valid and checks[i].skeleton_bones == config.assets[i].expected_bones
			valid = valid and checks[i].clips.size() == config.assets[i].expected_clips
			valid = valid and checks[i].unit_root
			valid = valid and checks[i].textures > 0
		_show_pair()
		valid = valid and model.get_child_count() == 2
		print("P02_GODOT_IMPORT ", JSON.stringify(checks))
		get_tree().quit(0 if valid else 1)

func _inspect(node: Node, info: Dictionary) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for surface in node.mesh.get_surface_count():
			var material: Material = node.get_active_material(surface)
			if material is BaseMaterial3D and material.albedo_texture != null:
				info["textures"] = int(info.get("textures", 0)) + 1
	if node is Skeleton3D:
		info.skeleton_bones += node.get_bone_count()
	if node is AnimationPlayer:
		node.stop()
		for clip in node.get_animation_list():
			if clip != "RESET":
				info.clips[clip] = node.get_animation(clip).length
	for child in node.get_children():
		_inspect(child, info)

func _show_asset() -> void:
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	var item: Dictionary = config.assets[selected]
	model = Node3D.new()
	model.name = "DerivedPreview"
	add_child(model) # Unit-scale root; only display child carries legacy preview transform.
	var imported: Node3D = load("res://" + item.get("prepared_scene", item.source)).instantiate()
	imported.scale = Vector3.ONE * float(item.preview_scale)
	imported.rotation_degrees.y = float(item.preview_yaw_degrees)
	model.add_child(imported)
	var center: Array = item.get("framing_center", [0, 0, 0])
	view_center = Vector3(center[0], center[1], center[2])
	view_span = float(item.get("framing_span", 10.0))
	caption.text = str(item.asset_id) + " | TAB animal | 1 front / 2 side / 3 top\n" + str(item.calibration_status)
	caption.text += " | Map-fit proposal | M mother+juvenile | A play clip / R stop"
	_inspect(model, {"skeleton_bones": 0, "clips": {}})
	_set_view()

func _show_pair() -> void:
	if is_instance_valid(model):
		remove_child(model)
		model.queue_free()
	model = Node3D.new()
	add_child(model)
	for i in [0, 3]:
		var item: Dictionary = config.assets[i]
		var visual: Node3D = load("res://" + item.get("prepared_scene", item.source)).instantiate()
		visual.position.x = float(config.pair_offset_m) * (-0.5 if i == 0 else 0.5)
		visual.position.z = float(config.pair_z_positions_m[0 if i == 0 else 1])
		model.add_child(visual)
	view_center = Vector3(0, 0.25, 0.075)
	view_span = float(config.pair_view_span_m)
	caption.text = "Mother + juvenile | 1 metre rulers | -Z forward, feet Y=0\nM single / TAB animal / 1-3 views | PROPOSED map fit, visual approval pending"
	_set_view()

func _play_clip(node: Node, stop: bool) -> void:
	if node is AnimationPlayer:
		if stop:
			node.stop()
		else:
			var clips: PackedStringArray = node.get_animation_list()
			if "RESET" in clips:
				clips.remove_at(clips.find("RESET"))
			if not clips.is_empty():
				node.play(clips[clip_index % clips.size()])
	for child in node.get_children():
		_play_clip(child, stop)

func _set_view() -> void:
	camera.size = view_span
	camera.far = maxf(4000.0, view_span * 4.0)
	var direction: Vector3 = [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP][view_index]
	camera.position = view_center + direction * view_span * 2.0
	camera.look_at(view_center, Vector3.FORWARD if view_index == 2 else Vector3.UP)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_TAB:
		pair_mode = false
		selected = (selected + 1) % config.assets.size()
		_show_asset()
	elif event.keycode == KEY_M:
		pair_mode = not pair_mode
		if pair_mode:
			_show_pair()
		else:
			_show_asset()
	elif event.keycode in [KEY_A, KEY_R]:
		_play_clip(model, event.keycode == KEY_R)
		if event.keycode == KEY_A:
			clip_index += 1
	elif event.keycode in [KEY_1, KEY_2, KEY_3]:
		view_index = event.keycode - KEY_1
		_set_view()
