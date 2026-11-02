extends CanvasLayer
## Observes the loop; F1 only changes panel visibility.

@export var mode_status: String = "BASELINE"
@export var state_status: String = "GUARD (placeholder)"
@export var pose_status: String = "NOT INITIALIZED"
@export var controller_status: String = "UNVERIFIED (not initialized)"
@export var feedback_status: String = "OFF (not initialized)"
@export var panel_offset: Vector2 = Vector2(16, 16)

var _label: Label


func _ready() -> void:
	layer = 10
	var panel := PanelContainer.new()
	panel.name = "StatusPanel"
	panel.position = panel_offset
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 12)
	panel.add_child(margin)

	var label := Label.new()
	_label = label
	label.name = "StatusLabel"
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text = "F1: toggle debug panel\nmode: %s\nstate: %s\npose: %s\ncontroller: %s\nfeedback: %s" % [
		mode_status, state_status, pose_status, controller_status, feedback_status
	]
	margin.add_child(label)


func _process(_delta: float) -> void:
	_refresh()


func _refresh() -> void:
	if not get_parent().is_node_ready() or not get_parent().has_method("debug_text"):
		return
	_label.text = ("W/S: forward/back | A/D: gradual turn | Space: attack\n"
		+ "F1: panel | live: Pose left/right + pitch forward/back + L2/R2 attack\n"
		+ get_parent().gateway.debug_text() + "\n"
		+ get_parent().debug_text())


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_F1:
			visible = not visible
			get_viewport().set_input_as_handled()
