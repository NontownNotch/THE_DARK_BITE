extends Node
## Only CombatResolver's single semantic impact may enter this receiver.
signal stealth_hit_received(count: int)
signal jaguar_killed
const DEFAULT_AMBUSH_ANGLE := 180.0
@export var required_hits := 2
@export var stagger_seconds := 1.2
@export_range(0, 180) var ambush_angle := DEFAULT_AMBUSH_ANGLE
@export_range(0.1, 1) var alert_check_scale := 0.5
var stealth_hit_count := 0
var stagger_remaining := 0.0
var rearmed := true
var actor: Node3D
var _impact_position := Vector3.ZERO
var _last_id := 0
var _normal_check := 1.0

func setup(owner_actor: Node3D) -> void:
	actor = owner_actor
	_normal_check = actor.encounter.search.check_seconds

func reset() -> void:
	stealth_hit_count = 0
	stagger_remaining = 0
	rearmed = true
	actor.encounter.search.check_seconds = _normal_check
	# Resolver IDs are monotonic across R; retain replay protection.

func receive_attack(data: Dictionary) -> bool:
	var combat = actor._loop.combat
	var id := int(data.get("attack_id", 0))
	if not actor.active_in_level or int(data.get("attacker_id", -1)) != actor._mother.get_instance_id():
		return false
	if id <= _last_id or id != combat.attack_id or not combat._resolved or combat.stage == combat.Stage.READY:
		return false
	return _apply_attack(id)

## The experimental bridge may enter only during the resolver's actual contact commit.
func receive_contact(data: Dictionary, resolver: Node, receiver: Node3D, attacker: Node3D) -> bool:
	if not actor.active_in_level or not resolver.is_committing_contact(receiver, attacker, data):
		return false
	return _apply_attack(int(data.attack_id))

func _apply_attack(id: int) -> bool:
	if id <= _last_id:
		return false
	_last_id = id
	if stagger_remaining > 0 or not rearmed or actor.perception.target_confirmed or _interfered():
		return false
	if not is_in_ambush_arc(actor, actor._mother.global_position, ambush_angle):
		return false
	stealth_hit_count += 1
	rearmed = false
	_impact_position = actor._mother.global_position
	var encounter = actor.encounter
	encounter.disruption.reset()
	encounter._stop()
	encounter.resolver.advance(0, actor, [], false)
	encounter._impact = false
	encounter.investigation.state = "DETECT"
	encounter.search.finish("KILLED" if stealth_hit_count >= maxi(2, required_hits) else "NEW_TARGET")
	if stealth_hit_count >= maxi(2, required_hits):
		actor.active_in_level = false
		actor._noises.clear()
		actor.perception.reset()
		encounter.state = "DEAD"
		encounter.reason = "second_stealth_hit"
		stealth_hit_received.emit(stealth_hit_count)
		jaguar_killed.emit()
	else:
		stagger_remaining = maxf(0, stagger_seconds)
		encounter.state = "HURT"
		encounter.reason = "first_stealth_hit"
		encounter.search.check_seconds = _normal_check * clampf(alert_check_scale, .1, 1)
		stealth_hit_received.emit(stealth_hit_count)
	return true

func advance(delta: float) -> bool:
	var encounter = actor.encounter
	if stagger_remaining > 0 or encounter.state == "HURT":
		stagger_remaining = maxf(0, stagger_remaining - delta)
		encounter._stop()
		encounter.resolver.advance(delta, actor, [], false)
		if stagger_remaining <= 0:
			# Contact is a legitimate frozen clue, never a fabricated visual confirmation.
			encounter._engaged = true
			encounter._lost = true
			encounter.search.begin(actor.routine, _impact_position, actor._loop.noise.current_time())
			encounter.state = "SEARCH"
			if actor.perception.target_confirmed:
				encounter._confirmed(actor.perception.last_seen_position)
		return true
	if stealth_hit_count > 0 and not rearmed and not actor.perception.visible_now and not _interfered():
		# A blind stationary combo is not a fresh approach. Must leave melee range unseen.
		if actor.global_position.distance_to(actor._mother.global_position) > actor._loop.combat.attack_radius:
			rearmed = true
	return false

func _interfered() -> bool:
	return actor.perception.visual_interference > 0 or actor.perception.reason == "visual_interference" or actor.encounter.disruption.active

## Both encounters use the same side/rear arc after CombatResolver validates contact.
static func is_in_ambush_arc(observer: Node3D, attacker_position: Vector3, angle := DEFAULT_AMBUSH_ANGLE) -> bool:
	var offset := (attacker_position - observer.global_position).slide(Vector3.UP)
	if offset.is_zero_approx():
		return false
	var rear := observer.global_basis.z.slide(Vector3.UP)
	return rear.normalized().dot(offset.normalized()) >= cos(deg_to_rad(clampf(angle, 0, 180) * 0.5)) - 0.000001
