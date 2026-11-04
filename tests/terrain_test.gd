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
	await continuous_bends()
	if "--bends-only" in OS.get_cmdline_user_args():
		print("CONTINUOUS_BENDS: ", checks, " checks, ", failures, " failures")
		scene.free()
		quit(1 if failures else 0)
		return
	await oblique_contact()
	await automatic_avoidance()
	contact_recovery()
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
			check(body is StaticBody3D and (body.collision_layer & 5)==5 and not body.find_children("*","CollisionShape3D",true,false).is_empty() and not body.find_children("*","MeshInstance3D",true,false).is_empty(),"Editable movement/sight solid "+body.name)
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

func automatic_avoidance() -> void:
	# Same mother controller/size, deterministic isolated physics at x=200.
	var fixture := Node3D.new()
	fixture.position.x = 200.0
	root.add_child(fixture)
	var actor = mother.duplicate()
	actor.position = Vector3(0, 0.35, 6)
	fixture.add_child(actor)
	for spec in [Vector4(0, 0, 4, 1.2), Vector4(0, -6, 4, 1.2)]:
		var wall := StaticBody3D.new()
		wall.position = Vector3(spec.x, 0.5, spec.y)
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(spec.z, 2, spec.w)
		wall.add_child(shape)
		fixture.add_child(wall)
	await physics_frame
	await physics_frame
	for spawn_z in [6.0, 2.1]:
		actor.reset_actor()
		actor.position.z = spawn_z
		var first_avoid := NAN
		var overlaps := false
		var stalled := 0
		var longest_stall := 0
		for frame in 720:
			var before: Vector3 = actor.position
			actor.advance({"side":0,"turn":0.0,"forward":1.0}, 1.0/60)
			overlaps = overlaps or not actor._is_clear(actor.rotation.y, Vector3.ZERO)
			if actor.motion_state == actor.Motion.AVOID and is_nan(first_avoid):
				first_avoid = before.z
			stalled = stalled+1 if actor.position.distance_to(before)<0.001 else 0
			longest_stall = maxi(longest_stall, stalled)
			if actor.position.z < -9:
				break
		check(actor.position.z < -9, "Held W automatically passes two obstacles from z="+str(spawn_z))
		check(not overlaps, "Automatic bypass never overlaps")
		check(longest_stall < 60, "Automatic bypass has no one-second stall")
		if spawn_z > 5:
			check(first_avoid > 2.5, "Avoidance begins before contact")
		print("AUTO_AVOID start=", spawn_z, " end=", actor.position, " first=", first_avoid, " stall=", longest_stall)
	# A previous detour must not become an automatic U-turn or veto a new choice.
	actor.reset_actor()
	actor.position.z = 3.3
	actor._avoid_goal = 0.0
	actor._avoid_heading = PI
	var worst_heading := 0.0
	for frame in 120:
		actor.advance({"side":0,"turn":0.0,"forward":1.0}, 1.0/60)
		worst_heading = maxf(worst_heading, absf(angle_difference(0.0, actor.rotation.y)))
	check(worst_heading < PI*0.5, "Stale bypass cannot cause automatic U-turn")
	for turn in [-1.0, 1.0, -0.25, 0.25]:
		actor.reset_actor()
		actor.position.z = 3.3
		actor._avoid_goal = 0.0
		actor._avoid_heading = signf(turn)*PI*0.5 # Old detour opposes new intent.
		var overlaps := false
		for frame in 60:
			actor.advance({"side":int(signf(turn)),"turn":turn,"forward":1.0}, 1.0/60)
			overlaps = overlaps or not actor._is_clear(actor.rotation.y, Vector3.ZERO)
		check(actor.position.x*turn > 0.25 and actor.rotation.y*turn < 0, "New continuous turn overrides old bypass: "+str(turn))
		check(not overlaps, "Chosen turn preserves collision safety")
	for side in [-1, 1]:
		actor.reset_actor()
		actor.position.z = 3.3
		actor._avoid_goal = -side*0.8
		actor._avoid_heading = -side*PI*0.5
		actor.set_branch_context(true, 0.8, -0.8)
		for frame in 90:
			actor.advance({"side":side,"turn":float(side),"forward":1.0}, 1.0/60)
		check(actor.position.x*side > 0.5, "Confirmed branch follows new choice: "+str(side))
	# A real three-sided dead end must still refuse forward, with S available.
	for wall_x in [-2.0, 2.0]:
		var wall := StaticBody3D.new()
		wall.position = Vector3(wall_x, 0.5, 4)
		var shape := CollisionShape3D.new()
		shape.shape = BoxShape3D.new()
		shape.shape.size = Vector3(0.8, 2, 9)
		wall.add_child(shape)
		fixture.add_child(wall)
	await physics_frame
	await physics_frame
	# A rotated box touches the front wall with one corner; a short retreat fits,
	# but the full look-ahead fan cannot fit between these side walls.
	for side in [-1.0, 1.0]:
		actor.reset_actor()
		actor.rotation.y = side*0.32
		actor.position.z = 0.6 + 1.4*cos(0.32) + 0.8*sin(0.32) + 0.011
		var before: Vector3 = actor.position
		var start_yaw: float = actor.rotation.y
		var overlaps := false
		var path_length := 0.0
		for frame in 45:
			var previous: Vector3 = actor.position
			actor.advance({"side":int(-side),"turn":-side,"forward":1.0}, 1.0/60)
			path_length += actor.position.distance_to(previous)
			overlaps = overlaps or not actor._is_clear(actor.rotation.y, Vector3.ZERO)
		check((actor.rotation.y-start_yaw)*side > 0.15, "Pinned box corner can gain turning clearance: "+str(side))
		check(path_length>0.03 and not overlaps, "Corner release moves safely without teleport/overlap")
		print("CORNER side=", side, " start=", before, " end=", actor.position, " yaw=", actor.rotation.y)
	actor.reset_actor()
	for frame in 300:
		actor.advance({"side":0,"turn":0.0,"forward":1.0}, 1.0/60)
	check(actor.position.z > 2 and absf(actor.position.x)<1.2, "Dead end remains contained")
	check(actor.motion_state == actor.Motion.BLOCKED and actor._is_clear(actor.rotation.y, Vector3.ZERO), "Dead end refuses without overlap")
	var stopped: Vector3 = actor.position
	for frame in 60:
		actor.advance({"side":0,"turn":0.0,"forward":-1.0}, 1.0/60)
	check(actor.position.z > stopped.z+1, "S leaves the dead end")
	fixture.free()

func continuous_bends() -> void:
	# A full-size body must follow successive bends beyond its initial heading fan.
	for side in [-1.0, 1.0]:
		for reverse_bend in [false, true]:
			await continuous_bend_case(side, reverse_bend)

func continuous_bend_case(side: float, reverse_bend: bool) -> void:
	var fixture := Node3D.new()
	fixture.position.x = 300.0
	root.add_child(fixture)
	for radius in [6.0, 10.0]:
		for segment in range(-2, 26 if reverse_bend else 22):
			var a := deg_to_rad(float(segment)*10.0)
			var b := a + deg_to_rad(10.0)
			var start := Vector3(side*radius*cos(a), 0.5, -radius*sin(a))
			var end := Vector3(side*radius*cos(b), 0.5, -radius*sin(b))
			if reverse_bend and segment >= 12:
				# Join a 120-degree bend to an opposite 120-degree bend.
				var center := Vector3(-side*8.0, 0.0, -8.0*sqrt(3.0))
				a = deg_to_rad(60.0 + float(segment-12)*10.0)
				b = a + deg_to_rad(10.0)
				var opposite_radius: float = 16.0-radius
				start = center + Vector3(side*opposite_radius*cos(a), 0.5, opposite_radius*sin(a))
				end = center + Vector3(side*opposite_radius*cos(b), 0.5, opposite_radius*sin(b))
			var wall := StaticBody3D.new()
			wall.position = (start+end)*0.5
			wall.rotation.y = atan2(-(end.x-start.x), -(end.z-start.z))
			var collision := CollisionShape3D.new()
			collision.shape = BoxShape3D.new()
			collision.shape.size = Vector3(0.3, 2.0, start.distance_to(end)+0.04)
			wall.add_child(collision)
			fixture.add_child(wall)
	var actor = mother.duplicate()
	actor.position = Vector3(side*8.0, 0.35, 0.0)
	fixture.add_child(actor)
	await physics_frame
	await physics_frame
	var yaw_total := 0.0
	var max_turn := 0.0
	var overlaps := false
	var stall := 0
	var longest_stall := 0
	for frame in 1800:
		var before: Vector3 = actor.position
		var yaw: float = actor.rotation.y
		actor.advance({"side":0, "turn":0.0, "forward":1.0}, 1.0/60.0)
		yaw_total += angle_difference(yaw, actor.rotation.y)
		max_turn = maxf(max_turn, yaw_total*side)
		overlaps = overlaps or not actor._is_clear(actor.rotation.y, Vector3.ZERO)
		stall = stall+1 if actor.position.distance_to(before)<0.001 else 0
		longest_stall = maxi(longest_stall, stall)
		if actor.position.x*side < -14.0 and actor.position.z < -15.5 if reverse_bend else yaw_total*side > PI and actor.position.x*side < -6.0:
			break
	var finished: bool = actor.position.x*side < -14.0 and actor.position.z < -15.5 and max_turn > 1.5 and max_turn-yaw_total*side > 1.0 if reverse_bend else yaw_total*side > PI and actor.position.x*side < -6.0
	check(finished, "Held W follows continuous bends: side=%s reverse=%s" % [side, reverse_bend])
	check(not overlaps and longest_stall < 60, "Continuous bends stay clear without one-second stall: "+str(side))
	var stopped: Vector3 = actor.position
	actor.advance({"side":0, "turn":0.0, "forward":0.0}, 1.0/60.0)
	check(actor.position == stopped, "Releasing W stops continuous avoidance")
	print("CONTINUOUS_BEND side=", side, " reverse=", reverse_bend, " end=", actor.position, " yaw=", yaw_total, " stall=", longest_stall)
	fixture.free()

func oblique_contact() -> void:
	var fixture := Node3D.new()
	fixture.position.x = 250
	root.add_child(fixture)
	var actor = mother.duplicate()
	actor.position = Vector3(0, 0.35, 5)
	fixture.add_child(actor)
	var wall := StaticBody3D.new()
	var collision := CollisionShape3D.new()
	collision.shape = BoxShape3D.new()
	collision.shape.size = Vector3(3.2, 2, 0.4)
	wall.add_child(collision)
	fixture.add_child(wall)
	for wall_x in [-3.5, 3.5]:
		var bank := StaticBody3D.new()
		bank.position = Vector3(wall_x, 0, 4)
		var bank_shape := CollisionShape3D.new()
		bank_shape.shape = BoxShape3D.new()
		bank_shape.shape.size = Vector3(0.4, 2, 20)
		bank.add_child(bank_shape)
		fixture.add_child(bank)
	for angle in [-0.25, 0.25, -0.6, 0.6]:
		wall.rotation.y = angle
		await physics_frame
		await physics_frame
		actor.reset_actor()
		# Full-size box starts just clear, with its leading corner near the slope.
		actor.position.z = (0.2+0.8*absf(sin(angle))+1.4*cos(angle)+0.011)/cos(angle)
		var start: Vector3 = actor.position
		var worst_stall := 0
		var stall := 0
		var overlaps := false
		for frame in 240:
			var previous: Vector3 = actor.position
			actor.advance({"side":0,"turn":0.0,"forward":1.0}, 1.0/60)
			stall = stall+1 if actor.position.distance_to(previous)<0.001 else 0
			worst_stall = maxi(worst_stall, stall)
			overlaps = overlaps or not actor._is_clear(actor.rotation.y, Vector3.ZERO)
		check(worst_stall < 60, "Held W does not pin on oblique wall: "+str(angle))
		check(actor.position.distance_to(start)>1 and not overlaps, "Oblique contact moves without overlap")
		print("OBLIQUE angle=", angle, " end=", actor.position, " stall=", worst_stall, " clear=", actor._is_clear(actor.rotation.y, Vector3.ZERO), " yaw=", actor.rotation.y)
	fixture.free()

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

func contact_recovery() -> void:
	# Independent water-side starts for exposed roots/logs.
	var avoidance: float = mother.avoidance_angle
	mother.avoidance_angle = 0.0 # A narrow approach with no safe alternate heading.
	for group_name in ["Roots", "Logs"]:
		for body in terrain.get_node(group_name).get_children():
			if body.name in ["B_RootFan1", "B_RootFan2"]:
				continue # Bank-adjacent fans: covered by traversal and the solid audit below.
			var found := false
			for i in 16:
				var direction := Vector3(sin(TAU*i/16), 0, cos(TAU*i/16))
				var start: Vector3 = body.global_position - direction*8.0
				start.y = mother.home.y
				mother.global_position = start
				var yaw := atan2(-direction.x, -direction.z)
				mother.rotation.y = yaw
				if not mother._is_clear(yaw, Vector3.ZERO):
					continue
				var ray := PhysicsRayQueryParameters3D.create(start, start+direction*8.0, 1)
				var hit: Dictionary = mother.get_world_3d().direct_space_state.intersect_ray(ray)
				if hit.is_empty() or hit.collider != body or mother._is_clear(yaw, direction*8.0):
					continue
				var low := 0.0
				var high := 8.0
				for step in 16:
					var mid := (low+high)*0.5
					if mother._is_clear(yaw, direction*mid):
						low = mid
					else:
						high = mid
				if low < 0.5:
					continue
				mother.global_position = start+direction*(low-0.3)
				var near: Vector3 = mother.position
				mother.advance({"side":0,"turn":0.0,"forward":1.0}, 1.0/30)
				check(mother.position.distance_to(near)>0.05, str(body.get_path())+" consumes safe near-wall travel")
				check(not mother._is_clear(yaw, direction*6), body.name+" rejects the unswept straight long step")
				mother.advance({"side":0,"turn":0.0,"forward":1.0}, 2.0)
				# A valid swept slide may progress around the log; longitudinal
				# distance alone no longer distinguishes sliding from penetration.
				check(mother._is_clear(mother.rotation.y, Vector3.ZERO), body.name+" long swept contact remains outside solids")
				for frame in 60:
					mother.advance({"side":0,"turn":0.0,"forward":1.0}, 1.0/30)
					check(mother._is_clear(mother.rotation.y, Vector3.ZERO), body.name+" sustained contact no overlap")
				var stopped: Vector3 = mother.position
				mother.advance({"side":0,"turn":0.0,"forward":-1.0}, 0.1)
				check((mother.position-stopped).dot(direction)<-0.2, body.name+" S exits contact")
				print("CONTACT ", body.get_path(), " approach=", near, " stop=", stopped)
				found = true
				break
			check(found, body.name+" has a water-side contact fixture")
	mother.avoidance_angle = avoidance
	mother.reset_actor()
