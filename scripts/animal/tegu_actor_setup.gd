extends RefCounted

const MAIN_VISUAL_SCALE := 1.3

const animation_set = preload("res://resources/animal/tegu_p10_v1.tres")
const rig_map = preload("res://assets/models/animals/tegu/tegu_p10.rig.tres")
const driver_script = preload("res://scripts/animal/tegu_animation_driver.gd")
const gait_script = preload("res://scripts/animal/native_gait_support.gd")
const probe_script = preload("res://scripts/animal/water_probe.gd")
const motor_script = preload("res://scripts/animal/tegu_motor.gd")

static func configure(actor: AnimalActor, seed: AnimalProfile, water: AnimalWaterSettings, speed_mps: float, turn_radps: float) -> void:
	var profile: AnimalProfile = seed.duplicate()
	profile.animation_set = animation_set
	profile.attack_profile = animation_set.attack_profile
	profile.rig_map = rig_map
	if profile.capabilities.is_empty():
		profile.capabilities = PackedStringArray(["walk", "run", "crawl", "swim", "bite"])
	profile.main_movement_overrides = {
		"move_speed": speed_mps, "forward_speed_multiplier": 1.0,
		"turn_speed": turn_radps, "moving_turn_scale": 1.0, "stationary_turn_scale": 1.0,
		"steering_response": profile.turn_accel_radps2, "steering_brake": profile.turn_brake_radps2,
		"turn_slowdown": 0.0,
	}
	actor.profile = profile
	actor.get_node("AnimalMotor").set_script(motor_script)
	actor.get_node("AnimalMotor").settings = water
	actor.get_node("WaterProbe").set_script(probe_script)
	actor.get_node("WaterProbe").settings = water
	actor.get_node("AnimationDriver").set_script(driver_script)
	actor.get_node("GroundingSolver").set_script(gait_script)
