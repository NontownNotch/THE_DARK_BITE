@tool
extends Node3D
## Presentation only. Keep the actor's original mesh for collision queries/framing.

@export_group("Model placement")
@export var model_scene: PackedScene
## Uniform GLB scale; never scale the actor or its collision proxy.
@export var model_scale: float = 1.0:
	set(value):
		model_scale = maxf(value, 0.000001)
		_update_placement()
## Offset relative to the actor origin. Mother: lower this to submerge more.
@export var height_offset: float = 0.0:
	set(value):
		height_offset = value
		_update_placement()
@export var horizontal_offset := Vector2.ZERO:
	set(value):
		horizontal_offset = value
		_update_placement()
## Align the model's nose with the actor's -Z movement/attack direction.
@export var yaw_degrees: float = 0.0:
	set(value):
		yaw_degrees = value
		_update_placement()
@export var model_tint := Color.WHITE:
	set(value):
		model_tint = value
		if is_node_ready():
			_apply_tint()


func _ready() -> void:
	# R packs the actor configuration, then rebuilds a fresh imported GLB. Do not
	# pack live skeleton/material overrides into the runtime enemy template.
	if not Engine.is_editor_hint():
		owner = get_parent()
		if not has_node("AnimalModel") and model_scene != null:
			var model := model_scene.instantiate()
			model.name = "AnimalModel"
			add_child(model)
		for model_root in get_children():
			model_root.owner = null
	_update_placement()
	_apply_tint()
	# The tegu GLB contains clips; this task uses its unanimated rest pose only.
	for player: AnimationPlayer in find_children("*", "AnimationPlayer", true, false):
		player.active = false
		player.stop()


func _update_placement() -> void:
	scale = Vector3.ONE * model_scale
	rotation_degrees = Vector3(0.0, yaw_degrees, 0.0)
	position = Vector3(horizontal_offset.x, height_offset, horizontal_offset.y)


func _apply_tint() -> void:
	for model: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if model.mesh == null:
			continue
		for surface in model.mesh.get_surface_count():
			var source := model.mesh.surface_get_material(surface) as BaseMaterial3D
			if source == null:
				continue
			var current := model.get_surface_override_material(surface) as BaseMaterial3D
			if current != null and current.albedo_color == source.albedo_color * model_tint:
				continue
			var tinted := source.duplicate() as BaseMaterial3D
			tinted.albedo_color = source.albedo_color * model_tint
			model.set_surface_override_material(surface, tinted)
