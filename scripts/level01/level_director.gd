extends Node
## Only owner of level phase/objective. Actor behavior stays in the existing loop.

signal phase_changed(old_phase: int, new_phase: int, reason: String)
signal objective_changed(objective_id: String, text: String)

enum Phase { INTRO, LEARN, GUARD, WARNING, APPROACH, FIRST_RESOLVED,
	SEARCH_ENCOUNTER, THREAT_FADING, RETURN, COMPLETE, FAILED }

const OBJECTIVES := {
	Phase.INTRO: ["intro", "THE DARK BITE — 传递意向，守护幼体。\nEnter：开始"],
	Phase.LEARN: ["learn", "W/S 前后，A/D 转向；母体会拒绝不安全的方向。\n离开出生点试游，或按 Enter 跳过学习。"],
	Phase.GUARD: ["guard", "保护幼体。留意水面的异常。"],
	Phase.WARNING: ["warning", "幼体发出警报。接近威胁，近距离 Space / L2+R2 威慑。"],
}

@export var learn_distance: float = 1.5
@export var learn_nest_radius: float = 3.2

var phase: Phase = Phase.INTRO
var objective_id: String = "intro"
var objective_text: String = OBJECTIVES[Phase.INTRO][1]
var _learn_travel: float = 0.0


func reset_level() -> void:
	_learn_travel = 0.0
	_set_phase(Phase.INTRO, "reset")


func start_level() -> bool:
	if phase != Phase.INTRO:
		return false
	_learn_travel = 0.0
	_set_phase(Phase.LEARN, "start")
	return true


func finish_learning(skipped: bool = false) -> bool:
	if phase != Phase.LEARN:
		return false
	_set_phase(Phase.GUARD, "learning_skipped" if skipped else "movement_observed")
	return true


func observe_motion(distance: float, nest_distance: float) -> void:
	if phase != Phase.LEARN:
		return
	_learn_travel += maxf(distance, 0.0)
	if _learn_travel >= learn_distance and nest_distance >= learn_nest_radius:
		finish_learning()


func report_offspring_danger() -> bool:
	if phase != Phase.GUARD:
		return false
	_set_phase(Phase.WARNING, "offspring_danger")
	return true


func snapshot() -> Dictionary:
	# JSON-compatible level state, not an actor/world checkpoint (I01).
	return {"phase": int(phase), "objective_id": objective_id, "learn_travel": _learn_travel}


func restore_snapshot(data: Dictionary) -> bool:
	# Reject future phases and inconsistent objectives before mutating anything.
	var saved = data.get("phase")
	if not (saved is int or saved is float):
		return false
	if not is_finite(float(saved)) or float(saved) != floorf(float(saved)):
		return false
	if not OBJECTIVES.has(int(saved)):
		return false
	if data.get("objective_id") != OBJECTIVES[int(saved)][0]:
		return false
	var travel = data.get("learn_travel", 0.0)
	if not (travel is int or travel is float) or not is_finite(float(travel)) or travel < 0.0:
		return false
	_learn_travel = float(travel)
	_set_phase(int(saved), "restore")
	return true


func _set_phase(next: Phase, reason: String) -> void:
	if phase == next:
		return
	var previous := phase
	phase = next
	objective_id = OBJECTIVES[phase][0]
	objective_text = OBJECTIVES[phase][1]
	# Commit phase and objective together before notifying observers.
	phase_changed.emit(previous, phase, reason)
	objective_changed.emit(objective_id, objective_text)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or event.keycode != KEY_ENTER:
		return
	if start_level() or finish_learning(true):
		get_viewport().set_input_as_handled()


func debug_text() -> String:
	var text := "phase: %s | objective: %s" % [Phase.keys()[phase], objective_id]
	if OS.is_debug_build():
		text += "\nJ: restart learning | K: skip learning | L: warning (from GUARD)"
	return text
