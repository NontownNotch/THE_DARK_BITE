extends Node
## Keyboard-only lab adapter; production InputGateway/hardware protocol unchanged.
var _keys: Dictionary = {}

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo:
		_keys[event.physical_keycode] = event.pressed

func read_intent() -> AnimalIntent:
	var x := float(_keys.get(KEY_D, false)) - float(_keys.get(KEY_A, false))
	var y := float(_keys.get(KEY_S, false)) - float(_keys.get(KEY_W, false))
	return AnimalIntent.create(Vector2(x, y), &"Player")

func release_input() -> void:
	_keys.clear()
