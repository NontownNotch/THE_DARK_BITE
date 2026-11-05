extends Control
## Independent H01 bench; no game loop, enemies, camera or MediaPipe.

@export var textures: Array[HapticTexture] = []
@export var composer: HapticComposer
@export_file("*.wav") var splash_sample := "res://assets/haptics/water_splash.wav"
var adapter: Node
var feedback: Node
var _status: Label
var _box: VBoxContainer
var _secondary: OptionButton
var _sliders: Dictionary = {}
var _file: FileDialog
var _recordings: CheckButton
var _source_paths: Array[String] = []
var _note := "Connect USB first. Physical haptics remain UNVERIFIED."


func _ready() -> void:
	get_tree().auto_accept_quit = false
	adapter = preload("res://scripts/input/dualsense_adapter.gd").new()
	feedback = preload("res://scripts/feedback/feedback_manager.gd").new()
	add_child(adapter)
	add_child(feedback)
	feedback.adapter = adapter
	feedback.audio_gain = 0.0
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)
	_box = VBoxContainer.new()
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_box)
	_label("THE DARK BITE / HapticLab H01", 26)
	_label("C Connect | 1-4 textures | 5 Blend | 6 Splash | B Recordings/Synthesis | R Rumble | Space STOP | Esc Quit")
	_label("USB PCM16 48kHz / channels 3-4 / <=6 seconds / output peak <=0.85 / physical UNVERIFIED")
	_label("Recordings: Stream Sounds — kurt (CC BY 3.0); wood — Joao_Janz; splash — rubberduck (CC0). Sources/licenses: assets/haptics/SOURCES.json", 14)
	_status = _label("")
	var controls := HBoxContainer.new()
	_box.add_child(controls)
	_button(controls, "Connect USB", _connect_usb)
	_button(controls, "Rumble (0.3s)", _rumble)
	_button(controls, "STOP", func(): feedback.stop(); _note = "Stopped")
	_button(controls, "Import PCM48k WAV", func(): _file.popup_centered_ratio(0.8))
	var sources := HBoxContainer.new()
	_box.add_child(sources)
	_recordings = CheckButton.new()
	_recordings.text = "Use recordings (B); applies on next Play"
	_recordings.button_pressed = true
	for texture in textures:
		_source_paths.append(texture.wav_path)
	_recordings.toggled.connect(_set_recordings)
	sources.add_child(_recordings)
	_button(sources, "6 Recorded Water Splash", _import_wav.bind(splash_sample))
	var presets := HBoxContainer.new()
	_box.add_child(presets)
	for index in range(textures.size()):
		_button(presets, "%d %s" % [index + 1, textures[index].kind], _choose.bind(index))
	var routing := HBoxContainer.new()
	_box.add_child(routing)
	_button(routing, "Left only", _side.bind(1.0, 0.0))
	_button(routing, "Right only", _side.bind(0.0, 1.0))
	_button(routing, "Both", _side.bind(1.0, 1.0))
	_button(routing, "5 Blend / Replay", _play)
	_secondary = OptionButton.new()
	for texture in textures:
		_secondary.add_item("Secondary: " + texture.kind)
	_secondary.select(1)
	_secondary.item_selected.connect(func(index: int): composer.secondary = textures[index])
	routing.add_child(_secondary)
	for spec in [["strength", 0.0, 1.0], ["output_gain", 0.0, 4.0], ["speed", 0.0, 1.0], ["roughness", 0.0, 1.0],
		["blend", 0.0, 1.0], ["left", 0.0, 1.0], ["right", 0.0, 1.0],
		["seconds", 0.2, 6.0], ["fade_in", 0.02, 1.0], ["fade_out", 0.02, 1.0], ["crossfade", 0.02, 1.0]]:
		_slider(spec[0], spec[1], spec[2])
	_label("Sliders apply on next Play. Switch while playing to compare crossfades. Rapid switches during a fade are rejected.")
	_file = FileDialog.new()
	_file.access = FileDialog.ACCESS_FILESYSTEM
	_file.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_file.filters = PackedStringArray(["*.wav ; Haptic PCM16 stereo or silent-1/2 quad, 48kHz, <=6s"])
	_file.file_selected.connect(_import_wav)
	add_child(_file)
	Input.joy_connection_changed.connect(_joy_changed)


func _label(text: String, size: int = 16) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", size)
	_box.add_child(label)
	return label


func _button(parent: Node, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.pressed.connect(callback)
	parent.add_child(button)


func _slider(key: String, minimum: float, maximum: float) -> void:
	var row := HBoxContainer.new()
	_box.add_child(row)
	var label := Label.new()
	label.custom_minimum_size.x = 155
	label.text = key
	row.add_child(label)
	var value := SpinBox.new()
	value.min_value = minimum
	value.max_value = maximum
	value.step = 0.01
	value.value = composer.get(key)
	value.value_changed.connect(func(number: float): composer.set(key, number))
	row.add_child(value)
	_sliders[key] = value


func _connect_usb() -> void:
	feedback.stop()
	adapter.select(-1)
	var candidates: Array[int] = []
	for id in Input.get_connected_joypads():
		var name_lower := Input.get_joy_name(id).to_lower()
		if "dualsense" in name_lower or "ps5" in name_lower or "wireless controller" in name_lower:
			candidates.append(id)
	if candidates.size() == 1:
		adapter.select(candidates[0])
	adapter.haptic_output.connect_usb() # Worker independently checks Sony ID, USB and endpoint.
	_note = "USB probe requested; rumble input candidate count: %d" % candidates.size()


func _choose(index: int) -> void:
	composer.primary = textures[index]
	_sliders.blend.value = 0.0
	_play()


func _set_recordings(enabled: bool) -> void:
	for i in range(textures.size()):
		textures[i].wav_path = _source_paths[i] if enabled else ""
	_note = "Next 1-4 Play: %s" % ("recorded audio texture" if enabled else "procedural comparison")


func _play() -> void:
	_note = "%s + %s: request %s; physical UNVERIFIED" % [composer.primary.kind,
		composer.secondary.kind, "sent" if feedback.play_haptic(composer) else "unavailable"]


func _side(left: float, right: float) -> void:
	_sliders.left.value = left
	_sliders.right.value = right
	_play()


func _rumble() -> void:
	_note = "STANDARD RUMBLE: request %s; physical UNVERIFIED" % (
		"sent" if feedback.compare_haptic_rumble() else "unavailable")


func _import_wav(path: String) -> void:
	var texture := HapticTexture.new()
	texture.kind = "WAV"
	texture.wav_path = path
	composer.primary = texture
	_sliders.blend.value = 0.0
	_play() # Strict worker validation; malformed resources fail closed and require reconnect.


func _joy_changed(id: int, connected: bool) -> void:
	if not connected and id == adapter.device:
		feedback.stop()
		adapter.select(-1)
		_note = "Disconnected; stopped. Reconnect explicitly before replay."


func _process(_delta: float) -> void:
	_status.text = "%s\nRumble: %s / physical UNVERIFIED\n%s" % [_note,
		"request API available" if adapter.connected() else "unavailable", adapter.haptic_output.status]


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	match event.keycode:
		KEY_C: _connect_usb()
		KEY_1, KEY_2, KEY_3, KEY_4: _choose(event.keycode - KEY_1)
		KEY_5: _sliders.blend.value = 0.5; _play()
		KEY_6: _import_wav(splash_sample)
		KEY_B: _recordings.button_pressed = not _recordings.button_pressed
		KEY_R: _rumble()
		KEY_SPACE: feedback.stop(); _note = "Stopped"
		KEY_ESCAPE: _quit()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo():
		if event.keycode == KEY_SPACE:
			feedback.stop()
			_note = "Stopped"
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE:
			_quit()


func _quit() -> void:
	feedback.stop()
	adapter.haptic_output.close()
	get_tree().quit()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_instance_valid(feedback):
		feedback.stop()
		_note = "Focus lost; stopped. Play again manually."
