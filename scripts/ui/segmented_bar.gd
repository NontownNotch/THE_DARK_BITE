@tool
extends "res://scripts/ui/instrument_control.gd"

@export_range(2, 36) var segments := 14:
	set(value):
		segments = clampi(value, 2, 36)
		queue_redraw()
@export_range(1.0, 18.0, 0.5) var gap := 4.0:
	set(value):
		gap = value
		queue_redraw()
@export_range(0.0, 1.0) var level := 0.68:
	set(value):
		level = clampf(value, 0.0, 1.0)
		queue_redraw()
@export var crt_enabled := true:
	set(value):
		crt_enabled = value
		material = crt_material if crt_enabled else null
@export var crt_material: ShaderMaterial:
	set(value):
		crt_material = value
		material = crt_material if crt_enabled else null


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 5.0:
		return
	var spacing := minf(gap, size.x / segments * 0.48)
	var width := (size.x - spacing * (segments - 1)) / segments
	var height := size.y - 5.0
	var stroke := minf(1.0, width * 0.35)
	var frame := palette(&"frame")
	var highlight := state_color()
	for index in segments:
		var start := Vector2(index * (width + spacing), 0.0)
		var cell := Rect2(start, Vector2(width, height))
		draw_rect(cell, dim(frame, 0.16))
		if state == State.UNKNOWN:
			var inset := minf(2.0, width * 0.25)
			draw_line(start + Vector2(inset, height - 3), start + Vector2(width - inset, 2),
				dim(highlight, 0.44), 1.0, true)
		else:
			var fill_width := width * clampf(level * reveal * segments - index, 0.0, 1.0)
			if fill_width > 0.0:
				draw_rect(Rect2(cell.position, Vector2(fill_width, cell.size.y)), dim(highlight, 0.49))
				draw_rect(Rect2(cell.position, Vector2(fill_width, stroke)), dim(highlight, 0.96))
		draw_rect(cell.grow(-stroke * 0.5), dim(frame, 0.54), false, stroke)
		if index % 4 == 0:
			draw_line(start + Vector2(0, height + 3), start + Vector2(0, height + 5), dim(frame, 0.9))
