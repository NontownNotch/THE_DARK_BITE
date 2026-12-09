@tool
extends "res://scripts/ui/instrument_control.gd"
## The caller supplies normalized samples. The style preview generates its own test signal.

@export_range(24, 256) var sample_count := 128:
	set(value):
		sample_count = clampi(value, 24, 256)
		_upload_samples()
@export_range(0.0, 1.7, 0.01) var amplitude := 1.0:
	set(value):
		amplitude = value
		queue_redraw()
@export var crt_enabled := true:
	set(value):
		crt_enabled = value
		queue_redraw()
@export var crt_material: ShaderMaterial:
	set(value):
		crt_material = value
		_apply_material()

var _samples := PackedFloat32Array()
var _image: Image
var _sample_texture: ImageTexture


func _ready() -> void:
	_apply_material()


func _apply_material() -> void:
	var glass := get_node_or_null("Glass") as ColorRect
	if glass:
		glass.material = crt_material
		_upload_samples()
		queue_redraw()


func set_samples(samples: PackedFloat32Array) -> void:
	_samples = samples.duplicate()
	_upload_samples()


func _upload_samples() -> void:
	var glass := get_node_or_null("Glass") as ColorRect
	if glass == null:
		return
	var new_size := _image == null or _image.get_width() != sample_count
	if new_size:
		_image = Image.create_empty(sample_count, 1, false, Image.FORMAT_RGBA8)
	for index in sample_count:
		var value := 0.2
		if not _samples.is_empty():
			var at := float(index) / float(sample_count - 1) * (_samples.size() - 1)
			var left := floori(at)
			var right := mini(left + 1, _samples.size() - 1)
			value = lerpf(_samples[left], _samples[right], at - left)
		_image.set_pixel(index, 0, Color(clampf(value, 0.0, 1.0), 0, 0, 1))
	if new_size:
		_sample_texture = ImageTexture.create_from_image(_image)
	else:
		_sample_texture.update(_image)
	var shader_material := glass.material as ShaderMaterial
	if shader_material:
		shader_material.set_shader_parameter(&"samples", _sample_texture)


func _draw() -> void:
	var glass := get_node_or_null("Glass") as ColorRect
	if glass == null or not glass.material is ShaderMaterial:
		return
	var shader_material := glass.material as ShaderMaterial
	shader_material.set_shader_parameter(&"amplitude", amplitude)
	shader_material.set_shader_parameter(&"crt_enabled", crt_enabled)
	shader_material.set_shader_parameter(&"trace_reveal", reveal)
	shader_material.set_shader_parameter(&"phosphor", state_color())
