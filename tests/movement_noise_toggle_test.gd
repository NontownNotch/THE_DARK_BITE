extends SceneTree
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").start_live = false
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	await physics_frame
	var noise = game.noise
	var key := InputEventKey.new()
	key.keycode = KEY_H
	key.pressed = true
	check(not noise.movement_muted, "default movement sound remains enabled")
	game.gateway._focused = true
	key.keycode = KEY_F8
	game.gateway._unhandled_key_input(key)
	check(not noise.movement_muted, "editor stop key F8 no longer controls noise")
	key.keycode = KEY_H
	check(not noise.sample(game.mother.global_position, 4.5, false, .4).is_empty(), "normal movement still emits")
	game.gateway._focused = true
	game.gateway._unhandled_key_input(key)
	check(noise.movement_muted, "H semantic signal reaches production noise toggle")
	check(game._noise_debug_button.text.contains("静音"), "visible status shows muted")
	var clock: float = noise.current_time()
	var count: int = noise.emitted_count
	check(noise.sample(game.mother.global_position, 4.5, false, .4).is_empty(), "fast movement does not emit when muted")
	check(noise.sample(game.mother.global_position, 1, false, .4).is_empty(), "slow movement does not emit when muted")
	check(noise.emitted_count == count and noise.current_time() > clock, "mute keeps clock advancing without new sound events")
	check(not noise.sample(game.mother.global_position, 0, true, .4).is_empty(), "attacks still emit while movement muted")
	check(not noise.emit_splash(game.mother.global_position, 24, game.mother.get_instance_id()).is_empty(), "splash still emits while movement muted")
	key.echo = true
	game.gateway._unhandled_key_input(key)
	check(noise.movement_muted, "held key repeat cannot toggle repeatedly")
	key.echo = false
	key.pressed = false
	game.gateway._unhandled_key_input(key)
	check(noise.movement_muted, "key release does not toggle")
	key.pressed = true
	game.gateway._focused = false
	game.gateway._unhandled_key_input(key)
	check(noise.movement_muted, "unfocused input cannot toggle")
	game.gateway._focused = true
	game.gateway._unhandled_key_input(key)
	check(not noise.movement_muted, "second H restores normal movement sound")
	check(not noise.sample(game.mother.global_position, 4.5, false, .4).is_empty(), "unmute allows next normal pulse")
	game._noise_debug_button.pressed.emit()
	check(noise.movement_muted, "status button uses same toggle")
	game.reset_loop()
	check(not noise.movement_muted and game._noise_debug_button.text == "H: 移动噪声开", "R resets toggle and visible status")
	print("MOVEMENT_NOISE_TOGGLE: %d checks / %d failures" % [checks, failures])
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
