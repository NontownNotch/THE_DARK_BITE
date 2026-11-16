extends RefCounted
## Snapshot memory, no target references. Clock supplied by caller in seconds.
var last_seen_position := Vector3.ZERO
var last_heard_position := Vector3.ZERO
var seen_confidence := 0.0
var heard_confidence := 0.0
var last_known_confidence := 0.0
var heard_event: Dictionary = {}
var _received: Dictionary = {}

func advance(delta: float, decay: float, now: float, lifetime: float) -> void:
	seen_confidence = maxf(0, seen_confidence - maxf(0, decay) * maxf(0, delta))
	heard_confidence = maxf(0, heard_confidence - maxf(0, decay) * maxf(0, delta))
	last_known_confidence = maxf(seen_confidence, heard_confidence)
	for id in _received.keys():
		if now - float(_received[id]) > lifetime:
			_received.erase(id)

func see(point: Vector3) -> void:
	last_seen_position = point
	seen_confidence = 1.0
	last_known_confidence = 1.0

func hear(event: Dictionary, confidence: float) -> bool:
	if _received.has(event.event_id) or confidence <= 0:
		return false
	_received[event.event_id] = event.timestamp
	heard_event = event.duplicate(true)
	last_heard_position = event.position
	heard_confidence = confidence
	last_known_confidence = maxf(seen_confidence, heard_confidence)
	return true
