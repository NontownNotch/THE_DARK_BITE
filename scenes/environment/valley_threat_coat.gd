extends RefCounted
## Keep the imported skin textures and tune the width of their direct-light response.

class Surface:
	var mesh: WeakRef
	var index: int
	var previous: Material
	var material: BaseMaterial3D
	var roughness: float
	var specular: float
	var target: Vector2

var _surfaces: Array[Surface] = []
var _last_strength := -1.0


func bind(actor: Node3D, kind: StringName) -> void:
	clear()
	for mesh: MeshInstance3D in actor.find_children("*", "MeshInstance3D", true, false):
		for index in mesh.get_surface_override_material_count():
			var original := mesh.get_active_material(index) as BaseMaterial3D
			if original == null:
				continue
			var coat := Vector2.ZERO
			if kind == &"jaguar" and original.resource_name == "aiStandardSurface.004":
				coat = Vector2(0.71, 0.38)
			elif kind == &"tegu" and original.normal_enabled and original.roughness_texture != null:
				coat = Vector2(0.43, 0.52)
			if coat == Vector2.ZERO:
				continue
			var surface := Surface.new()
			surface.mesh = weakref(mesh)
			surface.index = index
			surface.previous = mesh.get_surface_override_material(index)
			surface.material = original.duplicate()
			surface.roughness = original.roughness
			surface.specular = original.metallic_specular
			surface.target = coat
			mesh.set_surface_override_material(index, surface.material)
			_surfaces.append(surface)


func apply(strength: float) -> void:
	if is_equal_approx(strength, _last_strength):
		return
	_last_strength = strength
	for surface in _surfaces:
		surface.material.roughness = lerpf(surface.roughness, surface.target.x, strength)
		surface.material.metallic_specular = lerpf(surface.specular, surface.target.y, strength)


func clear() -> void:
	for surface in _surfaces:
		var mesh := surface.mesh.get_ref() as MeshInstance3D
		if mesh != null and mesh.get_surface_override_material(surface.index) == surface.material:
			mesh.set_surface_override_material(surface.index, surface.previous)
	_surfaces.clear()
	_last_strength = -1.0
