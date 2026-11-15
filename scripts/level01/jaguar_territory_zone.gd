extends Resource
## Authored positions are terrain-local X/Z; Y is sampled by existing navigation.

@export_enum("A", "B", "C", "D", "E", "F", "G") var zone_id := "F"
@export_enum("CORE", "CORRIDOR", "OBSERVATION", "REST", "SCENT", "WATER_EDGE", "LOW_INTEREST") var zone_role := "CORE"
@export_range(0.0, 1.0) var habitat_suitability := 0.5
@export_range(0.0, 1.0) var observation_value := 0.5
@export_range(0.0, 1.0) var nest_avoidance := 0.0
@export_flags("LAND", "SHALLOW_WATER", "SWIM") var allowed_movement_modes: int = 7
## Relative to GameplayZones and Main respectively; never edit the source Areas.
@export var semantic_zone_path: NodePath
@export var navigation_region_or_waypoints := NodePath("MotherPlaceholder/Waypoints")
@export var has_travel_anchor := true
@export var travel_anchor := Vector3.ZERO
@export var rest_anchors := PackedVector3Array()
@export var observation_anchors := PackedVector3Array()
@export var scent_anchors := PackedVector3Array()
@export var water_check_anchors := PackedVector3Array()
@export var search_anchors := PackedVector3Array()


func anchors() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if has_travel_anchor:
		result.append({"kind": "TRAVEL", "position": travel_anchor})
	var groups := {"REST": rest_anchors, "OBSERVE": observation_anchors,
		"SCENT_CHECK": scent_anchors, "WATER_CHECK": water_check_anchors, "SEARCH": search_anchors}
	for kind in groups:
		var positions: PackedVector3Array = groups[kind]
		for point in positions:
			result.append({"kind": kind, "position": point})
	return result
