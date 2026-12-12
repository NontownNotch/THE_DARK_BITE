extends Node
## Shows the opening's individual alarm letter in the debug overlay.

const AlarmEvents = preload("res://scripts/guard_loop/guard_alarm_events.gd")

var _events: AlarmEvents
var _letter: Label
var _overlay: CanvasLayer


func bind(events: AlarmEvents, letter: Label, overlay: CanvasLayer) -> void:
	_events = events
	_letter = letter
	_overlay = overlay
	_overlay.visibility_changed.connect(_update_letter)
	_events.danger_changed.connect(_update_letter.unbind(1))
	_events.scope_changed.connect(_update_letter.unbind(1))
	_update_letter()


func has_individual_alarm() -> bool:
	return _events.active_dangers().any(func(event: Dictionary) -> bool: return event.mark_location)


func _update_letter() -> void:
	_letter.visible = _overlay.visible and has_individual_alarm()
