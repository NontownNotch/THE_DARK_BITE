extends MeshInstance3D
## One evidence-driven encounter. No raw input, hardware, health or spawning loop.

signal strong_encounter_cleared
signal mother_struck
enum Behavior { REST, NOTICE, INVESTIGATE, CHASE, LOSE_TARGET, SEARCH, RETURN_TO_BANK }
@export var investigate_speed := 2.4
@export var chase_speed := 3.1
@export var notice_seconds := 0.7
@export var investigation_seconds := 25.0
@export var search_seconds := 14.0
@export var safe_seconds := 2.5
@export var replan_seconds := 0.65
@export var attack_range := 2.0
@export var attack_windup := 0.45
@export var attack_cooldown := 2.5
@export var escape_seconds := 1.2
@export var encounter_entry_radius := 22.0

var enemy_id := "jaguar_01"
var species_id := "jaguar"
var faction := "wildlife"
var threat_to_offspring := false
var active_in_level := true
var behavior: Behavior = Behavior.REST
var cleared := false
var last_known_target_position: Vector3:
	get: return perception.last_known_position
var perception = preload("res://scripts/level01/perception_component.gd").new()
var motion = preload("res://scripts/level01/jaguar_motion.gd").new()
var _mother: Node3D
var _zones: Node3D
var _requested := false
var _introduced := false
var _timer := 0.0
var _budget := 0.0
var _replan := 0.0
var _cooldown := 0.0
var _escape := 0.0
var _windup := -1.0
var _goal := Vector3.ZERO
var _checks := PackedVector3Array()
var _check_index := 0
var _hit_ids: Dictionary = {}


func _ready() -> void:
	_mother = get_node("../MotherPlaceholder")
	_zones = get_node("../GameplayZones")
	perception.name = "PerceptionComponent"
	perception.sight_distance = 18.0
	perception.occluder_mask = 5
	add_child(perception)
	motion.name = "JaguarMotion"
	add_child(motion)
	motion.setup(self, _mother.routes, get_parent().offspring)
	# Visible placeholder fits the actual S04 collision sphere exactly.
	var shape := SphereMesh.new()
	shape.radius = _mother.routes.jaguar_radius
	shape.height = shape.radius * 2.0
	mesh = shape
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.23, 0.06)
	material_override = material
	reset_actor()


func reset_actor() -> void:
	global_position = motion.home
	rotation = Vector3.ZERO
	behavior = Behavior.REST
	active_in_level = true
	cleared = false
	_requested = false
	_introduced = false
	_timer = 0.0
	_budget = 0.0
	_cooldown = 0.0
	_escape = 0.0
	_windup = -1.0
	_replan = 0.0
	_checks.clear()
	_check_index = 0
	motion.points.clear()
	motion.reason = "idle"
	perception.reset()


func begin_encounter() -> void:
	if _requested or cleared:
		return
	_requested = true
	# Arm the encounter; do not spend the search budget while the mother is at A.


func receive_noise(event: Dictionary) -> void:
	if cleared or behavior == Behavior.RETURN_TO_BANK or _escape > 0.0:
		return
	if perception.hear_noise(event, global_position, get_instance_id()) and behavior == Behavior.REST:
		_notice(perception.last_heard_position)


func receive_attack(data: Dictionary) -> bool:
	var source := int(data.get("attacker_id", 0))
	var id := int(data.get("attack_id", 0))
	if not active_in_level or id <= int(_hit_ids.get(source, 0)) or not data.get("world_position") is Vector3:
		return false
	_hit_ids[source] = id
	_goal = data.world_position # Contact evidence; never confirms an unseen target.
	_escape = escape_seconds
	_windup = -1.0
	_cooldown = attack_cooldown
	behavior = Behavior.NOTICE
	_timer = escape_seconds
	motion.plan(motion.home) # Brief recoil toward bank, not an instant kill/clear.
	return true


func _notice(point: Vector3) -> void:
	_goal = point
	behavior = Behavior.NOTICE
	_timer = notice_seconds
	_budget = 0.0


func advance(delta: float) -> void:
	if cleared:
		return
	if _requested and not _introduced:
		var entrance: Vector3 = _mother.routes.anchor("D")
		var bank: Vector3 = _mother.routes.anchor("F")
		var at_entrance := Vector2(_mother.global_position.x-entrance.x, _mother.global_position.z-entrance.z).length() <= encounter_entry_radius
		var at_bank := Vector2(_mother.global_position.x-bank.x, _mother.global_position.z-bank.z).length() <= encounter_entry_radius
		if at_entrance or at_bank or behavior != Behavior.REST:
			_introduced = true
			if behavior == Behavior.REST:
				_notice(entrance) # Authored introduction point, never hidden target coordinates.
	_cooldown = maxf(0.0, _cooldown-delta)
	_escape = maxf(0.0, _escape-delta)
	_replan -= delta
	perception.observe(self, _mother, delta, _zones.get_exposure_at(_mother.global_position))
	if _escape > 0.0:
		motion.walk(investigate_speed, delta)
		return
	var confirmed: bool = perception.visible_now and perception.target_confirmed and motion.in_bounds(perception.last_seen_position)
	if confirmed and behavior != Behavior.CHASE:
		behavior = Behavior.CHASE
		_replan = 0.0
	match behavior:
		Behavior.REST:
			if perception.visible_now:
				_notice(perception.last_seen_position)
		Behavior.NOTICE:
			_timer -= delta
			_face(_goal)
			if _timer <= 0.0:
				behavior = Behavior.INVESTIGATE
				_budget = 0.0
				motion.plan(_goal)
		Behavior.INVESTIGATE:
			_budget += delta
			if motion.walk(investigate_speed, delta) or motion.points.is_empty() or _budget >= investigation_seconds:
				_start_search()
		Behavior.CHASE:
			if not confirmed:
				_windup = -1.0
				_goal = perception.last_seen_position
				behavior = Behavior.LOSE_TARGET
				_budget = 0.0
				motion.plan(_goal)
			else:
				_goal = perception.last_seen_position
				if _replan <= 0.0:
					motion.plan(_goal)
					_replan = replan_seconds
				_attack(delta)
				if _windup < 0.0 and _escape <= 0.0:
					motion.walk(chase_speed, delta)
				if motion.points.is_empty() and global_position.distance_to(_goal) > attack_range:
					_return_to_bank()
		Behavior.LOSE_TARGET:
			_budget += delta
			if motion.walk(investigate_speed, delta) or motion.points.is_empty() or _budget >= investigation_seconds:
				_start_search()
		Behavior.SEARCH:
			_budget += delta
			if _budget >= search_seconds:
				_return_to_bank()
			elif motion.walk(investigate_speed, delta) or motion.points.is_empty():
				if _check_index < _checks.size():
					motion.plan(_checks[_check_index])
					_check_index += 1
				else:
					_return_to_bank()
		Behavior.RETURN_TO_BANK:
			if motion.walk(investigate_speed, delta) or global_position.distance_to(motion.home) < 0.05:
				if not perception.visible_now and perception.time_since_seen >= safe_seconds:
					behavior = Behavior.REST
					if _requested and _introduced:
						cleared = true
						active_in_level = false
						strong_encounter_cleared.emit()


func _start_search() -> void:
	behavior = Behavior.SEARCH
	_budget = 0.0
	_checks = motion.search_points(_goal)
	_check_index = 0
	motion.points.clear()


func _return_to_bank() -> void:
	behavior = Behavior.RETURN_TO_BANK
	_windup = -1.0
	motion.plan(motion.home)


func _face(point: Vector3) -> void:
	var flat := Vector3(point.x, global_position.y, point.z)
	if flat.distance_squared_to(global_position) > 0.000001:
		look_at(flat)


func _attack(delta: float) -> void:
	var close := global_position.distance_to(_mother.global_position) <= attack_range
	if _windup < 0.0:
		if close and _cooldown <= 0.0:
			_windup = attack_windup
		return
	_windup -= delta
	if _windup <= 0.0:
		_windup = -1.0
		_cooldown = attack_cooldown
		_escape = escape_seconds # Pause even on a miss: a real escape window.
		if close and perception.visible_now and perception.target_confirmed:
			mother_struck.emit()


func debug_text() -> String:
	return "jaguar: %s | suspicion %.0f visible=%s confirmed=%s noise=%s\nknown=%s valid=%s | search %.1fs | checks %d/%d\nwindup %.1f cooldown %.1f | %s" % ["WAITING_D/F" if _requested and not _introduced else Behavior.keys()[behavior], perception.suspicion, perception.visible_now, perception.target_confirmed, perception.heard_noise_kind, perception.last_known_position, perception.has_last_known, maxf(0.0, search_seconds-_budget), _check_index, _checks.size(), _windup, _cooldown, motion.reason]
