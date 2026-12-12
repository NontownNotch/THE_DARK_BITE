extends CanvasLayer

signal restart_requested
signal collision_debug_requested
signal movement_noise_toggle_requested

const Resolver = preload("res://scripts/level01/combat_resolver.gd")
const Receiver = preload("res://scripts/guard_loop/guard_life.gd").Receiver
const JUVENILE_VIEW_KEY := KEY_C
const JAGUAR_SPAWN_KEY := KEY_Y
const JUVENILE_VIEW_OFFSET := Vector3(2.2, 1.65, 2.5)
const JUVENILE_VIEW_SIZE_M := 4.2
const MENU_MARGIN := 16

var _panel: PanelContainer
var _status: Label
var _noise_button: Button
var _tegu_button: Button
var _tegu_countdown_button: Button
var _jaguar_button: Button
var _fear_button: Button
var _teleport_button: Button
var _teleport_pending := false
var _teleport_status := ""
var _juvenile_camera: Camera3D
var _previous_camera: Camera3D
var _mother_health_label: Label3D
var _juvenile_health_label: Label3D
var _juvenile_health_lift := 0.0
var _preview_buttons: Array[Button] = []
var _preview_actors: Dictionary[StringName, Node3D] = {}
var _preview_targets: Dictionary[Node3D, Receiver] = {}
var _next_preview := -1
var _alarm_preview := preload("res://scripts/guard_loop/guard_alarm_preview.gd").new()
var _layout := VBoxContainer.new()
@onready var _guard = get_parent()


func _ready() -> void:
	var layout := _layout
	add_child(layout)
	layout.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, MENU_MARGIN)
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
	restart.text = "从开场重来 [R]" if _guard._opening != null else "重开平静守护（固定开局）[R]"
	restart.focus_mode = Control.FOCUS_NONE
	restart.pressed.connect(restart_requested.emit)
	column.add_child(restart)
	var collision := Button.new()
	collision.name = "CollisionAndRanges"
	collision.text = "碰撞线框与范围 [B]"
	collision.focus_mode = Control.FOCUS_NONE
	collision.pressed.connect(collision_debug_requested.emit)
	column.add_child(collision)
	_noise_button = Button.new()
	_noise_button.focus_mode = Control.FOCUS_NONE
	_noise_button.pressed.connect(movement_noise_toggle_requested.emit)
	column.add_child(_noise_button)
	var attack_audio := OptionButton.new()
	attack_audio.name = "AttackAudioOutput"
	attack_audio.add_item("咬击音效 · 默认音频设备")
	attack_audio.add_item("咬击音效 · DualSense 扬声器")
	attack_audio.tooltip_text = "下次咬击生效。USB 手柄音频不可用时走默认音频设备。"
	attack_audio.focus_mode = Control.FOCUS_NONE
	attack_audio.item_selected.connect(func(index: int): _guard.feedback.attack_on_controller = index == 1)
	column.add_child(attack_audio)
	for title in ["预演 · 蜥咬幼体群 [1]", "预演 · 豹咬幼体群 [2]", "预演 · 豹咬母鳄 [3]"]:
		var button := Button.new()
		button.text = title
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_queue_preview.bind(_preview_buttons.size()))
		column.add_child(button)
		_preview_buttons.append(button)
	_fear_button = Button.new()
	_fear_button.focus_mode = Control.FOCUS_NONE
	_fear_button.pressed.connect(_toggle_juvenile_fear)
	column.add_child(_fear_button)
	var close_view := Button.new()
	close_view.text = "近看第一只幼体 [%s]" % OS.get_keycode_string(JUVENILE_VIEW_KEY)
	close_view.focus_mode = Control.FOCUS_NONE
	close_view.pressed.connect(_toggle_juvenile_camera)
	column.add_child(close_view)
	_teleport_button = Button.new()
	_teleport_button.name = "TeleportJuveniles"
	_teleport_button.text = "幼体传到身边"
	_teleport_button.focus_mode = Control.FOCUS_NONE
	_teleport_button.pressed.connect(func(): _teleport_pending = true)
	column.add_child(_teleport_button)
	add_child(_alarm_preview)
	_alarm_preview.bind(_guard.alarm, _guard.feedback, column, _guard.tegu_pack.occupied, _guard.jaguar.enter_alarm_preview)
	_tegu_button = Button.new()
	_tegu_button.text = "来一组真蜥 [N]"
	_tegu_button.focus_mode = Control.FOCUS_NONE
	_tegu_button.pressed.connect(_guard.tegu_pack.request_spawn)
	column.add_child(_tegu_button)
	_tegu_countdown_button = Button.new()
	_tegu_countdown_button.name = "ToggleTeguCountdown"
	_tegu_countdown_button.text = "暂停泰加蜥生成倒计时"
	_tegu_countdown_button.focus_mode = Control.FOCUS_NONE
	_tegu_countdown_button.pressed.connect(_guard.encounter_clock.toggle_tegu_countdown)
	column.add_child(_tegu_countdown_button)
	_jaguar_button = Button.new()
	_jaguar_button.name = "SpawnJaguar"
	_jaguar_button.text = "来一只美洲豹 [%s]" % OS.get_keycode_string(JAGUAR_SPAWN_KEY)
	_jaguar_button.focus_mode = Control.FOCUS_NONE
	_jaguar_button.pressed.connect(_guard.jaguar.request_spawn)
	column.add_child(_jaguar_button)
	var mother: MeshInstance3D = _guard.mother
	_mother_health_label = _make_health_label(mother, &"MotherHealth")
	_mother_health_label.position.y = mother.get_aabb().end.y + mother.get_aabb().size.y
	_juvenile_health_label = _make_health_label(_guard, &"JuvenileGroupHealth")
	var juveniles: Array[Node3D] = _guard.map.juvenile_anchors()
	if not juveniles.is_empty():
		var bounds := (juveniles.front() as MeshInstance3D).get_aabb()
		_juvenile_health_lift = bounds.end.y + bounds.size.y
	visibility_changed.connect(_update_health_labels)


func set_top_clearance(pixels: float) -> void:
	_layout.position.y = maxf(MENU_MARGIN, pixels)


func _make_health_label(parent: Node3D, label_name: StringName) -> Label3D:
	var label := Label3D.new()
	label.name = label_name
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.hide()
	parent.add_child(label)
	return label


func _process(_delta: float) -> void:
	if is_instance_valid(_juvenile_camera) and _juvenile_camera.current:
		_position_juvenile_camera()
	_update_health_labels()
	if _panel.visible:
		var status: Dictionary = _guard.guard_status()
		var state: String = "平静守护" if status.state == &"GUARD" else "守护失败"
		if status.alarm != &"":
			state = "警报中"
		_status.text = "%s\n母鳄 %d · 幼体 %d · 泰加蜥 %d · 美洲豹 %d\n%s\n%s\n%s" % [
			state, status.mother, status.juveniles, status.tegu, status.jaguar,
			_guard.life.health_text(), _guard.jaguar.playtest_status(), _guard.encounter_clock.playtest_status()]
		var sensed: String = _guard.sortie.playtest_status()
		if not sensed.is_empty():
			_status.text += "\n" + sensed
		var spatial: String = _guard.spatial_hearing.preview_text()
		if not spatial.is_empty():
			_status.text += "\n" + spatial
		var pursuit_status: String = _guard.pursuit.playtest_status()
		if not pursuit_status.is_empty():
			_status.text += "\n" + pursuit_status
		_status.text += "\n" + _guard.pursuit.tally_status()
		if not _teleport_status.is_empty():
			_status.text += "\n" + _teleport_status
		_teleport_button.disabled = not _guard.can_spawn()
		_noise_button.text = "移动噪声%s [H]" % ("关" if _guard.noise.movement_muted else "开")
		_fear_button.text = "解除幼体受惊 [F7]" if _guard.juvenile_group.is_alarm_frozen() else "预演幼体受惊 [F7]"
		_fear_button.disabled = not _guard.can_spawn() or _guard.alarm.species != &""
		_alarm_preview.update_text(_guard.can_spawn())
		_tegu_button.disabled = not _guard.tegu_pack.can_request_spawn()
		_tegu_countdown_button.disabled = not _guard.can_spawn()
		_tegu_countdown_button.text = "恢复泰加蜥生成倒计时" if _guard.encounter_clock.tegu_countdown_paused \
			else "暂停泰加蜥生成倒计时"
		_jaguar_button.disabled = not _guard.jaguar.can_request_spawn()
		for index in _preview_buttons.size():
			_preview_buttons[index].disabled = not _can_preview(index)


func _update_health_labels() -> void:
	var showing := visible and _panel.visible
	_mother_health_label.visible = showing
	if not showing:
		_juvenile_health_label.hide()
		return
	_mother_health_label.text = _guard.life.receiver_for(_guard.mother).health.health_text()
	var positions: PackedVector3Array = _guard.juvenile_positions()
	_juvenile_health_label.visible = not positions.is_empty()
	if positions.is_empty():
		return
	var center := Vector3.ZERO
	for point in positions:
		center += point
	_juvenile_health_label.global_position = center / positions.size() + Vector3.UP * _juvenile_health_lift
	_juvenile_health_label.text = _guard.life.juvenile_group_health_text()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_M: _toggle()
		KEY_B: collision_debug_requested.emit()
		KEY_F7: _toggle_juvenile_fear()
		JUVENILE_VIEW_KEY:
			if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or event.shift_pressed:
				return
			_toggle_juvenile_camera()
		KEY_1, KEY_2, KEY_3:
			if not _panel.visible:
				return
			_queue_preview(event.keycode - KEY_1)
		KEY_N:
			if not _panel.visible:
				return
			_guard.tegu_pack.request_spawn()
		JAGUAR_SPAWN_KEY:
			if not _panel.visible:
				return
			_guard.jaguar.request_spawn()
		_:
			if not _panel.visible or not _guard.can_spawn() or not _alarm_preview.handle_key(event.keycode):
				return
	get_viewport().set_input_as_handled()


func _toggle() -> void:
	_panel.visible = not _panel.visible


func _toggle_juvenile_fear() -> void:
	_guard.toggle_fear_preview()


func _toggle_juvenile_camera() -> void:
	if not _guard.life.active:
		return
	if not is_instance_valid(_juvenile_camera):
		_juvenile_camera = Camera3D.new()
		_juvenile_camera.name = "JuvenilePreviewCamera"
		_juvenile_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		_juvenile_camera.size = JUVENILE_VIEW_SIZE_M
		_guard.add_child(_juvenile_camera)
	if _juvenile_camera.current:
		if is_instance_valid(_previous_camera):
			_previous_camera.make_current()
		else:
			_juvenile_camera.clear_current()
		return
	_previous_camera = get_viewport().get_camera_3d()
	_position_juvenile_camera()
	_juvenile_camera.make_current()


func _position_juvenile_camera() -> void:
	var display: Node3D = _guard._juvenile_displays[0]
	var focus := display.global_position
	focus.y = _guard.map.water_plane.global_position.y
	_juvenile_camera.look_at_from_position(focus + JUVENILE_VIEW_OFFSET, focus)


func _physics_process(delta: float) -> void:
	if not _guard.can_spawn():
		_teleport_pending = false
		return
	if _teleport_pending:
		_teleport_pending = false
		_teleport_juveniles()
	if _next_preview >= 0:
		_start_preview(_next_preview)
		_next_preview = -1
	for actor in _preview_targets:
		if not _guard.can_spawn():
			break
		var resolver: Resolver = actor.get_node("CombatResolver")
		resolver.advance(delta, actor, [_preview_targets[actor]])


func _teleport_juveniles() -> void:
	if not _guard.juvenile_group.teleport_near_mother():
		_teleport_status = "附近没有幼体能下水的位置"
		return
	for display in _guard._juvenile_displays:
		display.reset_travel_sample()
	_teleport_status = "幼体已到母鳄身边"


func _start_preview(index: int) -> void:
	var species := _preview_species(index)
	var actor := _preview_actors.get(species) as Node3D
	if actor == null:
		actor = Node3D.new()
		actor.name = "Preview_" + str(species)
		add_child(actor)
		var attack := Resolver.new()
		attack.name = "CombatResolver"
		actor.add_child(attack)
		_guard.life.register_attacker(actor, attack, species)
		_preview_actors[species] = actor
	var resolver: Resolver = actor.get_node("CombatResolver")
	var juveniles: Array[Node3D] = _guard.map.juvenile_anchors()
	var target_animal: Node3D = _guard.mother
	if index != 2:
		target_animal = juveniles.front() if index == 0 else juveniles.back()
	var target: Receiver = _guard.life.receiver_for(target_animal)
	if resolver.request_attack():
		# Place the preview source once. The resolver checks the moving target at impact.
		actor.global_position = target.global_position + Vector3.BACK * resolver.attack_radius * 0.5
		_preview_targets[actor] = target


func _queue_preview(index: int) -> void:
	if _next_preview < 0 and _can_preview(index):
		_next_preview = index


func _can_preview(index: int) -> bool:
	if not _guard.can_spawn():
		return false
	var actor := _preview_actors.get(_preview_species(index)) as Node3D
	return actor == null or actor.get_node("CombatResolver").stage == Resolver.Stage.READY


func _preview_species(index: int) -> StringName:
	return &"tegu" if index == 0 else &"jaguar"
