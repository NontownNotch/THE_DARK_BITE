extends MeshInstance3D
## Opening-only patrol. Production combat remains the sole source of a hit.

const Clips = preload("res://resources/animal/tegu_p10_v1.tres")
const Rig = preload("res://assets/models/animals/tegu/tegu_p10.rig.tres")

@export var approach_speed_mps := 2.2
@export var retreat_speed_mps := 3.0
@export var recoil_seconds := 0.30
@export var visual_scale := 1.3
@export var swim_approach_speed_mps := 2.9
@export var swim_retreat_speed_mps := 6.0

var spawn_generation := 0
var active_in_level := false
var accepted_attack_id := 0
var dead := false
var _spawn: Transform3D
var _combat
var _mother: Node3D
var _recoil_remaining := 0.0
var _loader = preload("res://scripts/animal/animation_clip_loader.gd").new()


func bind(combat: Node, mother: Node3D, prepared_clips: AnimationLibrary = null,
		staged := false) -> AnimationLibrary:
	_combat = combat
	_mother = mother
	_spawn = global_transform
	var visual := Node3D.new()
	visual.position.y = get_aabb().position.y
	add_child(visual)
	var animation_set: AnimalAnimationSet = _loader.compatible_set(Clips)
	var built: bool
	if staged and prepared_clips == null:
		built = await _loader.build_staged(visual, animation_set, Rig)
	else:
		built = _loader.build(visual, animation_set, Rig, prepared_clips)
	if built:
		_loader.model.scale *= visual_scale
		layers = 0
		if _loader.missing.is_empty():
			return _loader.player.get_animation_library(&"")
	else:
		visual.hide()
	return null


func reset_encounter() -> void:
	spawn_generation += 1
	global_transform = _spawn
	active_in_level = false
	accepted_attack_id = 0
	dead = false
	_recoil_remaining = 0.0
	visible = true
	_play(&"idle")


func receive_attack(data: Dictionary) -> bool:
	if not active_in_level or data.attacker_id != _mother.get_instance_id() or data.attack_id != _combat.attack_id:
		return false
	if _combat.contact_candidates.is_valid() and not _combat.is_committing_contact(self, _mother, data):
		return false
	accepted_attack_id = data.attack_id
	active_in_level = false
	dead = true
	_recoil_remaining = recoil_seconds
	_play(&"hurt_L")
	return true


func approach(destination: Vector3, delta: float) -> bool:
	return _move(destination, approach_speed_mps, &"low_walk", delta)


func swim_to(destination: Vector3, focus: Vector3, delta: float) -> bool:
	var arrived := _move(destination, swim_approach_speed_mps, &"swim_slow", delta)
	_face(focus - global_position)
	return arrived


func retreat(destination: Vector3, delta: float, swimming := false) -> bool:
	var speed := swim_retreat_speed_mps if swimming else retreat_speed_mps
	return _move(destination, speed, &"swim_fast" if swimming else &"burst", delta)


func advance_death(delta: float) -> void:
	if not dead:
		return
	if _recoil_remaining > 0.0:
		var recoil_step := minf(delta, _recoil_remaining)
		_recoil_remaining -= recoil_step
		if layers == 0 and _loader.player.current_animation == &"hurt_L":
			_sample(recoil_step * _loader.player.current_animation_length / recoil_seconds)
		if _recoil_remaining > 0.0:
			return
		delta -= recoil_step
	if layers == 0 and _loader.has_clip(&"death") and _loader.player.assigned_animation != &"death":
		_play(&"death")
	_sample(delta)


func hold(delta: float) -> void:
	_play(&"float_idle")
	_sample(delta)


func _move(destination: Vector3, speed: float, clip: StringName, delta: float) -> bool:
	_face(destination - global_position)
	_play(clip)
	global_position = global_position.move_toward(destination, speed * delta)
	_sample(delta)
	return global_position.is_equal_approx(destination)


func _face(offset: Vector3) -> void:
	if not offset.slide(Vector3.UP).is_zero_approx():
		rotation.y = atan2(-offset.x, -offset.z)


func _play(clip: StringName) -> void:
	if layers == 0 and _loader.has_clip(clip) and _loader.player.current_animation != clip:
		_loader.player.play(clip)


func _sample(delta: float) -> void:
	if layers == 0:
		_loader.player.advance(delta)
