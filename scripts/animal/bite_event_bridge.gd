extends RefCounted
## Mock GameLoop/noise/feedback consumer. Never applies damage or outputs hardware.
var results := 0
var noise := 0
var feedback := 0
var major_feedback := 0
var last: Dictionary = {}
var _last_id := 0
var identity: Dictionary = {}

func bind_identity(value: Dictionary) -> void:
	identity = value.duplicate()

func consume(result: Dictionary, stamp: Dictionary) -> bool:
	if stamp.get("actor_id") != identity.get("actor_id") or stamp.get("spawn_generation") != identity.get("spawn_generation") or int(result.attack_id) <= _last_id:
		return false
	_last_id = int(result.attack_id)
	results += 1
	noise += 1
	feedback += 1
	if result.hits > 0:
		major_feedback += 1
	last = result.duplicate()
	return true
