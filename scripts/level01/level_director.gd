extends Node
## Only owner of level phase/objective. Actor behavior stays in the existing loop.

signal phase_changed(old_phase: int, new_phase: int, reason: String)
signal objective_changed(objective_id: String, text: String)
signal semantic_event(event: String)
signal search_encounter_requested

enum Phase { INTRO, LEARN, GUARD, WARNING, APPROACH, FIRST_RESOLVED,
	SEARCH_ENCOUNTER, THREAT_FADING, RETURN, COMPLETE, FAILED }

const OBJECTIVES := {
	Phase.INTRO: ["intro", "THE DARK BITE — 传递意向，守护幼体。\nEnter：开始"],
	Phase.LEARN: ["learn", "母体会拒绝不安全的方向；离巢试游。Enter：跳过教学"],
	Phase.GUARD: ["guard", "保护幼体。留意水面的异常。"],
	Phase.WARNING: ["warning", "幼体警报：巢穴外圈有威胁！向北从 B 暗渠或 C 开阔水道接近 D/E。"],
	Phase.APPROACH: ["approach", "接近 D 沉木交汇 / E 泥岸，观察威胁。可随时改走 B 暗渠或 C 开阔水道。"],
	Phase.FIRST_RESOLVED: ["first_resolved", "弱敌已撤离，幼体外圈暂时安全。北岸传来新的动静。"],
	Phase.SEARCH_ENCOUNTER: ["search_encounter", "沿 B/C 进入 D/E/F 后，经 B→G 或 C→A 安全脱离；摆脱确认追击并远离美洲豹，存活也可绕过。或完成两次伏击。F1 查看判定。"],
	Phase.THREAT_FADING: ["threat_fading", "强敌遭遇已解除。威胁消退，重新留意幼体。"],
	Phase.RETURN: ["return", "母体正在自主返回幼体。局部路线由母体选择。"],
	Phase.COMPLETE: ["complete", "母体已回到幼体照料范围。本阶段演示结束，R 重试。"],
}
const LEARN_ACTIONS := ["W 前进", "S 后退", "A 左转", "D 右转", "Space / L2+R2 威慑"]
const ALL_ACTIONS := (1 << 5) - 1
const NEAR_OBJECTIVE := ["observe_threat", "已接近 D/E 危险水域。观察弱敌；近距离 Space / L2+R2 威慑。"]

@export var learn_distance: float = 1.5
@export var learn_nest_radius: float = 3.2
@export_range(0.1, 10.0) var first_resolved_seconds: float = 2.5

var phase: Phase = Phase.INTRO
var objective_id: String = "intro"
var objective_text: String = OBJECTIVES[Phase.INTRO][1]
var _learn_travel: float = 0.0
var _learn_actions: int = 0
var _near_threat: bool = false
var weak_resolution: Dictionary = {}
var strong_outcome := ""
var _resolved_elapsed := 0.0
var last_search_end := ""


func reset_level() -> void:
	_learn_travel = 0.0
	_learn_actions = 0
	_near_threat = false
	weak_resolution.clear()
	strong_outcome = ""
	last_search_end = ""
	_resolved_elapsed = 0.0
	_set_phase(Phase.INTRO, "reset")


func start_level() -> bool:
	if phase != Phase.INTRO:
		return false
	_learn_travel = 0.0
	_learn_actions = 0
	_near_threat = false
	_set_phase(Phase.LEARN, "start")
	return true


func finish_learning(skipped: bool = false) -> bool:
	if phase != Phase.LEARN:
		return false
	_set_phase(Phase.GUARD, "learning_skipped" if skipped else "movement_observed")
	return true


func observe_motion(distance: float, nest_distance: float, intent: Dictionary = {}) -> void:
	if phase != Phase.LEARN:
		return
	_learn_travel += maxf(distance, 0.0)
	var forward: float = intent.get("forward", 0.0)
	var turn: float = intent.get("turn", intent.get("side", 0.0))
	var observed := [forward > 0.0, forward < 0.0, turn < 0.0, turn > 0.0, intent.get("attack_pressed", false)]
	for i in range(observed.size()):
		if observed[i]:
			_learn_actions |= 1 << i
	if intent.get("attack_pressed", false):
		semantic_event.emit("attack_strong" if intent.get("attack_strength") == "strong" else "attack_weak")
	_refresh_objective()
	if _learn_actions == ALL_ACTIONS and _learn_travel >= learn_distance and nest_distance >= learn_nest_radius:
		finish_learning()


func report_offspring_danger() -> bool:
	if phase != Phase.GUARD:
		return false
	_set_phase(Phase.WARNING, "offspring_danger")
	semantic_event.emit("offspring_warning")
	return true


func observe_zone(zone_id: String) -> void:
	if phase not in [Phase.WARNING, Phase.APPROACH] or zone_id not in ["B", "C", "D", "E"]:
		return
	_near_threat = _near_threat or zone_id in ["D", "E"]
	if phase == Phase.WARNING:
		_set_phase(Phase.APPROACH, "approach_waterway")
	else:
		_refresh_objective()


func report_weak_threat_resolved(enemy_id: String, method: String) -> bool:
	# Consume the actor's semantic contract: outside nest danger, no renewed
	# approach for resolved_seconds. Hits/kills/visibility alone are not evidence.
	if phase not in [Phase.GUARD, Phase.WARNING, Phase.APPROACH]:
		return false
	weak_resolution = {"enemy_id": enemy_id, "method": method}
	_near_threat = false
	_resolved_elapsed = 0.0
	_set_phase(Phase.FIRST_RESOLVED, "weak_threat_resolved")
	return true


func report_strong_encounter_cleared() -> bool:
	# Legacy callers cannot use search timeout as completion evidence.
	if phase != Phase.SEARCH_ENCOUNTER or strong_outcome.is_empty():
		return false
	_set_phase(Phase.THREAT_FADING, strong_outcome)
	return true

func report_jaguar_killed() -> bool:
	return _record_strong_outcome("strong_encounter_killed")

func report_jaguar_search_ended(reason: String) -> void:
	# Diagnostic rhythm only. Never creates an encounter result.
	last_search_end = reason

func report_mother_return_started() -> bool:
	if phase != Phase.THREAT_FADING:
		return false
	_set_phase(Phase.RETURN, "mother_return_started")
	return true

func report_mother_returned() -> bool:
	if phase != Phase.RETURN:
		return false
	_set_phase(Phase.COMPLETE, "mother_returned")
	return true

func report_strong_encounter_bypassed() -> bool:
	return _record_strong_outcome("strong_encounter_bypassed")

func _record_strong_outcome(outcome: String) -> bool:
	if not strong_outcome.is_empty() or phase in [Phase.INTRO, Phase.LEARN, Phase.THREAT_FADING, Phase.RETURN, Phase.COMPLETE, Phase.FAILED]:
		return false
	strong_outcome = outcome
	report_strong_encounter_cleared()
	return true


func advance(delta: float) -> void:
	if phase != Phase.FIRST_RESOLVED:
		return
	_resolved_elapsed += maxf(delta, 0.0)
	if _resolved_elapsed >= first_resolved_seconds:
		_set_phase(Phase.SEARCH_ENCOUNTER, "first_resolved_transition")
		# E04 can subscribe here; no search completion or Jaguar AI in F03.
		search_encounter_requested.emit()
		report_strong_encounter_cleared() # Preserve a valid kill before this phase.


func snapshot() -> Dictionary:
	# JSON-compatible level state, not an actor/world checkpoint (I01).
	return {"phase": int(phase), "objective_id": objective_id, "learn_travel": _learn_travel,
		"learn_actions": _learn_actions, "near_threat": _near_threat}


func restore_snapshot(data: Dictionary) -> bool:
	# Reject future phases and inconsistent objectives before mutating anything.
	var saved = data.get("phase")
	if not (saved is int or saved is float):
		return false
	if not is_finite(float(saved)) or float(saved) != floorf(float(saved)):
		return false
	if int(saved) < Phase.INTRO or int(saved) > Phase.APPROACH:
		return false
	var near = data.get("near_threat", false)
	if not near is bool or (near and int(saved) != Phase.APPROACH):
		return false
	if data.get("objective_id") != (NEAR_OBJECTIVE[0] if near else OBJECTIVES[int(saved)][0]):
		return false
	var travel = data.get("learn_travel", 0.0)
	if not (travel is int or travel is float) or not is_finite(float(travel)) or travel < 0.0:
		return false
	var actions = data.get("learn_actions", 0)
	if not (actions is int or actions is float) or not is_finite(float(actions)):
		return false
	if float(actions) != floorf(float(actions)) or actions < 0 or actions > ALL_ACTIONS:
		return false
	_learn_travel = float(travel)
	_learn_actions = int(actions)
	_near_threat = near
	if phase == int(saved):
		_refresh_objective()
	_set_phase(int(saved), "restore")
	return true


func _set_phase(next: Phase, reason: String) -> void:
	if phase == next:
		return
	var previous := phase
	phase = next
	_refresh_objective(false)
	# Commit phase and objective together before notifying observers.
	phase_changed.emit(previous, phase, reason)
	objective_changed.emit(objective_id, objective_text)


func _refresh_objective(notify: bool = true) -> void:
	var entry: Array = NEAR_OBJECTIVE if phase == Phase.APPROACH and _near_threat else OBJECTIVES[phase]
	var text: String = entry[1]
	if phase in [Phase.THREAT_FADING, Phase.RETURN, Phase.COMPLETE]:
		text = ("潜行绕过：美洲豹仍存活。" if strong_outcome == "strong_encounter_bypassed" else "两次伏击：美洲豹已死亡。") + text
	if phase == Phase.LEARN:
		var prompts: PackedStringArray = []
		for i in range(LEARN_ACTIONS.size()):
			prompts.append(("✓ " if _learn_actions & (1 << i) else "○ ") + LEARN_ACTIONS[i])
		text = "  ".join(prompts) + "\n" + text
	if objective_id == entry[0] and objective_text == text:
		return
	objective_id = entry[0]
	objective_text = text
	if notify:
		objective_changed.emit(objective_id, objective_text)


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo() or event.keycode != KEY_ENTER:
		return
	if start_level() or finish_learning(true):
		get_viewport().set_input_as_handled()


func debug_text() -> String:
	var text := "phase: %s | objective: %s | outcome: %s" % [Phase.keys()[phase], objective_id, strong_outcome]
	if OS.is_debug_build():
		text += "\nJ: restart learning | K: skip learning | L: simulate outer-zone threat (GUARD)"
	return text
