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
	var toggle := InputEventKey.new()
	toggle.keycode = rig.overview_key
	toggle.pressed = true
	rig._unhandled_key_input(toggle)
	check(root.get_camera_3d() == rig._overview and rig._overview.projection == Camera3D.PROJECTION_ORTHOGONAL, "F4 switches to orthographic debug overview")
	var overview_origin: Vector3 = rig._overview.global_position
	mother.position += Vector3(1.0, 0.0, 0.0)
	await frames(30)
	check(rig._overview.global_position == overview_origin, "global overview remains fixed while mother moves")
	var covered := true
	for corner in [Vector3(-48,0,15), Vector3(47,0,15), Vector3(-48,0,-60), Vector3(47,0,-60)]:
		covered = covered and root.get_visible_rect().has_point(rig._overview.unproject_position(corner))
	check(covered, "overview contains all four authored terrain extents")
	rig._unhandled_key_input(toggle)
	check(root.get_camera_3d() == camera, "F4 restores original gameplay Camera3D")
	# At open water, small actor moves/turns must ease rather than snap.
	mother.position = Vector3(21,0.35,-17)
	mother.rotation.y = 0.0
	rig._snap()
	await frames(180)
	var pivot_before: Vector3 = rig.global_position
	mother.position += Vector3(1,0,0)
	mother.rotation.y = PI / 2.0
	await frames(1)
	check(rig.global_position.distance_to(pivot_before) < 0.25 and absf(rig.global_rotation.y) < 0.1, "one frame of movement and 90-degree heading change preserves camera inertia")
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
