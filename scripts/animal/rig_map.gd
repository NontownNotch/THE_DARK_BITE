class_name AnimalRigMap
extends Resource
## Explicit semantic -> actual bone names. Empty means unavailable, never guess.
@export var bones: Dictionary[StringName, StringName] = {}
@export var socket_offsets: Dictionary[StringName, Transform3D] = {}
