class_name AnimalInteractionProfile
extends Resource
## Empty rules mean unsupported, not unlimited.
@export var size_ratio_rules: Dictionary = {}
@export var constraint_rules: Dictionary = {}
@export var exit_rules: PackedStringArray = []

@export_group("Bite reaction")
@export_range(0.0, 0.5, 0.01, "suffix:s") var bite_reaction_seconds := 0.0
@export_range(0.0, 1.0, 0.01, "suffix:m") var bite_visual_reach_m := 0.0
@export_range(0.0, 1.0, 0.01, "radians_as_degrees") var bite_limp_angle_rad := 0.0
