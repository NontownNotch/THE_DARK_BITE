extends SceneTree
## Actual terrain/camera; deterministic path samples, obstruction and real RETURN.
var game
var rig
var mother
var camera: Camera3D
var checks := 0
var failures := 0
var route_frames := 0
var bad_frame := false
var max_camera_step := 0.0


func _initialize() -> void:
	root.size = Vector2i(1280, 720)
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func frames(count: int) -> void:
	for i in count:
		await physics_frame
		await process_frame


func inspect_frame(previous: Vector3) -> void:
	route_frames += 1
	# The rear half is deliberately cropped in narrow zones; observe the front.
	var focus: Vector3 = mother.to_global(Vector3(0, 0, -0.7)) if rig.profile_id in ["B", "G"] else mother.global_position
	var screen := camera.unproject_position(focus)
	var viewport := root.get_visible_rect().size
	var in_view := not camera.is_position_behind(focus) and Rect2(viewport * 0.05, viewport * 0.9).has_point(screen)
	var ray := PhysicsRayQueryParameters3D.create(camera.global_position, focus, rig.collision_mask)
	var visible: bool = game.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
	if (not in_view or not visible) and not bad_frame:
		print("CAMERA_DIAG hidden mother=%s camera=%s profile=%s screen=%s" % [mother.position, camera.global_position, rig.profile_id, screen])
	if previous.distance_to(camera.global_position) > 1.0:
		print("CAMERA_DIAG jump mother=%s camera=%s arm=%.3f hit=%.3f" % [mother.position, camera.global_position, rig.arm.spring_length, rig.arm.get_hit_length()])
	bad_frame = bad_frame or not in_view or not visible
	max_camera_step = maxf(max_camera_step, previous.distance_to(camera.global_position))


func traverse(tag: String) -> void:
	var line: PackedVector2Array = game.get_node("TerrainRoot").get_meta("route_" + tag)
	mother.position = Vector3(line[0].x, 0.35, line[0].y)
	mother.rotation.y = atan2(-(line[1].x-line[0].x), -(line[1].y-line[0].y))
	rig._snap()
	await frames(120)
	bad_frame = false
	max_camera_step = 0.0
	for index in range(1, line.size()):
		var end := Vector3(line[index].x, 0.35, line[index].y)
		var start: Vector3 = mother.position
		var count := maxi(1, ceili(start.distance_to(end) / 0.05))
		var direction := end - start
		var yaw := atan2(-direction.x, -direction.z)
		for i in count:
			var previous := camera.global_position
			mother.position = start.lerp(end, float(i+1)/count)
			mother.rotation.y = rotate_toward(mother.rotation.y, yaw, 1.4/60.0)
			await frames(1)
			inspect_frame(previous)
	check(not bad_frame, tag + ": mother stays inside frame with clear centre sightline")
	check(max_camera_step < 1.0, tag + ": no >1m camera jumps during continuous 3m/s traversal (%.3f)" % max_camera_step)
	print("CAMERA_ROUTE %s: max_step=%.3f visible=%s" % [tag, max_camera_step, not bad_frame])


func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.get_node("InputGateway").start_live = false # Camera geometry tests never open hardware.
	var original: Camera3D = game.get_node("MainCamera")
	game.get_node("InputGateway").pose.port = 0
	root.add_child(game)
	game.set_physics_process(false)
	game.feedback.audio_gain = 0.0
	mother = game.mother
	rig = game.get_node("CameraRig")
	camera = rig.camera
	await frames(120)
	check(camera == original and camera.get_parent() == rig.arm and camera.current, "reuse sole authored current Camera3D under SpringArm")
	check(is_equal_approx(rig.pitch_degrees, 20.0), "default 20 degree forward-looking pitch")
	if "--look-only" in OS.get_cmdline_user_args() or "--pitch-jump-only" in OS.get_cmdline_user_args():
		if "--pitch-jump-only" in OS.get_cmdline_user_args():
			await pitch_continuity()
		else:
			await limited_look()
		game.free()
		print("CAMERA_LOOK_TEST: %d checks / %d failures" % [checks, failures])
		quit(0 if failures == 0 else 1)
		return
	var toggle := InputEventKey.new()
	toggle.keycode = rig.overview_key
	toggle.pressed = true
	root.push_input(toggle)
	check(root.get_camera_3d() == rig._overview and rig._overview.projection == Camera3D.PROJECTION_ORTHOGONAL, "F4 switches to orthographic debug overview")
	var overview_origin: Vector3 = rig._overview.global_position
	mother.position += Vector3(1.0, 0.0, 0.0)
	await frames(30)
	check(rig._overview.global_position == overview_origin, "global overview remains fixed while mother moves")
	var covered := true
	for corner in [Vector3(-48,0,15), Vector3(47,0,15), Vector3(-48,0,-60), Vector3(47,0,-60)]:
		covered = covered and root.get_visible_rect().has_point(rig._overview.unproject_position(corner))
	check(covered, "overview contains all four authored terrain extents")
	var release := toggle.duplicate() as InputEventKey
	release.pressed = false
	root.push_input(release)
	root.push_input(toggle)
	check(root.get_camera_3d() == camera, "F4 restores original gameplay Camera3D")
	root.push_input(release)
	if "--overview-only" in OS.get_cmdline_user_args():
		game.free()
		print("CAMERA_OVERVIEW_TEST: %d checks / %d failures" % [checks, failures])
		quit(0 if failures == 0 else 1)
		return
	# At open water, small actor moves/turns must ease rather than snap.
	mother.position = Vector3(21,0.35,-17)
	mother.rotation.y = 0.0
	rig._snap()
	await frames(180)
	var pivot_before: Vector3 = rig.global_position
	mother.position += Vector3(1,0,0)
	mother.rotation.y = 0.1
	await frames(1)
	check(rig.global_position.distance_to(pivot_before) < 0.25 and absf(rig.global_rotation.y) < 0.05, "one frame of movement and small heading change preserves camera inertia inside view envelope")
	await frames(240)
	check(absf(angle_difference(rig.global_rotation.y, mother.global_rotation.y)) < 0.05, "inertial rotation eventually converges")
	var profiles := []
	for entry in [["A", Vector3(0,0.35,2.3)], ["B", Vector3(-25.675,0.35,-17)], ["C", Vector3(21,0.35,-17)], ["D", Vector3(-1,0.35,-32)], ["F", Vector3(20,0.35,-44)]]:
		mother.position = entry[1]
		await frames(180)
		check(rig.profile_id == entry[0], "position-only profile " + entry[0])
		profiles.append(rig._profile.x)
	check(profiles[1] < profiles[0] and profiles[2] > profiles[3], "B close / C wide profiles")
	for entry in [["C", Vector3(21,0.35,-17)], ["B", Vector3(-25.675,0.35,-17)]]:
		mother.position = entry[1]
		mother.rotation.y = 0.0
		rig._snap()
		await frames(300)
		var bounds: AABB = mother.get_aabb()
		var tail := camera.unproject_position(mother.to_global(Vector3(0, bounds.position.y, bounds.end.z))) / root.get_visible_rect().size
		var nose := camera.unproject_position(mother.to_global(Vector3(0, bounds.position.y, bounds.position.z))) / root.get_visible_rect().size
		var middle := camera.unproject_position(mother.to_global(Vector3(0, bounds.position.y, bounds.get_center().z))) / root.get_visible_rect().size
		if entry[0] == "C":
			check(tail.y > 0.90 and tail.y < 0.99 and nose.y > 0.05, "open water: complete body ends just above bottom edge")
		else:
			# In an over-body close-up the tail can lie behind the camera plane.
			var rear_outside := camera.is_position_behind(mother.to_global(Vector3(0, bounds.position.y, bounds.end.z))) or tail.y > 1.0
			check(rear_outside and middle.y > 0.90 and middle.y < 0.99 and nose.y > 0.05 and nose.y < 0.95, "narrow water: front half visible, rear half outside frame")
			var top := 1.0
			for x in [bounds.position.x, bounds.end.x]:
				for y in [bounds.position.y, bounds.end.y]:
					for z in [bounds.position.z, bounds.get_center().z]:
						var point := camera.unproject_position(mother.to_global(Vector3(x,y,z))) / root.get_visible_rect().size
						top = minf(top, point.y)
			var height: float = rig.body_screen_bottom - top
			check(height >= 0.45 and height <= 0.55, "narrow visible upper body occupies about half viewport height (%.3f)" % height)
			print("CAMERA_BODY_HEIGHT %.3f" % height)
		var forward: Vector3 = -camera.global_basis.z
		check(rad_to_deg(asin(clampf(-forward.y, -1.0, 1.0))) < 12.0, "settled view points forward with less than 12 degrees downward tilt")
		print("CAMERA_BODY %s tail=%s middle=%s nose=%s" % [entry[0], tail, middle, nose])
	# Changing hidden enemy information cannot affect profile or framing.
	var before: Vector3 = rig._select_profile()
	game.jaguar.position += Vector3(30,0,30)
	check(rig._select_profile() == before, "hidden enemy coordinates never drive camera")
	await traverse("b")
	await traverse("c")
	await traverse("b_cross")
	# Deterministic wall suddenly intersects a camera arm; release must ease out.
	mother.position = Vector3(21,0.35,-17)
	mother.rotation.y = 0.0
	rig._snap()
	await frames(180)
	var full_length: float = rig.arm.spring_length
	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(8,0.5,8)
	shape.shape = box
	wall.add_child(shape)
	game.add_child(wall)
	wall.global_position = rig.arm.global_position + rig.arm.global_basis.z * 4.0
	await frames(30)
	check(rig.arm.get_hit_length() < full_length-1.0, "real SpringArm collision retracts at overhead obstruction")
	var short_length: float = rig.arm.spring_length
	wall.free()
	await frames(1)
	check(rig.arm.spring_length < short_length+0.5, "obstruction release never snaps to full distance")
	await frames(240)
	check(rig.arm.spring_length > short_length+1.0, "arm recovers after release delay")
	# Use unchanged autonomous routing/steering, not a camera-specific return path.
	mother.position = mother.routes.anchor("D")
	mother.rotation.y = 0.0
	rig._snap()
	mother.begin_return(game.offspring, game.return_home_radius)
	await frames(120)
	check(rig.profile_id == "RETURN", "return profile reads mother.returning")
	bad_frame = false
	max_camera_step = 0.0
	var arrived := false
	for i in 4200:
		var previous := camera.global_position
		arrived = mother.advance({"side":0,"forward":0.0}, 1.0/60.0)
		await frames(1)
		inspect_frame(previous)
		if arrived:
			break
	check(arrived, "unchanged D autonomous return reaches nest")
	print("CAMERA_RETURN: max_step=%.3f visible=%s" % [max_camera_step, not bad_frame])
	check(not bad_frame and max_camera_step < 1.0, "return keeps mother visible without >1m camera jumps")
	game.reset_loop()
	await frames(2)
	check(rig.global_position.distance_to(mother.global_position) < 3.0, "R/teleport reacquires mother without flying across map")
	game.free()
	print("CAMERA_TEST: %d checks / %d failures / %d route+return frames" % [checks, failures, route_frames])
	quit(0 if failures == 0 else 1)


func limited_look() -> void:
	var gateway = game.get_node("InputGateway")
	var adapter = load("res://scripts/input/dualsense_adapter.gd").new()
	adapter.neutral_valid = true
	var motion := {"gravity": Vector3.DOWN * 9.81, "acceleration": Vector3.DOWN * 9.81,
		"gyro": Vector3.DOWN * PI / 2.0, "ready": true}
	var sample: Dictionary
	for i in 12:
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(sample.valid and is_equal_approx(sample.camera_look, 1.0), "horizontal gyro becomes normalized right look")
	motion.gyro = Vector3(1, 0, 1)
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_zero_approx(sample.camera_look), "pitch and roll cannot pan view")
	motion.gyro = Vector3.RIGHT * PI / 2.0
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_zero_approx(sample.camera_look_pitch), "one pitch sample cannot activate vertical observation")
	for i in 12:
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_equal_approx(sample.camera_look_pitch, 1.0) and is_zero_approx(sample.camera_look), "pitch gyro produces up look without horizontal pan")
	adapter.look_pitch_sign = -1
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_zero_approx(sample.camera_look_pitch), "reversing pitch requires a fresh deliberate stroke")
	for i in 12:
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_equal_approx(sample.camera_look_pitch, -1.0), "vertical gyro direction can be inverted")
	adapter.look_pitch_sign = 1
	motion.gyro = Vector3.BACK * PI / 2.0
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_zero_approx(sample.camera_look_pitch) and is_zero_approx(sample.camera_look), "roll alone cannot tilt or rotate the view")
	motion.gyro = Vector3(PI / 2.0, -PI / 2.0, 0.0)
	for i in 12:
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(sample.camera_look == 1.0 and sample.camera_look_pitch == 1.0, "diagonal gyro preserves both observation axes")
	pitch_activation(adapter, motion)
	motion.gyro = Vector3.DOWN * 0.01
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(is_zero_approx(sample.camera_look) and is_zero_approx(sample.camera_look_pitch), "gyro deadzone suppresses stationary drift on both axes")
	motion.ready = false
	sample = adapter._sample_motion({"valid": false, "camera_look": 1.0, "camera_look_pitch": 1.0}, motion, 1.0 / 60.0)
	check(not sample.valid and sample.camera_look == 0.0 and sample.camera_look_pitch == 0.0, "invalid sensors cannot retain either look axis")
	adapter.free()
	mother.position = Vector3(21, 0.35, -17)
	mother.rotation.y = 0.0
	rig._snap()
	await frames(120)
	var origin: Transform3D = mother.transform
	Input.action_press("camera_look_right")
	for i in 90:
		gateway.read_intent()
		await frames(1)
	Input.action_release("camera_look_right")
	check(rig._look_offset < -deg_to_rad(12.0) and absf(rig._look_offset) <= deg_to_rad(rig.look_max_degrees) + 0.001, "arrow-key fallback exceeds old 12-degree range while obeying new cap")
	check(mother.transform == origin, "look never changes mother transform")
	check(absf(angle_difference(mother.rotation.y, rig.rotation.y)) <= rig._view_yaw_limit() + 0.001, "entire screen azimuth fits configured mother view")
	var offset_before: float = absf(rig._look_offset)
	Input.action_press("intent_forward")
	Input.action_press("camera_look_right")
	for i in 45:
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
	check(rig._look_offset < -offset_before * 0.9, "forward movement still accepts right look instead of locking ahead")
	Input.action_release("camera_look_right")
	Input.action_press("camera_look_left")
	for i in 90:
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
	check(rig._look_offset > 0.05 and rig.rotation.y > 0.03, "forward movement can reverse observation to the left on screen")
	Input.action_release("camera_look_left")
	offset_before = absf(rig._look_offset)
	for i in ceili((rig.look_idle_seconds + 0.5) * 60.0):
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
	check(absf(rig._look_offset) < offset_before and absf(rig._look_offset) > offset_before * 0.5, "released look gently recenters while advancing, without snapping ahead")
	for i in 300:
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
	check(is_zero_approx(rig._look_offset) and absf(rig.rotation.y) < 0.05, "sustained forward movement eventually recenters the visible camera")
	Input.action_release("intent_forward")
	rig._receive_look(1.0, true)
	rig._advance_look(0.1, Vector3.ZERO)
	check(absf(rig._look_offset) > deg_to_rad(6.0), "manual observation responds faster than the previous 35 deg/s setting")
	check(rig.look_max_degrees > 12.0 and absf(rig._look_offset) <= rig._view_yaw_limit(), "larger look range still obeys mother viewing envelope")
	rig._receive_look(1.0, true)
	rig._advance_look(0.1, Vector3.ZERO)
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(rig._look_offset == 0.0 and rig._look == 0.0, "focus loss immediately clears retained look")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	gateway.mode = "live_hardware"
	gateway._sample = {"connected": true, "valid": true, "camera_look": -0.5}
	gateway._publish_camera_look()
	check(rig._look == -0.5, "gateway forwards normalized hardware look independently of Pose")
	gateway._sample.calibrating = true
	gateway._publish_camera_look()
	check(rig._look == 0.0, "calibration blocks hardware look")
	gateway._sample = {"connected": false, "valid": false, "camera_look": 1.0}
	gateway._publish_camera_look()
	check(rig._look == 0.0, "disconnect cannot reuse previous look")
	rig._receive_look(-1.0, true)
	rig._advance_look(0.1, Vector3.ZERO)
	rig._look_received_ms = -1000
	rig._advance_look(1.0, Vector3.ZERO)
	check(rig._look_offset == 0.0, "missing fresh input decays bounded offset to center")
	mother.rotation.y = PI
	await frames(1)
	check(absf(angle_difference(mother.rotation.y, rig.rotation.y)) <= rig._view_yaw_limit() + 0.001, "sudden heading change cannot leave follow lag outside view")
	await vertical_look()
	await pitch_continuity()
	recenter_timing()


func pitch_continuity() -> void:
	mother.position = Vector3(21, 0.35, -17)
	mother.rotation.y = 0.0
	rig._snap()
	await frames(180)
	for i in 90:
		rig._receive_look(0.0, true, 1.0)
		await frames(1)
	var previous: float = camera.global_rotation.x
	rig._receive_look(0.0, false)
	await frames(1)
	var step := absf(angle_difference(previous, camera.global_rotation.x))
	check(step <= deg_to_rad(0.5), "disabling pitch after large observation must not snap the visible camera (%.2f deg)" % rad_to_deg(step))
	var largest := step
	for i in 120:
		previous = camera.global_rotation.x
		rig._receive_look(0.0, i % 2 == 0, 1.0 if i % 2 == 0 else 0.0)
		await frames(1)
		largest = maxf(largest, absf(angle_difference(previous, camera.global_rotation.x)))
	check(largest <= deg_to_rad(0.5), "validity flapping cannot cause pitch jumps (%.2f deg maximum)" % rad_to_deg(largest))
	print("CAMERA_PITCH_CONTINUITY: disable=%.3f deg max_frame=%.3f deg" % [rad_to_deg(step), rad_to_deg(largest)])
	previous = camera.global_rotation.x
	rig._look_pitch_offset = deg_to_rad(rig.look_pitch_max_degrees)
	rig._limit_view_pitch(0.5) # A stalled render frame must not catch up in one jump.
	check(absf(angle_difference(previous, camera.global_rotation.x)) <= deg_to_rad(0.61), "long render frame cannot produce a large pitch catch-up jump")
	rig._receive_look(0.0, false)
	for i in 300:
		rig._receive_look(0.0, true)
		await frames(1)
	check(absf(camera.rotation.x - rig._framing_pitch) < 0.01, "visible pitch eventually settles back to automatic framing after interruption")


func vertical_look() -> void:
	var gateway = game.get_node("InputGateway")
	gateway.mode = "keyboard_demo"
	mother.position = Vector3(21, 0.35, -17)
	mother.rotation.y = 0.0
	rig._snap()
	await frames(120)
	var origin: Transform3D = mother.transform
	var neutral_pitch: float = camera.global_rotation.x
	Input.action_press("camera_look_up")
	Input.action_press("camera_look_right")
	for i in 90:
		gateway.read_intent()
		await frames(1)
	check(rig._look_pitch_offset > deg_to_rad(10.0) and camera.global_rotation.x > neutral_pitch + 0.1, "up arrow visibly raises the camera above automatic framing")
	check(rig._look_offset < -0.05, "diagonal keyboard look moves horizontally and vertically together")
	check(absf(rig._look_pitch_offset) <= deg_to_rad(rig.look_pitch_max_degrees) + 0.001 and absf(camera.global_rotation.x) <= rig._view_pitch_limit() + 0.001, "up look obeys manual cap and full vertical viewing envelope")
	check(absf(angle_difference(mother.rotation.y, rig.rotation.y)) <= rig._view_yaw_limit() + 0.001 and is_zero_approx(camera.rotation.z), "combined look obeys horizontal envelope and keeps horizon level")
	check(mother.transform == origin, "diagonal look cannot move or steer the mother")
	Input.action_release("camera_look_up")
	Input.action_release("camera_look_right")
	Input.action_press("intent_forward")
	Input.action_press("camera_look_down")
	var yaw_before: float = absf(rig._look_offset)
	for i in 210:
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
	check(rig._look_pitch_offset < -0.05 and camera.global_rotation.x < neutral_pitch - 0.05, "down arrow can look down while advancing")
	check(absf(rig._look_offset) < yaw_before - 0.05, "unused yaw axis gently recenters independently during active pitch look")
	check(absf(camera.global_rotation.x) <= rig._view_pitch_limit() + 0.001, "down look remains inside vertical viewing envelope")
	Input.action_release("camera_look_down")
	var before: float = absf(rig._look_pitch_offset)
	var previous_pitch: float = camera.global_rotation.x
	var maximum_step := 0.0
	for i in ceili((rig.look_idle_seconds + 0.5) * 60.0):
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
		maximum_step = maxf(maximum_step, absf(angle_difference(previous_pitch, camera.global_rotation.x)))
		previous_pitch = camera.global_rotation.x
	# Traversal changes automatic framing and can tighten the safety clamp on the
	# relative offset; observe visible continuity here, exact timing in recenter_timing.
	check(absf(rig._look_pitch_offset) < before and maximum_step <= deg_to_rad(0.5), "vertical view recenters continuously during traversal without snapping")
	for i in ceili((rig.look_pitch_max_degrees / rig.look_pitch_center_speed_degrees + 1.0) * 60.0):
		gateway.read_intent()
		mother.position += -mother.basis.z * 0.025
		await frames(1)
	check(is_zero_approx(rig._look_pitch_offset), "forward motion eventually recenters vertical observation")
	Input.action_release("intent_forward")
	gateway.mode = "live_hardware"
	gateway._sample = {"connected": true, "valid": true, "camera_look": -0.5, "camera_look_pitch": 0.7}
	gateway._publish_camera_look()
	check(rig._look == -0.5 and rig._look_pitch == 0.7, "gateway forwards both hardware axes through the same semantic signal")
	rig._advance_look(0.1, Vector3.ZERO)
	gateway._sample.calibrating = true
	gateway._publish_camera_look()
	check(rig._look_pitch == 0.0 and rig._look_pitch_offset == 0.0, "calibration clears vertical input and accumulated offset")
	gateway._sample = {"connected": false, "valid": false, "camera_look_pitch": 1.0}
	gateway._publish_camera_look()
	check(rig._look_pitch == 0.0, "disconnected controller cannot retain vertical look")
	rig._receive_look(0.0, true, 1.0)
	rig._advance_look(0.1, Vector3.ZERO)
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(rig._look_pitch == 0.0 and rig._look_pitch_offset == 0.0, "focus loss clears vertical observation")
	gateway._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	rig._receive_look(0.0, true, 1.0)
	rig._advance_look(0.1, Vector3.ZERO)
	rig._look_received_ms = -1000
	rig._advance_look(1.0, Vector3.ZERO)
	check(rig._look_pitch_offset == 0.0, "missing fresh input recenters vertical observation")
	rig._receive_look(0.0, true, 1.0)
	rig._advance_look(0.1, Vector3.ZERO)
	var idle_pitch: float = rig._look_pitch_offset
	for i in 20:
		rig._receive_look(0.0, true)
		rig._advance_look(1.0 / 60.0, Vector3.ZERO)
	check(is_equal_approx(rig._look_pitch_offset, idle_pitch) and idle_pitch > 0.0, "stationary vertical observation preserves the idle grace period")
	for i in ceili((rig.look_idle_seconds + idle_pitch / deg_to_rad(rig.look_pitch_center_speed_degrees) + 0.5) * 60.0):
		rig._receive_look(0.0, true)
		rig._advance_look(1.0 / 60.0, Vector3.ZERO)
	check(rig._look_pitch_offset == 0.0, "stationary vertical observation recenters after idle grace period")


func recenter_timing() -> void:
	var offset := deg_to_rad(10.0)
	for moving in [false, true]:
		rig._look_offset = -offset
		rig._look_pitch_offset = offset
		rig._look_idle = Vector2.ZERO
		var velocity: Vector3 = -mother.basis.z if moving else Vector3.ZERO
		for i in 90: # 1.5 seconds, longer than the former 0.6-second grace period.
			rig._receive_look(0.0, true)
			rig._advance_look(1.0 / 60.0, velocity)
		check(is_equal_approx(rig._look_offset, -offset) and is_equal_approx(rig._look_pitch_offset, offset), "both observation axes hold longer before recentering (moving=%s)" % moving)
		for i in 60:
			rig._receive_look(0.0, true)
			rig._advance_look(1.0 / 60.0, velocity)
		var pitch_change: float = offset - rig._look_pitch_offset
		check(pitch_change > 0.0 and pitch_change <= deg_to_rad(rig.look_pitch_center_speed_degrees) and pitch_change < offset - absf(rig._look_offset), "vertical recenter is slower than horizontal after delayed start (moving=%s)" % moving)


func pitch_activation(adapter, motion: Dictionary) -> void:
	var sample: Dictionary
	var quiet := true
	for rate in [8.0, 18.0]:
		for i in 120:
			motion.gyro = Vector3.RIGHT * deg_to_rad(rate)
			sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
			quiet = quiet and is_zero_approx(sample.camera_look_pitch)
	check(quiet, "gentle sustained pitch below start threshold never moves the camera")
	quiet = true
	for i in 180:
		motion.gyro = Vector3.RIGHT * deg_to_rad(120.0 if i % 2 == 0 else -120.0)
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
		quiet = quiet and is_zero_approx(sample.camera_look_pitch)
	check(quiet, "alternating vibration cannot accumulate a deliberate pitch stroke")
	adapter._clear_camera_pitch()
	quiet = true
	for i in 3:
		motion.gyro = Vector3.RIGHT * deg_to_rad(300.0)
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
		quiet = quiet and is_zero_approx(sample.camera_look_pitch)
	check(quiet, "brief strong shake exceeding angular distance still needs minimum duration")
	motion.gyro = Vector3.ZERO
	adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	quiet = true
	for i in 12:
		motion.gyro = Vector3.RIGHT * deg_to_rad(30.0)
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
		quiet = quiet and is_zero_approx(sample.camera_look_pitch)
	check(quiet, "sufficient duration but only six degrees of travel cannot activate pitch")
	for i in 18:
		sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(sample.camera_look_pitch > 0.0, "large continuous same-direction stroke activates pitch")
	motion.gyro = Vector3.RIGHT * deg_to_rad(9.0)
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(sample.camera_look_pitch == 0.0, "returning below stop threshold immediately ends manual pitch")
	motion.gyro = Vector3.RIGHT * deg_to_rad(30.0)
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(sample.camera_look_pitch == 0.0, "a stopped stroke cannot resume on a single small sample")
	adapter._camera_pitch_last_ms = -1000
	sample = adapter._sample_motion({"valid": false}, motion, 1.0 / 60.0)
	check(sample.camera_look_pitch == 0.0, "stale motion cannot reuse pitch activation")
