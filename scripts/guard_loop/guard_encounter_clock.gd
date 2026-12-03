extends Node
## Re-evaluate the current episode after the shared alarm has resolved this frame.

enum Mode { STAY, SORTIE, AWAY }

@export var guard_wait_seconds := 30.0
@export var sortie_allowance_seconds := 45.0
@export var leave_radius_m := 12.0
@export var spawn_retry_seconds := 0.5
@export var away_wait_seconds := 15.0
@export var wait_random_max_seconds := 15.0
@export_range(0.0, 180.0, 1.0) var sortie_half_angle_degrees := 120.0

var mode := Mode.STAY
var _guard
var _rng := RandomNumberGenerator.new()
var _waits: Dictionary[Mode, Dictionary] = {}
var _started_at := 0.0
var _extra_wait := 0.0
var _retry_at := 0.0
var _served := false
var _away := false
var _reset_pending := false
var _reunion_reset_pending := false
var tegu_countdown_paused: bool:
	get: return _tegu_pause_at >= 0.0
var _tegu_pause_at := -1.0
var _tegu_paused_total := 0.0


func bind(round_root) -> void:
	_guard = round_root
	_rng.randomize()
	_guard.alarm.alarm_ended.connect(_on_alarm_ended)
	_guard.jaguar.sortie_succeeded.connect(_request_reset)


func start_initial_countdowns() -> void:
	if not _waits.is_empty():
		return
	var now: float = _guard.alarm.clock.call()
	_select_wait(now)
	_guard.jaguar.schedule_first_spawn(now)


func cancel_initial_countdowns() -> void:
	_waits.clear()
	_started_at = 0.0
	_extra_wait = 0.0
	_guard.jaguar.cancel_first_spawn()


func advance() -> void:
	var now: float = _guard.alarm.clock.call()
	var tegu_now := _tegu_time(now)
	var away: bool = not _guard.juvenile_group.is_mother_near(leave_radius_m)
	if _away and not away:
		_guard.sortie.finish_excursion()
	elif away and not _guard.sortie.has_target():
		_guard.sortie.consider_sortie(_guard.tegu_pack.center(), sortie_half_angle_degrees, not _away)
	var current := Mode.STAY
	if away:
		current = Mode.SORTIE if _guard.sortie.has_target() else Mode.AWAY
	if _reunion_reset_pending:
		var left_nest: bool = current == Mode.AWAY and not _away \
			and _guard.sortie.stepped_outside(_guard.tegu_pack.center(), leave_radius_m)
		_reset_pending = _guard.alarm.respite_remaining() <= 0.0 or left_nest
		_reunion_reset_pending = not _reset_pending
	if _reset_pending:
		_waits.clear()
		_served = false
		_retry_at = tegu_now
	if current != mode or _reset_pending:
		# Changing intent within the same outing preserves its group budget.
		if _away != away:
			_served = false
		mode = current
		if not _served:
			_select_wait(tegu_now)
	_reset_pending = false
	_away = away
	if not tegu_countdown_paused and not _served and tegu_now >= _retry_at and tegu_now >= _deadline() \
			and _guard.tegu_pack.can_request_spawn():
		_served = _guard.tegu_pack.try_spawn_now()
		_retry_at = tegu_now + spawn_retry_seconds
		if _served:
			_waits.clear()
	for slot in _guard.jaguar.slots():
		slot.advance_replacement(now, spawn_retry_seconds)


func toggle_tegu_countdown() -> void:
	var now: float = _guard.alarm.clock.call()
	if tegu_countdown_paused:
		_tegu_paused_total += now - _tegu_pause_at
		_tegu_pause_at = -1.0
	else:
		_tegu_pause_at = now


func _tegu_time(now: float) -> float:
	return (_tegu_pause_at if tegu_countdown_paused else now) - _tegu_paused_total


func _on_alarm_ended(_species: StringName) -> void:
	if not _guard._is_directed():
		_reunion_reset_pending = true


func _request_reset() -> void:
	_reset_pending = true


func _select_wait(now: float) -> void:
	if not _waits.has(mode):
		_waits[mode] = {"started_at": now,
			"extra_wait": _rng.randf_range(0.0, maxf(0.0, wait_random_max_seconds))}
	var wait: Dictionary = _waits[mode]
	_started_at = wait.started_at
	_extra_wait = wait.extra_wait


func _deadline() -> float:
	return _started_at + _wait() + _extra_wait


func _wait() -> float:
	match mode:
		Mode.STAY: return guard_wait_seconds
		Mode.SORTIE: return sortie_allowance_seconds
		_: return away_wait_seconds


func playtest_status() -> String:
	if _served:
		return "本次已来一组蜥"
	var remaining := maxf(0.0, _deadline() - _tegu_time(_guard.alarm.clock.call()))
	match mode:
		Mode.STAY: return "留守 · 还可等 %.1f 秒" % remaining
		Mode.SORTIE: return "出击离巢 · 还可等 %.1f 秒" % remaining
		_: return "普通离巢 · 还可等 %.1f 秒" % remaining
