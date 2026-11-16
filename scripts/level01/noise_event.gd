extends RefCounted
## Shared snapshot contract; legacy aliases stay available for existing listeners.
const TYPES := ["SLOW_MOVEMENT_WATER", "FAST_SWIM", "SPLASH_ESCAPE", "ATTACK_MISS", "IMPACT", "ENVIRONMENT_DISTURBANCE", "OFFSPRING_WARNING"]

static func create(id: String, kind: String, point: Vector3, radius: float,
		stamp: float, confidence: float = 1.0, source: int = -1) -> Dictionary:
	return normalize({"event_id": id, "type": kind, "position": point, "loudness": maxf(0, radius),
		"timestamp": stamp, "confidence": clampf(confidence, 0, 1), "source_id": source})

static func normalize(event: Dictionary) -> Dictionary:
	var e := event.duplicate(true)
	var aliases := {"slow_swim": "SLOW_MOVEMENT_WATER", "normal_swim": "SLOW_MOVEMENT_WATER",
		"fast_swim": "FAST_SWIM", "attack_impact": "IMPACT"}
	e.type = str(e.get("type", aliases.get(e.get("kind", ""), "ENVIRONMENT_DISTURBANCE")))
	e.position = e.get("position", e.get("world_position", null))
	e.loudness = maxf(0, float(e.get("loudness", e.get("radius", 0))))
	e.confidence = clampf(float(e.get("confidence", e.get("intensity", 1))), 0, 1)
	e.source_id = int(e.get("source_id", e.get("emitter_id", -1)))
	e.timestamp = float(e.get("timestamp", -INF))
	e.event_id = str(e.get("event_id", "%s:%s" % [e.source_id, e.timestamp]))
	# Canonical producers can also feed the existing Dictionary bus/listeners.
	e.world_position = e.position
	e.radius = e.loudness
	e.intensity = e.get("intensity", e.confidence)
	e.emitter_id = e.source_id
	e.kind = e.get("kind", e.type.to_lower())
	return e
