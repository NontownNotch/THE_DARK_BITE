class_name AnimalAnimationSet
extends Resource
@export var clips: Dictionary[StringName, StringName] = {}
## Per-clip metadata must carry explicit units when authored.
@export var gait_metadata: Dictionary = {}
