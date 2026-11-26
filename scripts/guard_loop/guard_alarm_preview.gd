extends Node
## Playtest sources submit the same entry requests and retreat results as live actors.

const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")

var _alarm: Alarm
var _sources: Array[Node3D] = []
var _status: Label
var _alarm_text := ""
var _reunion_text := ""
var _live_tegu_occupied: Callable
var _enter_preview: Callable


func bind(alarm: Alarm, feedback, column: VBoxContainer, live_tegu_occupied: Callable, enter_preview: Callable) -> void:
	_alarm = alarm
	_live_tegu_occupied = live_tegu_occupied
	_enter_preview = enter_preview
	_alarm.entry_resolved.connect(_entry_resolved)
	feedback.guard_event_reported.connect(_on_feedback)
	_status = Label.new()
	_status.name = "AlarmStatus"
	column.add_child(_status)
	var buttons := HBoxContainer.new()
	column.add_child(buttons)
	for action in [[KEY_J, "弱 [J]"], [KEY_K, "强 [K]"], [KEY_U, "同时 [U]"], [KEY_L, "撤走 [L]"]]:
		var button := Button.new()
		button.text = action[1]
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(handle_key.bind(action[0]))
		buttons.add_child(button)
	update_text()


func handle_key(key: Key) -> bool:
	match key:
		KEY_J: _try_enter(Alarm.TEGU)
		KEY_K: _try_enter(Alarm.JAGUAR)
		KEY_U:
			_try_enter(Alarm.TEGU)
			_try_enter(Alarm.JAGUAR)
		KEY_L:
			for source in _sources:
				_alarm.report_disposition(source, Alarm.Disposition.SAFE_RETREAT)
				source.queue_free()
			_sources.clear()
		_: return false
	return true


func update_text(round_active := true) -> void:
	if not round_active:
		_status.text = "本局已结束"
		return
	var parts := PackedStringArray()
	if not _alarm_text.is_empty():
		parts.append(_alarm_text)
	var remaining := _alarm.respite_remaining()
	if remaining > 0.0:
		parts.append("喘息 %.1f 秒" % remaining)
	if not _reunion_text.is_empty():
		parts.append(_reunion_text)
	_status.text = " · ".join(parts) if not parts.is_empty() else "警报预演"


func _try_enter(species: StringName) -> void:
	if _live_tegu_occupied.call() or not _enter_preview.call():
		return
	if species == Alarm.TEGU and not _alarm.can_spawn_tegu():
		return
	var source := Node3D.new()
	add_child(source)
	_sources.append(source)
	if not _alarm.request_entry(source, species):
		_sources.erase(source)
		source.queue_free()


func _entry_resolved(source: Node3D, _species: StringName, _raises_alarm: bool, allowed: bool) -> void:
	if not allowed and _sources.has(source):
		_sources.erase(source)
		source.queue_free()


func _on_feedback(event: StringName, quality: StringName) -> void:
	var strength := "强" if quality == &"strong" else "弱"
	match event:
		&"alarm_started":
			_alarm_text = strength + "警报"
			_reunion_text = ""
		&"alarm_ended":
			_alarm_text = strength + "警报已解除"
		&"reunion":
			_reunion_text = "轻柔团聚"
