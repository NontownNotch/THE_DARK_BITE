extends Node
## J11 adapter: consumes semantic actor context; never drives Jaguar behavior.
signal nest_danger_changed(danger: bool)
signal excessive_pursuit
var nest_danger := false
var direct_danger := false
var pursuit_elapsed := 0.0
var excessive_pursuit_count := 0
var _pursuit_reported := false
var _fade_elapsed := 0.0
var _weight := 0.0
var _had_threat := false
var _attention_complete := false
var _search_end := ""
var _return_pending := false
var loop: Node3D

func setup(game: Node3D) -> void:
	loop = game
	loop.jaguar.semantic_event.connect(_on_jaguar_event)

func reset() -> void:
	nest_danger = false
	direct_danger = false
	pursuit_elapsed = 0.0
	excessive_pursuit_count = 0
	_pursuit_reported = false
	_fade_elapsed = 0.0
	_weight = 0.0
	_had_threat = false
	_attention_complete = false
	_search_end = ""
	_return_pending = false

func _on_jaguar_event(event: String) -> void:
	loop.feedback.emit_event(event)

func _nest_intrusion(context: Dictionary) -> bool:
	if not context.active:
		return false
	for zone in loop.get_node("GameplayZones").get_children():
		if zone.has_method("contains_point") and zone.zone_id == "A":
			if zone.contains_point(context.position):
				return true
	return false

func advance(delta: float, intent: Dictionary, previous_position: Vector3) -> void:
	var context: Dictionary = loop.jaguar.guard_context()
	var danger := _nest_intrusion(context)
	if danger != nest_danger:
		nest_danger = danger
		nest_danger_changed.emit(danger)
		if danger:
			loop.feedback.emit_event("offspring_warning")
	direct_danger = context.direct or nest_danger or not loop.weak_threat_cleared
	if context.direct or nest_danger:
		_return_pending = true
	if context.search_end != _search_end:
		_search_end = context.search_end
		if not _search_end.is_empty():
			loop.director.report_jaguar_search_ended(_search_end)
	var paused: bool = intent.get("motion_paused", false) or intent.get("source", "") == "unfocused"
	var distance: float = loop.mother.distance_to_offspring(loop.offspring)
	var motion: Vector3 = loop.mother.position - previous_position
	var to_jaguar: Vector3 = context.position - loop.mother.global_position
	var from_nest: Vector3 = loop.mother.position - loop.offspring
	motion.y = 0
	to_jaguar.y = 0
	from_nest.y = 0
	# No hit/attack event increments pursuit. A defensive exchange is excluded.
	var pursuing: bool = loop.state != loop.State.RETURN and not paused and not direct_danger and context.active and context.state in ["INVESTIGATE", "ROUTINE"] and distance > loop.return_distance and intent.get("forward", 0.0) > 0 and not motion.is_zero_approx() and motion.normalized().dot(to_jaguar.normalized()) >= loop.pursuit_alignment and motion.dot(from_nest.normalized()) > 0
	pursuit_elapsed = pursuit_elapsed + maxf(delta, 0) if pursuing else 0.0
	if not pursuing:
		_pursuit_reported = false
	elif pursuit_elapsed >= loop.pursuit_seconds and not _pursuit_reported:
		_pursuit_reported = true
		excessive_pursuit_count += 1
		excessive_pursuit.emit()
	if not paused and not direct_danger and loop.state != loop.State.RETURN:
		var resolved: bool = loop.director.phase == loop.director.Phase.THREAT_FADING
		if distance > loop.return_distance and (resolved or _pursuit_reported or _return_pending):
			_return_pending = false
			loop.state = loop.State.RETURN
			loop.mother.begin_return(loop.offspring, loop.return_home_radius)
			loop.director.report_mother_return_started()
	_update_attention(delta, context.direct or nest_danger, paused)

func _update_attention(delta: float, threatened: bool, paused: bool) -> void:
	if threatened:
		_weight = 1.0
		_had_threat = true
		_attention_complete = false
		loop.feedback.enemy_weight = _weight
		loop.feedback.offspring_weight = 0.0
	elif _had_threat or (not _attention_complete and not loop.director.strong_outcome.is_empty()):
		_weight = move_toward(_weight, 0.0, maxf(delta, 0) / maxf(loop.feedback.warning_interval, loop.feedback.fade_interval))
		_fade_elapsed += maxf(delta, 0)
		if not paused and _fade_elapsed >= loop.feedback.fade_interval:
			var played: bool = loop.feedback.emit_event("threat_fade", _weight)
			_fade_elapsed = 0.0
			if is_zero_approx(_weight) and played:
				_had_threat = false
				_attention_complete = true

func debug_text() -> String:
	return "guard: nest %s | direct %s | excessive %d (%.2fs)" % [nest_danger, direct_danger, excessive_pursuit_count, pursuit_elapsed]
