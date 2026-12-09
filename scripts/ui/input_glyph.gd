@tool
extends "res://scripts/ui/instrument_control.gd"

enum Glyph { TRIGGERS, SHOULDERS, LEAN, HEAD_SHAKE, KEYS }

@export var glyph := Glyph.TRIGGERS:
	set(value):
		glyph = value
		queue_redraw()
@export var key_left := "A":
	set(value):
		key_left = value
		queue_redraw()
@export var key_right := "D":
	set(value):
		key_right = value
		queue_redraw()
@export_range(0.4, 1.5, 0.05) var icon_scale := 1.0:
	set(value):
		icon_scale = value
		queue_redraw()
@export_range(0.5, 4.0, 0.25) var line_width := 1.5:
	set(value):
		line_width = value
		queue_redraw()


func _draw() -> void:
	var fit := minf(size.x / 114.0, size.y / 54.0) * icon_scale * lerpf(0.93, 1.0, reveal)
	if fit <= 0.0:
		return
	draw_set_transform(size * 0.5, 0, Vector2.ONE * fit)
	var accent := dim(state_color(), reveal)
	match glyph:
		Glyph.TRIGGERS: _draw_pair("L2", "R2", 9.0, accent)
		Glyph.SHOULDERS: _draw_pair("L1", "R1", 5.0, accent)
		Glyph.KEYS: _draw_pair(key_left, key_right, 2.0, accent)
		Glyph.LEAN: _draw_pose(accent, false)
		Glyph.HEAD_SHAKE: _draw_pose(accent, true)


func _draw_pair(left: String, right: String, cut: float, accent: Color) -> void:
	var font := get_theme_font(&"font", &"InstrumentData")
	var font_size := get_theme_font_size(&"font_size", &"InstrumentData")
	for side in [-1.0, 1.0]:
		var x: float = side * 31.0
		var points := PackedVector2Array([
			Vector2(x - 23, -18), Vector2(x + 23 - cut, -18),
			Vector2(x + 23, -18 + cut), Vector2(x + 21, 18),
			Vector2(x - 21, 18), Vector2(x - 23, -18),
		])
		draw_colored_polygon(points.slice(0, -1), dim(accent, 0.13))
		draw_polyline(points, dim(accent, 0.8), line_width, true)
		var token := left if side < 0.0 else right
		draw_string(font, Vector2(x - 21, 6), token, HORIZONTAL_ALIGNMENT_CENTER, 42, font_size, accent)
	draw_line(Vector2(-4, 0), Vector2(4, 0), accent, 1.0, true)
	draw_line(Vector2(0, -4), Vector2(0, 4), accent, 1.0, true)


func _draw_pose(accent: Color, shake: bool) -> void:
	var head := Vector2(0, -13) if shake else Vector2(-10, -14)
	draw_arc(head, 9.5, 0.0, TAU, 30, accent, line_width, true)
	draw_polyline(PackedVector2Array([
		Vector2(-21, 21), Vector2(-18, 10), Vector2(-10, 5), Vector2(10, 5),
		Vector2(18, 10), Vector2(21, 21),
	]), accent, line_width, true)
	draw_dashed_line(Vector2.ZERO, Vector2(0, 24), dim(accent, 0.45), 1.0, 3.0)
	var y := -12.0 if shake else 10.0
	for side in [-1.0, 1.0]:
		var tip := Vector2(47 * side, y)
		draw_line(Vector2(26 * side, y), tip, dim(accent, 0.85), line_width, true)
		draw_polyline(PackedVector2Array([
			tip + Vector2(-6 * side, -5), tip, tip + Vector2(-6 * side, 5),
		]), dim(accent, 0.85), line_width, true)
