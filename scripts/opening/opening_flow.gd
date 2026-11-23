extends RefCounted
## Nine ordered beats. Producers retain the ticket captured when their work starts.

signal lifecycle(action: StringName, ticket: Vector3i, detail: StringName)
signal gate_changed(ticket: Vector3i, prompt: String)
signal finished

enum Beat { STRAGGLER, RESCUE, SECOND_THREAT, TURN, COUNTER,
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
		[&"tegu_withdrawn", "看泰加蜥退开。", ""],
		[&"juveniles_regrouped", "等小家伙游回同伴身边。", ""],
	],
	[
		[&"juvenile_group_alarm_resolved", "（身后的幼体群发出警报）", ""],
	],
	[
		[&"turn_completed_facing_jaguar", "快速转身。", "找一块能转身的水面，再试一次。"],
		[&"jaguar_approached", "迎上去。", "朝它再接近一点。"],
	],
	[
		[&"jaguar_counter_hit", "留意豹压低的肩和视线。", "它扑空了。重新接近。"],
		[&"mother_recovered_in_shallows", "等母鳄在浅水里恢复行动。", ""],
	],
	[
		[&"jaguar_sight_disrupted", "在浅水里，朝它甩水。", "回到浅水里，朝豹再甩一次。"],
	],
	[
		[&"all_juveniles_in_refuge", "带它们进芦苇湾，等最后一只赶上。", "回头带上队尾，再进芦苇湾。"],
	],
	[
		[&"jaguar_ambush_hit", "穿过湾，从芦苇旁绕回去。", "退回泥岸后挡住视线，再绕一次。"],
		[&"jaguar_exited_alive", "等豹沿岸退走。", ""],
	],
	[
		[&"mother_reunited", "松开操作。它们在湾里等你。", ""],
	],
]

var beat := Beat.STRAGGLER
var _run := 0
var _gate := 0
var _changing := false
var _seen: Dictionary[StringName, bool] = {}


func restart() -> void:
	if _changing:
		return
	_changing = true
	if _run != 0 and beat != Beat.COMPLETE:
		lifecycle.emit(&"leave", ticket(), &"restart")
	_run += 1
	_seen.clear()
	_enter(Beat.STRAGGLER)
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
		gate_changed.emit(ticket(), "母鳄已回到幼体身边。R 重来。")
		finished.emit()
		return
	lifecycle.emit(&"enter", ticket(), expected())
	_show_prompt()


func _show_prompt() -> void:
	lifecycle.emit(&"prompt", ticket(), expected())
	gate_changed.emit(ticket(), BEATS[beat][_gate][1])
