extends Node
signal contact_accepted(receiver: Node3D, data: Dictionary)
## Consumes semantic presses; resolves once at ACTIVE entry using current poses.

signal attack_resolved(result: Dictionary)
enum Stage { READY, WINDUP, ACTIVE, RECOVERY }
@export var attack_radius := 2.8
@export_range(1.0, 179.0) var arc_degrees := 90.0
@export var windup_seconds := 0.15
@export var active_seconds := 0.18
@export var recovery_seconds := 0.45
@export var attack_cooldown := 0.8
@export_range(0.0, 1.0) var weak_strength := 0.5
@export_range(0.0, 1.0) var strong_strength := 1.0
@export_flags_3d_physics var obstacle_mask: int = 5

var stage: Stage = Stage.READY
var attack_id := 0
var remaining := 0.0
var last_result: Dictionary = {}
var _elapsed := 0.0
var _resolved := false
var _strength := 0.5
var _grade := "weak"
var _hit_targets: Dictionary = {}
## Opt-in experimental contact source; empty keeps the production path unchanged.
var contact_candidates: Callable
## Opt-in only: query until hit or full action end, emitting one final result.
var contact_window_seconds := 0.0
var _contact_receiver: Node3D
var _contact_attacker: Node3D

func is_committing_contact(receiver: Node3D, attacker: Node3D, data: Dictionary) -> bool:
	return receiver != null and receiver == _contact_receiver and attacker != null and attacker == _contact_attacker \
		and int(data.get("attack_id", -1)) == attack_id and int(data.get("attacker_id", -1)) == attacker.get_instance_id()


func reset() -> void:
	# IDs stay monotonic, including across R, so stale hit data cannot be replayed.
	stage = Stage.READY
	remaining = 0.0
	_elapsed = 0.0
	_resolved = false
	_hit_targets.clear()
	last_result = {}


func request_attack(grade: String = "weak") -> bool:
	if stage != Stage.READY or remaining > 0.0:
		return false
	attack_id += 1
	_elapsed = 0.0
	_resolved = false
	_hit_targets.clear()
	_grade = grade if grade in ["strong", "normal"] else "weak"
	_strength = strong_strength if _grade in ["strong", "normal"] else weak_strength
	remaining = maxf(attack_cooldown, _duration())
	stage = Stage.WINDUP
	return true


func advance(delta: float, attacker: Node3D, targets: Array, enabled: bool = true) -> void:
	remaining = maxf(0.0, remaining - maxf(0.0, delta))
	if not enabled:
		# Cancel pending impact, but mode changes cannot bypass recovery/cooldown.
		_resolved = true
		stage = Stage.RECOVERY if remaining > 0.0 else Stage.READY
		return
	if stage == Stage.READY:
		return
	_elapsed += maxf(0.0, delta)
	if not _resolved and contact_candidates.is_valid() and contact_window_seconds > 0:
		_resolve_contacts(attacker, _elapsed >= contact_window_seconds)
	elif not _resolved and _elapsed >= maxf(0.0, windup_seconds):
		_resolved = true
		_resolve(attacker, targets)
	if remaining <= 0.0:
		stage = Stage.READY
	elif _elapsed < windup_seconds:
		stage = Stage.WINDUP
	elif _elapsed < windup_seconds + active_seconds:
		stage = Stage.ACTIVE
	else:
		stage = Stage.RECOVERY


func _duration() -> float:
	return maxf(0.01, windup_seconds + active_seconds + recovery_seconds)


func _resolve(attacker: Node3D, targets: Array) -> void:
	if int(last_result.get("attack_id", -1)) == attack_id:
		return
	if contact_candidates.is_valid():
		_resolve_contacts(attacker, contact_window_seconds <= 0 or _elapsed >= contact_window_seconds)
		return
	var hits := 0
	var reason := "no_active_target"
	for target in targets:
		if not is_instance_valid(target) or not target.has_method("receive_attack") or not target.active_in_level:
			continue
		var key: int = target.get_instance_id()
		if _hit_targets.has(key):
			continue
		var offset: Vector3 = target.global_position - attacker.global_position
		if offset.length() > attack_radius:
			# A distant second target must not erase a nearby target's arc/cover result.
			if reason == "no_active_target":
				reason = "out_of_range"
			continue
		var horizontal := Vector3(offset.x, 0.0, offset.z)
		var forward := -attacker.global_basis.z
		forward.y = 0.0
		reason = "outside_arc"
		if not horizontal.is_zero_approx() and forward.normalized().dot(horizontal.normalized()) < cos(deg_to_rad(arc_degrees * 0.5)):
			continue
		reason = "occluded"
		if not contact_line_clear(attacker, target):
			continue
		_hit_targets[key] = true
		reason = "target_rejected"
		var data := {"attack_id": attack_id, "attacker_id": attacker.get_instance_id(),
			"world_position": attacker.global_position, "hit_position": target.global_position,
			"strength": _strength, "grade": _grade}
		if _commit_contact(target, attacker, data):
			hits += 1
	last_result = {"attack_id": attack_id, "hits": hits, "reason": "hit" if hits > 0 else reason,
		"strength": _strength, "grade": _grade}
	attack_resolved.emit(last_result.duplicate())

func contact_line_clear(attacker: Node3D, target: Node3D) -> bool:
	var excluded: Array[RID] = []
	_exclude_tree(attacker, excluded)
	_exclude_tree(target, excluded)
	var query := PhysicsRayQueryParameters3D.create(attacker.global_position, target.global_position, obstacle_mask, excluded)
	query.hit_from_inside = true
	return attacker.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _resolve_contacts(attacker: Node3D, final := true) -> void:
	if int(last_result.get("attack_id", -1)) == attack_id:
		return
	var hits := 0
	var candidates: Array = contact_candidates.call()
	# Provider collects first; physical path order, then stable identity break ties.
	candidates.sort_custom(func(a, b):
		return a.path_fraction < b.path_fraction if a.path_fraction != b.path_fraction else str(a.actor_id) < str(b.actor_id))
	for contact in candidates:
		var target = contact.target.get_ref()
		if not is_instance_valid(target) or target.is_queued_for_deletion():
			continue
		if not contact.valid.call() or not target.active_in_level or not target.has_method("receive_attack"):
			continue
		var key: int = target.get_instance_id()
		if _hit_targets.has(key):
			continue
		var root_pose: Transform3D = contact.root_pose
		var offset: Vector3 = contact.hit_position - root_pose.origin
		var horizontal := Vector3(offset.x, 0, offset.z)
		var forward := -root_pose.basis.z
		forward.y = 0
		if offset.length() > attack_radius or (not horizontal.is_zero_approx() and forward.normalized().dot(horizontal.normalized()) < cos(deg_to_rad(arc_degrees * 0.5))):
			continue
		var excluded: Array[RID] = []
		_exclude_tree(attacker, excluded)
		_exclude_tree(target, excluded)
		var blocked := false
		# Check actual target direction as well as mouth travel; tolerance cannot bypass cover.
		var mouth_position: Vector3 = contact.get("mouth_position", contact.hit_position)
		for segment in [[root_pose.origin, contact.hit_position], [contact.previous_position, mouth_position], [mouth_position, contact.hit_position]]:
			var ray := PhysicsRayQueryParameters3D.create(segment[0], segment[1], obstacle_mask, excluded)
			ray.hit_from_inside = true
			if not attacker.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
				blocked = true
				break
		if blocked:
			continue
		_hit_targets[key] = true
		var data := {"attack_id": attack_id, "attacker_id": attacker.get_instance_id(),
			"world_position": root_pose.origin, "hit_position": contact.hit_position,
			"strength": _strength, "grade": _grade}
		if _commit_contact(target, attacker, data):
			hits = 1
			contact_accepted.emit(target, data)
			break
	if hits == 0 and not final:
		return
	_resolved = true
	var reason := "hit" if hits else ("no_contact" if _hit_targets.is_empty() else "target_rejected")
	last_result = {"attack_id": attack_id, "hits": hits, "reason": reason,
		"strength": _strength, "grade": _grade}
	attack_resolved.emit(last_result.duplicate())


func _commit_contact(receiver: Node3D, attacker: Node3D, data: Dictionary) -> bool:
	_contact_receiver = receiver
	_contact_attacker = attacker
	var accepted: bool = receiver.receive_attack(data)
	_contact_receiver = null
	_contact_attacker = null
	return accepted


func _exclude_tree(node: Node, excluded: Array[RID]) -> void:
	if node is CollisionObject3D:
		excluded.append(node.get_rid())
	for child in node.get_children():
		_exclude_tree(child, excluded)
