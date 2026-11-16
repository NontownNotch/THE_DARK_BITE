class_name AnimalProfile
extends Resource
@export var species_id: StringName = &"caiman"
@export var capabilities: PackedStringArray = []
@export_group("Dimensions (m)")
## P00 mother logical dimensions preserved as experimental default.
@export var body_size_m := Vector3(1.6, 0.55, 2.8)
@export var head_extent_m := Vector3(0.7, 0.3, 0.8)
@export var tail_length_m: float = 1.4
@export var limb_size_m := Vector3(0.25, 0.3, 0.5)
@export var navigation_clearance_m: float = 0.0
@export var camera_offset_m := Vector3.ZERO
@export var feet_max_reach_m: float = 0.0
@export_group("LandMotion (m/s)")
## Same starting proposal as old Mother.move_speed; not a production override.
@export var requested_speed_mps: float = 3.0
@export_group("WaterMotion")
## Empty groups are unavailable, not implicit movement defaults.
@export var water_motion: Dictionary = {}
@export_group("Turn")
@export var turn_rules: Dictionary = {}
@export_group("Animation")
@export var rig_map: AnimalRigMap
@export var animation_set: AnimalAnimationSet
@export_group("Combat")
@export var attack_profile: AnimalAttackProfile
@export_group("Interaction")
@export var interaction_profile: AnimalInteractionProfile
@export_group("Debug")
@export var placeholder_color := Color(0.03, 0.28, 0.34)

## Derived transverse half-width and longitudinal length; never a second default.
var body_radius_m: float:
	get:
		return body_size_m.x / 2.0
var body_length_m: float:
	get:
		return body_size_m.z
