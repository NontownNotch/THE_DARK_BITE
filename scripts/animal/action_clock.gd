extends RefCounted
## One logic clock. Events are diagnostics until P08 provides CombatResolver.
var alias: StringName = &""
var time_s: float = 0.0
var sequence: int = 0
var query_open := false
var swept_active := false
var displacement_m := Vector3.ZERO
var spec: Dictionary = {}
var events: Array[Dictionary] = []
var identity: Dictionary = {}
var _seen: Dictionary = {}

func begin(next: StringName, metadata: Dictionary, actor_identity: Dictionary) -> void:
	cancel()
	sequence += 1
	alias = next
	spec = metadata
	identity = actor_identity.duplicate()
	identity["action_sequence"] = sequence

func advance(delta: float) -> void:
	events.clear()
	swept_active = false
	if alias == &"":
		return
	var previous := time_s
	time_s = minf(time_s + delta, float(spec.duration_s))
	var markers: Dictionary = spec.get("markers_s", {})
	for marker in markers:
		var at := float(markers[marker])
		if previous < at and at <= time_s and not _seen.has(marker):
			_seen[marker] = true
			var event := identity.duplicate()
			event.merge({"marker": marker, "time_s": at, "clip": alias})
			events.append(event)
	if markers.has("active_start") or markers.has("legacy_active"):
		var start := float(markers.get("active_start", markers.get("legacy_active", 0)))
		var end := float(markers.get("active_end", markers.get("legacy_active_end", 0)))
		query_open = time_s >= start and time_s < end
		swept_active = previous < end and time_s >= start

func ordinary_cancel_allowed() -> bool:
	if alias == &"":
		return true
	for interval in spec.get("cancel_phase", []):
		var phase := time_s / float(spec.duration_s)
		if phase >= float(interval[0]) and phase < float(interval[1]):
			return true
	return false

func cancel() -> void:
	alias = &""
	time_s = 0.0
	query_open = false
	swept_active = false
	displacement_m = Vector3.ZERO
	events.clear()
	_seen.clear()

func finished() -> bool:
	return alias != &"" and time_s >= float(spec.duration_s)
