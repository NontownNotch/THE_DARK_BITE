extends SceneTree
## Scene-to-manager-to-adapter wiring with a fake PCM transport; no hardware calls.

class FakePCM extends Resource:
	var endpoint_ready := true
	var owns_triggers := true
	var status := "fake PCM"
	var sent: Array[Dictionary] = []
	var stops := 0
	func play(command: Dictionary) -> bool:
		sent.append(command)
		return true
	func stop() -> void:
		stops += 1
	func close() -> void:
		pass
	func advance(_delta: float) -> void:
		pass

var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(description)


func _run() -> void:
	var lab: Control = load("res://scenes/HapticLab.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	var fake := FakePCM.new()
	lab.adapter.haptic_output = fake
	check(lab.textures.size() == 4, "Four Inspector-editable textures")
	check(lab.composer.command().textures.size() == 2, "Two normalized descriptors")
	check(not lab.textures[0].wav_path.is_empty(), "Recording is default")
	lab._recordings.button_pressed = false
	check(lab.textures[0].wav_path.is_empty(), "Procedural comparison clears recording path")
	lab._recordings.button_pressed = true
	check(not lab.textures[0].wav_path.is_empty(), "Recording toggle restores original path")
	lab._choose(2)
	check(fake.sent.size() == 1, "Lab routes PCM through manager and adapter")
	check(fake.sent.back().textures[0].kind == "Water Turbulence", "Selected texture reaches transport")
	check(fake.sent.back().textures[0].path.ends_with("water_turbulence.wav"), "Named recording path reaches worker")
	lab._side(0.0, 1.0)
	check(fake.sent.back().left == 0.0 and fake.sent.back().right == 1.0, "Independent right actuator")
	lab._sliders.blend.value = 0.5
	lab._play()
	check(fake.sent.back().mix == 0.5, "UI mixture reaches composer")
	lab.feedback._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not lab.feedback.play_haptic(lab.composer), "Focus loss gates playback")
	check(fake.stops > 0, "Focus loss reaches transport stop")
	lab.feedback._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var stop_key := InputEventKey.new()
	stop_key.keycode = KEY_SPACE
	stop_key.pressed = true
	var before: int = fake.stops
	lab._input(stop_key)
	check(fake.stops > before, "Space stops before focused UI consumes it")
	lab.free()
	print("HAPTIC_LAB_TEST: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
