extends Node
## Round authority for entry, source lifetime and respite.

signal entry_resolved(source: Node3D, species: StringName, raises_alarm: bool, allowed: bool)
signal alarm_started(species: StringName)
signal alarm_ended(species: StringName)
signal frame_resolved

enum Disposition { CIRCLING, SAFE_RETREAT, LEFT_MAP, DEAD }

const TEGU := &"tegu"
const JAGUAR := &"jaguar"
const DirectedEvents = preload("res://scripts/guard_loop/guard_alarm_events.gd")

@export var weak_respite_seconds := 8.0
@export var strong_respite_seconds := 15.0

var clock := func() -> float: return Time.get_ticks_usec() / 1000000.0
var directed_events := DirectedEvents.new()
var species: StringName
var _requests: Dictionary[int, Dictionary] = {}
var _sources: Dictionary[int, WeakRef] = {}
var _respite_until := 0.0
var _respite_disabled := false
var _active := true
var _directed := false


func _ready() -> void:
	# Resolve after the default-priority behavior and combat producers.
	process_physics_priority = 100


func set_directed(enabled: bool) -> void:
	if not enabled:
		clear_directed_alarm()
	_directed = enabled
	process_mode = Node.PROCESS_MODE_ALWAYS if enabled else Node.PROCESS_MODE_INHERIT


func clear_directed_alarm() -> void:
	if not _directed:
		return
	directed_events.set_scope(Vector3i.ZERO, false)
	_requests.clear()
	_sources.clear()
	if species != &"":
		var ended := species
		species = &""
		alarm_ended.emit(ended)
	_respite_until = 0.0


func start_respite(kind: StringName, now: float) -> void:
	if not _respite_disabled:
		var duration := strong_respite_seconds if kind == JAGUAR else weak_respite_seconds
		_respite_until = now + maxf(0.0, duration)


func directed_juveniles() -> Array[Node3D]:
	var juveniles: Array[Node3D] = []
	for event in directed_events.active_dangers():
		if (_present(event.juvenile) and _present(event.threat)
				and has_source(event.threat) and event.juvenile not in juveniles):
			juveniles.append(event.juvenile)
	return juveniles


func respite_remaining() -> float:
	if _respite_disabled:
		return 0.0
	return maxf(0.0, _respite_until - clock.call())


func cancel_round_respite() -> void:
	_respite_disabled = true
	_respite_until = 0.0


func can_spawn_tegu() -> bool:
	return _active and respite_remaining() == 0.0 and species != JAGUAR


func source_count(kind: StringName) -> int:
	return _sources.size() if species == kind else 0


func has_source(source: Node3D) -> bool:
	return _sources.has(source.get_instance_id())


## Snapshot of the currently admitted sources, after entry arbitration.
func active_sources() -> Array[Node3D]:
	var sources: Array[Node3D] = []
	for reference: WeakRef in _sources.values():
		var source := reference.get_ref() as Node3D
		if _present(source):
			sources.append(source)
	return sources


## Advisory per-step gate. A new crossing still needs a frame grant.
func allows_entry(kind: StringName) -> bool:
	return _allows_entry_at(kind, clock.call())


func request_entry(source: Node3D, kind: StringName, raises_alarm := true) -> bool:
	if not _active or not _present(source) or kind not in [TEGU, JAGUAR]:
		return false
	if not raises_alarm and kind != JAGUAR:
		return false
	var id := source.get_instance_id()
	if (_sources.has(id) and species != kind) or (_requests.has(id) and _requests[id].kind != kind):
		return false
	if _requests.has(id):
		raises_alarm = raises_alarm or _requests[id].raises_alarm
	_requests[id] = {"source": weakref(source), "kind": kind, "raises_alarm": raises_alarm}
	return true


func report_disposition(source: Node3D, result: Disposition) -> bool:
	if not _active or not is_instance_valid(source) or result == Disposition.CIRCLING:
		return false
	var id := source.get_instance_id()
	var canceled := _requests.erase(id)
	return _sources.erase(id) or canceled


func stop_round() -> void:
	_active = false
	_requests.clear()
	_sources.clear()
	species = &""
	_respite_until = 0.0
	set_physics_process(false)


func _physics_process(_delta: float) -> void:
	if _directed:
		_refresh_directed_sources()
	var now: float = clock.call()
	for id in _sources.keys():
		if not _present(_sources[id].get_ref()):
			_sources.erase(id)
	if species != &"" and _sources.is_empty() and not _has_replacement_source(now):
		var ended := species
		species = &""
		if not _directed:
			start_respite(ended, now)
		alarm_ended.emit(ended)
	if not _active:
		return

	var batch := _requests
	_requests = {}
	var ids := batch.keys()
	ids.sort()
	var winner := _winner(batch, ids, now)
	var started := &""
	for id in ids:
		var request := batch[id]
		if request.kind == winner and request.raises_alarm and _present(request.source.get_ref()):
			_sources[id] = request.source
			if species == &"":
				species = winner
				started = winner
	if started != &"":
		alarm_started.emit(started)
	for id in ids:
		var request := batch[id]
		var source := request.source.get_ref() as Node3D
		if _present(source):
			entry_resolved.emit(source, request.kind, request.raises_alarm, _active and request.kind == winner)
	if _active:
		frame_resolved.emit()


func _refresh_directed_sources() -> void:
	var reported: Dictionary[int, bool] = {}
	for event in directed_events.active_dangers():
		if not _present(event.juvenile) or not _present(event.threat):
			continue
		reported[event.threat.get_instance_id()] = true
		if not has_source(event.threat):
			request_entry(event.threat, event.kind)
	for id in _sources.keys():
		if not reported.has(id):
			_sources.erase(id)


func _winner(batch: Dictionary, ids: Array, now: float) -> StringName:
	for kind: StringName in [JAGUAR, TEGU]:
		if not _allows_entry_at(kind, now):
			continue
		for id in ids:
			var request: Dictionary = batch[id]
			if request.kind == kind and _present(request.source.get_ref()):
				return kind
	return &""


func _has_replacement_source(now: float) -> bool:
	if not _allows_entry_at(species, now):
		return false
	for request: Dictionary in _requests.values():
		if request.kind == species and request.raises_alarm and _present(request.source.get_ref()):
			return true
	return false


func _allows_entry_at(kind: StringName, now: float) -> bool:
	return _active and kind in [TEGU, JAGUAR] and (_directed or _respite_disabled or now >= _respite_until) \
		and (species == &"" or species == kind)


func _present(source: Variant) -> bool:
	return is_instance_valid(source) and source is Node3D and source.is_inside_tree() and not source.is_queued_for_deletion()
