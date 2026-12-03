extends RefCounted
## Nine ordered beats. Producers retain the ticket captured when their work starts.

signal lifecycle(action: StringName, ticket: Vector3i, detail: StringName)
signal gate_changed(ticket: Vector3i, prompt: String)
signal finished

enum Beat { STRAGGLER, RESCUE, SECOND_THREAT, APPROACH, COUNTER,
	SPLASH, ESCORT, AMBUSH, REUNION, COMPLETE }

# Each gate has a result, its prompt, and what to show after a confirmed miss.
const BEATS := [
	[
		[&"calibration_ready", "面对摄像头，请勿移动身体或 DualSense", ""],
		[&"juvenile_danger_started", "", ""],
	],
	[
		[&"tegu_approached", "靠近白木旁的危险。", "再接近一点。"],
		[&"tegu_hit", "对准泰加蜥。", "靠近并对准泰加蜥，再试一次。"],
		[&"tegu_withdrawn", "等另外两只泰加蜥逃离。", ""],
		[&"juveniles_regrouped", "等小家伙游回同伴身边。", ""],
	],
	[
		[&"jaguar_warning_presented", "", ""],
		[&"turn_completed_facing_jaguar", "（身后的幼体群发出警报）", "找一块能转身的水面，再试一次。"],
	],
	[
		[&"jaguar_approached", "", ""],
	],
	[
		[&"jaguar_counter_hit", "", ""],
		[&"mother_recovered_in_shallows", "", ""],
	],
	[
		[&"jaguar_sight_disrupted", "", ""],
	],
	[
		[&"all_juveniles_in_refuge", "", ""],
	],
	[
		[&"jaguar_ambush_hit", "", ""],
		[&"jaguar_exited_alive", "", ""],
	],
	[
		[&"mother_reunited", "", ""],
	],
]

var beat := Beat.STRAGGLER
var _run := 0
var _gate := 0
var _changing := false
var _seen: Dictionary[StringName, bool] = {}


func restart(start: Beat = Beat.STRAGGLER) -> void:
	if _changing:
		return
	_changing = true
	if _run != 0 and beat != Beat.COMPLETE:
		lifecycle.emit(&"leave", ticket(), &"restart")
	_run += 1
	_seen.clear()
	_enter(start)
	_changing = false


func ticket() -> Vector3i:
	return Vector3i(_run, beat, _gate)


func expected() -> StringName:
	if _run == 0 or beat == Beat.COMPLETE:
		return &""
	return BEATS[beat][_gate][0]


func protects_juveniles() -> bool:
	return beat != Beat.COMPLETE


func report(scope: Vector3i, result: StringName, event_id: StringName, succeeded := true) -> bool:
	if _changing or expected() == &"" or scope != ticket() or event_id == &"" or _seen.has(event_id):
		return false
	# Even an early delivery of this event cannot be replayed with a new ticket.
	_seen[event_id] = true
	if result != expected():
		return false
	_changing = true
	if not succeeded:
		lifecycle.emit(&"retry", scope, result)
		var hint: String = BEATS[beat][_gate][2]
		gate_changed.emit(scope, hint if not hint.is_empty() else BEATS[beat][_gate][1])
	else:
		lifecycle.emit(&"success", scope, result)
		if _gate + 1 < BEATS[beat].size():
			_gate += 1
			_show_prompt()
		else:
			lifecycle.emit(&"leave", scope, result)
			_enter(beat + 1)
	_changing = false
	return true


func _enter(next: Beat) -> void:
	beat = next
	_gate = 0
	if beat == Beat.COMPLETE:
		lifecycle.emit(&"finished", ticket(), &"mother_reunited")
		gate_changed.emit(ticket(), "")
		finished.emit()
		return
	lifecycle.emit(&"enter", ticket(), expected())
	_show_prompt()


func _show_prompt() -> void:
	lifecycle.emit(&"prompt", ticket(), expected())
	gate_changed.emit(ticket(), BEATS[beat][_gate][1])
