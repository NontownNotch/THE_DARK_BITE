class_name AnimalAttackProfile
extends Resource
## Data interface only. No attack windows/damage are invented in P01.
@export var action_id: StringName = &"None"
@export var phases_seconds: PackedFloat32Array = []
@export var trajectory_meters: PackedVector3Array = []
@export var hit_rules: Dictionary = {}
@export var cancel_rules: PackedStringArray = []
