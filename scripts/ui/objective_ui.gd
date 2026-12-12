extends CanvasLayer
## Read-only subscriber: all transitions belong to LevelDirector.

const SubtitleButtonIcons = preload("res://scripts/ui/subtitle_button_icons.gd")

var director: Node
var _label := SubtitleButtonIcons.new()
var _panel: PanelContainer
var _overlay: CanvasLayer
var _tutorial := false
var _objective_id := ""
var _subtitle_background := StyleBoxEmpty.new()
@export_multiline var initial_text := ""
@export var tutorial_bottom_margin: float = 80.0
@export var tutorial_font_size: int = 30
@export var panel_bottom_margin: float = 104.0
@export var panel_height: float = 80.0


func _ready() -> void:
	layer = 9
	var panel := PanelContainer.new()
	_panel = panel
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	_label.name = "Objective"
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(0.45, 0.9, 0.95))
	_label.add_theme_color_override("font_outline_color", Color(0.04, 0.08, 0.09))
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_label)
	_position_panel()
	if is_instance_valid(director):
		director.objective_changed.connect(_on_objective_changed)
		_on_objective_changed(director.objective_id, director.objective_text)
	else:
		_on_objective_changed("", initial_text)


func bind_visibility(overlay: CanvasLayer) -> void:
	_overlay = overlay
	_overlay.visibility_changed.connect(_sync_visibility)
	_sync_visibility()


func _sync_visibility() -> void:
	_panel.visible = _objective_id != "guard_failed" and (_tutorial or _overlay == null or _overlay.visible)


func _position_panel() -> void:
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_panel.offset_left = 16.0
	_panel.offset_right = -16.0
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer = 12 if _tutorial else 9
	if _tutorial:
		_panel.offset_top = -tutorial_bottom_margin
		_panel.offset_bottom = -tutorial_bottom_margin
		_panel.add_theme_stylebox_override("panel", _subtitle_background)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_label.add_theme_constant_override("outline_size", 6)
		_label.add_theme_font_size_override("font_size", tutorial_font_size)
	else:
		# Reserve the existing S01/S03 diagnostic strip at the bottom.
		_panel.offset_top = -panel_bottom_margin - panel_height
		_panel.offset_bottom = -panel_bottom_margin
		_panel.remove_theme_stylebox_override("panel")
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_label.remove_theme_constant_override("outline_size")
		_label.remove_theme_font_size_override("font_size")


func _on_objective_changed(id: String, text: String) -> void:
	var tutorial := id in ["intro", "learn"]
	if tutorial != _tutorial:
		_tutorial = tutorial
		_position_panel()
	_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.2)
		if id in ["warning", "approach", "observe_threat"] else Color(0.45, 0.9, 0.95))
	if id == "learn" and _objective_id == id:
		_label.set_subtitle(text)
	else:
		_label.present_subtitle(text, id == "learn", _tutorial)
	_objective_id = id
	_sync_visibility()
