extends "res://scripts/level01/jaguar_routine_test.gd"
## Isolated keyboard lab. Receiver is a mother stand-in, never an offspring target.
@onready var investigation = $Investigation
@onready var perception = $Perception
@onready var encounter = $Encounter
@onready var attack = $JaguarAttack
@onready var mother = $MotherReceiver
var ready_for_encounter := false
var show_mother := true
var blocker: StaticBody3D
var _body := MeshInstance3D.new()

func _ready() -> void:
	await super._ready()
	_body.mesh = SphereMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.02, 0.35, 0.5)
	_body.material_override = material
	mother.add_child(_body)
	fixture.probe.global_position = fixture.motion.ground(Vector3(20, 0, -44))
	fixture.probe.rotation.y = -PI * 0.5
	mother.global_position = fixture.motion.ground(Vector3(26, 0, -44))
	investigation.setup(routine, perception)
	encounter.setup(routine, perception, investigation, attack, mother)
	routine.motion.points.clear()
	ready_for_encounter = true

func _physics_process(delta: float) -> void:
	if not ready_for_encounter:
		return
	perception.observe(fixture.probe, mother if show_mother else null, delta, {"now": investigation.now + delta})
	encounter.advance(delta)
	_label.global_position = fixture.probe.global_position + Vector3.UP * fixture.debug.label_height
	_label.text = "%s / %.1fs" % [encounter.state, attack.remaining]
	_nose.rotation.x = -0.6 if encounter.state == "ATTACK_WINDUP" else 0.0
	_body.scale = Vector3.ONE * (1.3 if mother.protection_remaining > 0 else 1.0)
	$RoutineUI/Panel/Status.text = "J06 | arrows: mother | V: visibility | B: root barrier | N: nest | R: reset\n%s | continuous vision %.2f / %.2fs | attack #%d remaining %.2f\naccepted hits %d | protection %.2fs | %s\nWINDUP: raised nose + countdown; LOST_SIGHT waits for J07. Main unchanged." % [encounter.state, perception.continuous_visible, perception.confirmation_seconds, attack.attack_id, attack.remaining, mother.accepted_hits, mother.protection_remaining, encounter.reason]

func toggle_blocker() -> void:
	if is_instance_valid(blocker):
		blocker.free()
		blocker = null
		return
	# Same real root collision geometry as J04, moved into this lab's sightline.
	blocker = fixture.world.get_node("TerrainRoot/Roots/B_RootFan1").duplicate()
	add_child(blocker)
	blocker.global_position = (fixture.probe.global_position + mother.global_position) * 0.5

func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_for_encounter or not event is InputEventKey or not event.pressed or event.echo:
		return
	var moves := {KEY_LEFT: Vector3.LEFT, KEY_RIGHT: Vector3.RIGHT, KEY_UP: Vector3.FORWARD, KEY_DOWN: Vector3.BACK}
	if event.keycode in moves:
		mother.global_position += moves[event.keycode]
	elif event.keycode == KEY_V:
		show_mother = not show_mother
		_body.visible = show_mother
	elif event.keycode == KEY_B:
		toggle_blocker()
	elif event.keycode == KEY_N:
		mother.global_position = fixture.motion.ground(fixture.motion.nest)
	elif event.keycode == KEY_R:
		get_tree().reload_current_scene()
	else:
		return
	get_viewport().set_input_as_handled()
