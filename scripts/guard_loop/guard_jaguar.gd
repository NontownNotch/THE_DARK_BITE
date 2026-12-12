extends Node
## Guard-specific targets and dispositions. JaguarActor owns sight, pursuit, search and stealth.

signal disposition_changed(actor: Node3D, disposition: int)
signal sortie_succeeded

const ActorScene = preload("res://scenes/level01/jaguar_actor.tscn")
const Alarm = preload("res://scripts/guard_loop/guard_alarm.gd")
const WaterSettings = preload("res://resources/animal/p07_water_settings.tres")
const Fit = preload("res://resources/animal/p11_collision_fit.tres")
const Display = preload("res://scripts/animal/jaguar_encounter_display.gd")
const MAX_JAGUARS := 5
const PLAYTEST_STATES := {
	"GUARD_PATROL": "巡逻", "ROUTINE": "巡逻", "APPROACH_JUVENILES": "转向幼体",
	"PAUSE_BEFORE_JUVENILE_ATTACK": "停在幼体旁", "ATTACK_JUVENILE": "扑幼体",
	"DETECT_CONFIRM": "观察母鳄", "STALK_MOTHER": "接近母鳄", "CHASE": "追击母鳄",
	"ATTACK_WINDUP": "准备扑咬母鳄", "ATTACK": "扑咬母鳄", "ATTACK_RECOVERY": "收招",
	"LOST_SIGHT": "失去母鳄视线", "SEARCH": "搜索母鳄", "INVESTIGATE": "调查动静",
	"DISORIENTED": "被水花扰乱", "RECOVERING": "恢复视线", "HURT": "受伤",
	"GUARD_WITHDRAW": "撤离"
}

@export var juvenile_detection_radius_m := 30.0
@export var near_spawn_min_radius_m := 19.0
@export var spawn_min_radius_m := 36.0
@export var juvenile_attack_pause_seconds := 6.0:
	set(value):
		juvenile_attack_pause_seconds = maxf(6.0, value)
@export var first_spawn_seconds := 30.0
@export var defeat_replacement_seconds := 45.0
@export var live_exit_replacement_seconds := 45.0
@export var replacement_random_max_seconds := 15.0
@export var withdrawal_speed_multiplier := 1.2
@export var patrol_paths: Array[NodePath] = []
@export var exit_paths: Array[NodePath] = []

var guard
var actor
var spawn_point := Vector3.INF
var active_hunt: bool:
	get:
		return is_instance_valid(actor) and guard.sortie.target == actor
var last_disposition := Alarm.Disposition.CIRCLING
var _spawn_pending := false
var _near_spawn_pending := false
var _extra_slots: Array[Node] = []
var _slot_number := 1
var _preview_suspended := false
var _first_spawn_pending := false
var _replacement_at := INF
var _replacement_rng := RandomNumberGenerator.new()
var _spawn_retry_at := 0.0
var _patrol_index := 0
var _regional_patrol := false
var _entry_granted := false
var _tracking := false
var _juvenile_target: Node3D
var _juvenile_pause_target: Node3D
var _juvenile_pause_elapsed := 0.0
var _retreat := Alarm.Disposition.CIRCLING
var _retreat_started_as_sortie := false
var _retreat_via_patrol := false
var _destination := Vector3.INF
var _repath := 0.0
var _repath_origin := Vector3.INF
var _spawn_sampler := preload("res://scripts/guard_loop/guard_jaguar_spawn.gd").new()
var _prepared_body: AnimalActor
var _mother_display_length_m := 0.0
var _swim_hull := CylinderShape3D.new()
var _peer_core: StaticBody3D


func bind(round_root) -> void:
	guard = round_root
	if _slot_number == 1 and guard._bite_available:
		# Use the initial pose before terrain and movement can change the measured extent.
		if guard._opening == null:
			_mother_display_length_m = Display.measure_mother_length(guard.mother, guard.bite._driver.loader.model)
		else:
			var opening_display = guard._opening.counter.jaguar._display
			if opening_display != null:
				_mother_display_length_m = opening_display.mother_length_m
	_replacement_rng.randomize()
	guard.alarm.entry_resolved.connect(_entry_resolved)
	_spawn_sampler.bind(guard.map, guard.mother.routes)
	_swim_hull.radius = guard.mother.routes.jaguar_radius
	_swim_hull.height = _swim_hull.radius * 2.0


func prepare_first_body(clips: AnimationLibrary) -> void:
	_prepared_body = preload("res://scripts/animal/main_jaguar_motor.gd").prepare_body(guard, WaterSettings, clips)


func slots() -> Array:
	return [self] + _extra_slots


func live_actors() -> Array[Node3D]:
	var actors: Array[Node3D] = []
	for slot in slots():
		if slot.has_live_actor(slot.actor):
			actors.append(slot.actor)
	return actors


func attack_preparation_actor() -> Node3D:
	var radius: float = guard.tegu_pack.danger_radius()
	for slot in slots():
		if not slot.has_live_actor(slot.actor):
			continue
		var candidate: Node3D = slot.actor
		if slot._distance(candidate.global_position) > radius:
			continue
		var state: String = slot.actor.encounter.state
		if state == "ATTACK_WINDUP" or (state == "PAUSE_BEFORE_JUVENILE_ATTACK" \
				and is_instance_valid(slot._juvenile_pause_target) and guard.alarm.has_source(candidate)):
			return candidate
	return null


func can_finish_preparation_call(candidate: Node3D, attack_committed: bool) -> bool:
	if not is_instance_valid(candidate):
		return false
	var radius: float = guard.tegu_pack.danger_radius()
	for slot in slots():
		if slot.has_live_actor(candidate) and slot._distance(candidate.global_position) <= radius:
			return attack_committed or slot.actor.encounter.state in ["ATTACK_JUVENILE", "ATTACK"]
	return false


func unlock_slots(capacity: int) -> void:
	for number in range(_extra_slots.size() + 2, mini(capacity, MAX_JAGUARS) + 1):
		# Duplicate scene configuration only. Each slot owns its runtime and actor.
		var slot = duplicate(DUPLICATE_SCRIPTS)
		slot.name = "GuardJaguarExtraEncounter%d" % number
		slot._slot_number = number
		slot._mother_display_length_m = _mother_display_length_m
		slot._near_spawn_pending = true
		guard.add_child(slot)
		slot.bind(guard)
		_extra_slots.append(slot)


func pending_near_count() -> int:
	var pending := 0
	for slot in _extra_slots:
		pending += int(slot._near_spawn_pending)
	return pending


func try_special_spawn() -> void:
	if _extra_slots.is_empty() or _preview_suspended or not guard.alarm.allows_entry(Alarm.JAGUAR):
		return
	for slot in _extra_slots:
		if slot._near_spawn_pending:
			slot._spawn(true)


func advance(delta: float) -> void:
	if _preview_suspended:
		return
	if _spawn_pending:
		_spawn_pending = false
		if _can_fill_slot():
			_spawn()
	if not is_instance_valid(actor):
		return
	actor.advance(delta)
	if not guard.can_spawn() or not is_instance_valid(actor) or not actor.active_in_level:
		return
	var distance := _distance(actor.global_position)
	if _retreat == Alarm.Disposition.CIRCLING and distance > juvenile_detection_radius_m:
		_tracking = false
		_entry_granted = false
	if distance > guard.tegu_pack.danger_radius():
		if guard.alarm.has_source(actor):
			guard.alarm.report_disposition(actor, Alarm.Disposition.SAFE_RETREAT)
		return
	# A confirmed mother changes the bite target, but the live leopard can still
	# threaten nearby juveniles when the group moves into range.
	if (_tracking or actor.encounter._engaged) \
			and _retreat == Alarm.Disposition.CIRCLING and not guard.alarm.has_source(actor) \
			and not actor.encounter.disruption.active:
		guard.alarm.request_entry(actor, Alarm.JAGUAR)


func has_live_actor(target) -> bool:
	return not _preview_suspended and is_instance_valid(target) and target == actor \
		and actor.active_in_level and actor.visible and not actor.is_queued_for_deletion() \
		and last_disposition not in [Alarm.Disposition.DEAD, Alarm.Disposition.LEFT_MAP]


func threatens_juveniles() -> bool:
	return has_live_actor(actor) and _retreat == Alarm.Disposition.CIRCLING and _tracking


func pursuit_target() -> Node3D:
	return actor if _retreat != Alarm.Disposition.CIRCLING and has_live_actor(actor) else null


func is_patrol_candidate(target) -> bool:
	return has_live_actor(target) and _retreat == Alarm.Disposition.CIRCLING and not _tracking \
		and actor.encounter.state == "GUARD_PATROL" and _mother_chain_idle() \
		and _distance(actor.global_position) > juvenile_detection_radius_m


func sense_patrol() -> Node3D:
	return actor if is_patrol_candidate(actor) else null


func can_request_spawn() -> bool:
	for slot in slots():
		if not slot._spawn_pending and slot._can_fill_slot():
			return true
	return false


func request_spawn() -> bool:
	for slot in slots():
		if not slot._spawn_pending and slot._can_fill_slot():
			slot._spawn_pending = true
			return true
	return false


func _can_fill_slot() -> bool:
	return not _near_spawn_pending and not _preview_suspended and guard.can_spawn() and not has_live_actor(actor)


func schedule_first_spawn(now: float) -> void:
	_first_spawn_pending = true
	_schedule_spawn(now, first_spawn_seconds)


func cancel_first_spawn() -> void:
	if _first_spawn_pending:
		_first_spawn_pending = false
		_replacement_at = INF


func _schedule_spawn(now: float, delay_seconds: float) -> void:
	var extra := _replacement_rng.randf_range(0.0, maxf(0.0, replacement_random_max_seconds))
	_replacement_at = now + delay_seconds + extra


func advance_replacement(now: float, retry_seconds: float) -> void:
	if not is_finite(_replacement_at) or now < maxf(_replacement_at, _spawn_retry_at) \
			or _spawn_pending or not _can_fill_slot():
		return
	# The first patrol starts far outside the juvenile approach gate.
	if not _first_spawn_pending and (guard.alarm.species != &"" or not guard.alarm.allows_entry(Alarm.JAGUAR)):
		return
	_spawn()
	if is_finite(_replacement_at):
		_spawn_retry_at = now + retry_seconds


func accepts_ambush() -> bool:
	return guard.can_spawn() and not _preview_suspended and _retreat == Alarm.Disposition.CIRCLING


func receive_ambush(data: Dictionary, attacker: Node3D) -> bool:
	if not guard.can_spawn() or not has_live_actor(actor):
		return false
	var id := int(data.get("attack_id", 0))
	var pursuit_hit: bool = _retreat != Alarm.Disposition.CIRCLING \
		and guard.pursuit.started_against_retreat(actor, id)
	if not actor.health.receive_contact(data, guard.combat, actor, attacker):
		return false
	if pursuit_hit:
		guard.pursuit.confirm_jaguar_hit(id)
	return true


func enter_alarm_preview() -> bool:
	if not _extra_slots.is_empty():
		return false
	if is_instance_valid(actor) and (guard.alarm.has_source(actor) or active_hunt):
		return false
	if not _preview_suspended and is_instance_valid(actor):
		actor.hide()
		if is_instance_valid(_peer_core):
			_peer_core.collision_layer = 0
		guard.splash.targets.erase(actor)
		guard.noise.noise_emitted.disconnect(actor.receive_noise)
	_preview_suspended = true
	return true


func playtest_status() -> String:
	var status := _slot_status()
	for slot in _extra_slots:
		status += "\n%d 号%s" % [slot._slot_number, slot._slot_status()]
	return status


func _slot_status() -> String:
	if _preview_suspended:
		return "美洲豹：警报预演 · 按 R 重开"
	if last_disposition == Alarm.Disposition.LEFT_MAP:
		return "美洲豹：已活着离场"
	if last_disposition == Alarm.Disposition.DEAD:
		return "美洲豹：已倒下"
	if not is_instance_valid(actor):
		return "美洲豹：未出现"
	var state: String = PLAYTEST_STATES.get(actor.encounter.state, "留意母鳄")
	return "美洲豹：%s · 伤 %d · %s" % [state, actor.health.stealth_hit_count, "主动出击" if active_hunt else "守巢"]


func center() -> Vector3:
	return guard.tegu_pack.center()


func on_map(point: Vector3) -> bool:
	return guard.map.contains_position(point)


func allows_step(from: Vector3, to: Vector3) -> bool:
	var distance := _distance(to)
	if distance > juvenile_detection_radius_m or guard.alarm.allows_entry(Alarm.JAGUAR):
		return true
	# An already present animal may leave a newly closed circle.
	return distance >= _distance(from)


func preview_spawn_point() -> Vector3:
	if patrol_paths.is_empty() or not _valid_radii():
		return Vector3.INF
	return _spawn_sampler.preview(center(), spawn_min_radius_m)


func _valid_radii() -> bool:
	return 0.0 < near_spawn_min_radius_m and _near_spawn_inner_radius() < juvenile_detection_radius_m \
		and juvenile_detection_radius_m < spawn_min_radius_m


func _near_spawn_inner_radius() -> float:
	return maxf(near_spawn_min_radius_m, guard.tegu_pack.danger_radius())


func _spawn(near_juveniles := false) -> void:
	if patrol_paths.is_empty() or not _valid_radii():
		return
	_patrol_index = patrol_paths.size() - 1
	var choice: Dictionary
	if near_juveniles:
		choice = _spawn_sampler.choose_near(center(), _near_spawn_inner_radius(),
			juvenile_detection_radius_m, _near_spawn_clear)
	else:
		choice = _spawn_sampler.choose(center(), spawn_min_radius_m)
	spawn_point = choice.get("point", Vector3.INF)
	if not spawn_point.is_finite():
		return
	_near_spawn_pending = false
	_first_spawn_pending = false
	if is_instance_valid(actor):
		actor.queue_free()
		guard.remove_child(actor)
	_replacement_at = INF
	_spawn_retry_at = 0.0
	last_disposition = Alarm.Disposition.CIRCLING
	_entry_granted = false
	_tracking = false
	_juvenile_target = null
	_clear_juvenile_pause()
	_retreat = Alarm.Disposition.CIRCLING
	_retreat_started_as_sortie = false
	_retreat_via_patrol = false
	_destination = choice.patrol
	_regional_patrol = true
	_repath = 0.0
	_repath_origin = Vector3.INF
	actor = ActorScene.instantiate()
	actor.guard_port = self
	actor.name = "GuardJaguar" if _slot_number == 1 else "GuardJaguarExtra%d" % _slot_number
	guard.add_child(actor)
	var facing := (_destination - spawn_point).slide(Vector3.UP)
	actor.rotation.y = atan2(-facing.x, -facing.z)
	actor.install_main_motor(WaterSettings, _prepared_body)
	_prepared_body = null
	actor.territory.guard_swim_route = _swim_route
	if actor.main_motor != null and not _swim_route(spawn_point, _destination).get("ok", false):
		# The sampled local leg can lie above submerged terrain. Pick a regional route instead.
		_destination = Vector3.INF
	actor.motion.guard_step_permission = allows_step
	actor.encounter.confirmation_allowed = accepts_ambush
	actor.encounter.lost_sight_seconds = 0.0
	var mother_receiver = guard.life.receiver_for(guard.mother)
	actor.receiver.guard_torso = guard.mother._motor.body.get_node("BodyCollision")
	actor.receiver.contact_gate = func(target: Node3D, data: Dictionary) -> bool:
		return guard.life._receive(mother_receiver, data, target)
	actor.mother_struck.connect(func(): guard.feedback.report_guard_event(&"jaguar_contact", &"strong"))
	actor.stealth_hit_received.connect(_on_stealth_hit)
	actor.jaguar_killed.connect(_on_killed)
	guard.life.register_attacker(actor, actor.attack, Alarm.JAGUAR)
	guard.splash.targets.append(actor)
	guard.noise.noise_emitted.connect(actor.receive_noise)
	if guard._bite_available:
		if actor.main_motor == null:
			guard.bite.add_guard_target(actor, actor, actor.motion._body)
		else:
			actor.main_motor.bind_display_length(_mother_display_length_m)
			var body: AnimalActor = actor.main_motor.body
			_peer_core = Fit.install_peer_core(body, guard.mother._motor.avoidance.peer_layer)
			var torso: CollisionShape3D = body.get_node("BodyCollision")
			guard.bite.add_guard_target(actor, body, actor.motion._body, torso.position, torso.shape)


func _near_spawn_clear(point: Vector3) -> bool:
	var separation := _swim_hull.radius * 2.0
	if (point - guard.mother.global_position).slide(Vector3.UP).length() <= separation:
		return false
	for peer in guard.jaguar.live_actors():
		if (point - peer.global_position).slide(Vector3.UP).length() <= separation:
			return false
	return true


func advance_behavior(delta: float) -> bool:
	if _retreat != Alarm.Disposition.CIRCLING:
		_advance_retreat(delta)
		return true
	if actor.encounter._engaged or actor.encounter.disruption.active or \
			(not _tracking and not _mother_chain_idle()):
		if actor.encounter._engaged:
			# Drop the juvenile pursuit when the mother encounter takes over.
			# It can then finish a heard-clue investigation before releasing control.
			_tracking = false
		_cancel_juvenile_attack()
		_destination = Vector3.INF
		return false
	var inside := _distance(actor.global_position) <= juvenile_detection_radius_m
	var allowed: bool = guard.alarm.allows_entry(Alarm.JAGUAR)
	if inside and allowed:
		if _entry_granted:
			if not _tracking:
				actor.encounter._stop()
				_tracking = true
				_regional_patrol = false
				_destination = Vector3.INF
			_advance_juvenile_attack(delta)
			return true
		guard.alarm.request_entry(actor, Alarm.JAGUAR, false)
	else:
		_entry_granted = false
		if _tracking:
			actor.encounter._stop()
			_destination = Vector3.INF
		_tracking = false
	_cancel_juvenile_attack()
	if actor.attack.stage != actor.attack.Stage.READY:
		actor.attack.advance(delta, actor, [], false)
	if _regional_patrol:
		_advance_regional_patrol(delta, allowed)
		return true
	if not _destination.is_finite():
		_destination = _point(patrol_paths[_patrol_index])
	if not allowed and _distance(_destination) <= juvenile_detection_radius_m:
		actor.encounter._stop()
		_patrol_index = (_patrol_index + 1) % patrol_paths.size()
		_destination = Vector3.INF
		return true
	if _move_to(_destination, delta, "GUARD_PATROL"):
		_destination = Vector3.INF
		_patrol_index = (_patrol_index + 1) % patrol_paths.size()
	return true


func _advance_regional_patrol(delta: float, allowed: bool) -> void:
	actor.encounter.state = "GUARD_PATROL"
	if not allowed and _destination.is_finite() and _distance(_destination) <= juvenile_detection_radius_m:
		actor.encounter._stop()
		_destination = Vector3.INF
	if not _destination.is_finite():
		_repath -= delta
		if _repath > 0.0:
			return
		var origin: Vector3 = actor.global_position
		var goal := center()
		if allowed:
			var approach := _point(patrol_paths.back())
			var goals := PackedVector3Array([goal])
			if _distance(approach) < juvenile_detection_radius_m and origin.distance_to(approach) < origin.distance_to(goal):
				goals.insert(0, approach)
			for target in goals:
				var path := _guard_route(target)
				if path.ok:
					_destination = target
					actor.motion.points = path.points
					actor.motion._index = 0
					break
		if not _destination.is_finite():
			var toward := goal if allowed else origin + (origin - goal)
			_destination = _spawn_sampler.local_patrol(origin, toward)
			if not _destination.is_finite():
				_repath = actor.encounter.repath_seconds
	if _destination.is_finite() and _move_to(_destination, delta, "GUARD_PATROL"):
		_destination = Vector3.INF


func _mother_chain_idle() -> bool:
	return not actor.perception.visible_now and not actor.encounter._engaged \
		and not actor.encounter.disruption.active and actor.investigation.state != "INVESTIGATE"


func _entry_resolved(source: Node3D, species: StringName, raises_alarm: bool, allowed: bool) -> void:
	if source == actor and species == Alarm.JAGUAR and not raises_alarm:
		_entry_granted = allowed


func _advance_juvenile_attack(delta: float) -> void:
	if _juvenile_target != null:
		var legal: bool = guard.alarm.has_source(actor) and _in_bite_range(_juvenile_target)
		actor.attack.advance(delta, actor, [_juvenile_target], legal)
		if not legal or actor.attack.stage == actor.attack.Stage.READY:
			_juvenile_target = null
		return
	actor.attack.advance(delta, actor, [], false)
	var closest := _juvenile_pause_target
	if not is_instance_valid(closest) or not _in_bite_range(closest):
		closest = _closest_juvenile()
	if closest == null:
		_clear_juvenile_pause()
		return
	if guard.alarm.has_source(actor) and _in_bite_range(closest):
		_pause_before_juvenile_attack(closest, delta)
		return
	_clear_juvenile_pause()
	_move_to(closest.global_position, delta, "APPROACH_JUVENILES", true)


func _closest_juvenile() -> Node3D:
	var closest: Node3D
	for animal in guard.map.juvenile_anchors():
		var target = guard.life.receiver_for(animal)
		if closest == null or actor.global_position.distance_squared_to(target.global_position) \
				< actor.global_position.distance_squared_to(closest.global_position):
			closest = target
	return closest


func _pause_before_juvenile_attack(target: Node3D, delta: float) -> void:
	actor.encounter._stop()
	actor.encounter.state = "PAUSE_BEFORE_JUVENILE_ATTACK"
	if _juvenile_pause_target == target:
		_juvenile_pause_elapsed += delta
	else:
		_juvenile_pause_target = target
		_juvenile_pause_elapsed = 0.0
	var offset: Vector3 = (target.global_position - actor.global_position).slide(Vector3.UP)
	if not offset.is_zero_approx():
		actor.rotation.y = rotate_toward(actor.rotation.y, atan2(-offset.x, -offset.z), actor.routine.turn_speed * delta)
	if _juvenile_pause_elapsed < juvenile_attack_pause_seconds + guard.unguarded_juvenile_attack_delay():
		return
	if offset.is_zero_approx() or (-actor.global_basis.z).dot(offset.normalized()) >= cos(deg_to_rad(actor.attack.arc_degrees * 0.5)):
		if actor.attack.request_attack("strong"):
			_juvenile_target = target
			_clear_juvenile_pause()
			actor.encounter.state = "ATTACK_JUVENILE"


func _in_bite_range(target: Node3D) -> bool:
	return actor.global_position.distance_to(target.global_position) <= actor.attack.attack_radius \
		and not guard.map.sight_blocked(actor.global_position, target.global_position)


func _cancel_juvenile_attack() -> void:
	_clear_juvenile_pause()
	if _juvenile_target != null:
		actor.attack.advance(0.0, actor, [], false)
		_juvenile_target = null


func _clear_juvenile_pause() -> void:
	_juvenile_pause_target = null
	_juvenile_pause_elapsed = 0.0


func _on_stealth_hit(count: int) -> void:
	if count != 1:
		return
	_retreat_started_as_sortie = active_hunt
	var inside_warning: bool = _distance(actor.global_position) <= guard.tegu_pack.danger_radius()
	_retreat = Alarm.Disposition.SAFE_RETREAT if inside_warning else Alarm.Disposition.LEFT_MAP
	_retreat_via_patrol = not inside_warning
	_destination = Vector3.INF
	_repath = 0.0
	_repath_origin = Vector3.INF
	_cancel_juvenile_attack()
	# The native hurt layer can play while withdrawal starts on this tick.
	actor.health.stagger_remaining = 0.0
	_clear_retreat_evidence()
	actor.encounter.state = "GUARD_WITHDRAW"
	_tracking = false
	_entry_granted = false


func _clear_retreat_evidence() -> void:
	actor.encounter.reset()
	actor.perception.reset()
	actor.investigation.reset(guard.noise.current_time())
	actor._noises.clear()


func _advance_retreat(delta: float) -> void:
	actor.attack.advance(delta, actor, [], false)
	if _retreat == Alarm.Disposition.SAFE_RETREAT and _distance(actor.global_position) > spawn_min_radius_m:
		_finish_retreat()
		return
	if not _destination.is_finite():
		_repath -= delta
		if _repath > 0.0:
			return
		_destination = _withdrawal_point()
		if not _destination.is_finite():
			_repath = actor.encounter.repath_seconds
			return
	if not _move_to(_destination, delta, "GUARD_WITHDRAW"):
		return
	if _retreat_via_patrol:
		_retreat_via_patrol = false
		_destination = Vector3.INF
		_repath = 0.0
		return
	if _retreat == Alarm.Disposition.SAFE_RETREAT and _distance(actor.global_position) <= spawn_min_radius_m:
		_destination = Vector3.INF
		return
	_finish_retreat()


func _finish_retreat() -> void:
	var result := _retreat
	_retreat = Alarm.Disposition.CIRCLING
	_retreat_via_patrol = false
	_destination = Vector3.INF
	_repath = 0.0
	actor.encounter._stop()
	_report(result)
	if result == Alarm.Disposition.LEFT_MAP:
		_detach_targets()
		actor.active_in_level = false
		actor.hide()
		actor.queue_free()
	else:
		_clear_retreat_evidence()
		actor.encounter.state = "GUARD_PATROL"
		_regional_patrol = true


func _withdrawal_point() -> Vector3:
	if _retreat_via_patrol:
		# Use the existing waterway around the submerged cover for a longer withdrawal.
		var via := _point(patrol_paths.front())
		if _start_withdrawal_path(via):
			return via
		_retreat_via_patrol = false
	var candidates := exit_paths if _retreat == Alarm.Disposition.LEFT_MAP else patrol_paths + exit_paths
	for path in candidates:
		var point := _point(path)
		var beyond_circle := _distance(point) > spawn_min_radius_m
		if (_retreat == Alarm.Disposition.LEFT_MAP or beyond_circle) and _start_withdrawal_path(point):
			return point
	if _retreat == Alarm.Disposition.SAFE_RETREAT:
		if spawn_point.is_finite() and _distance(spawn_point) > spawn_min_radius_m and _start_withdrawal_path(spawn_point):
			return spawn_point
		var origin: Vector3 = actor.global_position
		var current_radius := _distance(origin)
		return _spawn_sampler.local_patrol(origin, origin + (origin - center()), func(point: Vector3) -> bool:
			return _distance(point) > current_radius and _start_withdrawal_path(point))
	return Vector3.INF


func _start_withdrawal_path(point: Vector3) -> bool:
	var path := _guard_route(point)
	if not path.ok:
		return false
	actor.motion.points = path.points
	actor.motion._index = 0
	_repath_origin = actor.global_position
	_repath = actor.encounter.repath_seconds
	return true


func _guard_route(point: Vector3) -> Dictionary:
	return actor.territory.request_path(actor.global_position, point)


func _swim_route(from: Vector3, to: Vector3, blocked := false) -> Dictionary:
	if actor.main_motor == null or guard.map.surface_at(from).get("medium") != &"water" \
			or guard.map.surface_at(to).get("medium") != &"water":
		return {}
	var body: AnimalActor = actor.main_motor.body
	var settings: AnimalWaterSettings = body.motor.settings
	# During spawn the body has not settled yet. Plan at its eventual swim height.
	var swim_y := settings.float_center_y(guard.map.water_plane.global_position.y, body.profile.body_size_m.y)
	from.y = swim_y
	to.y = swim_y
	var routes = guard.mother.routes
	var path: Dictionary = routes.request_path_with_shape(from, to, _swim_hull, on_map)
	if (path.ok and not blocked) or not routes.disabled_routes.is_empty():
		return path
	if not guard.map.can_swim_step(to, Vector3.ZERO, Basis.IDENTITY, _swim_hull):
		return path
	# The shore can separate a legal swim pose from its nearest graph links.
	# Check both the escape leg at swim depth and the entire remaining route.
	var onward := {}
	_spawn_sampler.local_patrol(from, to, func(candidate: Vector3) -> bool:
		var step := candidate - from
		if not allows_step(from, candidate) or not guard.map.can_swim_step(from, step, Basis.IDENTITY, _swim_hull):
			return false
		if blocked and body.test_move(body.global_transform, step):
			return false
		var leg: Dictionary = routes.request_path_with_shape(candidate, to, _swim_hull, on_map)
		if not leg.ok:
			return false
		onward.merge(leg)
		return true)
	if onward.is_empty():
		return path
	onward.points.insert(0, from)
	return onward


func _on_killed() -> void:
	_detach_targets()
	_report(Alarm.Disposition.DEAD)


func _detach_targets() -> void:
	if is_instance_valid(_peer_core):
		_peer_core.collision_layer = 0
	guard.splash.targets.erase(actor)
	if guard.noise.noise_emitted.is_connected(actor.receive_noise):
		guard.noise.noise_emitted.disconnect(actor.receive_noise)
	if guard._bite_available:
		guard.bite.remove_guard_target(actor)


func _report(result: int) -> void:
	var successful_sortie := result != Alarm.Disposition.CIRCLING and (active_hunt or _retreat_started_as_sortie)
	_retreat_started_as_sortie = false
	last_disposition = result
	if result in [Alarm.Disposition.DEAD, Alarm.Disposition.LEFT_MAP] and not is_finite(_replacement_at):
		_spawn_sampler.reset()
		var delay := defeat_replacement_seconds if result == Alarm.Disposition.DEAD else live_exit_replacement_seconds
		_schedule_spawn(guard.alarm.clock.call(), delay)
	guard.alarm.report_disposition(actor, result)
	if successful_sortie:
		sortie_succeeded.emit()
	disposition_changed.emit(actor, result)


func withdrawal_speed_mps() -> float:
	return guard.mother.continuous_speed_limit_mps() * withdrawal_speed_multiplier


func _move_to(point: Vector3, delta: float, state: String, moving_target := false) -> bool:
	actor.encounter.state = state
	var offset: Vector3 = (point - actor.global_position).slide(Vector3.UP)
	if not moving_target and offset.length() <= actor.motion._body.radius:
		actor.encounter._stop()
		return true
	_repath -= delta
	if _repath <= 0:
		_repath = actor.encounter.repath_seconds
		var origin: Vector3 = actor.global_position
		# Sliding against cover may leave the Motor with no rejection and a stale path.
		var blocked: bool = actor.main_motor != null and _repath_origin.is_finite() and not actor.motion.points.is_empty() \
			and is_zero_approx(actor.main_motor.body.motor.angular_velocity_radps) \
			and (origin - _repath_origin).slide(Vector3.UP).length() <= actor.motion.waypoint_tolerance
		_repath_origin = origin
		if blocked or actor.motion.points.is_empty() or moving_target:
			var result := _swim_route(origin, point, true) if blocked else {}
			if not result.get("ok", false):
				result = _guard_route(point)
			actor.motion.points = result.points
			actor.motion._index = 0
	var target_speed: float = actor.routine.travel_speed
	if state == "GUARD_WITHDRAW":
		target_speed = withdrawal_speed_mps()
	actor.routine.speed = move_toward(actor.routine.speed, target_speed, actor.routine.acceleration * delta)
	return actor.motion.walk(actor.routine.speed, delta)


func _distance(point: Vector3) -> float:
	return (point - center()).slide(Vector3.UP).length()


func _point(path: NodePath) -> Vector3:
	return guard.mother.routes._surface(get_node(path).global_position)
