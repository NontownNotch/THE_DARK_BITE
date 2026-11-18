extends SceneTree
## P09.1 exported native rig, compensation, diagnostic poses and passive sockets.
var checks := 0
var failures := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("P09_RIG_FAILED " + message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var lab = load("res://scenes/tests/jaguar_rig_preview.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	var skeleton: Skeleton3D = lab.skeleton
	var data: Dictionary = lab.report
	check(skeleton.get_bone_count() == 301, "preserved 301 bones")
	check(lab.model.scale.is_equal_approx(Vector3.ONE), "unit scene root")
	var hash := FileAccess.get_sha256("res://" + data.source)
	check(hash == data.source_sha256, "original source unchanged")
	check(FileAccess.get_sha256("res://" + data.output) == data.output_sha256, "derived hash")
	var map := AnimalRigMap.new()
	for semantic: String in data.semantic_bones:
		var name: StringName = data.semantic_bones[semantic]
		var index := skeleton.find_bone(name)
		check(index >= 0, "semantic exists " + semantic)
		map.bones[StringName(semantic)] = name
		var reference: Array = data.bone_positions_blender_m[semantic]
		var expected := Vector3(reference[0], reference[2], -reference[1])
		var actual := skeleton.global_transform * skeleton.get_bone_global_pose(index).origin
		check(actual.distance_to(expected) < 0.0002, "export/import compensation " + semantic)
	for chain in [["pelvis", "spine_01", "spine_02", "spine_03", "chest"],
		["chest", "neck_01", "neck_02", "neck_03", "head", "jaw"],
		["pelvis", "tail_01", "tail_02", "tail_03", "tail_04", "tail_05", "tail_06", "tail_07", "tail_08", "tail_09", "tail_10", "tail_11"]]:
		for i in range(1, chain.size()):
			check(skeleton.get_bone_parent(skeleton.find_bone(map.bones[chain[i]])) == skeleton.find_bone(map.bones[chain[i - 1]]), "native parent " + chain[i])
	for side in ["L", "R"]:
		for chain in [["scapula", "upperarm", "forearm", "hand"], ["thigh", "shin", "foot", "toe_base"]]:
			for i in range(1, chain.size()):
				var child := skeleton.find_bone(map.bones[chain[i] + "." + side])
				check(skeleton.get_bone_parent(child) == skeleton.find_bone(map.bones[chain[i - 1] + "." + side]), "limb hierarchy")
	var reference_pose := skeleton.get_bone_global_pose(skeleton.find_bone(map.bones.jaw))
	for i in data.diagnostic_samples.size():
		lab.show_pose(i)
		for bone in skeleton.get_bone_count():
			check(skeleton.get_bone_global_pose(bone).is_finite(), "finite exported diagnostic pose")
		if i == 2:
			check(not skeleton.get_bone_global_pose(skeleton.find_bone(map.bones.jaw)).is_equal_approx(reference_pose), "jaw really moves")
	lab.show_pose(0)
	# Explicit anatomical references; offsets are passive authoring metadata only.
	var head := skeleton.find_bone(map.bones.head)
	var jaw_end := skeleton.find_bone("JawEnd_M_043")
	var nose := skeleton.find_bone("Nose_M_0109")
	check(jaw_end >= 0 and nose >= 0, "explicit mouth landmarks")
	var mouth := skeleton.get_bone_global_pose(jaw_end).origin.lerp(skeleton.get_bone_global_pose(nose).origin, 0.5)
	var sockets := {"Mouth": [head, mouth], "Grab": [head, mouth],
		"JawTip": [skeleton.find_bone(map.bones.jaw), skeleton.get_bone_global_pose(jaw_end).origin]}
	for pair in [["BodyCenter", "pelvis"], ["ShoulderSocket", "chest"], ["front_contact.L", "hand.L"], ["front_contact.R", "hand.R"], ["back_contact.L", "toe_base.L"], ["back_contact.R", "toe_base.R"]]:
		var bone := skeleton.find_bone(map.bones[pair[1]])
		sockets[pair[0]] = [bone, skeleton.get_bone_global_pose(bone).origin]
	for name: String in sockets:
		var index: int = sockets[name][0]
		map.socket_bones[StringName(name)] = skeleton.get_bone_name(index)
		var target := Transform3D(Basis.IDENTITY, sockets[name][1])
		if data.has("socket_positions_blender_m") and data.socket_positions_blender_m.has(name):
			var measured: Array = data.socket_positions_blender_m[name]
			var world := Vector3(measured[0], measured[2], -measured[1])
			target.origin = skeleton.global_transform.affine_inverse() * world
			if "contact" in name:
				check(absf(world.y) < 0.01, "measured sole near ground")
		map.socket_offsets[StringName(name)] = skeleton.get_bone_global_pose(index).affine_inverse() * target
		var rebuilt := skeleton.get_bone_global_pose(index) * map.socket_offsets[StringName(name)]
		check(rebuilt.origin.distance_to(target.origin) < 0.00001, "passive socket round trip")
	check(map.hurtbox_sizes_m.is_empty(), "no guessed gameplay hitboxes")
	var path: String = "res://" + data.output.replace(".glb", ".rig.tres")
	if "--write-rig-map" in OS.get_cmdline_user_args() and failures == 0:
		check(not FileAccess.file_exists(path), "never overwrite manual rig map")
		if not FileAccess.file_exists(path):
			check(ResourceSaver.save(map, path) == OK, "save passive RigMap")
	else:
		var saved := load(path) as AnimalRigMap
		check(saved != null, "saved RigMap loads")
		if saved:
			check(saved.bones == map.bones, "saved semantic mapping matches native rig")
			check(saved.socket_bones == map.socket_bones, "saved socket owners")
			check(saved.socket_offsets == map.socket_offsets, "saved socket offsets")
	lab.free()
	print("P09_NATIVE_RIG_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
