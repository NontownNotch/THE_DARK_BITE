extends RefCounted
## G07 consumes retreat state and the mother's executed horizontal step.

var elapsed := 0.0
var _target: Node3D
var _locked_until := 0.0
var _guard


func bind(round_root) -> void:
	_guard = round_root


func is_locked() -> bool:
	return _guard.alarm.clock.call() < _locked_until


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
		return "正在追撤退的%s" % ("美洲豹" if _target == _guard.jaguar.actor else "泰加蜥")
	return ""


func _chased_target(before: Vector3, step: Vector3) -> Node3D:
	var candidates: Array[Node3D] = _guard.tegu_pack.pursuit_targets()
	var jaguar: Node3D = _guard.jaguar.pursuit_target()
	if is_instance_valid(jaguar):
		candidates.append(jaguar)
	var direction := step.normalized()
	var best_distance := INF
	var nearest: Node3D
	for candidate in candidates:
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


func _reset_chase() -> void:
	elapsed = 0.0
	_target = null
