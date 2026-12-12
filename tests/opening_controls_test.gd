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
	var signs: Node3D = bay.get_node("Bay/Signs")
	_check(not signs.visible and bay.cave_cue.text.is_empty(), "opening starts without floating place names or cave glyph")
	_key(KEY_F4, true)
	await _frames(3)
	_key(KEY_F4, false)
	_check(bay.camera_rig._overview == root.get_camera_3d() and not signs.visible, "F4 opens the overview with place names hidden")
	_key(KEY_F4, true)
	await _frames(3)
	_key(KEY_F4, false)
	_check(bay.camera_rig.camera == root.get_camera_3d() and not signs.visible, "follow view resumes with place names hidden")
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
	_check(not overlay._preview_image.visible, "USB-only mode keeps the preview closed")
	_key(KEY_F3, true)
	await _frames(3)
	_key(KEY_F3, false)
	_check(bay.gateway.mode == "keyboard_demo", "F3 returns to keyboard")
	bay.free()
	var event := InputEventKey.new()
	event.physical_keycode = KEY_E
	_check(not InputMap.action_has_event("intent_quick_turn", event), "opening key binding does not leak to Main")
	await _test_shore_contact_recovery()

	print("OPENING_CONTROLS_TEST: %d checks, %d failures" % [checks, failures])
	quit(0 if failures == 0 else 1)


func _test_shore_contact_recovery() -> void:
	var opening = load("res://scenes/opening/opening_sequence.tscn").instantiate()
	opening.get_node("Bay/InputGateway").start_live = false
	root.add_child(opening)
	opening.set_physics_process(false)
	opening.downstream.guard.set_physics_process(false)
	await _frames(18)
	var mother = opening.mother
	var motor = mother._motor
	_check(motor._water_probe == null, "the opening uses its opening swim policy before departure")
	var cases := [
		["opening bay", Vector3(1.7, -0.0825, 5.0), 270.0],
		["connected riverbed", Vector3(-8.67193, -0.0825, 115.2281), 45.0],
		["guard pool", Vector3(-13.97523, -0.0825, 128.8752), 135.0],
	]
	for index in cases.size():
		if index == 1:
			opening.begin_downstream_departure()
			await _frames(3)
			_check(motor._water_probe != null and motor.avoidance.swim_only
				and not opening.downstream.guard.opening_completed,
				"physical swimming starts at departure before the guard flow begins")
			_test_join_channel(opening)
			_test_join_slopes(opening)
		var start: Vector3 = cases[index][1]
		motor.reset_main_at(Transform3D(Basis(Vector3.UP, deg_to_rad(cases[index][2])), start))
		var wet := true
		var continued := false
		var consecutive := 0
		for frame in 420:
			var previous: Transform3D = mother.global_transform
			mother.advance({"source": "keyboard", "turn": 0.0, "side": 0, "forward": 1.0}, 1.0 / 60.0)
			var current: Transform3D = mother.global_transform
			wet = wet and opening._allows_water_move(previous, current)
			var moved := (current.origin - previous.origin).slide(Vector3.UP).length() > 0.025
			consecutive = consecutive + 1 if moved and motor.avoidance._blocked_travel == 0.0 else 0
			if consecutive >= 12 and (current.origin - start).slide(Vector3.UP).length() > 0.75:
				continued = true
				print("Shore recovery %s resumed by tick %d" % [cases[index][0], frame + 1])
				break
		var finish: Vector3 = mother.global_position
		_check(wet and continued and (finish - start).slide(Vector3.UP).length() > 0.75,
			"%s resumes swimming after pressing into the shore" % cases[index][0])
		for frame in 8:
			mother.advance({"source": "keyboard", "turn": 0.0, "side": 0, "forward": 0.0}, 1.0 / 60.0)
		_check((mother.global_position - finish).slide(Vector3.UP).length() < 0.001,
			"%s stops horizontal travel after releasing W" % cases[index][0])
	opening.downstream.reset()
	_check(motor._water_probe == null and not motor.avoidance.swim_only
		and opening.downstream._outlet.collision_layer != 0, "opening reset restores the initial swim policy and closes the outlet")
	opening.queue_free()
	await process_frame


func _test_join_channel(opening) -> void:
	var mother = opening.mother
	var seam: float = opening.downstream._seam_z
	for route in [
		["west bank", Vector3(-7.0, -0.0825, -7.0), 180.0, 13.0],
		["east bank", Vector3(-2.3, -0.0825, -7.0), 180.0, 13.0],
		["diagonal from the opening", Vector3(-6.35, -0.0825, -3.0), 168.0, 13.0],
		["upstream from the guard pool", Vector3(-7.3, -0.0825, 7.0), -8.0, -9.0],
	]:
		var start: Vector3 = route[1] + Vector3.BACK * seam
		mother._motor.reset_main_at(Transform3D(Basis(Vector3.UP, deg_to_rad(route[2])), start))
		var crossed := false
		for frame in 420:
			mother.advance({"source": "keyboard", "turn": 0.0, "side": 0, "forward": 1.0}, 1.0 / 60.0)
			var z: float = mother.global_position.z - seam
			crossed = z >= route[3] if route[3] > 0.0 else z <= route[3]
			if crossed:
				break
		_check(crossed, "%s lane crosses the joined river without manual correction" % route[0])


func _test_join_slopes(opening) -> void:
	var mother = opening.mother
	var motor = mother._motor
	var seam: float = opening.downstream._seam_z
	var center: float = opening.downstream._origin.global_position.x
	for offset in [-4.0, 1.5]:
		for side in [-1.0, 1.0]:
			var start := Vector3(center + side * 1.8, -0.0825, seam + offset)
			motor.reset_main_at(Transform3D(Basis(Vector3.UP, PI + deg_to_rad(50.0) * side), start))
			motor.avoidance._avoid_side = 1.0
			for frame in 110:
				mother.advance({"source": "keyboard", "turn": 0.0, "side": 0, "forward": 1.0}, 1.0 / 60.0)
			var finish := Vector3(center, 0.0, seam + 13.0)
			var reached := false
			for frame in 420:
				var direction: Vector3 = finish - mother.global_position
				var yaw := atan2(-direction.x, -direction.z)
				var turn := clampf(-angle_difference(mother.rotation.y, yaw) * 1.4, -1.0, 1.0)
				mother.advance({"source": "keyboard", "turn": turn, "side": int(signf(turn)), "forward": 1.0}, 1.0 / 60.0)
				if mother.global_position.z >= finish.z:
					reached = true
					break
			_check(reached, "returns to the channel after swimming obliquely into the bank at %sm, side %s" % [offset, side])


func _debug_controls() -> void:
	var overlay = bay.get_node("DebugOverlay")
	_check(not overlay.visible and not bay.controls.visible and not bay.depth_label.visible
		and not bay.action_label.visible, "opening starts with its readouts hidden")
	await _tap(KEY_F1)
	var status: String = overlay._label.text
	_check(overlay.visible and bay.controls.visible and bay.depth_label.visible and bay.action_label.visible
		and "咬合 READY" in status
		and "速度" in status and "splash cooldown" in status,
		"F1 shows live opening parameters")
	_check(bay.controls.position.y >= bay._status_panel.get_rect().end.y,
		"opening controls sit below the parameter panel")
	var motor = bay.mother._motor
	await _tap(KEY_B)
	_check(motor._body_debug.visible and motor._head_debug.visible, "B shows production torso and snout collision previews")
	await _tap(KEY_B)
	_check(not motor._body_debug.visible and not motor._head_debug.visible, "B hides both collision previews")
	# Simulate camera mode with no bridge; the shared receiver test covers the JPEG transport.
	bay.gateway.mode = "live_hardware"
	var jpeg := Image.create(32, 24, false, Image.FORMAT_RGB8).save_jpg_to_buffer()
	await _tap(KEY_V)
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _frames(2)
	_check(overlay._preview_image.visible, "V shows a received preview frame in camera mode")
	await _tap(KEY_F1)
	_check(not overlay.visible and not bay.controls.visible and overlay._preview_image.visible,
		"F1 hides controls independently of the camera preview")
	await _tap(KEY_F1)
	_check(overlay._preview_image.visible, "F1 leaves the camera preview open")
	await _tap(KEY_V)
	_check(not overlay._preview_image.visible, "V hides the preview")
	await _tap(KEY_V)
	overlay._preview_received(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), jpeg)
	await _frames(2)
	_check(overlay._preview_image.visible, "V brings the preview back")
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
