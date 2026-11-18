extends RefCounted
## Experimental contact geometry. The legacy resolver still owns stealth policy.
const OWNERS := {"neck": &"neck_01", "chest": &"chest", "hip": &"pelvis"}

func attach(body: AnimalActor, skeleton: Skeleton3D, layer: int) -> Dictionary:
	var areas := {}
	var span := body.profile.body_size_m
	span.z /= OWNERS.size()
	# Map the existing actor dimensions into skeleton units. Import scale is
	# presentation data, so the sizing below cancels it before assigning shapes.
	for region: String in OWNERS:
		var attachment := BoneAttachment3D.new()
		attachment.bone_name = body.profile.rig_map.bones[OWNERS[region]]
		skeleton.add_child(attachment)
		var area := Area3D.new()
		area.name = region.capitalize() + "Hurtbox"
		area.collision_layer = layer
		area.collision_mask = 0
		area.monitoring = false
		attachment.add_child(area)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var size := body.profile.head_extent_m if region == "neck" else span
		box.size = size / skeleton.global_basis.get_scale().abs()
		shape.shape = box
		area.add_child(shape)
		areas[region] = area
	return areas
