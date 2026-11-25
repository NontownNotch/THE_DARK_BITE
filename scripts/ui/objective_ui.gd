extends CanvasLayer
## Read-only subscriber: all transitions belong to LevelDirector.

var director: Node
var _label := Label.new()
@export_multiline var initial_text := ""
@export var panel_bottom_margin: float = 104.0
@export var panel_height: float = 80.0


func _ready() -> void:
	layer = 9
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 16
	# Reserve the existing S01/S03 diagnostic strip at the bottom.
	panel.offset_top = -panel_bottom_margin - panel_height
	panel.offset_right = -16
	panel.offset_bottom = -panel_bottom_margin
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	_label.name = "Objective"
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(0.45, 0.9, 0.95))
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_label)
	if is_instance_valid(director):
		director.objective_changed.connect(_on_objective_changed)
		_on_objective_changed(director.objective_id, director.objective_text)
	else:
		_on_objective_changed("", initial_text)


func _on_objective_changed(id: String, text: String) -> void:
	_label.text = text
	_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.2)
		if id in ["warning", "approach", "observe_threat"] else Color(0.45, 0.9, 0.95))
