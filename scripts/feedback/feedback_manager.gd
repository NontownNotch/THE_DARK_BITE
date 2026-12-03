extends Node
## Semantic feedback with a separate voice for the recorded bite sound.

signal event_reported(event: String, strength: float, played: bool)
signal guard_event_reported(event: StringName, quality: StringName)
signal guard_sense_location_reported(world_position: Vector3)
signal guard_audio_requested(event: StringName, quality: StringName)
signal guard_haptic_requested(event: StringName, quality: StringName)

const ATTACK_SOUND := preload("res://assets/audio/Footsteps_Water_Jump_Big_02.wav")
const MovementAudio = preload("res://scripts/feedback/movement_audio.gd")

# weak motor, strong motor, duration, tone Hz, priority
const PROFILES := {
	"offspring_warning": [0.22, 0.10, 0.22, 920.0, 4],
	"water_ripple": [0.08, 0.0, 0.09, 180.0, 1],
	"attack_weak": [0.32, 0.24, 0.14, 120.0, 3],
	"attack_strong": [0.50, 0.65, 0.23, 75.0, 3],
	"threat_fade": [0.16, 0.08, 0.18, 260.0, 2],
	"return_home": [0.12, 0.04, 0.25, 620.0, 2],
}
# J11 reuses existing voice strengths/timing/priorities; no hardware calls here.
const JAGUAR_PROFILES := {
	"jaguar_confirmed": "attack_weak", "jaguar_chase": "attack_strong",
	"mother_struck": "attack_weak",
	"jaguar_search": "water_ripple", "jaguar_lost_target": "return_home",
	"jaguar_splash": "attack_weak", "jaguar_recovering": "water_ripple",
	"jaguar_patrol": "return_home",
}
@export_range(0.0, 1.0) var rumble_gain := 0.7
@export_range(0.0, 1.0) var audio_gain := 0.18
@export_range(0.0, 1.0) var juvenile_heartbeat_gain := 0.8
@export_range(0.0, 2.0) var strong_juvenile_heartbeat_gain := 1.4
@export var ripple_interval := 0.85
@export var warning_interval := 1.8
@export var fade_interval := 0.35
@export var minimum_motion_speed := 0.15
@export var water_feedback: Resource = preload("res://scripts/feedback/water_feedback.gd").new()

var adapter: Node
var attack_on_controller := false
var history: Array[String] = []
var enemy_weight := 0.0
var offspring_weight := 0.0
var active_event := ""
var _remaining := 0.0
var _priority := -1
var _focused := true
var _juvenile_haptic_quality: StringName
var _juvenile_haptic_elapsed := 0.0
var _jaguar_twig_haptic_requested := false
var _player: AudioStreamPlayer
var _attack_player: AudioStreamPlayer
var _movement_player: MovementAudio


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)
	_attack_player = AudioStreamPlayer.new()
	_attack_player.stream = ATTACK_SOUND
	add_child(_attack_player)


func use_movement_audio(recording: AudioStreamWAV) -> void:
	_movement_player = MovementAudio.new()
	_movement_player.name = "MovementAudio"
	_movement_player.use_recording(recording)
	add_child(_movement_player)


## G03 provides subscription points before any guard sound or haptic assets exist.
func report_guard_event(event: StringName, quality: StringName) -> void:
	guard_event_reported.emit(event, quality)
	if event != &"forced_return":
		guard_audio_requested.emit(event, quality)
	guard_haptic_requested.emit(event, quality)


func report_guard_sense_location(world_position: Vector3) -> void:
	guard_sense_location_reported.emit(world_position)


func emit_event(event: String, strength: float = 1.0, play_audio := true) -> bool:
	var profile_id: String = JAGUAR_PROFILES.get(event, event)
	if not PROFILES.has(profile_id) or not is_finite(strength):
		return false
	# The return cue is silent. Jaguar events can still use the shared tone profile.
	play_audio = play_audio and event != "return_home"
	strength = clampf(strength, 0.0, 1.0)
	var profile: Array = PROFILES[profile_id]
	var played: bool = _focused and (int(profile[4]) >= _priority or _remaining <= 0.0)
	var output := "audio/UI (no rumble request)" if play_audio else "no audio or rumble request"
	if played:
		stop(true)
		if event == "offspring_warning" and is_instance_valid(adapter):
			adapter.update_attack_feedback(false)
		active_event = event
		_remaining = profile[2]
		_priority = profile[4]
		var weak: float = profile[0] * strength
		var strong: float = profile[1] * strength
		if event == "threat_fade":
			enemy_weight = strength
			offspring_weight = 1.0 - strength
			# The enemy's low tone fades as the offspring's high tone becomes clearer.
			weak = profile[0] * enemy_weight
			strong = profile[1] * offspring_weight
		if is_instance_valid(adapter) and adapter.request_rumble(weak * rumble_gain, strong * rumble_gain, _remaining):
			output = "basic rumble REQUESTED"
		if play_audio and audio_gain > 0.0 and _player != null:
			_player.stream = _tone(event, profile[3], _remaining, strength)
			_player.play()
	else:
		output = "suppressed: focus/priority"
	history.push_front("%s %.2f: %s" % [event, strength, output])
	history.resize(mini(history.size(), 4))
	event_reported.emit(event, strength, played)
	return played


func _process(delta: float) -> void:
	if _focused and is_instance_valid(adapter) and adapter.has_method("take_attack_speaker_failure") \
			and adapter.take_attack_speaker_failure():
		_play_attack_sound()
	_remaining = maxf(0.0, _remaining - delta)
	if _remaining <= 0.0 and not active_event.is_empty():
		stop(true)


func update_attack_controls(ready: bool, released: bool = true) -> void:
	if is_instance_valid(adapter):
		adapter.update_attack_feedback(ready and _focused, released)


func play_haptic(composer: Resource) -> bool:
	if not _focused or composer == null or not is_instance_valid(adapter):
		return false
	# Do not call stop(): retain the outgoing PCM voice for the worker's crossfade.
	if _player != null:
		_player.stop()
	_remaining = 0.0
	active_event = ""
	_priority = -1
	return adapter.request_haptic(composer.command())


func update_environment(delta: float, speed: float, full_speed: float, context: Dictionary,
		allowed: bool = true) -> bool:
	if not allowed or not _focused:
		var movement_playing := _movement_player != null and _movement_player.playing
		if movement_playing or water_feedback.is_active() or _attack_haptic_playing() or (_attack_player != null and _attack_player.playing):
			stop()
		return false
	var movement_frame := -1
	if _movement_player != null:
		_movement_player.update_motion(water_feedback.speed_weight(speed, full_speed), audio_gain)
		movement_frame = _movement_player.audible_frame()
	if _attack_haptic_playing():
		return true
	if _remaining > 0.0 and _priority > 1:
		return false
	if not is_instance_valid(adapter):
		return false
	return water_feedback.update(delta, speed, full_speed, context, adapter, movement_frame)


func compare_haptic_rumble() -> bool:
	stop()
	if not _focused or not is_instance_valid(adapter):
		return false
	active_event = "haptic_lab_rumble"
	_remaining = 0.3
	return adapter.request_rumble(0.2, 0.2, _remaining)


func update_juvenile_haptic(delta: float, spatial_sample: Dictionary, quality: StringName = &"") -> void:
	if not is_instance_valid(adapter) or not adapter.has_method("request_juvenile_haptic"):
		return
	var gains := Vector2.ZERO
	if _focused and quality != &"" and not spatial_sample.is_empty():
		var scale := 1.0
		match quality:
			&"weak": scale = clampf(juvenile_heartbeat_gain, 0.0, 1.0)
			&"strong": scale = clampf(strong_juvenile_heartbeat_gain, 0.0, 2.0)
		gains = Vector2(spatial_sample.haptic_left, spatial_sample.haptic_right) * scale
	if gains == Vector2.ZERO:
		if _juvenile_haptic_quality != &"":
			adapter.request_juvenile_haptic(Vector2.ZERO, &"")
		_juvenile_haptic_quality = &""
		_juvenile_haptic_elapsed = 0.0
		return
	_juvenile_haptic_elapsed += delta
	if quality != _juvenile_haptic_quality or _juvenile_haptic_elapsed >= water_feedback.context_interval:
		_juvenile_haptic_quality = quality if adapter.request_juvenile_haptic(gains, quality) else &""
		_juvenile_haptic_elapsed = 0.0


func play_jaguar_twig_haptic(spatial_sample: Dictionary, audio_delay: float, variant: int) -> void:
	if not _focused or spatial_sample.is_empty() or not is_instance_valid(adapter) \
			or not adapter.has_method("request_juvenile_haptic"):
		return
	var gains := Vector2(spatial_sample.haptic_left, spatial_sample.haptic_right)
	_jaguar_twig_haptic_requested = adapter.request_juvenile_haptic(gains, &"twig", audio_delay, variant)


func stop_jaguar_twig_haptic() -> void:
	if _jaguar_twig_haptic_requested and is_instance_valid(adapter):
		adapter.request_juvenile_haptic(Vector2.ZERO, &"twig")
	_jaguar_twig_haptic_requested = false


func attack_triggered(strength: String) -> bool:
	# Trigger recoil starts on accepted windup, including misses, never on held input.
	if not _focused:
		return false
	_play_water_impact_feedback()
	if not is_instance_valid(adapter):
		return false
	# Alarm priority can suppress recoil, but never prevent the wall dropping.
	var gain := 0.0 if _remaining > 0.0 and _priority > 3 else rumble_gain
	return adapter.request_attack_trigger(strength == "strong", gain)


func splash_released(_position: Vector3) -> void:
	if _focused:
		_play_water_impact_feedback()


func _play_water_impact_feedback() -> void:
	var speaker_gain := audio_gain if attack_on_controller else 0.0
	var haptic_requested := false
	if is_instance_valid(adapter) and adapter.has_method("request_attack_haptic"):
		haptic_requested = adapter.request_attack_haptic(speaker_gain) if speaker_gain > 0.0 else adapter.request_attack_haptic()
	if haptic_requested:
		water_feedback.reset()
	if speaker_gain <= 0.0 or not haptic_requested:
		_play_attack_sound()
	elif _attack_player != null:
		_attack_player.stop()


func _play_attack_sound() -> void:
	if _attack_player == null:
		return
	_attack_player.stop()
	if audio_gain > 0.0:
		_attack_player.volume_db = linear_to_db(audio_gain)
		_attack_player.play()


func _attack_haptic_playing() -> bool:
	return is_instance_valid(adapter) and adapter.has_method("attack_haptic_playing") and adapter.attack_haptic_playing()


func stop(keep_attack_feedback: bool = false) -> void:
	water_feedback.reset()
	if is_instance_valid(adapter) and not (keep_attack_feedback and _attack_haptic_playing()):
		adapter.stop_feedback(keep_attack_feedback)
		_juvenile_haptic_quality = &""
		_juvenile_haptic_elapsed = 0.0
		_jaguar_twig_haptic_requested = false
	if _player != null:
		_player.stop()
	if not keep_attack_feedback and _attack_player != null:
		_attack_player.stop()
	if not keep_attack_feedback and _movement_player != null:
		_movement_player.stop_motion()
	_remaining = 0.0
	_priority = -1
	active_event = ""


func reset() -> void:
	stop()
	history.clear()
	enemy_weight = 0.0
	offspring_weight = 0.0


func debug_text() -> String:
	return "feedback: %s | enemy %.2f / offspring %.2f\n%s\n%s" % [
		active_event if not active_event.is_empty() else "idle (short pulses)",
		enemy_weight, offspring_weight, "\n".join(history), water_feedback.status]


func _tone(event: String, hz: float, seconds: float, strength: float) -> AudioStreamWAV:
	const RATE := 16000
	var samples := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(samples * 2)
	for i in range(samples):
		var t := float(i) / RATE
		var envelope := minf(t / 0.008, 1.0) * pow(1.0 - float(i) / samples, 2.0)
		var wave := sin(TAU * hz * t) * strength
		if event == "threat_fade":
			wave = sin(TAU * hz * t) * enemy_weight + sin(TAU * 820.0 * t) * offspring_weight
		data.encode_s16(i * 2, int(wave * envelope * audio_gain * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_focused = false
		stop()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		_focused = true
	elif what == NOTIFICATION_PAUSED:
		if _movement_player != null:
			_movement_player.stop_motion()
			water_feedback.release(adapter)
		stop_jaguar_twig_haptic()
		update_juvenile_haptic(0.0, {})


func _exit_tree() -> void:
	stop()
