extends Node3D
## V01 dressing for the opening's live Bay and connected water.

@export var mud: ShaderMaterial
@export var whitewood: ShaderMaterial
var water: ShaderMaterial


func _ready() -> void:
	for mesh: MeshInstance3D in $ShoalAprons.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = mud

	get_parent().ready.connect(_dress_opening, CONNECT_ONE_SHOT)


func _dress_opening() -> void:
	var opening := get_parent()
	var props := opening.get_node("Bay/Props")
	_replace_wood(props.get_node("Whitewood"), $Whitewood)
	_replace_wood(props.get_node("WhitewoodFork"), $WhitewoodFork)
	for prop: Node in props.get_children():
		if prop is MeshInstance3D and String(prop.name).contains("Reed"):
			prop.hide()

	var terrain := opening.get_node("Bay/Terrain")
	for bank in ["WestBank", "EastBank", "NorthwestBank", "JaguarShelf", "MudBank", "MudRidge"]:
		_coat_ground(terrain.get_node(bank), 0.0)
	_coat_ground(terrain.get_node("ShallowBed"), 0.66, true)
	_coat_ground(terrain.get_node("DeepBed"), 0.92)
	_coat_ground(terrain.get_node("RefugeBed"), 0.76)

	# The joined mesh is built by the opening before its ready signal.
	var valley := opening.get_node("GuardReach/TerrainRoot/FloodedValleyArt")
	water = valley.make_river_water()
	var surface := opening.get_node("Downstream/RiverVisuals/ConnectedWater") as MeshInstance3D
	surface.material_override = water
	var banks := opening.get_node("Downstream/RiverVisuals/ConnectedBanks") as MeshInstance3D
	banks.material_override = mud


func _replace_wood(anchor: MeshInstance3D, replacement: Node3D) -> void:
	replacement.global_transform = anchor.global_transform * replacement.transform
	for part: MeshInstance3D in replacement.find_children("*", "MeshInstance3D", true, false):
		part.material_override = whitewood
	anchor.hide()


func _coat_ground(ground: CSGPolygon3D, bed_mix: float, hide_proxy := false) -> void:
	var coating := mud.duplicate() as ShaderMaterial
	coating.set_shader_parameter("outside_color", (ground.material as StandardMaterial3D).albedo_color)
	coating.set_shader_parameter("bed_mix", bed_mix)
	coating.set_shader_parameter("hide_proxy", hide_proxy)
	ground.material_override = coating
