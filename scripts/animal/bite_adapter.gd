extends Node
## Single-direction identity bridge. Only resolver calls legacy receive_attack.
static var _legacy_id := 0
@export var settings: Resource = preload("res://resources/animal/p08_bite_settings.tres")
var resolver = preload("res://scripts/level01/combat_resolver.gd").new()
var sweep = preload("res://scripts/animal/mouth_sweep.gd").new()
var actor: Node3D
var legacy_attacker: Node3D
var identity: Dictionary = {}
var previous := Transform3D.IDENTITY
var current := Transform3D.IDENTITY
var snapshot: Dictionary = {}
var available := true
var _generation := -1
var attack_profile: AnimalAttackProfile = preload("res://resources/animal/p06_attack_profile.tres")
var _cancelled := false
var _poses: Array[Transform3D] = []

func configure(owner_actor: Node3D, existing_resolver: Node = null) -> void:
	actor = owner_actor
	if existing_resolver != null:
		resolver.free()
		resolver = existing_resolver
	else:
		add_child(resolver)
	use_attack_profile(actor.profile.attack_profile if actor is AnimalActor else attack_profile)
	resolver.arc_degrees = settings.assist_arc_degrees
	sweep.settings = settings
	resolver.contact_candidates = _contacts
	previous = actor.global_transform
	current = previous

func use_attack_profile(profile: AnimalAttackProfile) -> void:
	assert(profile != null and profile.valid())
	attack_profile = profile
	resolver.windup_seconds = profile.phases_seconds[0]
	resolver.active_seconds = profile.phases_seconds[1]
	resolver.recovery_seconds = profile.phases_seconds[2]
	resolver.contact_window_seconds = profile.duration_seconds()

func register_target(target: Node3D, areas: Array, actor_id: String, generation: int) -> void:
	var weak_target: WeakRef = weakref(target)
	var refs: Array = []
	for area in areas:
		refs.append(weakref(area))
	var valid := func():
		var value = weak_target.get_ref()
		return is_instance_valid(value) and not value.is_queued_for_deletion() and value.spawn_generation == generation
	sweep.bindings.append({"target": weak_target, "areas": refs, "actor_id": actor_id,
		"spawn_generation": generation, "valid": valid})

func request(payload: Dictionary) -> bool:
	if not actor.accepts_identity(payload) or actor.state.life != &"Alive":
		return false
	if resolver.stage != resolver.Stage.READY or resolver.remaining > 0:
		return false
	# Legacy receivers dedupe by integer alone, even when two new actors share them.
	resolver.attack_id = maxi(resolver.attack_id, _legacy_id)
	# User policy: one attack. Legacy grade inputs never select a different tier.
	if not resolver.request_attack("normal"):
		return false
	_cancelled = false
	_legacy_id = resolver.attack_id
	identity = actor.identity()
	identity["attack_id"] = resolver.attack_id
	_generation = actor.spawn_generation
	previous = actor.global_transform
	_poses.clear()
	return true

func sample(_actor: Node, delta: float) -> Dictionary:
	current = actor.global_transform
	if _generation != actor.spawn_generation or not actor.accepts_identity(identity) or actor.state.life != &"Alive":
		clear()
		return snapshot
	if actor is AnimalActor:
		var animation = actor.get_node("AnimationDriver")
		if animation.clock.alias not in [attack_profile.action_id, attack_profile.water_action_id]:
			_cancelled = true
	# Entire action, including charge/recovery. Never extend past its resource duration.
	var before: float = resolver._elapsed
	if delta > 0 and before + delta > resolver.contact_window_seconds:
		current = previous.interpolate_with(current, clampf((resolver.contact_window_seconds - before) / delta, 0, 1))
	_poses = [previous, current]
	if actor is AnimalActor and actor.motor.action_path_tick == actor.last_tick:
		# These poses were actually collision-solved; animation already clamps its clock.
		_poses = actor.motor.action_path.duplicate()
	resolver.advance(delta, legacy_attacker if legacy_attacker != null else actor, _legacy_targets(), not _cancelled)
	previous = actor.global_transform
	snapshot = resolver.last_result.duplicate()
	return snapshot

func _legacy_targets() -> Array:
	return []

func _contacts() -> Array:
	if not actor.accepts_identity(identity):
		return []
	var contacts: Array = []
	for index in range(_poses.size() - 1):
		for contact in sweep.collect(actor, _poses[index], _poses[index + 1]):
			contact.path_fraction = (index + contact.path_fraction) / (_poses.size() - 1)
			contacts.append(contact)
	return contacts

func clear() -> void:
	resolver.reset()
	identity.clear()
	snapshot.clear()
	_poses.clear()
	if is_instance_valid(actor):
		previous = actor.global_transform
