extends Node
## Semantic route proof only; never controls the Jaguar or mother.
signal strong_encounter_bypassed
@export var encounter_zones := PackedStringArray(["D", "E", "F"])
@export var safe_zones := PackedStringArray(["A", "G"])
var visited_encounter := false
var completed := false
var reason := "not_requested"
var actor: Node3D
var mother: Node3D
var zones: Node3D

func setup(jaguar: Node3D, target: Node3D, semantic_zones: Node3D) -> void:
	actor = jaguar
	mother = target
	zones = semantic_zones

func reset() -> void:
	visited_encounter = false
	completed = false
	reason = "not_requested"

func _inside(ids: PackedStringArray) -> bool:
	# Query every volume: priority overlaps must not hide an encounter boundary.
	for zone in zones.get_children():
		if zone.has_method("contains_point") and zone.zone_id in ids:
			if zone.contains_point(mother.global_position):
				return true
	return false

func advance() -> void:
	if completed:
		return
	if not actor.active_in_level:
		reason = "killed"
		return
	if not actor.encounter_requested:
		return
	var inside := _inside(encounter_zones)
	visited_encounter = visited_encounter or inside
	if not visited_encounter:
		reason = "visit_encounter_first"
	elif inside or not _inside(safe_zones):
		reason = "reach_safe_zone"
	elif actor.perception.visible_now or actor.perception.target_confirmed or actor.encounter.state in ["STALK_MOTHER", "CHASE", "ATTACK_WINDUP", "ATTACK", "ATTACK_RECOVERY", "LOST_SIGHT", "HURT"]:
		reason = "confirmed_or_attacking"
	elif actor.encounter.disruption.active:
		reason = "disruption_not_escape"
	elif mother.global_position.distance_to(actor.global_position) <= maxf(actor.encounter.chase_distance, actor.attack.attack_radius):
		reason = "too_close"
	else:
		completed = true
		reason = "bypassed"
		strong_encounter_bypassed.emit()
