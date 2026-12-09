extends CanvasLayer
## Read-only mother health for the standalone and embedded guard rounds.

@export_range(0.05, 1.0, 0.01) var fade_seconds := 0.22
@export_range(0.05, 1.0, 0.01) var hide_seconds := 0.09

@export_group("Mother Health")
@export var health_enabled := true
@export_range(0.0, 1.0) var health_opacity := 1.0

@onready var _health_bar: Panel = $Layout/Health
@onready var _health_fill: ColorRect = $Layout/Health/Fill
@onready var _phosphor := _health_fill.material as ShaderMaterial

var _guard: Node
var _debug_overlay: CanvasLayer
var _camera_rig
var _opening
var _displayed_level := -1.0


func _ready() -> void:
	_health_bar.resized.connect(_sync_phosphor_geometry)
	_sync_phosphor_geometry()
	_health_bar.modulate.a = 0.0
	_health_bar.hide()
	set_process(false)


func _sync_phosphor_geometry() -> void:
	var origin := -_health_fill.position
	var size := _health_bar.size
	_phosphor.set_shader_parameter(&"track_rect", Vector4(origin.x, origin.y, size.x, size.y))


func bind(guard_round: Node, diagnostics: CanvasLayer, rig: Node, opening: Node = null) -> void:
	_guard = guard_round
	_debug_overlay = diagnostics
	_camera_rig = rig
	_opening = opening
	set_process(true)


func _process(delta: float) -> void:
	if not is_instance_valid(_guard):
		return
	var covered := _other_view_owns_screen()
	var has_health := _read_health()
	var duration := hide_seconds if covered else fade_seconds
	var alpha := health_opacity if not covered and health_enabled and has_health else 0.0
	_health_bar.modulate.a = move_toward(_health_bar.modulate.a, alpha, delta / duration)
	_health_bar.visible = _health_bar.modulate.a > 0.0


func _other_view_owns_screen() -> bool:
	return _debug_overlay.visible or get_tree().paused or not _camera_rig.camera.current \
		or (_opening != null and _opening.flow.expected() == &"calibration_ready")


func _read_health() -> bool:
	var receiver = _guard.life.receiver_for(_guard.mother)
	if receiver == null:
		return false
	var health = receiver.health
	var level := float(health.hp) / float(health.max_hp)
	if level != _displayed_level:
		_phosphor.set_shader_parameter(&"level", level)
		_displayed_level = level
	return true
