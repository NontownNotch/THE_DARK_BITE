extends Node
## Encounter owns ticking; only heard snapshots and frozen visual evidence survive.
@export var retreat_seconds := 0.4
@export var recovery_seconds := 1.0
var encounter: Node
var active := false
var disoriented_remaining := 0.0
var recovery_remaining := 0.0
var splash_position := Vector3.ZERO
var _retreat := 0.0
var _heard: Dictionary = {}
var _confidence := 0.0
var _was_engaged := false

func reset() -> void:
	active = false
	disoriented_remaining = 0.0
	recovery_remaining = 0.0
	_retreat = 0.0
	_heard.clear()

func begin(origin: Vector3, duration: float) -> void:
	_was_engaged = encounter._engaged
	active = true
	splash_position = origin
	disoriented_remaining = maxf(0, duration)
	recovery_remaining = maxf(0, recovery_seconds)
	_retreat = maxf(0, retreat_seconds)
	_heard.clear()
	encounter.search.finish("NEW_TARGET")
	encounter._stop()
	encounter._impact = false
	encounter.investigation.state = "DETECT"
	encounter.state = "DISORIENTED"
	encounter.reason = "splash_escape"
	var routine = encounter.routine
	var away: Vector3 = routine.actor.global_position - origin
	away.y = 0
	var endpoint: Vector3 = routine.territory.ground(routine.actor.global_position + away.normalized() * routine.stalk_speed * _retreat)
	var path: Dictionary = routine.territory.request_path(routine.actor.global_position, endpoint)
	if path.ok:
		routine.motion.points = path.points.duplicate()
		routine.motion._index = 0

func hear(event: Dictionary) -> void:
	if event.type == "SPLASH_ESCAPE" and event.position.is_equal_approx(splash_position):
		_heard = event.duplicate(true)
		_confidence = float(encounter.perception.last_sound.confidence)

func advance(delta: float) -> void:
	var routine = encounter.routine
	encounter.investigation.now += delta
	routine.director.memory.advance(delta)
	# Cancel impact immediately, preserving the existing attack cooldown.
	encounter.resolver.advance(delta, routine.actor, [], false)
	if disoriented_remaining > 0:
		encounter.state = "DISORIENTED"
		disoriented_remaining = maxf(0, disoriented_remaining - delta)
		if _retreat > 0:
			var yaw: float = routine.actor.rotation.y
			routine.motion.walk(routine.stalk_speed, minf(delta, _retreat))
			routine.actor.rotation.y = yaw
			_retreat = maxf(0, _retreat - delta)
			if _retreat <= 0:
				encounter._stop()
		if disoriented_remaining <= 0:
			encounter._stop()
			encounter.state = "RECOVERING"
		return
	encounter.state = "RECOVERING"
	var offset: Vector3 = splash_position - routine.actor.global_position
	if not Vector2(offset.x, offset.z).is_zero_approx():
		routine.actor.rotation.y = rotate_toward(routine.actor.rotation.y, atan2(-offset.x, -offset.z), routine.turn_speed * delta)
	recovery_remaining = maxf(0, recovery_remaining - delta)
	if recovery_remaining > 0:
		return
	active = false
	if encounter.perception.target_confirmed:
		encounter._confirmed(encounter.perception.last_seen_position)
		return
	encounter._engaged = false
	encounter.investigation.state = "ROUTINE"
	if not _heard.is_empty() and encounter.investigation.accept_clue(_heard, _confidence):
		encounter.state = "INVESTIGATE"
	elif _was_engaged:
		encounter._engaged = true
		encounter._lost = true
		encounter.search.begin(routine, encounter.last_seen, encounter.last_seen_time)
		encounter.state = "SEARCH"
	else:
		encounter.investigation._resume("splash_recovered")
		encounter.state = "ROUTINE"
