extends CanvasLayer

const MAIN_MENU := preload("res://scenes/ui/main_menu.tscn")
const SPLASH_SECONDS := 5.0
const FADE_SECONDS := 0.5

@onready var artwork: TextureRect = $Backdrop/Artwork


func _ready() -> void:
	var fade := create_tween()
	fade.tween_property(artwork, ^"self_modulate:a", 1.0, FADE_SECONDS)
	fade.tween_interval(SPLASH_SECONDS - 2.0 * FADE_SECONDS)
	fade.tween_property(artwork, ^"self_modulate:a", 0.0, FADE_SECONDS)
	await fade.finished

	var error := get_tree().change_scene_to_packed(MAIN_MENU)
	if error != OK:
		push_error("Could not open the main menu: %s" % error_string(error))
