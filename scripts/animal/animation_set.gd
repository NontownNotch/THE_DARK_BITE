class_name AnimalAnimationSet
extends Resource
@export var clips: Dictionary[StringName, StringName] = {}
## Per-clip metadata must carry explicit units when authored.
@export var gait_metadata: Dictionary = {}
## Optional isolated revision; base assets remain immutable.
@export var base_set: AnimalAnimationSet
@export var metadata_overrides: Dictionary = {}
@export var attack_profile: AnimalAttackProfile

func resolved() -> AnimalAnimationSet:
	if base_set == null:
		return self
	var source := base_set.resolved()
	var result := AnimalAnimationSet.new()
	result.clips = source.clips.duplicate()
	result.clips.merge(clips, true)
	result.gait_metadata = source.gait_metadata.duplicate(true)
	_merge(result.gait_metadata, metadata_overrides)
	result.attack_profile = attack_profile if attack_profile != null else source.attack_profile
	if result.attack_profile != null:
		result.attack_profile.apply_timing(result.gait_metadata)
	return result

func _merge(target: Dictionary, changes: Dictionary) -> void:
	for key in changes:
		if target.get(key) is Dictionary and changes[key] is Dictionary:
			_merge(target[key], changes[key])
		else:
			var value: Variant = changes[key]
			target[key] = value.duplicate(true) if value is Dictionary or value is Array else value
