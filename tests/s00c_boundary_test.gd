extends SceneTree
## S00C geometry QA. Enemy-sized probes do not certify the legacy enemy AI.
var checks := 0
var failures := 0
var worst_slide_contact := 0.0
var space: PhysicsDirectSpaceState3D
var terrain: Node3D
var rim_exclusions: Array[RID] = []
var outline: PackedVector2Array
const CENTER := Vector2(-0.5,-22.5)
const HEIGHTS := [-1.4,0.35,2.5,5.8]

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures<=8:
			push_error(label)

func query(shape: Shape3D, p: Vector3, motion: Vector3, yaw := 0.0) -> PhysicsShapeQueryParameters3D:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.collision_mask = 1
	q.exclude = rim_exclusions
	q.transform = Transform3D(Basis(Vector3.UP,yaw),p)
	q.motion = motion
	return q

func sample(p: Vector2, label: String, shapes: Array) -> void:
	var outward := (p-CENTER).normalized()
	for height in HEIGHTS:
		for shape in shapes:
			for yaw in [0.0,0.7,1.5]:
				var q := query(shape,Vector3(p.x-outward.x*6,height,p.y-outward.y*6),Vector3(outward.x*12,0,outward.y*12),yaw)
				check(space.intersect_shape(q,1).is_empty(),label+" inner start is clear")
				check(space.cast_motion(q)[0]<0.999,label+" outward high speed blocked y="+str(height))
		# Thin rays expose seams that a wide body could bridge.
		var ray := PhysicsRayQueryParameters3D.create(Vector3(p.x-outward.x*4,height,p.y-outward.y*4),Vector3(p.x+outward.x*2,height,p.y+outward.y*2),1,rim_exclusions)
		var hit := space.intersect_ray(ray)
		check(not hit.is_empty(),label+" continuous visible wall")

func slide(p: Vector2, shape: Shape3D) -> void:
	var outward := (p-CENTER).normalized()
	var tangent := Vector2(-outward.y,outward.x)
	for direction in [-1,1]:
		var body := CharacterBody3D.new()
		body.collision_layer = 0
		body.collision_mask = 1
		var solid := CollisionShape3D.new()
		solid.shape = shape
		body.add_child(solid)
		root.add_child(body)
		for obstacle in terrain.find_children("*","StaticBody3D",true,false):
			if rim_exclusions.has(obstacle.get_rid()):
				body.add_collision_exception_with(obstacle)
		body.position = Vector3(p.x-outward.x*5,5.8,p.y-outward.y*5)
		for tick in 120:
			var motion := Vector3(outward.x+tangent.x*direction*0.3,0,outward.y+tangent.y*direction*0.3)*0.12
			var collision := body.move_and_collide(motion)
			if collision:
				body.move_and_collide(collision.get_remainder().slide(collision.get_normal()))
			var pos := body.position
			var contact := space.collide_shape(query(shape,pos,Vector3.ZERO),16)
			for i in range(0,contact.size(),2):
				worst_slide_contact = maxf(worst_slide_contact,contact[i].distance_to(contact[i+1]))
			check(Geometry2D.is_point_in_polygon(Vector2(pos.x,pos.z),outline),"High bank diagonal slide remains enclosed")
			# Native motion has a 0.001 safe margin; permit that plus solver precision.
			check(worst_slide_contact<0.002,"Native slide contact depth <0.002 including safe margin")
		body.free()

func visible_solids() -> void:
	var addition := terrain.get_node("Dressing/S00C")
	for body in addition.find_children("*","StaticBody3D",true,false):
		check(body.collision_layer==1,"Terrain obstacle layer "+str(body.name))
		var shape: Shape3D = body.get_node("Solid").shape
		var surface: MeshInstance3D = body.get_node("VisibleSolid")
		check(surface.transform==Transform3D.IDENTITY and body.get_node("Solid").transform==Transform3D.IDENTITY,"No visual/collision offset")
		if shape is ConvexPolygonShape3D:
			check(surface.mesh.surface_get_primitive_type(0)==Mesh.PRIMITIVE_TRIANGLES,"Filled faces, not debug lines")
			var vertices: PackedVector3Array = surface.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for vertex in shape.points:
				check(vertices.has(vertex),"Every collision vertex represented visibly")
		elif shape is CylinderShape3D:
			check(is_equal_approx(surface.mesh.height,shape.height) and is_equal_approx(surface.mesh.bottom_radius,shape.radius),"Trunk/root physical dimensions match")
	check(addition.get_node("DistantForest_VisualOnly").find_children("*","CollisionObject3D",true,false).is_empty(),"Distant forest has no invisible barrier")
	check(terrain.find_children("*","NavigationRegion3D",true,false).is_empty(),"No premature navigation")

func shore_joints() -> void:
	var edges := {}
	for body in terrain.find_children("Shore_*","StaticBody3D",true,false):
		for solid in body.find_children("*","CollisionShape3D",true,false):
			var points := PackedVector2Array()
			for p in solid.shape.points:
				var world: Vector3 = solid.global_transform*p
				points.append(Vector2(world.x,world.z))
			var poly := Geometry2D.convex_hull(points)
			for i in range(poly.size()-1):
				var a := poly[i].snapped(Vector2(0.001,0.001))
				var b := poly[i+1].snapped(Vector2(0.001,0.001))
				var key := str(a)+str(b) if a.x<b.x or (a.x==b.x and a.y<b.y) else str(b)+str(a)
				if not edges.has(key):
					edges[key] = {"a":a,"b":b,"bodies":[]}
				if not body in edges[key].bodies:
					edges[key].bodies.append(body)
	var probe := SphereShape3D.new()
	probe.radius = 0.002
	var shared := 0
	for edge in edges.values():
		if edge.bodies.size()<2:
			continue
		shared += 1
		for fraction in [0.0,0.25,0.5,0.75,1.0]:
			var p: Vector2 = edge.a.lerp(edge.b,fraction)
			for height in [-0.5,0.12]:
				check(not space.intersect_shape(query(probe,Vector3(p.x,height,p.y),Vector3.ZERO),1).is_empty(),"Original shared shore seam closed "+str(p))
	check(shared>100,"Shared shore seam audit is nonempty")
	print("ORIGINAL_SHORE_SEAMS ",shared," shared edges; 5 points x 2 heights; 0.002 radius probe")

func camera_visibility(camera: Camera3D) -> void:
	# Static geometry line-of-sight samples; translucent crowns intentionally excluded.
	var triangles: Array = []
	for surface in terrain.find_children("*","MeshInstance3D",true,false):
		var m: Material = surface.material_override
		if m is StandardMaterial3D and m.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:
			continue
		var faces: PackedVector3Array = surface.mesh.get_faces()
		for i in range(0,faces.size(),3):
			triangles.append([surface.global_transform*faces[i],surface.global_transform*faces[i+1],surface.global_transform*faces[i+2]])
	for spec in [[Vector3(-25,9,-7),[Vector2(-25.675,-17),Vector2(-25,-20),Vector2(-20,-24)]],[Vector3(-1,13,-19),[Vector2(-1,-32),Vector2(-6,-32),Vector2(5,-32)]]]:
		for p in spec[1]:
			var target := Vector3(p.x,0.5,p.y)
			var blocked := false
			for tri in triangles:
				if Geometry3D.segment_intersects_triangle(spec[0],target,tri[0],tri[1],tri[2])!=null:
					blocked = true
					break
			check(not blocked,"B/D inspection camera sees body sample "+str(p))
	print("CAMERA B/D six static center samples; original camera retained at ",camera.position)

func run() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("InputGateway").pose.port = 0
	root.add_child(scene)
	scene.set_physics_process(false)
	await physics_frame
	await physics_frame
	terrain = scene.get_node("TerrainRoot")
	outline = terrain.get_meta("outline")
	space = terrain.get_world_3d().direct_space_state
	for body in terrain.find_children("*","StaticBody3D",true,false):
		if body.get_parent()!=terrain.get_node("Dressing/S00C/Escarpment"):
			rim_exclusions.append(body.get_rid())
	var mother = scene.get_node("MotherPlaceholder")
	var enemy := BoxShape3D.new()
	enemy.size = scene.get_node("EnemyPlaceholder").mesh.get_aabb().size
	var shapes := [mother._body_shape,enemy]
	visible_solids()
	var seam_samples := 0
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var count := ceili(a.distance_to(b)/0.2)
		for j in count:
			sample(a.lerp(b,float(j)/count),"Rim %d sample %d" % [i,j],shapes)
		for offset in [-0.03,0.0,0.03]:
			sample(a+(b-a).normalized()*offset,"Joint %d offset %.2f" % [i,offset],shapes)
			seam_samples += 1
	print("PERIMETER edges=",outline.size()," max sample step=0.2 joints=",seam_samples," heights=",HEIGHTS," shapes=mother1.6x0.55x2.8/enemy1x0.65x1.2 yaw=0/0.7/1.5")
	for i in 8:
		var d := Vector2(sin(i*PI/4),-cos(i*PI/4))
		var point := CENTER
		while Geometry2D.is_point_in_polygon(point+d*0.05,outline):
			point += d*0.05
		sample(point,"Compass "+str(i),shapes)
		slide(point,mother._body_shape)
		print("COMPASS ",i," N/NE/E/SE/S/SW/W/NW rim=",point," sweep/slide checked")
	# Real mother navigation, including local avoidance, at 120 units/s test speed.
	rim_exclusions.clear()
	shore_joints()
	camera_visibility(scene.get_node("MainCamera"))
	for p in [Vector2(-10,-47),Vector2(20,-44),Vector2(34,-19),Vector2(22,-7),Vector2(0,2.3),Vector2(-27,0),Vector2(-34,-5),Vector2(-25,-20)]:
		mother.reset_actor()
		mother.position = Vector3(p.x,0.35,p.y)
		var d: Vector2 = (p-CENTER).normalized()
		mother.rotation.y = atan2(-d.x,-d.y)
		check(mother._is_clear(mother.rotation.y,Vector3.ZERO),"Water impact starts clear "+str(p))
		mother.move_speed = 120.0
		for tick in 180:
			mother.advance({"side":0,"turn":0.0,"forward":1.0},1.0/60)
			check(Geometry2D.is_point_in_polygon(Vector2(mother.position.x,mother.position.z),outline),"Real mother cannot exit "+str(p))
			check(mother._is_clear(mother.rotation.y,Vector3.ZERO),"Real mother no overlap "+str(p))
		print("WATER_IMPACT ",p," end=",mother.position)
	print("S00C_BOUNDARY_CHECK: ",checks," checks, ",failures," failures; enemy AI/RETURN navigation UNVERIFIED")
	print("NATIVE_SLIDE max contact depth=",worst_slide_contact," tolerance=0.002 (0.001 safe margin + solver precision); never outside outline")
	scene.free()
	quit(1 if failures else 0)
