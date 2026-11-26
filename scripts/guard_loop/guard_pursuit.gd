extends RefCounted
## Guard pursuit consequences use executed movement and confirmed attack outcomes.

const Tegu = preload("res://scripts/guard_loop/guard_tegu.gd")

var elapsed := 0.0
var tegu_kills := 0
var jaguar_hits := 0
var over_limit := false
var _target: Node3D
var _locked_until := 0.0
var _attack_id := 0
var _retreating_at_start: Dictionary[int, bool] = {}
var _counted_jaguar_attack := 0
var _guard


func bind(round_root) -> void:
	_guard = round_root


func is_locked() -> bool:
	return _guard.alarm.clock.call() < _locked_until


func begin_attack(attack_id: int) -> void:
	_attack_id = attack_id
	_retreating_at_start.clear()
	for target in _retreating_targets():
		_retreating_at_start[target.get_instance_id()] = true


func started_against_retreat(target: Node3D, attack_id: int) -> bool:
	return attack_id == _attack_id and _retreating_at_start.has(target.get_instance_id())


func confirm_tegu_kill() -> void:
	tegu_kills += 1
	_check_limit()


func confirm_jaguar_hit(attack_id: int) -> void:
	if attack_id <= _counted_jaguar_attack:
		return
	_counted_jaguar_attack = attack_id
	jaguar_hits += 1
	_check_limit()


func _check_limit() -> void:
	var tiers := floori(float(tegu_kills + jaguar_hits) / maxi(1, _guard.pursuit_limit))
	if tiers == 0:
		return
	_guard.jaguar.unlock_slots(1 + tiers)
	if not over_limit:
		over_limit = true
		_guard.sortie.finish_excursion()
		_guard.alarm.cancel_round_respite()
		_guard.feedback.report_guard_event(&"pursuit_limit_reached", &"guard")


func tally_status() -> String:
	var status := "追杀记录 · 撤蜥击杀 %d · 逃豹命中 %d · 每 %d 次增一豹" % [
		tegu_kills, jaguar_hits, maxi(1, _guard.pursuit_limit)]
	status += "\n豹上限 %d / %d" % [_guard.jaguar.slots().size(), _guard.jaguar.MAX_JAGUARS]
	if over_limit:
		status += "\n本局主动感知关闭 · 警报后无喘息"
		var pending: int = _guard.jaguar.pending_near_count()
		if pending > 0:
			status += " · %d 只豹待出现" % pending
	return status


func advance(delta: float, before: Vector3, after: Vector3, wants_forward: bool) -> bool:
	var center: Vector3 = _guard.juvenile_group._center()
	var from_group := (before - center).slide(Vector3.UP)
	var to_after := (after - center).slide(Vector3.UP)
	var step := to_after - from_group
	var minimum_distance: float = maxf(_guard.pursuit_distance_m, _guard.reunion_radius_m)
	if is_locked() or _guard.mother.returning or not wants_forward or step.is_zero_approx() \
			or to_after.length() <= minimum_distance or to_after.length_squared() <= from_group.length_squared():
		_reset_chase()
		return false
	var candidate := _chased_target(before, step)
	if candidate != _target:
		_reset_chase()
		_target = candidate
	if not is_instance_valid(candidate):
		_reset_chase()
		return false
	elapsed += delta
	if elapsed < _guard.pursuit_seconds and not is_equal_approx(elapsed, _guard.pursuit_seconds):
		return false
	_reset_chase()
	_locked_until = _guard.alarm.clock.call() + maxf(0.0, _guard.pursuit_lockout_seconds)
	return true


func playtest_status() -> String:
	var remaining: float = maxf(0.0, _locked_until - _guard.alarm.clock.call())
	var status := "母鳄正在返回幼体身边" if _guard.mother.returning else ""
	if remaining > 0.0:
		return "%s暂不能回血或主动感知 · 还需 %.1f 秒" % ["%s\n" % status if not status.is_empty() else "", remaining]
	if not status.is_empty():
		return status
	if is_instance_valid(_target):
		return "正在追撤退的%s" % ("泰加蜥" if _target is Tegu else "美洲豹")
	return ""


func _chased_target(before: Vector3, step: Vector3) -> Node3D:
	var direction := step.normalized()
	var best_distance := INF
	var nearest: Node3D
	for candidate in _retreating_targets():
		var offset := (candidate.global_position - before).slide(Vector3.UP)
		if offset.is_zero_approx() or direction.dot(offset.normalized()) < _guard.pursuit_alignment \
				or (offset - step).length_squared() >= offset.length_squared():
			continue
		if candidate == _target:
			return candidate
		if offset.length_squared() < best_distance:
			best_distance = offset.length_squared()
			nearest = candidate
	return nearest


func _retreating_targets() -> Array[Node3D]:
	var targets: Array[Node3D] = _guard.tegu_pack.pursuit_targets()
	for slot in _guard.jaguar.slots():
		var target: Node3D = slot.pursuit_target()
		if is_instance_valid(target):
			targets.append(target)
	return targets


func _reset_chase() -> void:
	elapsed = 0.0
	_target = null
