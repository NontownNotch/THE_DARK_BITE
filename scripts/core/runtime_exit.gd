extends Node
## Window shortcuts stay available during the splash, menu and paused transitions.

signal debug_visibility_changed(enabled: bool)

var debug_visible := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_window().size_changed.connect(_sync_cursor)
	get_window().focus_entered.connect(_sync_cursor)
	_sync_cursor()


func _sync_cursor() -> void:
	var fullscreen := get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if fullscreen and not debug_visible else Input.MOUSE_MODE_VISIBLE


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_F1:
			debug_visible = not debug_visible
			_sync_cursor()
			debug_visibility_changed.emit(debug_visible)
		KEY_ESCAPE:
			get_tree().quit()
		_:
			return
	get_viewport().set_input_as_handled()
