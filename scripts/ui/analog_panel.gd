@tool
extends "res://scripts/ui/instrument_control.gd"

@export_range(0.0, 42.0, 1.0) var corner_cut := 16.0:
	set(value):
		corner_cut = value
		queue_redraw()
@export_range(8.0, 85.0, 1.0) var bracket_length := 33.0:
	set(value):
		bracket_length = value
		queue_redraw()
@export_range(0.5, 4.0, 0.25) var line_width := 1.0:
	set(value):
		line_width = value
		queue_redraw()
@export_range(0.0, 1.0) var fill_opacity := 0.87:
	set(value):
		fill_opacity = value
		queue_redraw()
@export_range(0, 64) var content_padding := 22:
	set(value):
		content_padding = value
		_update_padding()


func _ready() -> void:
	_update_padding()


func _update_padding() -> void:
	var content := get_node_or_null("Content") as MarginContainer
	if content:
		for side in ["left", "right", "top", "bottom"]:
			content.add_theme_constant_override("margin_" + side, content_padding)


func _draw() -> void:
	var edge := size - Vector2.ONE
	var cut := clampf(corner_cut, 0.0, minf(edge.x, edge.y) * 0.24)
	var outline := PackedVector2Array([
		Vector2(cut, 0), Vector2(edge.x - cut, 0), Vector2(edge.x, cut),
		Vector2(edge.x, edge.y - cut), Vector2(edge.x - cut, edge.y),
		Vector2(cut, edge.y), Vector2(0, edge.y - cut), Vector2(0, cut),
	])
	if edge.x <= 0.0 or edge.y <= 0.0:
		return
	var frame := palette(&"frame")
	var fill := dim(palette(&"panel"), fill_opacity)
	if is_zero_approx(cut):
		draw_rect(Rect2(Vector2.ZERO, edge), fill)
	else:
		draw_colored_polygon(outline, fill)
	for index in outline.size():
		var start := outline[index]
		var finish := outline[(index + 1) % outline.size()]
		var delta := finish - start
		var length := delta.length()
		if length <= 0.0:
			continue
		var end_cap := delta.normalized() * minf(bracket_length * reveal, length * 0.5)
		draw_line(start, finish, dim(frame, 0.30), line_width, true)
		draw_line(start, start + end_cap, dim(frame, 0.91), line_width, true)
		draw_line(finish - end_cap, finish, dim(frame, 0.72), line_width, true)
