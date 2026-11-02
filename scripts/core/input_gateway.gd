extends Node
## Keyboard-only Task 03 input. No hardware or Pose data is consumed.

signal reset_requested

const KEY_BINDINGS := {
	"intent_forward": KEY_W, "intent_back": KEY_S,
	"intent_left": KEY_A, "intent_right": KEY_D, "intent_attack": KEY_SPACE,
}


func _ready() -> void:
	for action in KEY_BINDINGS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = KEY_BINDINGS[action]
			InputMap.action_add_event(action, key)


func read_intent() -> Dictionary:
	return {
		"side": int(Input.get_axis("intent_left", "intent_right")),
		"forward": Input.get_axis("intent_back", "intent_forward"),
		"attack_pressed": Input.is_action_just_pressed("intent_attack"),
		"source": "keyboard_demo",
	}


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_R:
		reset_requested.emit()
