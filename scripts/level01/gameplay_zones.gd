extends Node3D
## Adapts the existing mesh mother to semantic Areas, without changing her motion.
## Physics overlap lists settle after a few ticks, including after R/teleports.

signal zone_entered(zone_id: String, actor: Node3D)
signal zone_exited(zone_id: String, actor: Node3D)
signal current_zone_changed(previous_zone: String, next_zone: String)

@export_node_path("Node3D") var mother_path := NodePath("../MotherPlaceholder")
@export_node_path("CanvasLayer") var overlay_path := NodePath("../DebugOverlay")
@export_flags_3d_physics var probe_layer: int = 2
@export var debug_volumes: bool = false:
	set(value):
		debug_volumes = value
		if is_node_ready():
			for zone in _zones:
				zone.debug_visible = value

var current_zone: String = "NONE"
var entered_count: int = 0
var exited_count: int = 0
var transition_count: int = 0
var _zones: Array[Area3D] = []
var _active: Dictionary = {}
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
	return "current_zone: %s | overlaps: %s\nzone enters: %d | exits: %d | changes: %d" % [
		current_zone, ", ".join(ids), entered_count, exited_count, transition_count]
