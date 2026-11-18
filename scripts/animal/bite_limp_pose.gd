extends SkeletonModifier3D
## Short visual-only secondary motion. The modifier is evaluated on top of the
## sampled pose by Godot, so it cannot accumulate or stretch the skeleton.
var envelope := 0.0
var phase := 0.0
var angle_rad := 0.0
var segments: Array[Dictionary] = []

func configure(skeleton: Skeleton3D, rig: AnimalRigMap) -> void:
	for semantic in [&"chest", &"neck_01", &"head", &"tail_01", &"tail_02",
			&"upperarm.L", &"upperarm.R", &"thigh.L", &"thigh.R"]:
		var bone := skeleton.find_bone(rig.bones.get(semantic, &""))
		if bone < 0:
			continue
		var axes := skeleton.get_bone_global_rest(bone).basis.orthonormalized().inverse()
		segments.append({"bone": bone, "axis": axes * Vector3.RIGHT,
			"sign": -1.0 if str(semantic).begins_with("thigh") else 1.0})

func _process_modification_with_delta(_delta: float) -> void:
	if envelope <= 0.0:
		return
	var skeleton := get_skeleton()
	var size := segments.size()
	for index in size:
		var segment := segments[index]
		var bone: int = segment.bone
		var lag := float(index) / size
		var swing := cos(TAU * (phase - lag * 0.25)) * (1.0 - phase)
		var angle := angle_rad * envelope * float(segment.sign) * (0.5 + 0.5 * swing)
		skeleton.set_bone_pose_rotation(bone,
			(skeleton.get_bone_pose_rotation(bone) * Quaternion(segment.axis, angle)).normalized())
