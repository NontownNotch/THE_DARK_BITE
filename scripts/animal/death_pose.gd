extends Node
## A small death rig takes over only after the authored death clip. Reset
## returns collision ownership before Motor publishes the new spawn pose.
const BoundedBone = preload("res://scripts/animal/death_physical_bone.gd")
var scale_restorer: SkeletonModifier3D
var simulator: PhysicalBoneSimulator3D
var bones: Array[PhysicalBone3D] = []
var settings: Resource
var water: AnimalWaterVolume
var participant: Node
var actor_layer: int
var actor_mask: int
var core_layer: int
var bone_layer: int
var world_layer: int
var engaged := false
var attempted := false

class PreserveDisplayScale extends SkeletonModifier3D:
	var stretch: Dictionary[int, Basis] = {}

	func capture(sk: Skeleton3D, physical_bones: Array[PhysicalBone3D]) -> void:
		stretch.clear()
		for physical in physical_bones:
			var id := physical.get_bone_id()
			if id < 0:
				continue
			var authored := sk.get_bone_global_pose(id).basis
			stretch[id] = authored.orthonormalized().inverse() * authored

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		var result: Dictionary[int, Transform3D] = {}
		for id in stretch:
			var pose := sk.get_bone_global_pose(id)
			pose.basis = pose.basis.orthonormalized() * stretch[id]
			result[id] = pose
		# Snapshot all positions before changing any parent scale.
		var order := result.keys()
		order.sort()
		for id in order:
			sk.set_bone_global_pose(id, result[id])

func configure(part: Node, config: Resource, layer: int, volume: AnimalWaterVolume, physical_layer := -1) -> void:
	participant = part
	settings = config
	world_layer = layer
	water = volume
	actor_layer = part.actor.collision_layer
	actor_mask = part.actor.collision_mask
	core_layer = part.peer_core.collision_layer if is_instance_valid(part.peer_core) else 0
	bone_layer = core_layer if physical_layer < 0 else physical_layer

func sample() -> void:
	if engaged:
		_sample_water()
		return
	if not settings.death_physics_enabled or attempted or participant.actor.state.life == &"Alive":
		return
	var driver = participant.driver
	if driver._death_time_s < float(driver.animation_set.gait_metadata.clips.death.duration_s):
		return
	attempted = true
	if not is_instance_valid(simulator):
		_build()
	if bones.size() != 3:
		return
	scale_restorer.capture(participant.skeleton, bones)
	var actor: AnimalActor = participant.actor
	actor.collision_layer = 0
	actor.collision_mask = 0
	if is_instance_valid(participant.peer_core):
		participant.peer_core.collision_layer = 0
	for bone in bones:
		bone.collision_layer = bone_layer
		bone.collision_mask = world_layer
	engaged = true
	simulator.active = true
	simulator.physical_bones_start_simulation()
	if bones.all(func(bone): return bone.is_simulating_physics()):
		scale_restorer.active = true
		_sample_water()
		for bone in bones:
			bone.linear_velocity = Vector3.ZERO
			bone.angular_velocity = Vector3.ZERO
	else:
		clear()
		attempted = true

func _sample_water() -> void:
	for bone in bones:
		bone.water_height_m = water.surface_at(bone.global_position).get("height_m") if is_instance_valid(water) else null

func _build() -> void:
	var actor: AnimalActor = participant.actor
	var sk: Skeleton3D = participant.skeleton
	var rig := actor.profile.rig_map
	simulator = PhysicalBoneSimulator3D.new()
	simulator.name = "DeathBones"
	simulator.active = false
	sk.add_child(simulator)
	for semantic in [&"pelvis", &"chest", &"head"]:
		var bone_name: StringName = rig.bones.get(semantic, &"")
		if sk.find_bone(bone_name) < 0:
			continue
		var physical := BoundedBone.new()
		physical.settings = settings
		physical.water_settings = water.settings if is_instance_valid(water) else null
		physical.name = str(semantic)
		physical.set("bone_name", bone_name)
		physical.collision_layer = 0
		physical.collision_mask = 0
		if semantic != &"pelvis":
			physical.joint_type = PhysicalBone3D.JOINT_TYPE_CONE
			physical.set("joint_constraints/swing_span", settings.death_joint_span_deg)
			physical.set("joint_constraints/twist_span", settings.death_joint_span_deg)
		simulator.add_child(physical)
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		var source: CollisionShape3D = actor.get_node("HeadCollision" if semantic == &"head" else "BodyCollision")
		var size: Vector3 = source.shape.size
		sphere.radius = minf(size.x, minf(size.y, size.z)) / 2.0
		physical.radius_m = sphere.radius
		shape.shape = sphere
		physical.add_child(shape)
		bones.append(physical)
	scale_restorer = PreserveDisplayScale.new()
	scale_restorer.name = "DeathDisplayScale"
	scale_restorer.active = false
	sk.add_child(scale_restorer)

func clear() -> void:
	attempted = false
	if not is_instance_valid(simulator):
		return
	simulator.physical_bones_stop_simulation()
	simulator.active = false
	scale_restorer.active = false
	for bone in bones:
		bone.collision_layer = 0
		bone.collision_mask = 0
		bone.water_height_m = null
	if engaged:
		participant.actor.collision_layer = actor_layer
		participant.actor.collision_mask = actor_mask
		if is_instance_valid(participant.peer_core):
			participant.peer_core.collision_layer = core_layer
	engaged = false
