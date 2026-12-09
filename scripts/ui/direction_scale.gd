@tool
extends "res://scripts/ui/instrument_control.gd"

@export_range(-1.0, 1.0, 0.01) var direction := -0.36:
	set(value):
		direction = value
		queue_redraw()
@export_range(0.0, 1.0, 0.01) var blur := 0.21:
	set(value):
		blur = value
		queue_redraw()
@export_range(3, 13) var major_ticks := 9:
	set(value):
		major_ticks = clampi(value, 3, 13)
		queue_redraw()
@export_range(2, 6) var subdivisions := 4:
	set(value):
		subdivisions = maxi(value, 1)
		queue_redraw()


func _draw() -> void:
	var span := maxf(1.0, size.x - 20.0)
	var base := size.y * 0.58
	var tick_count := (major_ticks - 1) * subdivisions
	var frame := palette(&"frame")
	var accent := state_color()
	draw_line(Vector2(10, base), Vector2(10 + span, base), dim(frame, 0.75))
	for index in range(tick_count + 1):
		var x := 10.0 + span * index / tick_count
		var major := index % subdivisions == 0
		var center := index * 2 == tick_count
		var length := 17.0 if center else (11.0 if major else 5.0)
		draw_line(Vector2(x, base - length), Vector2(x, base + (6 if major else 0)),
			dim(accent if center else frame, 0.92 if major else 0.48))
	if state == State.UNKNOWN or reveal <= 0.0:
		return
	var center_x := 10.0 + span * (clampf(direction, -1.0, 1.0) * 0.5 + 0.5)
	var half_width := maxf(5.0, span * blur * 0.27)
	for band in range(3, 0, -1):
		var left := maxf(10.0, center_x - half_width * band / 3.0)
		var right := minf(10.0 + span, center_x + half_width * band / 3.0)
		draw_rect(Rect2(left, base - 7.0, right - left, 14.0),
			dim(accent, reveal * 0.07))
	var point := Vector2(center_x, base - 21.0)
	var trace_color := dim(accent, reveal)
	if blur <= 0.4:
		draw_colored_polygon(PackedVector2Array([
			point + Vector2(-6, -7), point + Vector2(6, -7), point,
		]), trace_color)
	draw_line(Vector2(maxf(10, center_x - half_width), base + 12),
		Vector2(minf(10 + span, center_x + half_width), base + 12), trace_color, 1.5, true)
