extends Node
## Debug-only test starts; normal gameplay never teleports to a waypoint.

var _routes: Node3D
var _mother: Node3D
var _game: Node3D
var _zones: Node3D
var _line := MeshInstance3D.new()
var _target := Label3D.new()
var _status := Label.new()
var _panel := CanvasLayer.new()
var _last: Dictionary = {}
var _closure: int = 0
var _preview: bool = false
var _guard_preview := false
var round_root: Node3D

func _ready() -> void:
	_routes = get_parent()
	_mother = _routes.get_parent()
	_game = round_root if round_root != null else _mother.get_parent()
	_zones = _game.get_node("GameplayZones")
	_guard_preview = _game.has_method("juvenile_positions")
	_routes.add_child(_line)
	_routes.add_child(_target)
	_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_target.no_depth_test = true
	_target.font_size = 32
	_panel.layer = 11
	add_child(_panel)
	_panel.add_child(_status)
	_status.position = Vector2(16,180)
	_status.add_theme_color_override("font_shadow_color", Color.BLACK)
	_status.add_theme_constant_override("shadow_offset_x", 2)
	_status.add_theme_constant_override("shadow_offset_y", 2)

func _process(_delta: float) -> void:
	var enabled: bool = OS.is_debug_build() and _zones.debug_volumes
	var overlay := _zones.get_node_or_null(_zones.overlay_path) as CanvasLayer
	_panel.visible = enabled and (overlay == null or overlay.visible)
	_line.visible = enabled
	if not enabled:
		_target.hide()
		return
	if _last != _routes.last_result:
		_last = _routes.last_result.duplicate()
		_draw()
	var points: PackedVector3Array = _last.get("points", PackedVector3Array())
	var next: int = mini(_mother._return_index, points.size()-1) if _mother.returning and not _preview else points.size()-1
	_target.visible = _panel.visible and next >= 0
	_target.text = "target %d/%d" % [next+1, points.size()]
	if next >= 0:
		_target.global_position = points[next] + Vector3.UP*1.5
	var mother_routes := "4–7: preview routes to juveniles" if _guard_preview else "4:D  5:E  6:F(water)  7:G -> A (test start)"
	_status.text = ("S04 | %s | 8:F->D jaguar  9:D->F\n"
		+ "0: normal / close B+G exit / close C / isolate A | closures: %s\nreturn_path_ok=%s | %s\n%s | waypoint %d/%d") % [
		mother_routes, str(_routes.disabled_routes), str(_last.get("ok",false)), _last.get("reason","idle"),
		_mother.return_path_reason, next+1, points.size()]
	if _guard_preview and overlay != null:
		var main_panel := overlay.get_node("StatusPanel") as Control
		_status.position.y = main_panel.position.y + main_panel.size.y if overlay.visible else 180.0

func _draw() -> void:
	var mesh := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.albedo_color = Color(0.1,0.8,1.0) if _last.get("ok",false) else Color(1.0,0.25,0.05)
	var points: PackedVector3Array = _last.get("points", PackedVector3Array())
	if points.size() > 1:
		mesh.surface_begin(Mesh.PRIMITIVE_LINES, material)
		for i in range(1, points.size()):
			mesh.surface_add_vertex(points[i-1]+Vector3.UP)
			mesh.surface_add_vertex(points[i]+Vector3.UP)
		mesh.surface_end()
	_line.mesh = mesh

func _input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not _zones.debug_volumes or not event is InputEventKey:
		return
	if not event.pressed or event.echo:
		return
	if event.keycode == KEY_0:
		_closure = (_closure+1)%4
		_routes.disabled_routes = [[], ["b","home_g"], ["c"], ["home_west","home_east","home_g"]][_closure]
		if _mother.returning:
			_preview = false
			_mother._request_return_path()
	elif event.keycode in [KEY_4,KEY_5,KEY_6,KEY_7]:
		var zone: String = {KEY_4:"D", KEY_5:"E", KEY_6:"F", KEY_7:"G"}[event.keycode]
		if _guard_preview:
			_preview_to_juveniles(_routes.anchor(zone))
		else:
			_preview = false
			_game.reset_loop()
			_game.director.start_level()
			_game.director.finish_learning(true)
			_mother.global_position = _routes.anchor(zone)
			_mother.rotation.y = 0.0
			_game.state = _game.State.RETURN
			_mother.begin_return(_game.offspring, _game.return_home_radius)
	elif event.keycode in [KEY_8,KEY_9]:
		_preview = true
		var from := "F" if event.keycode == KEY_8 else "D"
		var to := "D" if from == "F" else "F"
		_routes.request_path(_routes.anchor(from,"jaguar"), _routes.anchor(to,"jaguar"), "jaguar")
	else:
		return
	get_viewport().set_input_as_handled()

func _preview_to_juveniles(from: Vector3) -> void:
	var juveniles: PackedVector3Array = _game.juvenile_positions()
	if juveniles.is_empty():
		return
	var target := Vector3.ZERO
	for point in juveniles:
		target += point
	target /= juveniles.size()
	target.y = from.y
	_preview = true
	_routes.request_path(from, target, "mother")
