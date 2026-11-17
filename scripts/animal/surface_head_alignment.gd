extends RefCounted
## Head/neck correction only, after the established body surface placement.
var last_pitch_rad: float = 0.0
var last_error_m: float = 0.0
var _sk: Skeleton3D
var _head: int
var _neck: int
var _tip_local := Vector3.ZERO
var _settings: AnimalAnimationSettings

func configure(actor: AnimalActor, model: Node3D, skeleton: Skeleton3D, settings: AnimalAnimationSettings) -> void:
	_sk = skeleton
	_settings = settings
	_head = skeleton.find_bone(actor.profile.rig_map.bones[&"head"])
	_neck = skeleton.find_bone(actor.profile.rig_map.bones[&"neck_01"])
	var rest := model.global_transform.affine_inverse() * skeleton.global_transform * skeleton.get_bone_global_rest(_head)
	_tip_local = rest.affine_inverse() * settings.swim_snout_tip_model_m

func tip_world() -> Vector3:
	return _sk.global_transform * _sk.get_bone_global_pose(_head) * _tip_local

func sample(water_y: float, weight: float) -> void:
	var neck := _sk.get_bone_global_pose(_neck)
	var pivot := _sk.global_transform * neck.origin
	var delta := tip_world() - pivot
	var horizontal := Vector2(delta.x, delta.z).length()
	var radius := delta.length()
	if radius <= 0.000001 or horizontal <= 0.000001:
		return
	var wanted := asin(clampf((water_y - pivot.y) / radius, -1, 1))
	var current := atan2(delta.y, horizontal)
	last_pitch_rad = clampf(wanted - current, -_settings.swim_head_max_pitch_rad, _settings.swim_head_max_pitch_rad) * weight
	var axis_world := Vector3(delta.x, 0, delta.z).normalized().cross(Vector3.UP)
	var axis := (_sk.global_basis.inverse() * axis_world).normalized()
	neck.basis = Basis(Quaternion(axis, last_pitch_rad)) * neck.basis
	_sk.set_bone_global_pose(_neck, neck)
	last_error_m = absf(tip_world().y - water_y)
