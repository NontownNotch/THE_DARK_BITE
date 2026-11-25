extends "res://scripts/animal/bite_adapter.gd"

signal lunge_started(stamp: Dictionary)
var _distance_targets: Callable

func use_distance_contacts(attacker: Node3D, radius: float, targets: Callable) -> void:
	legacy_attacker = attacker
	resolver.attack_radius = radius
	resolver.contact_candidates = Callable()
	_distance_targets = targets

func _legacy_targets() -> Array:
	return _distance_targets.call() if _distance_targets.is_valid() else []

func mouth_offset(swimming: bool) -> Vector3:
	var offset: Vector3 = settings.mouth_offset_m
	if swimming:
		offset.y += float(actor.profile.animation_set.gait_metadata.surface_reveal_m)
	return offset

func request_lunge() -> bool:
	var driver = actor.get_node("AnimationDriver")
	var swimming: bool = actor.state.locomotion == &"SurfaceSwim"
	if not swimming and actor.state.locomotion not in [&"Ground", &"Wade"]:
		return false
	if driver.clock.alias in [&"alert", &"freeze"]:
		driver.cancel_motion(&"attack_commit")
	if driver.clock.alias != &"" or not request(actor.identity()):
		return false
	var action := attack_profile.water_action_id if swimming else attack_profile.action_id
	if not driver.request(action):
		clear()
		return false
	actor.state.attack_id = resolver.attack_id
	driver.clock.identity["attack_id"] = resolver.attack_id
	driver.motion.identity["attack_id"] = resolver.attack_id
	sweep.settings = settings.duplicate()
	sweep.settings.mouth_offset_m = mouth_offset(swimming)
	lunge_started.emit(actor.identity())
	return true
