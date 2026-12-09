@tool
extends "res://scripts/ui/instrument_control.gd"

@export var title := "危险信号":
	set(value):
		title = value
		queue_redraw()
@export var detail := "幼体求救 · 模拟":
	set(value):
		detail = value
		queue_redraw()
@export_range(0.0, 1.0) var glow_strength := 0.62:
	set(value):
		glow_strength = value
		queue_redraw()
@export_range(0.05, 3.0, 0.01) var decay_seconds := 0.84
@export_range(0.0, 1.0) var flare := 0.2:
	set(value):
		flare = value
		queue_redraw()

var _pulse: Tween


func pulse(speed := 1.0) -> void:
	if _pulse:
		_pulse.kill()
	_pulse = create_tween()
	_pulse.set_speed_scale(speed)
	_pulse.tween_property(self, "flare", 1.0, reveal_seconds * 0.45)
	_pulse.tween_property(self, "flare", 0.20, decay_seconds).set_ease(Tween.EASE_OUT) \
		.set_trans(Tween.TRANS_CUBIC)


func _draw() -> void:
	if reveal <= 0.0 or size.x <= 0.0 or size.y <= 0.0:
		return
	var accent := state_color()
	var right := size.x - 1.0
	var bottom := size.y - 1.0
	var cut := minf(12.0, minf(right, bottom) * 0.4)
	var outline := PackedVector2Array([
		Vector2(0, 0), Vector2(right - cut, 0), Vector2(right, cut),
		Vector2(right, bottom), Vector2(cut, bottom), Vector2(0, bottom - cut),
	])
	draw_colored_polygon(outline, dim(accent, (0.07 + flare * glow_strength * 0.09) * reveal))
	var top_length := (right - cut) * reveal
	draw_line(Vector2.ZERO, Vector2(top_length, 0), dim(accent, 0.77), 1.0, true)
	draw_line(Vector2(0, bottom - cut), Vector2.ZERO, dim(accent, 0.92 * reveal), 3.0, true)
	draw_line(Vector2(cut, bottom), Vector2(cut + (right - cut) * reveal, bottom),
		dim(accent, 0.34), 1.0, true)
	for index in 3:
		var stripe_x := right - cut - 7.0 - index * 9.0
		draw_line(Vector2(stripe_x, 7), Vector2(stripe_x + 4, 3), dim(accent, 0.64 * reveal), 1.0, true)
	var icon := Vector2(39.0, size.y * 0.51)
	_draw_jaw(icon, dim(accent, reveal))
	var title_font := get_theme_font(&"font", &"InstrumentSection")
	var detail_font := get_theme_font(&"font", &"InstrumentLabel")
	var title_size := get_theme_font_size(&"font_size", &"InstrumentSection")
	var detail_size := get_theme_font_size(&"font_size", &"InstrumentLabel")
	var text_width := maxf(size.x - 88.0, 1.0)
	draw_string(title_font, Vector2(77, size.y * 0.47), title,
		HORIZONTAL_ALIGNMENT_LEFT, text_width, title_size, dim(accent, reveal))
	draw_string(detail_font, Vector2(77, size.y * 0.77), detail,
		HORIZONTAL_ALIGNMENT_LEFT, text_width, detail_size, dim(accent, 0.74 * reveal))


func _draw_jaw(center: Vector2, accent: Color) -> void:
	var upper := PackedVector2Array([
		center + Vector2(-20, -13), center + Vector2(-9, -18), center + Vector2(9, -13),
		center + Vector2(23, -4), center + Vector2(10, -2), center + Vector2(7, 3),
		center + Vector2(4, -4), center + Vector2(-2, -2), center + Vector2(-5, 2),
		center + Vector2(-9, -5), center + Vector2(-20, -3),
	])
	var lower := PackedVector2Array([
		center + Vector2(-18, 5), center + Vector2(-8, 7), center + Vector2(-4, 2),
		center + Vector2(0, 9), center + Vector2(9, 11), center + Vector2(15, 6),
		center + Vector2(22, 4), center + Vector2(18, 13), center + Vector2(7, 18),
		center + Vector2(-9, 14),
	])
	var halo := dim(accent, glow_strength * flare * 0.22)
	draw_polyline(upper, halo, 5.0, true)
	draw_polyline(lower, halo, 5.0, true)
	draw_colored_polygon(upper, accent)
	draw_colored_polygon(lower, dim(accent, 0.77))
