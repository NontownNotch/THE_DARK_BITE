extends RefCounted
## P01 draft: opt-in one-way migration seam. Never calls old advance/movement.
var enabled := false

func read_status(legacy: Node) -> Dictionary:
	if not enabled or not is_instance_valid(legacy):
		return {}
	return {"returning": legacy.get("returning"), "species_id": legacy.get("species_id")}

func request_return(legacy: Node) -> bool:
	if not enabled or not is_instance_valid(legacy) or not legacy.has_method("begin_return"):
		return false
	legacy.call("begin_return")
	return true

func receive_attack(_event: Dictionary) -> bool:
	# Mapping new identities to legacy signature requires explicit migration proof.
	return false
