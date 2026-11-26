extends Node
## Single update owner: caller observes first, then advances this coordinator.
signal lost_sight_requested(position: Vector3)
@export var chase_distance := 12.0
@export var repath_seconds := 0.25
@export var lost_sight_seconds := 0.6
var search = preload("res://scripts/level01/jaguar_search.gd").new()
var disruption = preload("res://scripts/level01/jaguar_disruption.gd").new()
var last_seen_time := 0.0
var _unseen := 0.0
var state := "ROUTINE"
var reason := "idle"
var last_seen := Vector3.ZERO
var routine: Node
var perception: Node
var investigation: Node
var resolver: Node
var receiver: Node3D
var confirmation_allowed: Callable
var _engaged := false
var _lost := false
var _repath := 0.0
var _impact := false

func setup(executor: Node, senses: Node, investigator: Node, combat: Node, mother: Node3D) -> void:
	routine = executor
	investigation = investigator
	_bind_engagement(senses, combat, mother)
	investigation.detect_requested.connect(_confirmed)
	perception.noise_event_received.connect(_heard_search)

func _bind_engagement(senses: Node, combat: Node, mother: Node3D) -> void:
	perception = senses
	resolver = combat
	receiver = mother
	add_child(search)
	add_child(disruption)
	disruption.encounter = self
	resolver.attack_resolved.connect(func(_result): _impact = true)

func _stop() -> void:
	routine.motion.points.clear()
	routine.speed = 0.0

func reset() -> void:
	disruption.reset()
	search.finish("ENCOUNTER_BYPASSED")
	search.phase = ""
	search.elapsed = 0.0
	search.search_end_reason = ""
	search.checked_positions.clear()
	search.last_known_position = Vector3.ZERO
	search.last_seen_time = 0.0
	_engaged = false
	_lost = false
	_unseen = 0.0
	_repath = 0.0
	_impact = false
	last_seen = Vector3.ZERO
	last_seen_time = 0.0
	state = "ROUTINE"
	reason = "reset"
	_stop()

func _confirmed(position: Vector3, at_time := NAN) -> void:
	if confirmation_allowed.is_valid() and not confirmation_allowed.call():
		return
	if disruption.active or state in ["HURT", "DEAD"]:
		return
	search.finish("NEW_TARGET")
	_engaged = true
	_lost = false
	_unseen = 0.0
	last_seen = position
	last_seen_time = at_time if is_finite(at_time) else investigation.now
	_repath = 0.0
	_stop()
	state = "STALK_MOTHER"

func _heard_search(event: Dictionary) -> void:
	if state in ["HURT", "DEAD"]:
		return
	if disruption.active:
		disruption.hear(event)
		return
	if not search.active:
		return
	# The investigator's normal listener rejects DETECT. Reuse its audibility score/path guard.
	investigation.state = "ROUTINE"
	if investigation.accept_clue(event, float(perception.last_sound.confidence)):
		search.finish("NEW_TARGET")
		_engaged = false
		investigation._start_path(routine.territory.ground(investigation.target))
		state = "INVESTIGATE"
	else:
		investigation.state = "DETECT"

func end_search(why: String) -> void:
	# Lifecycle hook only; J09/J10 own killed/bypassed behavior.
	if why in ["KILLED", "ENCOUNTER_BYPASSED"]:
		search.finish(why)
		_stop()
		_engaged = false

func _resume_routine() -> void:
	_engaged = false
	perception.memory.seen_confidence = 0.0
	perception.memory.last_known_confidence = perception.memory.heard_confidence
	if investigation != null:
		investigation._resume("search_timeout")
	state = "ROUTINE"

func advance(delta: float) -> void:
	if not is_finite(delta) or delta <= 0:
		return
	receiver.advance(delta)
	if disruption.active:
		disruption.advance(delta)
		return
	if not _engaged:
		if perception.visible_now:
			state = "DETECT_CONFIRM"
			_stop()
			investigation.now += delta
			routine.director.memory.advance(delta)
		else:
			investigation.advance(delta)
			state = investigation.state
		return
	investigation.now += delta
	routine.director.memory.advance(delta)
	_advance_engaged(delta, investigation.now)

func _advance_engaged(delta: float, now: float) -> void:
	# No target transform is read here. Only perception's current true-vision snapshot.
	var visible: bool = perception.visible_now
	var immediate_search: bool = lost_sight_seconds <= 0.0 and (not visible or search.active)
	if visible and not search.active:
		last_seen = perception.last_seen_position
		last_seen_time = now
		_unseen = 0.0
	elif not visible:
		_unseen += delta
		if not search.active and not immediate_search:
			_stop()
	var busy: bool = resolver.stage != resolver.Stage.READY
	if busy and immediate_search:
		# Cancel the pending impact while letting the recovery clock keep running.
		_advance_attack(delta, false)
		_impact = false
	elif busy:
		# Loss/block cancels impact, but retains the full remaining cooldown.
		_advance_attack(delta, visible and _attack_line_clear())
		_stop()
		if _impact:
			state = "ATTACK"
			_impact = false
		elif resolver.stage == resolver.Stage.WINDUP:
			state = "ATTACK_WINDUP"
		else:
			state = "ATTACK_RECOVERY"
		return
	if search.active:
		_advance_search(delta)
		return
	if not visible:
		state = "LOST_SIGHT"
		reason = "waiting_loss_threshold"
		if _unseen >= maxf(0, lost_sight_seconds) and not _lost:
			_lost = true
			lost_sight_requested.emit(last_seen)
			var approach_speed: float = routine.speed
			search.begin(routine, last_seen, last_seen_time)
			state = "SEARCH"
			reason = search.phase
			if immediate_search and search.phase in ["MOVE_TO_LAST_KNOWN", "SEARCH_POINT"]:
				routine.speed = approach_speed
				_advance_search(delta)
			elif immediate_search:
				_stop()
		return
	_lost = false
	var target := _attack_point()
	var offset: Vector3 = target - routine.actor.global_position
	var distance := offset.length()
	var close_enough: bool = distance <= maxf(0, resolver.attack_radius)
	var guard_contact := is_instance_valid(receiver.guard_torso)
	if close_enough and (not guard_contact or _attack_line_clear()):
		_stop()
		if not guard_contact and not _attack_line_clear():
			state = "STALK_MOTHER"
			reason = "unreachable_mother"
			return
		var yaw: float = routine.actor.rotation.y
		if Vector2(offset.x, offset.z).length() > routine.motion.waypoint_tolerance:
			routine.actor.rotation.y = rotate_toward(yaw, atan2(-offset.x, -offset.z), maxf(0.01, routine.turn_speed) * delta)
		var forward: Vector3 = -routine.actor.global_basis.z
		var horizontal := Vector3(offset.x, 0, offset.z)
		if horizontal.is_zero_approx() or forward.normalized().dot(horizontal.normalized()) >= cos(deg_to_rad(resolver.arc_degrees * 0.5)):
			if _request_attack():
				state = "ATTACK_WINDUP"
				reason = "committed_direction_no_lunge"
		return
	state = "CHASE" if distance <= maxf(0, chase_distance) else "STALK_MOTHER"
	_repath -= delta
	if _repath <= 0 or routine.motion.points.is_empty():
		_repath = maxf(0.01, repath_seconds)
		var path := _path_to(target)
		if not path.ok:
			_stop()
			reason = "unreachable_mother"
			return
		routine.motion.points = path.points.duplicate()
		routine.motion._index = 0
	var desired: float = routine.travel_speed if state == "CHASE" else routine.stalk_speed
	routine.speed = move_toward(routine.speed, maxf(0, desired), maxf(0.01, routine.acceleration) * delta)
	var yaw: float = routine.actor.rotation.y
	routine.motion.walk(routine.speed, delta)
	routine.actor.rotation.y = rotate_toward(yaw, routine.actor.rotation.y, maxf(0.01, routine.turn_speed) * delta)
	reason = routine.motion.reason

func _advance_search(delta: float) -> void:
	search.advance(delta)
	state = "SEARCH"
	reason = search.phase
	if not search.active:
		_resume_routine()

func _path_to(target: Vector3) -> Dictionary:
	return routine.territory.request_path(routine.actor.global_position, target)

func _attack_point() -> Vector3:
	return receiver.global_position if is_instance_valid(receiver.guard_torso) else last_seen

func _attack_line_clear() -> bool:
	if is_instance_valid(receiver.guard_torso):
		return resolver.contact_line_clear(routine.actor, receiver)
	return _path_to(last_seen).ok

func _request_attack() -> bool:
	return resolver.request_attack("strong")

func _advance_attack(delta: float, clear: bool) -> void:
	resolver.advance(delta, routine.actor, [receiver] if clear else [], clear)
