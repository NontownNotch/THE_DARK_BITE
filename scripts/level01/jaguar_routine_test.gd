extends Node3D
## Isolated J03 fixture: real terrain/collision, frozen production actors.

@onready var fixture = $Fixture
@onready var routine = $Routine
@onready var director = $TerritoryDirector
var ready_for_routine := false
var _nose := MeshInstance3D.new()
var _label := Label3D.new()


func _ready() -> void:
	while not fixture.ready_for_input:
		await get_tree().physics_frame
	fixture.set_physics_process(false)
	fixture.set_process_unhandled_key_input(false)
	fixture.get_node("UI").hide()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.25, 0.25, 1.4)
	_nose.mesh = mesh
	_nose.position.z = -0.7
	fixture.probe.add_child(_nose)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	add_child(_label)
	routine.setup(fixture.probe, fixture.territory, director, fixture.motion)
	ready_for_routine = true


func _physics_process(delta: float) -> void:
	if not ready_for_routine:
		return
	routine.advance(delta)
	# One-shot gesture envelope, no animation assets required.
	var progress: float = 1.0 - routine.remaining / maxf(0.1, routine.duration)
	_nose.rotation.x = sin(progress * PI) * (0.5 if routine.state == "SCENT_CHECK" else 0.2 if routine.state == "WATER_CHECK" else 0.0)
	_nose.position.y = -0.2 if routine.state == "REST" else 0.0
	_label.global_position = fixture.probe.global_position + Vector3.UP * fixture.debug.label_height
	_label.text = "%s / %s / %.1fs" % [routine.zone_id, routine.state, routine.remaining]
	$RoutineUI/Panel/Status.text = "J03 ROUTINE | F4: zones | 0: C blocker | I: C interest\n1:F 2:E 3:D 4:C reachable activity (NO teleport)\nzone %s | %s | speed %.2f | remaining %.1f / %.1fs\ncompleted %d | %s\nMain remains the original encounter; STALK requires explicit clue." % [routine.zone_id, routine.state, routine.speed, routine.remaining, routine.duration, routine.completed, routine.reason]


func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_for_routine or not event is InputEventKey or not event.pressed or event.echo:
		return
	var zones := {KEY_1: "F", KEY_2: "E", KEY_3: "D", KEY_4: "C"}
	if event.keycode in zones:
		routine.begin_zone(zones[event.keycode])
	elif event.keycode == KEY_I:
		director.memory.add_interest("C", 1.0)
	elif event.keycode == KEY_0:
		await fixture._toggle_wall()
	else:
		return
	get_viewport().set_input_as_handled()
