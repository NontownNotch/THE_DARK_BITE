extends RefCounted
## Shared mother systems. The round supplies the intent and each action gate.

const MotherMotor = preload("res://scripts/animal/main_mother_motor.gd")
const MotherBite = preload("res://scripts/animal/main_mother_bite.gd")
const Combat = preload("res://scripts/level01/combat_resolver.gd")
const Splash = preload("res://scripts/level01/splash_escape.gd")
const NoiseEmitter = preload("res://scripts/level01/noise_emitter.gd")
const Feedback = preload("res://scripts/feedback/feedback_manager.gd")
const CollisionFit = preload("res://resources/animal/p11_collision_fit.tres")

var mother
var gateway
var combat: Combat
var splash: Splash
var bite: MotherBite
var noise: NoiseEmitter
var feedback: Feedback
var bite_available := false


func create_fixture_nodes(parent: Node) -> void:
	combat = Combat.new()
	splash = Splash.new()
	bite = MotherBite.new()
	noise = NoiseEmitter.new()
	feedback = Feedback.new()
	for component in [feedback, noise, combat, splash, bite]:
		parent.add_child(component)
	splash.play_audio = false


func bind(actor, input, map: Node3D, surface: Node3D, wet_at: Callable,
		allows_move: Callable, visual_scale: float, width_scale: float, depth_bounds: Vector2,
		physical_water: bool) -> void:
	_prepare_binding(actor, input, map, wet_at, allows_move, width_scale, depth_bounds, physical_water)
	bite_available = bite.bind_actor(mother, mother._motor, combat, splash, surface, visual_scale)


func bind_opening_staged(actor, input, surface: Node3D, wet_at: Callable,
		allows_move: Callable, visual_scale: float, width_scale: float, depth_bounds: Vector2) -> void:
	_prepare_binding(actor, input, null, wet_at, allows_move, width_scale, depth_bounds, false)
	bite_available = await bite.bind_actor_staged(mother, mother._motor, combat, splash, surface, visual_scale)


func _prepare_binding(actor, input, map: Node3D, wet_at: Callable, allows_move: Callable,
		width_scale: float, depth_bounds: Vector2, physical_water: bool) -> void:
	mother = actor
	gateway = input
	feedback.adapter = gateway.controller
	splash.setup(mother, map, noise, [], wet_at)
	splash.splashed.connect(feedback.splash_released)
	mother._motor = MotherMotor.install(mother, true, width_scale, depth_bounds, physical_water)
	mother._motor.restrict_to_water(allows_move)


func update_attack_controls(intent: Dictionary, allowed: bool) -> void:
	feedback.update_attack_controls(allowed and gateway.mode == "live_hardware", intent.get("attack_released", false))


func advance_motion(intent: Dictionary, delta: float) -> void:
	mother.advance(intent, delta)


func advance_actions(intent: Dictionary, delta: float, splash_allowed: bool) -> void:
	splash.advance(intent, delta, splash_allowed and combat.stage == combat.Stage.READY)
	if bite_available:
		bite.advance_main(delta)


func resolve_fallback(delta: float, targets: Array, enabled := true) -> void:
	if not bite_available:
		combat.advance(delta, mother, targets, enabled)


func request_attack(grade := "weak") -> bool:
	return bite.request_main() if bite_available else combat.request_attack(grade)


func is_biting() -> bool:
	if not bite_available:
		return combat.stage != combat.Stage.READY
	var profile := bite.attack_profile
	return bite._driver.clock.alias in [profile.action_id, profile.water_action_id]


func attack_view_anchor() -> Vector3:
	if bite_available:
		var head: AABB = CollisionFit.hulls[&"caiman"][1]
		return Vector3(0.0, head.end.y, head.end.z) * bite._driver.visual_scale
	var bounds: AABB = mother.get_aabb()
	return Vector3(0.0, bounds.end.y, bounds.position.z)


func reset_mother() -> void:
	mother.reset_actor()
	if bite_available:
		bite.clear()
	else:
		combat.reset()
	splash.reset()
	noise.reset()
	feedback.reset()


func interrupt_directed_action() -> void:
	mother.clear_motion()
	bite.clear_water_request()
	combat.advance(0.0, mother, [], false)
	splash.cancel_windup()
	feedback.stop()
