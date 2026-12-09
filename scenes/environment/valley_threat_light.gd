extends Node3D
## Fixed canopy gaps shared by the standalone and joined river.

const RECEIVER_LAYER := 1 << 14
const ENTER_PER_SECOND := 4.4
const LEAVE_PER_SECOND := 1.7
const BOUNDARY_HOLD_M := 1.5
const ThreatCoat := preload("res://scenes/environment/valley_threat_coat.gd")
const ThreatFilter := preload("res://scenes/environment/valley_threat_filter.gd")
const ForestFinish := preload("res://scenes/environment/valley_forest_finish.gd")
const THREAT_ORANGE := Color("#ff8737")
const ORANGE_LIGHT_GAIN := 1.45
const SPOT_ANGLE_PADDING_DEGREES := 7.0
const SPOT_ANGLE_ATTENUATION := 1.1
const FILTER_RADIUS_SCALE := 1.18
const WEAK_FILTER := 0.115
const STRONG_FILTER := 0.255
const FILTER_FADE_SECONDS := 3.0
const AREA_CROSSFADE_SECONDS := 5.0
const OPENING_SPOT_EXTRA_DEGREES := 9.0
const OPENING_SPOT_RANGE_SCALE := 1.35
const OPENING_FILTER_RADIUS_SCALE := 1.8

# Each entry places a fixed aim point in scene space, then sets horizontal throw,
# height above the aim point, cone half-angle, and full-strength energy.
const GUARD_AREAS := {
	"A": [Vector3(-0.5, 0.4, 3), Vector4(12, 8, 41, 3.6), ""],
	"B": [Vector3(-23, 0.4, -19), Vector4(13, 8, 39, 4.1), "RootChannelGap"],
	"C": [Vector3(20, 0.3, -15), Vector4(16, 15, 43, 5.8), "OpenWaterAfterglow"],
	"D": [Vector3(-1, 0.4, -32), Vector4(13, 8, 39, 4.0), "LogJunctionGap"],
	"E": [Vector3(-10, 0.6, -47), Vector4(14, 6, 37, 3.8), "ErodedBankGrazingSky"],
	"F": [Vector3(22, 0.7, -44), Vector4(14, 6, 37, 3.8), "JaguarBankGrazingSky"],
	"G": [Vector3(-27, 0.3, 0), Vector4(11, 8, 40, 3.6), ""],
	"WestBranch": [Vector3(-32, 0.4, -9), Vector4(12, 8, 38, 3.7), "RootChannelGap"],
	"EastBranch": [Vector3(34, 0.4, -16), Vector4(14, 8, 37, 3.8), "OpenWaterAfterglow"],
	"WestForest": [Vector3(-48, 1, -22), Vector4(17, 11, 42, 2.5), ""],
	"EastForest": [Vector3(48, 1, -22), Vector4(17, 11, 42, 2.5), ""],
	"LowerShore": [Vector3(6, 0.6, -53), Vector4(14, 7, 40, 2.6), "JaguarBankGrazingSky"],
}
const OPENING_AREAS := {
	"Whitewood": [Vector3(-1.5, 0.35, 12), Vector4(8, 6.5, 43, 3.4), "WhitewoodSunGap"],
	"Shoal": [Vector3(4.2, 0.65, 27.5), Vector4(11, 7, 40, 3.8), ""],
	"Refuge": [Vector3(-3.1, 0.4, 41), Vector4(10, 7, 39, 3.6), "RootPassHighLeaves"],
	"RootPass": [Vector3(-3.9, 0.4, 61), Vector4(12, 7, 39, 2.6), "RootPassHighLeaves"],
}

class Transition:
	var target := 0.0
	var duration := 0.0
	var _start := 0.0
	var _elapsed := 0.0

	func retarget(current: float, next: float, seconds: float) -> void:
		if next != target:
			_start = current
			target = next
			duration = seconds
			_elapsed = 0.0

	func advance(delta: float) -> float:
		if _elapsed < duration:
			_elapsed += delta
		if _elapsed >= duration:
			return target
		return lerpf(_start, target, smoothstep(0.0, duration, _elapsed))

	func clear() -> void:
		target = 0.0
		duration = 0.0

class AreaLight:
	var spot := SpotLight3D.new()
	var anchor: Vector2
	var is_opening := false
	var energy: float
	var strength := 0.0
	var light_fade := Transition.new()
	var filter_radius: float
	var filter_strength := 0.0
	var filter_fade := Transition.new()

class AnimalResponse:
	var area: AreaLight
	var coat := ThreatCoat.new()
	var strength := 0.0

var _guard: Node
var _toward_sun: Vector3
var _directed: Array[Dictionary] = []
var _areas: Array[AreaLight] = []
var _animals: Dictionary[int, AnimalResponse] = {}
var _filter := ThreatFilter.new()


func bind(guard: Node, opening: Node3D, sun: DirectionalLight3D, _zones: Node3D, daylight: Node3D) -> void:
	name = "ValleyThreatLight"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_guard = guard
	_toward_sun = sun.global_basis.z.slide(Vector3.UP).normalized()
	var stage := guard if opening == null else opening
	for light: Light3D in stage.find_children("*", "Light3D", true, false):
		light.light_cull_mask &= ~RECEIVER_LAYER
		light.shadow_caster_mask &= ~RECEIVER_LAYER
	var water: Node3D = guard.map.water_plane if opening == null else opening.get_node("Bay/Water/Surface")
	_filter.configure(water.global_position.y)
	add_child(_filter)
	_add_areas(GUARD_AREAS, daylight, daylight)
	if opening != null:
		var canopy := opening.get_node("WhitewoodShoalArt/Lighting")
		_add_areas(OPENING_AREAS, opening, canopy, true)
		var mouth: Node3D = opening.get_node("Downstream/GuardTerrainOrigin")
		var inlet := Vector3(mouth.global_position.x, mouth.global_position.y + 0.35, opening.downstream._seam_z - 2.0)
		_add_area("RiverMouth", inlet, Vector4(11, 6, 39, 2.6), null, true)
		var events = _guard.alarm.directed_events
		events.danger_changed.connect(func(_event): _read_directed())
		events.scope_changed.connect(_scope_changed)
		_read_directed()


func _add_areas(layout: Dictionary, space: Node3D, gaps: Node3D, is_opening := false) -> void:
	for label: String in layout:
		var placement: Array = layout[label]
		var gap := gaps.get_node(placement[2]) as Light3D if not placement[2].is_empty() else null
		_add_area(label, space.to_global(placement[0]), placement[1], gap, is_opening)


func _add_area(label: String, aim: Vector3, profile: Vector4, gap: Light3D, is_opening: bool) -> void:
	var area := AreaLight.new()
	area.anchor = Vector2(aim.x, aim.z)
	area.is_opening = is_opening
	area.energy = profile.w * ORANGE_LIGHT_GAIN
	area.filter_radius = profile.x * FILTER_RADIUS_SCALE + 1.5
	var spot := area.spot
	spot.name = "Warm" + label
	spot.light_color = THREAT_ORANGE
	spot.light_specular = 0.67
	spot.light_energy = 0.0
	spot.shadow_enabled = true
	spot.shadow_caster_mask = ForestFinish.FOREST_SHADOW_LAYER
	spot.shadow_bias = 0.035
	spot.shadow_normal_bias = 0.24
	spot.shadow_blur = 2.0
	spot.spot_angle = profile.z + SPOT_ANGLE_PADDING_DEGREES
	spot.spot_range = Vector2(profile.x, profile.y).length() * 2.25
	spot.spot_attenuation = 1.25
	spot.spot_angle_attenuation = SPOT_ANGLE_ATTENUATION
	if is_opening:
		spot.spot_angle += OPENING_SPOT_EXTRA_DEGREES
		spot.spot_range *= OPENING_SPOT_RANGE_SCALE
		area.filter_radius *= OPENING_FILTER_RADIUS_SCALE
	spot.hide()
	add_child(spot)
	var direction := _toward_sun
	if gap != null:
		var heading := gap.global_basis.z.slide(Vector3.UP).normalized()
		direction = direction.rotated(Vector3.UP, direction.signed_angle_to(heading, Vector3.UP) * 0.65)
	spot.global_position = aim + direction * profile.x + Vector3.UP * profile.y
	spot.look_at(aim)
	_areas.append(area)


func _scope_changed(keep_danger: bool) -> void:
	if not keep_danger:
		for response: AnimalResponse in _animals.values():
			response.coat.clear()
		_animals.clear()
	_read_directed()


func clear_opening_lighting() -> void:
	for area in _areas:
		area.strength = 0.0
		area.light_fade.clear()
		area.spot.light_energy = 0.0
		area.spot.hide()
		area.filter_strength = 0.0
		area.filter_fade.clear()
	_filter.hide()


func _read_directed() -> void:
	_directed = _guard.alarm.directed_events.active_dangers()


func _active_sources() -> Dictionary[int, Array]:
	var active: Dictionary[int, Array] = {}
	if not _guard.life.active or _guard._restart_pending:
		return active
	if _guard._is_directed():
		for event in _directed:
			if _present(event.threat) and _present(event.juvenile):
				active[event.threat.get_instance_id()] = [event.threat, event.kind]
	else:
		for source: Node3D in _guard.alarm.active_sources():
			active[source.get_instance_id()] = [source, _guard.alarm.species]
	return active


func _process(delta: float) -> void:
	var active := _active_sources()
	var occupied: Dictionary[AreaLight, float] = {}
	var crossing: Dictionary[AreaLight, bool] = {}
	for id: int in active:
		var actor: Node3D = active[id][0]
		if not _animals.has(id):
			var response := AnimalResponse.new()
			response.coat.bind(actor, active[id][1])
			_animals[id] = response
		var response := _animals[id]
		var point := Vector2(actor.global_position.x, actor.global_position.z)
		var previous := response.area
		response.area = _area_at(point, previous)
		if previous != null and previous != response.area:
			crossing[previous] = true
			crossing[response.area] = true
		var grade := STRONG_FILTER if _guard._alarm_quality(active[id][1]) == &"strong" else WEAK_FILTER
		occupied[response.area] = maxf(grade, occupied.get(response.area, 0.0))
	for id: int in _animals.keys():
		var response := _animals[id]
		var present := active.has(id)
		response.strength = _fade(response.strength, present, delta)
		response.coat.apply(response.strength)
		if not present:
			response.area = null
			if is_zero_approx(response.strength):
				response.coat.clear()
				_animals.erase(id)
	var filter_changed := false
	for area in _areas:
		var lit := occupied.has(area)
		var cross_seconds := AREA_CROSSFADE_SECONDS if crossing.has(area) else 0.0
		var filter_seconds := cross_seconds if cross_seconds > 0.0 else FILTER_FADE_SECONDS
		var light_seconds := filter_seconds if area.is_opening else cross_seconds
		area.light_fade.retarget(area.strength, float(lit), light_seconds)
		var strength := area.light_fade.advance(delta) if area.light_fade.duration > 0.0 else _fade(area.strength, lit, delta)
		if strength != area.strength:
			area.strength = strength
			var brightness := strength if area.is_opening else smoothstep(0.0, 1.0, strength)
			area.spot.light_energy = area.energy * brightness
			area.spot.visible = strength > 0.0
		area.filter_fade.retarget(area.filter_strength, occupied.get(area, 0.0), filter_seconds)
		var tint := area.filter_fade.advance(delta)
		filter_changed = filter_changed or tint != area.filter_strength
		area.filter_strength = tint
	if filter_changed:
		var regions := PackedVector4Array()
		for area in _areas:
			if area.filter_strength > 0.0:
				regions.append(Vector4(area.anchor.x, area.anchor.y, area.filter_radius, area.filter_strength))
		_filter.present(regions)


func _area_at(point: Vector2, current: AreaLight) -> AreaLight:
	var closest: AreaLight
	var distance_squared := INF
	for area in _areas:
		var candidate := point.distance_squared_to(area.anchor)
		if candidate < distance_squared:
			closest = area
			distance_squared = candidate
	if current != null and point.distance_to(current.anchor) <= sqrt(distance_squared) + BOUNDARY_HOLD_M:
		return current
	return closest


func _fade(strength: float, lit: bool, delta: float) -> float:
	return move_toward(strength, float(lit), delta * (ENTER_PER_SECOND if lit else LEAVE_PER_SECOND))


func _present(actor: Variant) -> bool:
	return is_instance_valid(actor) and actor.is_inside_tree() and not actor.is_queued_for_deletion()
