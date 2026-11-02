extends SceneTree
## Native hardware remains UNVERIFIED here; fake samples exercise gateway safety.

const Gateway = preload("res://scripts/core/input_gateway.gd")
const Adapter = preload("res://scripts/input/dualsense_adapter.gd")

class FakeController extends "res://scripts/input/dualsense_adapter.gd":
	var frame := {"connected": true, "calibrating": false, "valid": true,
		"forward": 0.75, "left": 0.0, "right": 0.0, "source": "synthetic pitch"}
	func sample(_delta: float) -> Dictionary:
		return frame.duplicate()
	func select(id: int) -> void:
		device = id
	func calibrate() -> void:
		frame.calibrating = true

var gateway
var failures := 0
var checks := 0
var resets := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	gateway = Gateway.new()
	gateway.controller.free()
	gateway.controller = FakeController.new()
	root.add_child(gateway)
	gateway.reset_requested.connect(func(): resets += 1)
	_check(gateway.read_intent().source == "keyboard_demo", "keyboard default")
	Input.action_press("intent_forward")
	Input.action_press("intent_left")
	var intent: Dictionary = gateway.read_intent()
	_check(intent.forward == 1.0 and intent.side == -1, "keyboard independent of missing hardware")
	Input.action_release("intent_forward")
	Input.action_release("intent_left")
	_key(KEY_F2)
	if Input.get_connected_joypads().is_empty():
		_check(gateway.mode == "keyboard_demo", "F2 no device safely remains keyboard")
	gateway.mode = "live_hardware"
	_key(KEY_F2, true)
	_check(gateway.mode == "live_hardware", "key echo cannot toggle mode")
	_no_camera()
	for side in [-1, 0, 1, 0]:
		_pose(side)
		intent = gateway.read_intent()
		_check(intent.side == side and intent.forward == 0.75, "fresh Pose side %d" % side)
	# Receiver not processing: consumption itself must expire an old packet.
	gateway.pose._last_valid_ms = Time.get_ticks_msec() - 400
	intent = gateway.read_intent()
	_check(intent.side == 0 and intent.forward == 0.75 and not intent.attack_pressed, "stale Pose clears only side, fresh controller remains usable")
	Input.action_press("intent_back")
	Input.action_press("intent_right")
	intent = gateway.read_intent()
	_check(intent.side == 1 and intent.forward == -1.0 and "keyboard" in intent.source, "lost Pose keyboard takeover")
	Input.action_release("intent_back")
	Input.action_release("intent_right")
	_pose(0)
	gateway.controller.frame.valid = false
	_pose(-1)
	intent = gateway.read_intent()
	_check(intent.forward == 0.0 and intent.side == -1, "invalid motion stops forward without blocking fresh Pose")
	gateway.controller.frame.valid = true
	gateway.controller.frame.calibrating = true
	_check(gateway.read_intent().forward == 0.0, "calibration blocks movement")
	gateway.controller.frame.calibrating = false
	_key(KEY_R)
	_check(resets == 1 and gateway.controller.frame.calibrating, "R resets loop and recalibrates")
	gateway.controller.frame.calibrating = false
	_key(KEY_F2)
	_check(gateway.mode == "keyboard_demo", "F2 leaves hardware")
	_triggers()
	_pitch()
	gateway.mode = "live_hardware"
	gateway.controller.device = 42
	gateway._connection_changed(42, false)
	_check(gateway.mode == "keyboard_demo", "disconnect event immediately demotes")
	gateway._connection_changed(42, true)
	_check(gateway.mode == "keyboard_demo", "reconnect cannot auto resume")
	gateway.mode = "live_hardware"
	gateway.controller.frame.connected = false
	_check(gateway.read_intent().forward == 0.0 and gateway.mode == "keyboard_demo", "poll disconnect also demotes")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check(gateway.read_intent().source == "unfocused", "focus loss neutralizes input")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	print("INPUT_GATEWAY_TEST: %s (%d checks, %d failures)" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	quit(0 if failures == 0 else 1)


func _no_camera() -> void:
	# No Pose packet ever received: use the real gateway read path with fresh controller samples.
	var intent: Dictionary = gateway.read_intent()
	_check(gateway.pose.tracking_lost and intent.side == 0 and intent.forward == 0.75,
		"no camera: live controller forward survives missing Pose")
	gateway.controller.frame.forward = -0.5
	_check(gateway.read_intent().forward == -0.5, "no camera: live controller reverse")
	gateway.controller.frame.forward = 0.0
	_check(gateway.read_intent().forward == 0.0, "no camera: controller neutral stops movement")
	gateway.controller.frame.left = 0.9
	gateway.controller.frame.right = 0.9
	_check(gateway.read_intent().attack_pressed, "no camera: joint trigger rising edge reaches game intent")
	_check(not gateway.read_intent().attack_pressed, "no camera: held triggers cannot repeat")
	gateway.controller.frame.left = 0.0
	gateway.controller.frame.right = 0.0
	gateway.controller.frame.forward = 0.75
	gateway._next_attack_ms = 0
	_check("live_hardware" in gateway.read_intent().source, "no camera: source still identifies live controller")


func _pose(side: int) -> void:
	gateway.pose._publish(side, false, 0.95)
	gateway.pose._last_valid_ms = Time.get_ticks_msec()


func _key(key: Key, echo: bool = false) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = true
	event.echo = echo
	gateway._unhandled_key_input(event)


func _triggers() -> void:
	gateway._armed = false
	_check(not gateway._trigger(1.0, 1.0, 1000), "held on entry cannot attack")
	gateway._trigger(0.0, 0.0, 1000)
	_check(not gateway._trigger(1.0, 0.0, 1000), "one trigger cannot attack")
	_check(gateway._trigger(0.8, 0.8, 1000), "joint press fires once")
	_check(not gateway._trigger(1.0, 1.0, 5000), "held cannot repeat after cooldown")
	gateway._trigger(0.2, 0.5, 5000)
	_check(not gateway._trigger(0.9, 0.9, 5000), "both triggers must release")
	gateway._trigger(0.35, 0.35, 5000)
	_check(gateway._trigger(0.9, 0.9, 5000), "release then press fires again")
	gateway._trigger(0.0, 0.0, 5100)
	_check(not gateway._trigger(0.9, 0.9, 5100), "cooldown rejects rapid re-press")
	_check(not gateway._trigger(0.9, 0.9, 9000), "cooldown does not defer held press")
	gateway._trigger(0.0, 0.0, 9000)
	_check(not gateway._trigger(0.65, 0.65, 9000), "press threshold requires greater than 0.65")
	gateway._next_attack_ms = 0
	var keyboard := {"side": 0, "forward": 0.0, "attack_pressed": false, "source": "keyboard_demo"}
	var frame: Dictionary = gateway.controller.frame.duplicate()
	frame.connected = true
	frame.left = 0.0
	frame.right = 0.0
	gateway._live_intent(keyboard, frame, false, 0)
	frame.left = 0.9
	frame.right = 0.9
	var intent: Dictionary = gateway._live_intent(keyboard, frame, false, 0)
	_check(intent.attack_pressed and intent.attack_strength == "strong", "combined sample exposes strong single edge")
	_check(not gateway._live_intent(keyboard, frame, true, 1).attack_pressed, "Pose loss cannot repeat a held trigger attack")
	_check(not gateway._live_intent(keyboard, frame, false, 0).attack_pressed, "Pose recovery cannot repeat a held trigger attack")
	frame.left = 0.0
	frame.right = 0.0
	frame.valid = false
	frame.calibrating = true
	gateway._live_intent(keyboard, frame, true, 0)
	frame.left = 0.9
	frame.right = 0.9
	gateway._next_attack_ms = 0
	_check(gateway._live_intent(keyboard, frame, true, 0).attack_pressed,
		"buttons work independently of Pose, invalid motion and calibration")
	frame.valid = true
	frame.calibrating = false
	keyboard.side = -1
	keyboard.forward = -1.0
	intent = gateway._live_intent(keyboard, frame, false, 1)
	_check(intent.side == -1 and intent.forward == -1.0, "keyboard overrides conflicting hardware")


func _pitch() -> void:
	var adapter := Adapter.new()
	_check(adapter.sample(0.016).forward == 0.0, "native adapter without device returns neutral")
	_check(adapter._gravity_valid(Vector3(0, -9.81, 0)) and not adapter._gravity_valid(Vector3.ZERO), "gravity validity")
	_check(not adapter._gravity_valid(Vector3(NAN, 0, 0)), "nonfinite gravity rejected")
	var forward := 0.0
	for index in range(120):
		forward = adapter._pitch_forward(30.0, 1.0 / 60.0)
	_check(forward > 0.99 and forward <= 1.0, "relative pitch bounded forward")
	_check(adapter._pitch_forward(0.0, 0.016) == 0.0, "neutral immediately removes old forward")
	_check(adapter._pitch_forward(-30.0, 0.016) <= 0.0, "reversal cannot retain forward")
	for index in range(120):
		forward = adapter._pitch_forward(-30.0, 1.0 / 60.0)
	_check(forward < -0.99, "relative pitch reverse")
	_check(adapter._deadzone(0.1, 0.18, 1.0) == 0.0, "stick fallback deadzone")
	adapter.free()


func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
