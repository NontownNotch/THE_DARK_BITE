class_name AnimalRigMap
extends Resource
## Explicit semantic -> actual bone names. Empty means unavailable, never guess.
@export var bones: Dictionary[StringName, StringName] = {}
@export var socket_offsets: Dictionary[StringName, Transform3D] = {}
## Offsets are bone-local metres. P03 preview metadata; no collision activation.
@export var socket_bones: Dictionary[StringName, StringName] = {}
@export var hurtbox_bones: Dictionary[StringName, StringName] = {}
@export var hurtbox_offsets: Dictionary[StringName, Transform3D] = {}
@export var hurtbox_sizes_m: Dictionary[StringName, Vector3] = {}
