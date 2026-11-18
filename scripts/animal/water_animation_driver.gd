extends "res://scripts/animal/motion_animation_driver.gd"
## Physics-driven proxy. Does not claim authored Jaguar/Tegu skeletal clips.
var water_weight: float = 0
var ik_weight: float = 1
var _phase: float = 0

func sample(actor: AnimalActor, dt: float) -> Dictionary:
	var probe: AnimalWaterProbe = actor.get_node("WaterProbe")
	water_weight = probe.water_weight
	ik_weight = probe.ik_weight
	actor.get_node("VisualRoot/Tail").rotation.y = sin(_phase * TAU) * actor.profile.gait_swing_rad * water_weight
	if probe.mode not in [&"SurfaceSwim", &"BankTransition"]:
		return super.sample(actor, dt)
	if is_instance_valid(_player):
		_player.stop()
	clip = probe.mode
	playback_rate = 0
	_phase += dt / actor.profile.gait_cycle_s
	for side in [-1, 1]:
		for end in [-1, 1]:
			var limb: Node3D = actor.get_node("VisualRoot/Limb_%s_%s" % [side, end])
			limb.rotation.x = actor.profile.gait_swing_rad * water_weight * side
	var tail: Node3D = actor.get_node("VisualRoot/Tail")
	tail.rotation.y = sin(_phase * TAU) * actor.profile.gait_swing_rad * water_weight
	return snapshot

func clear() -> void:
	super.clear()
	water_weight = 0
	ik_weight = 1
	_phase = 0
	if is_inside_tree() and get_parent().has_node("VisualRoot/Tail"):
		get_parent().get_node("VisualRoot/Tail").rotation = Vector3.ZERO
