extends SceneTree
const Lab = preload("res://scenes/tests/animal_lab.tscn")
const Mother = preload("res://scripts/behavior/mother.gd")
const Adapter = preload("res://scripts/animal/intent_adapter.gd")
var checks := 0
var failures := 0
var tick := 0
var lab: Node3D
var actor: AnimalActor
var baseline: MeshInstance3D
var geometry: Array[Node3D] = []

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func box(point: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 32
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = size
	body.add_child(shape)
	root.add_child(body)
	body.position = point
	geometry.append(body)
	return body

func clear_walls() -> void:
	for body in geometry:
		body.free()
	geometry.clear()

func place(point: Vector3) -> void:
	actor.motor.reset_pose(actor, Transform3D(Basis.IDENTITY, point))

func step(sample: Dictionary, count: int, compare := false) -> void:
	for index in range(count):
		await physics_frame
		tick += 1
		actor.adapter.submit(Adapter.from_legacy(sample))
		actor.advance(1.0 / 60, tick)
		if compare:
			baseline.advance(sample, 1.0 / 60)

func run() -> void:
	Engine.physics_ticks_per_second = 60
	lab = Lab.instantiate()
	lab.config = load("res://resources/animal/lab_config.tres").duplicate(true)
	root.add_child(lab)
	lab.set_physics_process(false)
	for other: AnimalActor in lab.actors:
		other.motor.reset_pose(other, Transform3D(Basis.IDENTITY, Vector3(180 + other.get_index() * 10, 1, 0)))
	actor = lab.actors[0]
	actor.adapter.set_control_owner(&"Player")
	var floor := box(Vector3(60, -0.2, 0), Vector3(100, 0.4, 100))
	geometry.erase(floor)
	baseline = Mother.new()
	baseline.obstacle_mask = 0 # Clear-space production trace, no second actor collider.
	root.add_child(baseline)
	place(Vector3(60, 0.28, 20))
	baseline.position = actor.position
	check(actor.motor.avoidance.get_script().get_base_script() == Mother, "strategy directly inherits production Mother")
	check(Adapter.from_legacy({"side":1,"turn":0}).side==1,"original branch side remains independent of analog turn")
	for sample in [{"side":0,"turn":0.0,"forward":1.0},{"side":1,"turn":0.7,"forward":1.0},{"side":-1,"turn":-0.8,"forward":-1.0},{"side":0,"turn":0.0,"forward":0.0}]:
		await step(sample, 30, true)
		check(Vector2(actor.position.x-baseline.position.x, actor.position.z-baseline.position.z).length() < 0.002, "free movement trace matches production position")
		check(absf(angle_difference(actor.rotation.y, baseline.rotation.y)) < 0.0001, "free movement trace matches production yaw")
	place(Vector3(60, 0.28, 8))
	await step({"forward":1.0}, 20)
	check(absf(actor.motor.actual_velocity_mps.length()-4.5) < 0.02, "production forward multiplier retained (3x1.5)")
	await step({"forward":0.0}, 5)
	check(Vector2(actor.velocity.x,actor.velocity.z).length() < 0.001, "production release stops horizontal travel")
	for action in ["dash_pressed", "quick_turn_pressed"]:
		place(Vector3(60,0.28,20))
		baseline.reset_actor()
		baseline.position=actor.position
		baseline.rotation=actor.rotation
		var sample := {"side":0,"turn":0.0,"forward":0.0,action:true}
		await step(sample,40,true)
		check(Vector2(actor.position.x-baseline.position.x,actor.position.z-baseline.position.z).length()<0.002,"production short-action displacement parity: "+action)
		check(absf(angle_difference(actor.rotation.y,baseline.rotation.y))<0.0001,"production short-action yaw parity: "+action)
	# Gap admits .7m head but not 1.6m torso: whole body must reject it.
	box(Vector3(58.75,1,2), Vector3(1.5,2,2))
	box(Vector3(61.25,1,2), Vector3(1.5,2,2))
	place(Vector3(60,0.28,8))
	await physics_frame # Register new static bodies before the direct query.
	actor.motor.avoidance.sync_pose()
	check(not actor.motor.avoidance._is_clear(0,Vector3(0,0,-6)), "whole-body sweep rejects head-only gap")
	clear_walls()
	box(Vector3(58.8,1,10),Vector3(0.4,2,20))
	box(Vector3(61.2,1,10),Vector3(0.4,2,20))
	place(Vector3(60,0.28,10))
	await step({"forward":0.2,"turn":1.0,"side":1},90)
	var before_reverse := actor.position.z
	await step({"forward":-1.0,"turn":0.0,"side":0},90)
	check(actor.position.z>before_reverse+1,"narrow corridor refused turn still permits reversing out")
	actor.motor.avoidance.sync_pose()
	check(actor.motor.avoidance._probe(actor.global_transform,Vector3.ZERO).clear,"narrow turn/reverse has no torso overlap")
	clear_walls()
	box(Vector3(60,1,2),Vector3(20,2,0.4))
	place(Vector3(60,0.28,8))
	var max_side := 0.0
	var no_overlap := true
	for frame in range(360):
		await step({"forward":1.0},1)
		max_side=maxf(max_side,absf(actor.position.x-60))
		actor.motor.avoidance.sync_pose()
		no_overlap=no_overlap and actor.motor.avoidance._probe(actor.global_transform,Vector3.ZERO).clear
	print("MAIN_WALL_END=",actor.position," SIDE=",max_side)
	check(max_side>1, "long front wall causes lateral bypass instead of repeated impact")
	check(no_overlap, "body and tail never overlap front wall")
	clear_walls()
	# Confirmed right branch: preserve original Mother.set_branch_context semantics.
	box(Vector3(57.8,1,6),Vector3(0.4,2,12))
	box(Vector3(62.2,1,8),Vector3(0.4,2,8))
	box(Vector3(66,1,-0.2),Vector3(16,2,0.4))
	box(Vector3(68,1,4.2),Vector3(12,2,0.4))
	place(Vector3(60,0.28,3)) # Confirmed branch context starts inside its junction.
	actor.motor.set_branch_context(true,PI/2,-PI/2)
	await step({"forward":1.0,"turn":1.0,"side":1},360)
	print("MAIN_BRANCH_END=",actor.position," STATE=",actor.motor.avoidance.state)
	check(actor.position.x>64, "production confirmed branch turns and clears corridor")
	clear_walls()
	place(Vector3(60,0.28,8))
	await step({"forward":1.0},60)
	check(actor.get_node("AnimationDriver").clip==&"Walk" and lab.noise_count>0,"resolved movement still drives proxy and ground event bus")
	actor.state.action=&"Bite"
	await step({"motion_paused":true,"forward":1.0},1)
	check(actor.state.action==&"None" and actor.motor.actual_velocity_mps==Vector3.ZERO,"pause cancels actual motion/action cache")
	var generation:=actor.spawn_generation
	actor.reset_actor()
	check(actor.spawn_generation==generation+1,"reset retains actor generation contract")
	place(Vector3(60,0.28,20))
	await step({"dash_pressed":true},5)
	var cooldown: float=actor.motor.avoidance._burst._cooldown
	actor.release_control()
	check(cooldown>0 and actor.motor.avoidance._burst._cooldown==cooldown,"interruption preserves production burst cooldown")
	actor.reset_actor()
	check(actor.motor.avoidance._burst._cooldown==0,"explicit actor reset clears production burst cooldown")
	baseline.free()
	floor.free()
	lab.free()
	await process_frame
	print("MAIN_STRATEGY_CHECKS=%s FAILURES=%s" % [checks,failures])
	quit(0 if failures==0 else 1)
