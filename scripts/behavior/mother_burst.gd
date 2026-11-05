extends RefCounted
## Finite semantic actions. All geometry queries are supplied by the mother.

var active := ""
var _remaining := 0.0
var _cooldown := 0.0
var _direction := 1.0
var _queued_attack := ""
var _ready_attack := ""


func clear(reset_cooldown: bool = false) -> void:
	active = ""
	_remaining = 0.0
	_queued_attack = ""
	_ready_attack = ""
	if reset_cooldown:
		_cooldown = 0.0


func take_attack() -> String:
	var result := _ready_attack
	_ready_attack = ""
	return result


func advance(body, intent: Dictionary, delta: float) -> bool:
	var dt := clampf(delta, 0.0, 0.1)
	_cooldown = maxf(0.0, _cooldown - dt)
	if active.is_empty() and _cooldown <= 0.0:
		if intent.get("quick_turn_pressed", false):
			active = "turn"
			_remaining = PI
			var turn: float = intent.get("turn", intent.get("side", 0))
			_direction = -signf(turn) if not is_zero_approx(turn) else 1.0
		elif intent.get("dash_pressed", false):
			active = "dash"
			_remaining = body.dash_distance
		if not active.is_empty():
			_cooldown = body.burst_cooldown
			body._yaw_rate = 0.0
			body._avoid_goal = NAN
			body._avoid_heading = NAN
	if active.is_empty():
		return false
	if active == "dash":
		if intent.get("attack_pressed", false):
			_queued_attack = intent.get("attack_strength", "weak")
		body.motion_state = body.Motion.DASH
		var travel: float = minf(_remaining, body.dash_distance / maxf(0.01, body.dash_seconds) * dt)
		var motion: Vector3 = body._heading(body.rotation.y) * travel
		var fraction: float = body._safe_fraction(body.rotation.y, motion)
		body.position += motion * fraction
		_remaining = maxf(0.0, _remaining - travel)
		if fraction < 1.0:
			body.motion_state = body.Motion.BLOCKED
		if _remaining <= 0.0001 or fraction < 1.0:
			active = ""
			_ready_attack = _queued_attack
			_queued_attack = ""
	else:
		body.motion_state = body.Motion.QUICK_TURN
		var angle: float = minf(_remaining, PI / maxf(0.01, body.quick_turn_seconds) * dt)
		# Check intermediate orientations, not just a clear final 180-degree pose.
		while angle > 0.0001:
			var step: float = minf(angle, maxf(0.001, body.burst_turn_step))
			var yaw: float = body.rotation.y + _direction * step
			if not body._is_clear(yaw, Vector3.ZERO):
				body.motion_state = body.Motion.BLOCKED
				active = ""
				break
			body.rotation.y = yaw
			angle -= step
			_remaining = maxf(0.0, _remaining - step)
		if _remaining <= 0.0001:
			active = ""
	return true
