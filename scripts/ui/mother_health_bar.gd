extends CanvasLayer
## The guard HUD reads the round's existing mother health.

const Health = preload("res://scripts/guard_loop/guard_life.gd").Health
const DebugOverlay = preload("res://scripts/ui/debug_overlay.gd")
const CRT = preload("res://resources/ui/mother_health_bar.gdshader")

const REFERENCE_VIEW := Vector2(1672.0, 941.0)
const FRAME_POSITION := Vector2(40.0, 37.0)
const FRAME_SIZE := Vector2(467.0, 17.0)
const HALO_MARGIN := 10.0
const BLUE_MIN_HP := 7
const GREEN_MIN_HP := 4

# Each palette is sampled from the reference frame, lit fill, and empty track.
const BLUE: Array[Color] = [Color("#19e7eb"), Color("#69fafc"), Color("#0a2227")]
const GREEN: Array[Color] = [Color("#6ce6a6"), Color("#86fcb8"), Color("#0e231a")]
const ORANGE: Array[Color] = [Color("#f29a05"), Color("#fdab1f"), Color("#1d0c00")]

@export_range(0.10, 1.0, 0.01) var transition_seconds := 0.34
@export_range(0.10, 2.0, 0.01) var healing_transition_seconds := 2.0
@export_range(0.0, 5.0, 0.05) var change_hold_seconds := 3.0
@export_range(0.10, 1.0, 0.01) var slide_seconds := 0.16

var _health: Health
var _debug_overlay: DebugOverlay
var _should_show: Callable
var _can_reveal: Callable
var _bar := ColorRect.new()
var _crt := ShaderMaterial.new()
var _transition: Tween
var _slide: Tween
var _slide_progress := 0.0
var _target_visible := false
var _damage_pending := false
var _target_hp := -1
var _target_capacity := 0


func _ready() -> void:
	layer = 8
	hide()
	set_process(false)
	_crt.shader = CRT
	_crt.set_shader_parameter(&"frame_size", FRAME_SIZE)
	_crt.set_shader_parameter(&"halo_margin", HALO_MARGIN)
	_bar.name = "Bar"
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.size = FRAME_SIZE + Vector2.ONE * HALO_MARGIN * 2.0
	_bar.material = _crt
	add_child(_bar)
	get_viewport().size_changed.connect(_fit_viewport)
	visibility_changed.connect(_fit_viewport)
	_fit_viewport()


func bind(health: Health, debug_overlay: DebugOverlay, should_show: Callable, can_reveal: Callable) -> void:
	set_active(false)
	_health = health
	_debug_overlay = debug_overlay
	_should_show = should_show
	_can_reveal = can_reveal


func set_active(active: bool) -> void:
	if _transition != null:
		_transition.kill()
		_transition = null
	_damage_pending = false
	_target_hp = -1
	set_process(active and _health != null)
	if is_processing():
		_process(0.0)
	else:
		_set_slide_target(false)


func is_showing_injury() -> bool:
	return _target_visible and _health != null and _health.hp < _health.max_hp


func _fit_viewport() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var ui_scale := minf(viewport_size.x / REFERENCE_VIEW.x, viewport_size.y / REFERENCE_VIEW.y)
	_bar.scale = Vector2.ONE * ui_scale
	_place_bar(_slide_progress)
	if is_instance_valid(_debug_overlay):
		var bottom := (FRAME_POSITION.y + FRAME_SIZE.y + HALO_MARGIN) * ui_scale
		_debug_overlay.set_top_clearance(bottom if visible else 0.0)


func _place_bar(progress: float) -> void:
	_slide_progress = progress
	var resting_position := FRAME_POSITION - Vector2.ONE * HALO_MARGIN
	var x := lerpf(-_bar.size.x, resting_position.x, progress)
	_bar.position = Vector2(x, resting_position.y) * _bar.scale.x


func _set_slide_target(reveal: bool) -> void:
	if reveal == _target_visible:
		return
	_target_visible = reveal
	if _slide != null:
		_slide.kill()
	if reveal:
		show()
	var target := 1.0 if reveal else 0.0
	var duration := slide_seconds * absf(target - _slide_progress)
	var easing := Tween.EASE_OUT if reveal else Tween.EASE_IN
	_slide = create_tween().set_trans(Tween.TRANS_SINE).set_ease(easing)
	_slide.tween_method(_place_bar, _slide_progress, target, duration)
	if not reveal:
		_slide.tween_callback(hide)


func _process(_delta: float) -> void:
	_update_health()
	var showing_change := _damage_pending or (_transition != null and _transition.is_running())
	_set_slide_target(bool(_can_reveal.call()) and (showing_change or bool(_should_show.call())))


func _update_health() -> void:
	var capacity := maxi(_health.max_hp, 1)
	var hp := clampi(_health.hp, 0, capacity)
	if hp == _target_hp and capacity == _target_capacity and not _damage_pending:
		return
	var first_display := _target_hp < 0
	if not first_display and (_damage_pending or hp < _target_hp) and _slide_progress < 1.0:
		_damage_pending = true
		if _transition != null:
			_transition.kill()
			_transition = null
		return

	_damage_pending = false
	var duration := healing_transition_seconds if hp > _target_hp else transition_seconds
	_target_hp = hp
	_target_capacity = capacity

	var palette := ORANGE
	if hp >= BLUE_MIN_HP:
		palette = BLUE
	elif hp >= GREEN_MIN_HP:
		palette = GREEN
	var ratio := float(hp) / capacity
	if first_display:
		_crt.set_shader_parameter(&"fill_ratio", ratio)
		_crt.set_shader_parameter(&"frame_color", palette[0])
		_crt.set_shader_parameter(&"fill_color", palette[1])
		_crt.set_shader_parameter(&"track_color", palette[2])
		return

	if _transition != null:
		_transition.kill()
	_transition = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_transition.tween_property(_crt, ^"shader_parameter/fill_ratio", ratio, duration)
	_transition.tween_property(_crt, ^"shader_parameter/frame_color", palette[0], duration)
	_transition.tween_property(_crt, ^"shader_parameter/fill_color", palette[1], duration)
	_transition.tween_property(_crt, ^"shader_parameter/track_color", palette[2], duration)
	_transition.chain().tween_interval(change_hold_seconds)
