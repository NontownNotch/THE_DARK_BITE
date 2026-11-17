extends Node
## P05 proxy gait only; no combat tracks or AnimationTree writes (P06).
var available := true
var snapshot: Dictionary = {}
var clip: StringName = &"Idle"
var playback_rate: float = 0.0
var _player: AnimationPlayer

func build(actor: AnimalActor) -> void:
	_player = actor.get_node("VisualRoot/AnimationPlayer")
	_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var gait := Animation.new()
	gait.length = actor.profile.gait_cycle_s
	gait.loop_mode = Animation.LOOP_LINEAR
	for side in [-1, 1]:
		for end in [-1, 1]:
			var track := gait.add_track(Animation.TYPE_VALUE)
			gait.track_set_path(track, NodePath("Limb_%s_%s:rotation" % [side, end]))
			for key in range(5):
				var phase := key / 4.0
				gait.track_insert_key(track, phase * gait.length, Vector3(sin(phase * TAU) * actor.profile.gait_swing_rad * side * end, 0, 0))
	var library := AnimationLibrary.new()
	library.add_animation(&"proxy_walk", gait)
	_player.add_animation_library(&"p05", library)

func sample(actor: AnimalActor, delta: float) -> Dictionary:
	if not is_instance_valid(_player):
		build(actor)
	var velocity: Vector3 = snapshot.get("actual_velocity_mps", Vector3.ZERO)
	var speed := Vector2(velocity.x, velocity.z).length()
	if not snapshot.get("grounded", false) or speed < actor.profile.motion_idle_speed_mps:
		clear()
		return snapshot
	clip = &"Reverse" if velocity.dot(-actor.global_basis.z) < 0 else &"Walk"
	playback_rate = clampf(speed / actor.profile.gait_reference_speed_mps, actor.profile.gait_min_rate, actor.profile.gait_max_rate)
	if not _player.is_playing():
		_player.play(&"p05/proxy_walk")
	_player.speed_scale = playback_rate * (-1.0 if clip == &"Reverse" else 1.0)
	_player.advance(delta)
	return snapshot

func clear() -> void:
	clip = &"Idle"
	playback_rate = 0.0
	if is_instance_valid(_player):
		_player.stop()
		for child in _player.get_parent().get_children():
			if child is Node3D and str(child.name).begins_with("Limb_"):
				child.rotation = Vector3.ZERO
