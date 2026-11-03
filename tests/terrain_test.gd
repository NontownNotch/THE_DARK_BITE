extends SceneTree
var failures := 0
var checks := 0
var mother
var terrain: Node3D

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func path(key: String,reverse: bool = false) -> Array:
	var result: Array = []
	for point in terrain.get_meta("route_"+key):
		result.append(point)
	if reverse:
		result.reverse()
	return result

func tail(key: String,point: Vector2) -> Array:
	var points := path(key)
	var closest := 0
	for i in points.size():
		if points[i].distance_to(point)<points[closest].distance_to(point):
			closest = i
	return points.slice(closest)

func head_reverse(key: String,point: Vector2) -> Array:
	var result := tail(key,point)
	result.reverse()
	return result

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("InputGateway").pose.port = 0
	root.add_child(scene)
	scene.set_physics_process(false)
	await physics_frame
	await physics_frame
	mother = scene.get_node("MotherPlaceholder")
	terrain = scene.get_node("TerrainRoot")
	check(terrain.get_meta("design_extent") == Vector2(95,75),"95x75 quarter footprint")
	var outline: PackedVector2Array = terrain.get_meta("outline")
	for x in [-39,39]:
		for z in [-29,29]:
			check(Geometry2D.is_point_in_polygon(Vector2(-0.5+x,-22.5+z),outline),"Squared irregular corner %s" % Vector2(x,z))
	check(mother._body_shape.size.is_equal_approx(Vector3(1.6,0.55,2.8)),"Mother size retained")
	check(is_equal_approx(mother.move_speed,3.0),"Original movement speed retained")
	check(terrain.get_node("Water").find_children("*","CollisionObject3D",true,false).is_empty(),"Water has no blocking collision")
	for i in 24:
		check(mother._is_clear(TAU*i/24,Vector3.ZERO),"A spawn orientation %d" % i)
	check(mother._is_clear(0,Vector3(0,0,-3)),"A forward sweep")
	check(mother._is_clear(0,Vector3(0,0,3)),"A reverse sweep")
	var start := [Vector2(0,2.3)]
	var end := [Vector2(0,2.3)]
	var ab := start+path("b")
	var ac := start+path("c")
	var de := path("e")
	replay(ab+de+path("e",true)+path("c",true)+end,"A-B-D-E-D-C-A")
	replay(ac+path("b",true)+end,"A-C-D-B-A")
	replay(ac+head_reverse("b",Vector2(-25,-14))+path("g")+end,"A-C-D-B-G-A")
	replay(start+path("g",true)+tail("b",Vector2(-25,-14))+path("c",true)+end,"A-G-B-D-C-A")
	replay(path("b_branch")+path("b_branch",true),"B side branch both ways")
	replay(path("c_branch")+path("c_branch",true),"C side branch both ways")
	replay(path("b_cross")+path("b_cross",true),"B-D crossover both ways")
	replay(path("ef")+path("f",true)+path("e"),"E-F-D-E northern loop")
	var backtrack := head_reverse("b",Vector2(-18,-5))
	while backtrack.size()>1 and backtrack[0].distance_to(Vector2(-25,-20))>0.8:
		backtrack.pop_front()
	replay(backtrack,"B reverse with S",-1.0)
	# Real mother sweeps probe each straight outer edge and every joint.
	var space: PhysicsDirectSpaceState3D = mother.get_world_3d().direct_space_state
	var center := Vector2(-0.5,-22.5)
	for i in outline.size():
		for fraction in [0.0,0.25,0.5,0.75]:
			var point := outline[i].lerp(outline[(i+1)%outline.size()],fraction)
			var direction := (point-center).normalized()
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = mother._body_shape
			query.collision_mask = 1
			var outside := point+direction*7
			query.transform = Transform3D(Basis.IDENTITY,Vector3(outside.x,0.35,outside.y))
			query.motion = Vector3(-direction.x*13,0,-direction.y*13)
			check(space.intersect_shape(query).is_empty(),"Perimeter probe starts outside")
			check(space.cast_motion(query)[0]<0.999,"Outer perimeter edge %d at %.2f" % [i,fraction])
	for key in ["b","c"]:
		var line: PackedVector2Array = terrain.get_meta("route_"+key)
		var length := 0.0
		for i in range(1,line.size()):
			length += line[i].distance_to(line[i-1])
		check(length>line[0].distance_to(line[-1])*1.3,key+" winds rather than running straight")
		print("CHANNEL ",key," length=",length," designed width=",terrain.get_meta("width_"+key))
		var sample := 0
		var desired := Vector2(-23,-22) if key=="b" else Vector2(18,-14)
		for i in range(1,line.size()-1):
			if line[i].distance_to(desired)<line[sample].distance_to(desired):
				sample = i
		var normal := Vector2(-(line[sample+1]-line[sample-1]).y,(line[sample+1]-line[sample-1]).x).normalized()
		var origin := Vector3(line[sample].x,0.12,line[sample].y)
		var hits: Array = []
		for direction in [-1,1]:
			hits.append(space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin+Vector3(normal.x,0,normal.y)*12*direction,1)))
		check(not hits[0].is_empty() and not hits[1].is_empty(),key+" has real shore banks")
		if not hits[0].is_empty() and not hits[1].is_empty():
			var width: float = hits[0].position.distance_to(hits[1].position)
			print("MEASURED_WIDTH ",key," ",width)
			check(width>3.3 if key=="b" else width>6.5,key+" fits the original mother")
	for group_name in ["Boundary","Banks","Islands","RootChannels","Roots","Logs"]:
		for body in terrain.get_node(group_name).get_children():
			if body is MeshInstance3D:
				check(body.find_children("*","CollisionObject3D",true,false).is_empty(),"Shallow floor stays visual only")
				continue
			check(body is StaticBody3D and body.collision_layer==1 and not body.find_children("*","CollisionShape3D",true,false).is_empty() and not body.find_children("*","MeshInstance3D",true,false).is_empty(),"Editable solid "+body.name)
	for log_name in ["D_WestFallenTrunk","D_NorthFallenTrunk","C_LoneSnag"]:
		var log_body: Node3D = terrain.get_node("Logs/"+log_name)
		mother.position = log_body.position+Vector3(6,0,0)
		mother.position.y = mother.home.y
		check(not mother._is_clear(0,Vector3(-12,0,0)),log_name+" blocks long swept motion")
	mother.reset_actor()
	for i in 60:
		mother.advance({"side":0,"turn":0.0,"forward":1.0},1.0/60)
	check(mother.position.z<0,"Original mother moves from A")
	mother.reset_actor()
	check(mother.position.is_equal_approx(Vector3(0,0.35,2.3)),"R spawn retained")
	print("COMPACT_TERRAIN_CHECK: ",checks," checks, ",failures," failures")
	scene.free()
	quit(1 if failures else 0)

func replay(points: Array,label: String,forward: float = 1.0) -> void:
	mother.reset_actor()
	mother.position = Vector3(points[0].x,mother.home.y,points[0].y)
	var ticks := 0
	var no_overlap := true
	for point in points.slice(1):
		var target := Vector3(point.x,mother.home.y,point.y)
		var count := 0
		while mother.position.distance_to(target)>0.50 and count<1200:
			var offset: Vector3 = (target-mother.position)*forward
			var error := angle_difference(mother.rotation.y,atan2(-offset.x,-offset.z))
			mother.advance({"side":0,"turn":clampf(-error*2.5,-1,1),"forward":forward if absf(error)<0.20 else 0.0},1.0/60)
			no_overlap = no_overlap and mother._is_clear(mother.rotation.y,Vector3.ZERO)
			count += 1
			ticks += 1
		check(count<1200,label+" target="+str(point)+" actual="+str(mother.position))
		if count>=1200:
			break
	check(no_overlap,label+" no overlaps")
	print("ROUTE ",label," simulated seconds=",ticks/60.0)
