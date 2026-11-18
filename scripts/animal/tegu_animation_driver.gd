extends "res://scripts/animal/skeletal_animation_driver.gd"

var _dry_model_y_m := 0.0
var surface_lift_m := 0.0

func build(actor: AnimalActor) -> void:
	super.build(actor)
	if not available:
		return
	_dry_model_y_m = loader.model.position.y
	for socket in actor.profile.rig_map.socket_bones:
		var attachment := BoneAttachment3D.new()
		var semantic: StringName = actor.profile.rig_map.socket_bones[socket]
		attachment.bone_name = actor.profile.rig_map.bones[semantic]
		loader.skeleton.add_child(attachment)
		var marker := Marker3D.new()
		marker.name = socket
		marker.transform = actor.profile.rig_map.socket_offsets.get(socket, Transform3D.IDENTITY)
		attachment.add_child(marker)

func prepare(actor: AnimalActor, intent: AnimalIntent, delta: float) -> bool:
	var free: bool = super.prepare(actor, intent, delta)
	# Alert is a presentation stance. The Motor can still align to the nest.
	return free or (actor.state.life == &"Alive" and clock.alias in [&"alert", &"freeze"])

func sample(actor: AnimalActor, delta: float) -> Dictionary:
	var result := super.sample(actor, delta)
	if available and physical_water != null:
		var reveal := smoothstep(0.0, 1.0, physical_water.water_weight)
		surface_lift_m = float(animation_set.gait_metadata.surface_reveal_m) * reveal
		loader.model.position.y = _dry_model_y_m + surface_lift_m
	return result

func _swim_turn_limit(actor: AnimalActor) -> float:
	if physical_water != null and actor.state.locomotion == &"SurfaceSwim":
		return actor.motor.settings.turn_speed_radps
	return super._swim_turn_limit(actor)

func _swim_turn_mix() -> Vector2:
	# Select the side once, then blend its pose against float/forward. The
	# opposite side is selected at zero contribution when the turn reverses.
	return Vector2(-signf(swim_turn_weight), smoothstep(0.0, 1.0, absf(swim_turn_weight)))

func clear() -> void:
	super.clear()
	swim_turn_weight = 0.0
	swim_speed_weight = 0.0
	surface_lift_m = 0.0
	if available:
		loader.model.position.y = _dry_model_y_m
