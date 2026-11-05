extends Node3D
## Adapts the existing mesh mother to semantic Areas, without changing her motion.
## Physics overlap lists settle after a few ticks, including after R/teleports.

signal zone_entered(zone_id: String, actor: Node3D)
signal zone_exited(zone_id: String, actor: Node3D)
signal current_zone_changed(previous_zone: String, next_zone: String)

@export_node_path("Node3D") var mother_path := NodePath("../MotherPlaceholder")
@export_node_path("CanvasLayer") var overlay_path := NodePath("../DebugOverlay")
@export_node_path("Node3D") var terrain_path := NodePath("../TerrainRoot")
## Layer 1: movement solids; layer 2: semantic probe; layer 3: sight occluders.
@export_flags_3d_physics var occluder_mask: int = 4
@export_flags_3d_physics var probe_layer: int = 2
@export var debug_volumes: bool = false:
	set(value):
		debug_volumes = value
		if is_node_ready():
			for zone in _zones:
				zone.debug_visible = value
			_update_occluder_debug()

var current_zone: String = "NONE"
var entered_count: int = 0
var exited_count: int = 0
var transition_count: int = 0
var _zones: Array[Area3D] = []
var _active: Dictionary = {}
var _occluder_debug: Array[MeshInstance3D] = []
@onready var _mother := get_node(mother_path) as Node3D
@onready var _overlay := get_node_or_null(overlay_path) as CanvasLayer
@onready var _probe: Area3D = $MotherProbe


func _ready() -> void:
	# Main advances the mother at default priority 0; follow after that update.
	process_physics_priority = 10
	_probe.collision_layer = probe_layer
	_probe.global_transform = _mother.global_transform
	for child in get_children():
		if child is Area3D and child != _probe:
			_zones.append(child)
			if debug_volumes:
				child.debug_visible = true
	if debug_volumes:
		_update_occluder_debug()


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(_mother):
		return
	_probe.collision_layer = probe_layer
	_probe.global_transform = _mother.global_transform
	var overlaps: Dictionary = {}
	for zone in _zones:
		# Exact probe identity: other Areas/bodies, even on the same layer, cannot enter.
		if zone.overlaps_area(_probe):
			overlaps[zone.zone_id] = zone
	var previous := current_zone
	var next_zone := "NONE"
	var best_priority := -2147483648
	for id: String in overlaps:
		var priority: int = overlaps[id].zone_priority
		if priority > best_priority or (priority == best_priority and id < next_zone):
			next_zone = id
			best_priority = priority
	current_zone = next_zone
	var old := _active
	_active = overlaps
	# Commit the complete overlap set first; observers always read one settled state.
	for id: String in old:
		if not overlaps.has(id):
			exited_count += 1
			zone_exited.emit(id, _mother)
	for id: String in overlaps:
		if not old.has(id):
			entered_count += 1
			zone_entered.emit(id, _mother)
	if previous != current_zone:
		transition_count += 1
		current_zone_changed.emit(previous, current_zone)


func _process(_delta: float) -> void:
	$ZoneDebug.visible = is_instance_valid(_overlay) and _overlay.visible
	$ZoneDebug/Status.text = debug_text()


func debug_text() -> String:
	var ids := _active.keys()
	ids.sort()
	var context := get_exposure_at(_mother.global_position)
	return ("current_zone: %s | overlaps: %s | enters/exits/changes: %d/%d/%d\n"
		+ "environment: %s | cover x%.2f | noise x%.2f (C: fast-swim risk)\n"
		+ "F3: cover cyan / exposure orange / occluders yellow [mask %d] | %s") % [
		current_zone, ", ".join(ids), entered_count, exited_count, transition_count,
		context.zone_id, context.cover_multiplier, context.noise_multiplier, occluder_mask,
		"ON" if debug_volumes else "OFF"]


func get_exposure_at(world_position: Vector3) -> Dictionary:
	# Point query, independent of the mother/probe and physics overlap latency.
	# Multipliers affect future evidence accumulation, never grant invisibility.
	var best: Area3D = null
	for zone in _zones:
		if not zone.contains_point(world_position):
			continue
		if best == null or zone.zone_priority > best.zone_priority or (
			zone.zone_priority == best.zone_priority and zone.zone_id < best.zone_id):
			best = zone
	return {
		"zone_id": best.zone_id if best != null else "NONE",
		"haptic_environment": best.haptic_environment if best != null else "OpenWater",
		"cover_multiplier": clampf(best.cover_multiplier, 0.05, 2.0) if best != null else 1.0,
		"noise_multiplier": clampf(best.noise_multiplier, 0.05, 2.0) if best != null else 1.0,
		"occluder_mask": occluder_mask,
	}


func _input(event: InputEvent) -> void:
	if OS.is_debug_build() and event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_F3:
			debug_volumes = not debug_volumes
			get_viewport().set_input_as_handled()


func _update_occluder_debug() -> void:
	if debug_volumes and _occluder_debug.is_empty() and OS.is_debug_build():
		var terrain := get_node_or_null(terrain_path)
		if terrain == null:
			return
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color(1.0, 0.8, 0.1)
		for shape in terrain.find_children("*", "CollisionShape3D", true, false):
			var body := shape.get_parent() as StaticBody3D
			if body == null or not (body.collision_layer & occluder_mask) or shape.shape == null:
				continue
			var mesh := MeshInstance3D.new()
			mesh.name = "OccluderDebug_VisualOnly"
			mesh.mesh = shape.shape.get_debug_mesh()
			mesh.material_override = material
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shape.add_child(mesh)
			_occluder_debug.append(mesh)
	for mesh in _occluder_debug:
		mesh.visible = debug_volumes and OS.is_debug_build()
