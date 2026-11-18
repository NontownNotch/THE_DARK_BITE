extends RefCounted
## Instance-owned control poses; no shared clip or runtime AnimationNode mutation.
func build(player: AnimationPlayer, skeleton: Skeleton3D, model: Node3D, settings: AnimalAnimationSettings, rig: AnimalRigMap = null) -> AnimationNodeBlendSpace2D:
	var look := AnimationNodeBlendSpace2D.new()
	look.min_space = Vector2(-1, -1)
	var poses := {"Center": Vector2.ZERO, "Left": Vector2(-1, 0), "Right": Vector2(1, 0), "Up": Vector2(0, 1), "Down": Vector2(0, -1)}
	var library := AnimationLibrary.new()
	for name: String in poses:
		var point: Vector2 = poses[name]
		var rotation := Quaternion(Vector3.UP, -point.x * settings.look_yaw_limit_rad) * Quaternion(Vector3.RIGHT, point.y * settings.look_pitch_limit_rad)
		var neck := str(rig.bones.get(&"neck_01", &"neck_01")) if rig != null else "neck_01"
		library.add_animation(StringName(name), pose(skeleton, model, neck, rotation))
		var node := AnimationNodeAnimation.new()
		node.animation = StringName("P06Local/" + name)
		look.add_blend_point(node, point, -1, StringName(name))
	var jaw := str(rig.bones.get(&"jaw", &"jaw")) if rig != null else "jaw"
	library.add_animation(&"Jaw", pose(skeleton, model, jaw, Quaternion(Vector3.RIGHT, -settings.idle_jaw_open_rad)))
	player.add_animation_library(&"P06Local", library)
	return look

func pose(skeleton: Skeleton3D, model: Node3D, bone: String, offset: Quaternion) -> Animation:
	var animation := Animation.new()
	var index := skeleton.find_bone(bone)
	if index < 0:
		return animation # Graph reports missing mandatory mask; no guessed chain.
	var track := animation.add_track(Animation.TYPE_ROTATION_3D)
	animation.track_set_path(track, NodePath(str(model.get_path_to(skeleton)) + ":" + bone))
	var parent := skeleton.get_bone_parent(index)
	var parent_basis := skeleton.get_bone_global_rest(parent).basis if parent >= 0 else Basis.IDENTITY
	var local_basis := parent_basis.inverse() * Basis(offset) * skeleton.get_bone_global_rest(index).basis
	animation.track_insert_key(track, 0, local_basis.get_rotation_quaternion())
	return animation
