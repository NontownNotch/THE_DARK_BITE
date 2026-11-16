extends "res://scripts/level01/jaguar_routine_test.gd"
## Keyboard-only isolated real terrain lab. No production actor/hardware changes.
const NoiseEvent = preload("res://scripts/level01/noise_event.gd")
@onready var investigation = $Investigation
@onready var perception = $Perception
var ready_for_investigation := false
var source := MeshInstance3D.new()
var mother := MeshInstance3D.new()
var serial := 0
var show_mother := false

func _ready() -> void:
	await super._ready()
	set_process_unhandled_key_input(true)
	source.mesh = SphereMesh.new()
	mother.mesh = SphereMesh.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.02, 0.35, 0.5)
	mother.material_override = material
	add_child(source)
	add_child(mother)
	mother.hide()
	source.global_position = fixture.territory.ground(fixture.territory.get_zone("E").scent_anchors[0])
	investigation.setup(routine, perception)
	ready_for_investigation = true

func emit_clue(kind: String = "SPLASH_ESCAPE", age: float = 0.0) -> bool:
	serial += 1
	var event := NoiseEvent.create("lab_%d" % serial, kind, source.global_position,
		60.0, investigation.now - age)
	return perception.receive_noise(event, fixture.probe, investigation.now)

func _physics_process(delta: float) -> void:
	if not ready_for_investigation:
		return
	# One monotonic clock shared with Perception, no raw/player coordinate in investigator.
	perception.observe(fixture.probe, mother if show_mother else null, delta, {"now": investigation.now + delta})
	investigation.advance(delta)
	_label.global_position = fixture.probe.global_position + Vector3.UP * fixture.debug.label_height
	_label.text = "%s / %s" % [investigation.state, investigation.phase]
	_nose.rotation.x = 0.5 if investigation.phase == "SCENT_CHECK" else 0.2 if investigation.phase == "WATER_CHECK" else 0.0
	$RoutineUI/Panel/Status.text = "J05 | P water noise | O old clue | arrows move SOURCE | V visual candidate | R reset\n%s / %s | interest %.3f | elapsed %.1f | checked %d\nspeed %.2f | %s\nDETECT is J06 handoff only. Main unchanged." % [investigation.state, investigation.phase, investigation.interest, investigation.elapsed, investigation.checked_positions.size(), routine.speed, investigation.reason]

func _unhandled_key_input(event: InputEvent) -> void:
	if not ready_for_investigation or not event is InputEventKey or not event.pressed or event.echo:
		return
	var moves := {KEY_LEFT: Vector3.LEFT, KEY_RIGHT: Vector3.RIGHT, KEY_UP: Vector3.FORWARD, KEY_DOWN: Vector3.BACK}
	if event.keycode in moves:
		source.global_position = fixture.territory.ground(source.global_position + moves[event.keycode])
	elif event.keycode == KEY_P:
		emit_clue()
	elif event.keycode == KEY_O:
		emit_clue("ENVIRONMENT_DISTURBANCE", perception.noise_lifetime * 0.8)
	elif event.keycode == KEY_V:
		show_mother = not show_mother
		mother.visible = show_mother
		mother.global_position = fixture.probe.global_position - fixture.probe.global_basis.z * 3.0
	elif event.keycode == KEY_R:
		get_tree().reload_current_scene()
	else:
		return
	get_viewport().set_input_as_handled()
