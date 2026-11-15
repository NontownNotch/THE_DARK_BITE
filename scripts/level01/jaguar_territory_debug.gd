extends Node3D
## Read-only J01 overlay. Cyan = valid, orange = unavailable, A/G remain visible.

@export var debug_visible := true:
	set(value):
		debug_visible = value
		visible = value
@export var label_height := 3.0
var territory: Node3D


func refresh(map: Node3D) -> void:
	territory = map
	for child in get_children():
		child.free()
	for zone in map.zones:
		var area = map.semantic_zones.get_node(zone.semantic_zone_path)
		var shape: CollisionShape3D = area.get_node("CollisionShape3D")
		var color := Color(0.06, 0.65, 0.8) if map.report[zone.zone_id].ok or zone.zone_role == "LOW_INTEREST" else Color(1, 0.3, 0.06)
		var bounds := MeshInstance3D.new()
		bounds.mesh = shape.shape.get_debug_mesh()
		bounds.material_override = _material(color)
		add_child(bounds)
		bounds.global_transform = shape.global_transform
		var status: Dictionary = map.report[zone.zone_id]
		_label(zone.zone_id + "  " + zone.zone_role + "\n" + ("reachable" if status.ok else status.reason), area.global_position + Vector3.UP * label_height, color)
		var index := 0
		for anchor in status.anchors:
			var marker := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.22
			sphere.height = 0.44
			marker.mesh = sphere
			marker.material_override = _material(color if anchor.ok else Color.RED)
			add_child(marker)
			marker.global_position = anchor.position
			_label(zone.zone_id + ":" + anchor.kind, anchor.position + Vector3.UP * (0.8 + index * 0.4), color)
			index += 1
	for connection in map.connections:
		var line := MeshInstance3D.new()
		var mesh := ImmediateMesh.new()
		var points: PackedVector3Array = connection.points
		if connection.ok and points.size() > 1:
			mesh.surface_begin(Mesh.PRIMITIVE_LINES, _material(Color(0.1, 0.8, 1.0)))
			for i in range(1, points.size()):
				mesh.surface_add_vertex(to_local(points[i - 1] + Vector3.UP * 0.3))
				mesh.surface_add_vertex(to_local(points[i] + Vector3.UP * 0.3))
			mesh.surface_end()
		line.mesh = mesh
		add_child(line)
		if not connection.ok:
			var midpoint: Vector3 = (map.ground(map.get_zone(connection.from).travel_anchor) + map.ground(map.get_zone(connection.to).travel_anchor)) * 0.5
			_label(connection.from + "→" + connection.to + " BLOCKED\n" + connection.reason, midpoint + Vector3.UP * label_height, Color.ORANGE_RED)


func _label(value: String, point: Vector3, color: Color) -> void:
	var label := Label3D.new()
	label.text = value
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.font_size = 28
	label.modulate = color
	add_child(label)
	label.global_position = point


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.no_depth_test = true
	return material


func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F4:
		debug_visible = not debug_visible
		get_viewport().set_input_as_handled()
