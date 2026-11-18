extends Node3D
## P09.1 diagnostic only: no AI, Motor, combat or production AnimationSet.
const MODEL = "res://assets/models/animals/jaguar/p09/jaguar_native_review_v3.glb"
const REPORT = "res://assets/models/animals/jaguar/p09/jaguar_native_review_v3.report.json"
@export var camera_span_m := 2.2
var report: Dictionary
var model: Node3D
var skeleton: Skeleton3D
var player: AnimationPlayer
var camera: Camera3D
var label: Label
var pose_index := 0
var view_index := 0
var animation: StringName

func _ready() -> void:
	report = JSON.parse_string(FileAccess.get_file_as_string(REPORT))
	model = (load(MODEL) as PackedScene).instantiate()
	add_child(model)
	skeleton = find_type(model, "Skeleton3D") as Skeleton3D
	player = find_type(model, "AnimationPlayer") as AnimationPlayer
	assert(skeleton != null and player != null)
	player.stop()
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for name in player.get_animation_list():
		if name != &"RESET":
			animation = name
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = camera_span_m
	add_child(camera)
	camera.current = true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, -25, 0)
	add_child(sun)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_energy = 0.7
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.12, 0.12, 0.12)
	add_child(environment)
	var ruler := MeshInstance3D.new()
	ruler.mesh = BoxMesh.new()
	ruler.mesh.size = Vector3(1, 0.01, 0.01)
	ruler.position = Vector3(0, -0.03, 0)
	add_child(ruler)
	var canvas := CanvasLayer.new()
	add_child(canvas)
	label = Label.new()
	label.position = Vector2(16, 16)
	canvas.add_child(label)
	show_pose(0)

func find_type(node: Node, type: String) -> Node:
	if node.is_class(type):
		return node
	for child in node.get_children():
		var found := find_type(child, type)
		if found:
			return found
	return null

func show_pose(index: int) -> void:
	pose_index = posmod(index, report.diagnostic_samples.size())
	# Baked hold intervals; never reset native bones and lose bind compensation.
	player.play(animation)
	player.seek(float(report.diagnostic_samples[pose_index].time_s) + 0.4, true)
	player.advance(0)
	skeleton.force_update_all_bone_transforms()
	var target := Vector3(0, 0.35, 0)
	var directions := [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)]
	camera.position = target + directions[view_index] * 4
	camera.look_at(target, Vector3.FORWARD if view_index == 2 else Vector3.UP)
	label.text = "P09.1 native 301-bone review | %s\nSPACE pose / R reference / 1 front / 2 side / 3 top | white ruler 1 m\nDIAGNOSTIC ONLY: full animations + AI/pounce pending; visual UNVERIFIED" % report.diagnostic_samples[pose_index].pose

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.keycode == KEY_SPACE:
		show_pose(pose_index + 1)
	elif event.keycode == KEY_R:
		show_pose(0)
	elif event.keycode in [KEY_1, KEY_2, KEY_3]:
		view_index = event.keycode - KEY_1
		show_pose(pose_index)
