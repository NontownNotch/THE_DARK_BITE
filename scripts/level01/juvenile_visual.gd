extends Node3D
## Display only. The parent retains the authored nest position and legacy mesh.
@export var animation_set: AnimalAnimationSet
var _loader = preload("res://scripts/animal/animation_clip_loader.gd").new()
var _anchor: MeshInstance3D
var _legacy_layers: int
var _available := false


func _ready() -> void:
	_anchor = get_parent() as MeshInstance3D
	_legacy_layers = _anchor.layers
	# The P04 rig has a ground origin. Align it to the legacy mesh's base.
	position.y = _anchor.get_aabb().position.y
	_available = _loader.build(self, animation_set.resolved()) and _loader.has_clip(&"idle") and _loader.has_clip(&"alert")
	if not _available:
		push_error("Juvenile display requires the P04 idle and alert clips.")
	set_enabled(false, false)


func set_enabled(enabled: bool, alarm: bool) -> void:
	visible = enabled and _available
	_anchor.layers = 0 if visible else _legacy_layers
	set_process(visible)
	if visible:
		reset_display(alarm)
	elif _available:
		_loader.player.stop()


func reset_display(alarm: bool = false) -> void:
	if visible:
		_loader.player.stop()
		_loader.skeleton.reset_bone_poses()
		show_alarm(alarm)


func show_alarm(alarm: bool) -> void:
	if not visible:
		return
	var clip := &"alert" if alarm else &"idle"
	if _loader.player.current_animation != clip:
		_loader.player.play(clip)
		_loader.player.advance(0.0)


func _process(delta: float) -> void:
	_loader.player.advance(delta)
