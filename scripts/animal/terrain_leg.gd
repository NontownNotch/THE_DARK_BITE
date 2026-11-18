extends RefCounted
## Rotation-only correction of a sampled, authored two-bone leg.
var upper: int
var lower: int
var paw: int
var pad: int
var pad_offset: Vector3
var name: StringName
var axis_rest: Vector3
var pole_rest: Vector3
var planted := false
var has_target := false
var support_weight := 0.0
var anchor := Vector3.ZERO
var target := Vector3.ZERO
var correction := Vector3.ZERO
var normal := Vector3.UP
var skeleton: Skeleton3D

func configure(sk: Skeleton3D, rig: AnimalRigMap, front: bool, left: bool) -> bool:
	skeleton = sk
	var side := ".L" if left else ".R"
	name = StringName(("hand" if front else "foot") + side)
	upper = sk.find_bone(rig.bones.get(("upperarm" if front else "thigh") + side, &""))
	lower = sk.find_bone(rig.bones.get(("forearm" if front else "shin") + side, &""))
	paw = sk.find_bone(rig.bones.get(name, &""))
	if mini(upper, mini(lower, paw)) < 0:
		return false
	var socket := StringName(("front_contact" if front else "back_contact") + side)
	if not rig.socket_bones.has(socket):
		socket = StringName("foot_contact." + ("F" if front else "H") + ("L" if left else "R"))
	var bone_name: StringName = rig.socket_bones.get(socket, &"")
	pad = sk.find_bone(rig.bones.get(bone_name, bone_name))
	pad_offset = rig.socket_offsets.get(socket, Transform3D.IDENTITY).origin
	if pad < 0:
		pad = paw
	var a := sk.get_bone_global_rest(upper).origin
	var b := sk.get_bone_global_rest(lower).origin
	var c := sk.get_bone_global_rest(paw).origin
	axis_rest = (c - a).normalized()
	pole_rest = (b - a).slide(axis_rest).normalized()
	return not axis_rest.is_zero_approx() and not pole_rest.is_zero_approx()

func pad_world() -> Vector3:
	return skeleton.global_transform * skeleton.get_bone_global_pose(pad) * pad_offset

func solve(weight: float, reach_ratio: float) -> void:
	var a := skeleton.get_bone_global_pose(upper)
	var b := skeleton.get_bone_global_pose(lower)
	var c := skeleton.get_bone_global_pose(paw)
	var pad_local := skeleton.get_bone_global_pose(pad) * pad_offset
	var correction_local := (skeleton.to_local(target) - pad_local) * weight
	if correction_local.is_zero_approx():
		return
	var base_axis := (c.origin - a.origin).normalized()
	var wanted := c.origin + correction_local
	var axis := (wanted - a.origin).normalized()
	if axis.is_zero_approx():
		return
	# A world anchor can end up behind the shoulder during a fast pivot.
	# Stay in the anatomical hemisphere so the pole transport has no antipode.
	if axis.dot(base_axis) < 0.0:
		axis = axis.slide(base_axis).normalized()
		if axis.is_zero_approx():
			axis = base_axis
	var l1 := a.origin.distance_to(b.origin)
	var l2 := b.origin.distance_to(c.origin)
	if is_zero_approx(l1) or is_zero_approx(l2):
		return
	var minimum := absf(l1 - l2) + minf(l1, l2) * 0.001
	# An authored extension can already exceed the terrain limit. Do not bend
	# it simply because the ground correction is small.
	var maximum := maxf(a.origin.distance_to(c.origin), (l1 + l2) * reach_ratio)
	var distance := clampf(a.origin.distance_to(wanted), minimum, maxf(minimum, maximum))
	var along := (l1 * l1 - l2 * l2 + distance * distance) / (2.0 * distance)
	var bend := (b.origin - a.origin).slide(base_axis).normalized()
	if bend.is_zero_approx():
		bend = Quaternion(axis_rest, base_axis) * pole_rest
	var pole := Quaternion(base_axis, axis) * bend
	var joint := a.origin + axis * along + pole * sqrt(maxf(0.0, l1 * l1 - along * along))
	var end := a.origin + axis * distance
	a.basis = Basis(Quaternion((b.origin - a.origin).normalized(), (joint - a.origin).normalized())) * a.basis
	skeleton.set_bone_global_pose(upper, a)
	b = skeleton.get_bone_global_pose(lower)
	var moved_paw := skeleton.get_bone_global_pose(paw)
	b.basis = Basis(Quaternion((moved_paw.origin - b.origin).normalized(), (end - b.origin).normalized())) * b.basis
	skeleton.set_bone_global_pose(lower, b)
	# Retain the sampled paw orientation, including the authored hock/toe bend.
	moved_paw = skeleton.get_bone_global_pose(paw)
	moved_paw.basis = c.basis
	skeleton.set_bone_global_pose(paw, moved_paw)
