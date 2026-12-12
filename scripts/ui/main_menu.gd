extends CanvasLayer

const OPENING_SCENE := "res://scenes/opening/opening_sequence.tscn"
const OPENING_DRAW_BATCH := 4
const OPENING_WARMUP_SCALE := 0.5
const WARMUP_FRAME_USEC := 16667

@export var opening_music_fade_seconds := 1.0

@onready var _music: AudioStreamPlayer = $Music

var _opening_requested := false


func _ready() -> void:
	_start_music.call_deferred()


func _start_music() -> void:
	# Keep the player in the tree while the opening scene is initialized.
	_music.reparent(get_tree().root)
	_music.play()


func _exit_tree() -> void:
	if not _opening_requested and is_instance_valid(_music):
		_music.queue_free()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventJoypadButton):
		return
	if not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and event.keycode in [KEY_ESCAPE, KEY_F1]:
		return  # Leave window shortcuts to RuntimeExit.

	get_viewport().set_input_as_handled()
	if _opening_requested:
		return
	_opening_requested = true
	_enter_opening.call_deferred()


func _enter_opening() -> void:
	var tree := get_tree()
	var error := ResourceLoader.load_threaded_request(OPENING_SCENE, "PackedScene")
	if error != OK:
		_opening_failed(error)
		return
	var status := ResourceLoader.load_threaded_get_status(OPENING_SCENE)
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
		status = ResourceLoader.load_threaded_get_status(OPENING_SCENE)
	if status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		_opening_failed(ERR_CANT_OPEN)
		return
	# The request has finished, so retrieving it does not wait on the loader.
	var opening_scene := ResourceLoader.load_threaded_get(OPENING_SCENE) as PackedScene
	if opening_scene == null:
		_opening_failed(ERR_CANT_OPEN)
		return
	var opening = opening_scene.instantiate()
	if opening == null:
		_opening_failed(ERR_CANT_CREATE)
		return
	opening.staged_start = true

	var cover := CanvasLayer.new()
	cover.name = "OpeningTransition"
	cover.layer = layer
	tree.root.add_child(cover)
	var backdrop := $Backdrop
	backdrop.reparent(cover, false)

	var was_paused := tree.paused
	var was_3d_disabled := tree.root.disable_3d
	_music.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.paused = true
	tree.root.disable_3d = true
	error = tree.change_scene_to_node(opening)
	if error != OK:
		tree.paused = was_paused
		tree.root.disable_3d = was_3d_disabled
		opening.free()
		backdrop.reparent(self, false)
		cover.queue_free()
		_opening_failed(error)
		return
	_reveal_opening_after_fade(tree, opening, cover, _music, opening_music_fade_seconds,
		was_paused, was_3d_disabled)


func _opening_failed(error: Error) -> void:
	_opening_requested = false
	push_error("Could not open the opening scene: %s" % error_string(error))


static func _reveal_opening_after_fade(tree: SceneTree, opening, cover: CanvasLayer,
		music: AudioStreamPlayer, fade_seconds: float, was_paused: bool, was_3d_disabled: bool) -> void:
	await tree.scene_changed
	await opening.startup_completed
	if not was_3d_disabled and DisplayServer.get_name() != "headless":
		await _draw_opening_in_batches(tree, opening)
	tree.root.disable_3d = was_3d_disabled
	# Let the fully restored opening frame render under the cover before the fade.
	await tree.process_frame
	var fade := music.create_tween().set_ignore_time_scale(true)
	fade.tween_property(music, ^"volume_linear", 0.0, fade_seconds)
	await fade.finished

	music.stop()
	music.queue_free()
	cover.queue_free()
	tree.paused = was_paused


static func _draw_opening_in_batches(tree: SceneTree, opening: Node) -> void:
	# Compatibility prepares shader variants on the first draw. Spread that work
	# across covered frames and restore each instance's original render layers.
	var camera := tree.root.get_camera_3d()
	if camera == null:
		return
	var frustum := camera.get_frustum()
	var sun := opening.get_node_or_null("Bay/Sun") as DirectionalLight3D
	var original_layers: Dictionary[GeometryInstance3D, int] = {}
	var first_view: Array[GeometryInstance3D] = []
	for geometry: GeometryInstance3D in opening.find_children("*", "GeometryInstance3D", true, false):
		if not geometry.is_visible_in_tree() or (geometry.layers & camera.cull_mask) == 0:
			continue
		original_layers[geometry] = geometry.layers
		if _can_affect_first_view(geometry, frustum, sun):
			first_view.append(geometry)
		geometry.layers = 0
	var original_scale := tree.root.scaling_3d_scale
	tree.root.scaling_3d_scale = minf(original_scale, OPENING_WARMUP_SCALE)
	tree.root.disable_3d = false
	await tree.process_frame
	var batch_size := 1
	var queued := 0
	for index in first_view.size():
		var geometry := first_view[index]
		geometry.layers = original_layers[geometry]
		original_layers.erase(geometry)
		queued += 1
		if queued == batch_size:
			var frame_started := Time.get_ticks_usec()
			await tree.process_frame
			var drawing_caught_up := Time.get_ticks_usec() - frame_started <= WARMUP_FRAME_USEC
			batch_size = clampi(batch_size + (1 if drawing_caught_up else -1), 1, OPENING_DRAW_BATCH)
			queued = 0
	for geometry in original_layers:
		geometry.layers = original_layers[geometry]
	tree.root.scaling_3d_scale = original_scale


static func _can_affect_first_view(geometry: GeometryInstance3D, frustum: Array[Plane],
		sun: DirectionalLight3D) -> bool:
	var local_bounds := geometry.custom_aabb
	if not local_bounds.has_volume():
		local_bounds = geometry.get_aabb()
	var bounds := geometry.global_transform * local_bounds.grow(geometry.extra_cull_margin)
	if sun != null and sun.shadow_enabled and (geometry.layers & sun.shadow_caster_mask) != 0 \
			and geometry.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
		var shadow_end := bounds
		shadow_end.position -= sun.global_basis.z.normalized() * sun.directional_shadow_max_distance
		bounds = bounds.merge(shadow_end)
	for plane in frustum:
		if plane.is_point_over(bounds.get_support(-plane.normal)):
			return false
	return true
