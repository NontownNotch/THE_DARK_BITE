extends Node
## Presentation for the existing ability clock, with a rigid fallback for Main.
var settings: Resource = preload("res://resources/animal/splash_escape_pose.tres")
var _model: Node3D
var _visual: Node3D
var _rest: Transform3D
var _modifier: SkeletonModifier3D
var _posed := false

class SplashBones extends SkeletonModifier3D:
	var actor: Node3D
	var neck := -1
	var chest := -1
	var tail := -1
	var angles := Vector2.ZERO

	func _process_modification_with_delta(_delta: float) -> void:
		if angles.is_zero_approx():
			return
		var sk := get_skeleton()
		var axes := sk.global_basis.orthonormalized().inverse() * actor.global_basis.orthonormalized()
		_rotate(sk, chest, axes.x, angles.x)
		_rotate(sk, neck, axes.x, angles.x)
		_rotate(sk, tail, axes.y, angles.y)

	func _rotate(sk: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
		if bone >= 0:
			var pose := sk.get_bone_global_pose(bone)
			pose.basis = Basis(axis, angle) * pose.basis
			sk.set_bone_global_pose(bone, pose)

func bind_rigid(actor: Node3D) -> void:
	_visual = actor.get_node_or_null("VisualRoot") as Node3D
	_model = _visual.get_node_or_null("AnimalModel") as Node3D if _visual != null else null
	if _model != null:
		_rest = _model.transform

func bind_skeleton(actor: Node3D, sk: Skeleton3D, rig: AnimalRigMap) -> void:
	sample(-1.0)
	if is_instance_valid(_modifier):
		_modifier.queue_free()
	_model = null
	var modifier := SplashBones.new()
	modifier.name = "SplashPose"
	modifier.actor = actor
	modifier.chest = sk.find_bone(rig.bones.get(&"chest", &""))
	modifier.neck = sk.find_bone(rig.bones.get(&"neck_01", &""))
	modifier.tail = sk.find_bone(rig.bones.get(&"tail_01", &""))
	sk.add_child(modifier)
	_modifier = modifier

func sample(phase: float) -> void:
	var angles := Vector2.ZERO
	if phase >= 0.0 and phase <= 1.0:
		angles = Vector2(0.5 * sin(PI * phase) - phase * phase, -phase)
	elif phase > 1.0:
		var follow := clampf(phase - 1.0, 0.0, 1.0)
		var envelope := 1.0 - follow
		var rebound := -cos(TAU * follow) * envelope
		angles = Vector2(rebound * envelope, rebound)
	angles *= Vector2(settings.pitch_rad, settings.tail_yaw_rad)
	if is_instance_valid(_modifier):
		_modifier.angles = angles
	elif is_instance_valid(_model):
		if phase < 0.0 or angles.is_zero_approx():
			if _posed:
				_model.transform = _rest
			_posed = false
		else:
			var pose := _visual.transform * _rest
			pose.basis = Basis(Vector3.RIGHT, angles.x) * pose.basis
			_model.transform = _visual.transform.affine_inverse() * pose
			_posed = true
