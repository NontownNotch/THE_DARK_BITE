@tool
extends "res://scripts/ui/instrument_control.gd"

@export_range(0.2, 1.0, 0.01) var marker_scale := 0.68:
	set(value):
		marker_scale = value
		queue_redraw()
@export_range(0.0, 1.0, 0.01) var confidence := 0.82:
	set(value):
		confidence = value
		queue_redraw()
@export_range(0.5, 4.0, 0.25) var line_width := 1.4:
	set(value):
		line_width = value
		queue_redraw()


func _draw() -> void:
	if reveal <= 0.0:
		return
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5 * marker_scale
	var reach := radius * lerpf(1.22, 1.0, reveal)
	var color := dim(state_color(), reveal)
	for index in 4:
		var angle := index * PI * 0.5
		draw_arc(center, reach, angle + 0.17, angle + 1.39, 14,
			dim(color, lerpf(0.29, 0.79, confidence)), line_width, true)
		var normal := Vector2.from_angle(angle)
		draw_line(center + normal * (reach + 3.0), center + normal * (reach + 8.0),
			dim(color, 0.8), line_width, true)
	if state == State.UNKNOWN:
		for index in 3:
			draw_circle(center + Vector2((index - 1) * radius * 0.35, 0), 1.5, color, true, -1, true)
		return
	draw_arc(center, radius * 0.55, 0.2, TAU - 0.2, 28, dim(color, confidence * 0.62), 1.0, true)
	var core := radius * (0.15 + 0.10 * confidence)
	var diamond := PackedVector2Array([
		center + Vector2(0, -core), center + Vector2(core, 0),
		center + Vector2(0, core), center + Vector2(-core, 0),
	])
	draw_colored_polygon(diamond, dim(color, confidence))
