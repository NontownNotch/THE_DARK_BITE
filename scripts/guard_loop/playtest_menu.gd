extends CanvasLayer

signal restart_requested
signal collision_debug_requested
signal movement_noise_toggle_requested

var _panel: PanelContainer
var _status: Label
var _noise_button: Button


func _ready() -> void:
	var layout := VBoxContainer.new()
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	layout.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	var toggle := Button.new()
	toggle.text = "试玩菜单 [M]"
	toggle.focus_mode = Control.FOCUS_NONE
	toggle.pressed.connect(_toggle)
	layout.add_child(toggle)
	_panel = PanelContainer.new()
	_panel.hide()
	layout.add_child(_panel)
	var column := VBoxContainer.new()
	_panel.add_child(column)
	_status = Label.new()
	_status.name = "GuardStatus"
	column.add_child(_status)
	var restart := Button.new()
	restart.name = "RestartQuietGuard"
	restart.text = "重开平静守护（固定开局）[R]"
	restart.focus_mode = Control.FOCUS_NONE
	restart.pressed.connect(restart_requested.emit)
	column.add_child(restart)
	var collision := Button.new()
	collision.text = "母鳄碰撞线框 [B]"
	collision.focus_mode = Control.FOCUS_NONE
	collision.pressed.connect(collision_debug_requested.emit)
	column.add_child(collision)
	_noise_button = Button.new()
	_noise_button.focus_mode = Control.FOCUS_NONE
	_noise_button.pressed.connect(movement_noise_toggle_requested.emit)
	column.add_child(_noise_button)


func _process(_delta: float) -> void:
	if _panel.visible:
		var status: Dictionary = get_parent().guard_status()
		var state: String = "平静守护" if status.state == &"GUARD" else str(status.state)
		_status.text = "%s\n母鳄 %d · 幼体 %d · 泰加蜥 %d · 美洲豹 %d" % [
			state, status.mother, status.juveniles, status.tegu, status.jaguar]
		_noise_button.text = "移动噪声%s [H]" % ("关" if get_parent().noise.movement_muted else "开")


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_M: _toggle()
		KEY_B: collision_debug_requested.emit()
		_: return
	get_viewport().set_input_as_handled()


func _toggle() -> void:
	_panel.visible = not _panel.visible
