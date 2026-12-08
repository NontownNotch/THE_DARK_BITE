extends RefCounted
## P09 encounter-only proportions and display waterline.
var scale := 1.0
var mother_length_m := 0.0
var _dry_y := 0.0

func configure(body: AnimalActor, animation, mother: Node3D, mother_visual: Node3D) -> void:
	configure_model(animation.loader.model, body.profile.animation_set.gait_metadata, mother, mother_visual)

func configure_model(model: Node3D, metadata: Dictionary, mother: Node3D, mother_visual: Node3D) -> void:
	configure_length(model, metadata, measure_mother_length(mother, mother_visual))

static func measure_mother_length(mother: Node3D, mother_visual: Node3D) -> float:
	var visible := AABB()
	var sampled := false
	var to_mother := mother.global_transform.affine_inverse()
	for mesh: MeshInstance3D in mother_visual.find_children("*", "MeshInstance3D", true, false):
		if mesh.mesh != null and mesh.is_visible_in_tree():
			var bounds: AABB = (to_mother * mesh.global_transform) * mesh.get_aabb()
			visible = visible.merge(bounds) if sampled else bounds
			sampled = true
	return visible.size.z

func configure_length(model: Node3D, metadata: Dictionary, reference_mother_length_m: float) -> void:
	_dry_y = model.position.y
	var report = JSON.parse_string(FileAccess.get_file_as_string("res://" + str(metadata.rig_report)))
	if reference_mother_length_m <= 0.0 or not report is Dictionary:
		return
	var bounds: Array = report.diagnostic_samples[0].blender_xyz_bounds_m
	var length := float(bounds[1][1]) - float(bounds[1][0])
	if length <= 0.0:
		return
	mother_length_m = reference_mother_length_m
	scale = mother_length_m * float(metadata.encounter_mother_length_ratio) / length
	model.scale = Vector3.ONE * scale
	_dry_y -= float(bounds[2][0]) * scale
	model.position.y = _dry_y

func sample(body: AnimalActor, animation) -> void:
	# An unscaled encounter keeps the animation driver's native model offset.
	if mother_length_m <= 0.0:
		return
	var probe: AnimalWaterProbe = body.get_node("WaterProbe")
	var pivot := body.profile.body_size_m.y * probe.settings.float_fraction
	apply_waterline(animation.loader.model, pivot * probe.water_weight)

func apply_waterline(model: Node3D, immersion_m: float) -> void:
	model.position.y = _dry_y + (1.0 - scale) * immersion_m
