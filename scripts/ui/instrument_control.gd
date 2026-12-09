@tool
extends Control
## Shared palette and reveal animation for the instrument scenes.

enum State { QUIET, ACTIVE, DANGER, UNKNOWN }

@export var state := State.QUIET:
	set(value):
		state = value
		queue_redraw()
@export var tint := Color.WHITE:
	set(value):
		tint = value
		queue_redraw()
@export_range(0.0, 1.0) var opacity := 1.0:
	set(value):
		opacity = value
		modulate.a = value
@export_range(0.05, 5.0, 0.01) var reveal_seconds := 0.45
@export_range(0.0, 1.0) var reveal := 1.0:
	set(value):
		reveal = value
		queue_redraw()

var _reveal_tween: Tween


func _notification(what: int) -> void:
	if what in [NOTIFICATION_THEME_CHANGED, NOTIFICATION_RESIZED]:
		queue_redraw()


func palette(token: StringName) -> Color:
	return get_theme_color(token, &"Instrument") * tint


func state_color() -> Color:
	match state:
		State.ACTIVE: return palette(&"signal")
		State.DANGER: return palette(&"danger")
		State.UNKNOWN: return palette(&"muted")
	return palette(&"ink")


func dim(color: Color, alpha: float) -> Color:
	color.a *= clampf(alpha, 0.0, 1.0)
	return color


func animate_reveal(appear: bool, speed := 1.0) -> void:
	if _reveal_tween:
		_reveal_tween.kill()
	_reveal_tween = create_tween()
	_reveal_tween.set_speed_scale(speed)
	_reveal_tween.tween_property(self, "reveal", 1.0 if appear else 0.0, reveal_seconds) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
