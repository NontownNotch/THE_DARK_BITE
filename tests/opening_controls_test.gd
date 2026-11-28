extends SceneTree
## Drives physical key events through the independent opening, without devices.

const Opening = preload("res://scenes/opening/opening_controls.tscn")

var bay
var failures := 0
var checks := 0
var splash_count := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	bay = Opening.instantiate()
	root.add_child(bay)
	bay.splash.splashed.connect(func(_point): splash_count += 1)
	await _frames(4)
	var mother: Node3D = bay.mother
	var start := mother.global_position
	var camera_start: Vector3 = bay.camera_rig.camera.global_position
	print("O02 controllers=%s torso=%s offset=%s camera=%s splash=%.2f/%.2f bite=%.2f/%.2f" % [
		Input.get_connected_joypads(), mother._body_shape.size, mother._body_shape_offset, bay.camera_rig.default_profile,
		bay.splash.windup_seconds, bay.splash.cooldown_seconds, bay.combat.windup_seconds, bay.combat.attack_cooldown])
	_check(bay._bite_available and bay.gateway.mode == "keyboard_demo", "production P06 and device-free keyboard startup")
	_check("W 前进" in bay.controls.text and "E 快转" in bay.controls.text and "Q 甩水" in bay.controls.text, "keyboard prompts")
	_check(bay.camera_rig.camera == root.get_camera_3d(), "production follow camera starts active")
	_key(KEY_F4, true)
	await _frames(3)
	_key(KEY_F4, false)
	_check(bay.camera_rig._overview == root.get_camera_3d() and bay.map_signs.visible, "F4 opens labelled map overview")
	_key(KEY_F4, true)
	await _frames(3)
	_key(KEY_F4, false)
	_check(bay.camera_rig.camera == root.get_camera_3d() and not bay.map_signs.visible, "follow view hides staging labels")
	_key(KEY_W, true)
	await _frames(20)
	_key(KEY_W, false)
	_check(mother.global_position.z < start.z - 0.8, "W advances the motor")
	_check(bay.camera_rig.camera.global_position.distance_to(camera_start) > 0.35, "follow camera tracks movement")
	await _reset()

	_key(KEY_Q, true)
	await _frames(2)
	_check(bay.splash.pending and splash_count == 0, "Q begins the existing water windup")
	await _frames(18)
	_key(KEY_Q, false)
	_check(splash_count == 1 and absf(mother.rotation.y) < 0.001, "Q emits once without quick turn")
	_key(KEY_Q, true)
	await _frames(20)
	_key(KEY_Q, false)
	_check(splash_count == 1 and bay.splash.cooldown > 0.0, "splash cooldown blocks a second press")
	await _reset()
	bay.water.enabled = false
	_key(KEY_Q, true)
	await _frames(3)
	_key(KEY_Q, false)
	_check(not bay.splash.pending and bay.splash.reason == "not_water", "dry splash is rejected")
	bay.water.enabled = true

	_key(KEY_E, true)
	await _frames(3)
	_check(mother.motion_state == mother.Motion.QUICK_TURN, "E starts the production quick turn")
	await _frames(100)
	_check(absf(absf(mother.rotation.y) - PI) < 0.001, "holding E past cooldown turns exactly once")
	_check((mother.global_position - start).slide(Vector3.UP).length() < 0.02 and splash_count == 1,
		"turn stays in place horizontally and does not splash")
	_check((-bay.camera_rig.camera.global_basis.z).dot(-mother.global_basis.z) > 0.45, "camera follows the new heading")
	_key(KEY_E, false)
	await _frames(2)
	_key(KEY_E, true)
	await _frames(3)
	_check(mother.motion_state == mother.Motion.QUICK_TURN, "release and press rearms E")
	await _frames(32)
	_key(KEY_E, false)
	await _reset()

	var wall := _wall(start + Vector3(-1.5, 0, -1), Vector3(0.25, 2, 8))
	await _frames(3)
	_key(KEY_E, true)
	await _frames(36)
	_key(KEY_E, false)
	_check(absf(absf(mother.rotation.y) - PI) < 0.001
		and (mother.global_position - start).slide(Vector3.UP).length() < 0.02, "E completes an in-place half turn against a wall")
	wall.free()
	await _reset()

	_key(KEY_SPACE, true)
	await _frames(3)
	_check(bay.combat.stage == bay.combat.Stage.WINDUP and bay.combat.last_result.is_empty(), "Space starts the existing bite windup")
	var attack_id: int = bay.combat.attack_id
	await _frames(70)
	_key(KEY_SPACE, false)
	var free_bite_distance := start.z - mother.global_position.z
	_check(bay.combat.last_result.get("attack_id") == attack_id and bay.combat.stage == bay.combat.Stage.READY, "bite resolves and recovers once")
	_check(bay.combat.attack_id == attack_id and free_bite_distance > 0.2, "held Space does not repeat the production lunge")
	await _reset()
	wall = _wall(start + Vector3(0, 0, -2.8), Vector3(5, 2, 0.2))
	await _frames(3)
	_key(KEY_SPACE, true)
	await _frames(70)
	_key(KEY_SPACE, false)
	_check(start.z - mother.global_position.z < free_bite_distance - 0.1, "bite lunge stops on collision")
	wall.free()
	await _reset()

	await _focus_cycle(start)
	await _debug_controls()
	await _test_direct_cave()

	_key(KEY_F3, true)
	await _frames(3)
	_key(KEY_F3, false)
	_check(bay.gateway.mode == "live_hardware" and not bay.gateway.pose_enabled and bay.gateway.pose.bridge_pid < 0, "USB-only mode leaves camera bridge stopped")
	var overlay = bay.get_node("DebugOverlay")
	_check(not overlay._preview_panel.visible, "USB-only mode keeps the preview closed")
	_key(KEY_F3, true)
	await _frames(3)
	_key(KEY_F3, false)
	_check(bay.gateway.mode == "keyboard_demo", "F3 returns to keyboard")
	bay.free()
	var event := InputEventKey.new()
	event.physical_keycode = KEY_E
	_check(not InputMap.action_has_event("intent_quick_turn", event), "opening key binding does not leak to Main")

	print("OPENING_CONTROLS_TEST: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _debug_controls() -> void:
	var overlay = bay.get_node("DebugOverlay")
	_check(not overlay.visible, "opening starts with the parameter panel hidden")
	await _tap(KEY_F1)
	var status: String = overlay._label.text
	_check(overlay.visible and not bay.controls.visible and "咬合 READY" in status
		and "速度" in status and "splash cooldown" in status,
		"F1 shows live opening parameters")
	var motor = bay.mother._motor
	await _tap(KEY_B)
	_check(motor._body_debug.visible and motor._head_debug.visible, "B shows production torso and snout collision previews")
	await _tap(KEY_B)
	_check(not motor._body_debug.visible and not motor._head_debug.visible, "B hides both collision previews")
	# Simulate camera mode with no bridge; the shared receiver test covers the JPEG transport.
	bay.gateway.mode = "live_hardware"
	await _frames(3)
	_check(overlay._preview_panel.visible, "camera mode in the opening exposes the shared preview panel")
	await _tap(KEY_F1)
	_check(not overlay.visible and bay.controls.visible and overlay._preview_panel.visible,
		"F1 restores controls and leaves the preview visible")
	await _tap(KEY_V)
	_check(not overlay._preview_panel.visible, "V hides the preview")
	await _tap(KEY_V)
	_check(overlay._preview_panel.visible, "V brings the preview back")
	bay.gateway.set_live(false)


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


func _test_direct_cave() -> void:
	var body: CharacterBody3D = bay.mother._motor.body
	var cave_start: Vector3 = bay.cave_guide.to_global(bay.cave_guide.curve.get_point_position(0))
	body.global_transform = Transform3D(Basis.IDENTITY, Vector3(cave_start.x, 0.18, cave_start.z + 1.0))
	await _frames(3)
	_key(KEY_W, true)
	await _frames(68)
	_key(KEY_W, false)
	_check(body.position.z < cave_start.z - 0.3, "production mother advances through the narrower straight channel")
	bay.mother.clear_motion()
	body.global_transform = Transform3D(Basis.IDENTITY, Vector3(cave_start.x, 0.18, cave_start.z - 1.2))
	await _frames(3)
	_key(KEY_S, true)
	await _frames(120)
	_key(KEY_S, false)
	_check(body.position.z > cave_start.z + 0.9, "production mother reverses through the narrower straight channel")

	var entry_z: float = bay.get_node("Bay/Marks/BypassEntrance").global_position.z
	body.global_transform = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(2.5, 0.18, entry_z))
	await _frames(3)
	_key(KEY_W, true)
	await _frames(118)
	_key(KEY_W, false)
	_check(body.position.x > 10.5, "production mother advances through the narrower crosswise channel")

	var bypass: Path3D = bay.get_node("Bay/Routes/MudBypass")
	var rear_bend := bypass.to_global(bypass.curve.get_point_position(3))
	body.global_transform = Transform3D(Basis.IDENTITY, Vector3(rear_bend.x + 0.15, 0.18, rear_bend.z))
	await _frames(3)
	_key(KEY_W, true)
	await _frames(120)
	_key(KEY_W, false)
	_check(body.position.z < rear_bend.z - 8.0, "production mother advances along the tightened rear bypass")

	body.global_transform = Transform3D(Basis.IDENTITY, Vector3(cave_start.x + 0.25, 0.18, cave_start.z + 0.2))
	await _frames(3)
	_key(KEY_D, true)
	_key(KEY_W, true)
	await _frames(3)
	_check(not bay.cave_guide.active, "explicit keyboard steering takes priority at the cave approach")
	_key(KEY_D, false)
	await _frames(72)
	_check(bay.cave_guide.active, "an off-centre approach acquires guidance")
	_key(KEY_W, false)
	await _frames(3)
	var stopped := body.global_position
	await _frames(12)
	_check(not bay.cave_guide.active and (body.global_position - stopped).slide(Vector3.UP).length() < 0.02,
		"release stops guided travel before the cave")
	_key(KEY_W, true)
	var assisted := false
	var turned := false
	var covered := false
	for tick in 1700:
		await _frames(1)
		assisted = assisted or bay.cave_guide.active
		turned = turned or body.global_rotation.y > 1.0
		covered = covered or bay.cave_cue.visible
		if body.global_position.x < -4.5:
			break
		if tick % 180 == 179:
			print("cave guide: body=%s yaw=%.3f assist=%s" % [
				body.global_position, body.global_rotation.y, bay.cave_guide.active])
	_key(KEY_W, false)
	_check(assisted and turned and covered, "forward alone guides the production mother around the bend and inside the cave")
	_check(body.position.x < -4.5 and not bay.cave_cue.visible, "production mother exits the cave into the west reach")
	await _reset()


func _focus_cycle(start: Vector3) -> void:
	_key(KEY_Q, true)
	await _frames(3)
	_check(bay.splash.pending, "splash is pending before focus loss")
	for key in [KEY_W, KEY_E, KEY_SPACE]:
		_key(key, true)
	bay.gateway.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var attack_id: int = bay.combat.attack_id
	bay.gateway.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await _frames(30)
	_check(not bay.splash.pending and splash_count == 1, "focus interruption cancels a splash windup")
	_check(bay.combat.attack_id == attack_id and (bay.mother.global_position - start).slide(Vector3.UP).length() < 0.02
		and absf(bay.mother.rotation.y) < 0.001, "W/E/Space/Q stay neutral while held across focus")
	for key in [KEY_W, KEY_E, KEY_SPACE, KEY_Q]:
		_key(key, false)
	await _frames(3)
	_key(KEY_W, true)
	await _frames(20)
	_key(KEY_W, false)
	_check(bay.mother.global_position.z < start.z - 0.8, "fresh input after full release resumes movement")


func _wall(point: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	body.position = point
	bay.add_child(body)
	return body


func _reset() -> void:
	_key(KEY_R, true)
	await _frames(2)
	_key(KEY_R, false)
	await _frames(3)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for index in count:
		await physics_frame


func _check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
	print("%s %s" % ["PASS" if condition else "FAIL", label])
