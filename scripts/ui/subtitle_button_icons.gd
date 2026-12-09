extends Label

const ICON_DIRECTORY := "res://assets/textures/ui/dualsense/"

@export_range(0.0, 30.0, 0.1) var subtitle_hold_seconds := 4.0
@export_range(0.0, 2.0, 0.05) var subtitle_fade_seconds := 0.25

static var _button_pair := RegEx.create_from_string(r"\b(L[12]) *\+ *(R[12])\b")
var _icon_subtitle: RichTextLabel
var _subtitle_tween: Tween


func present_subtitle(subtitle: String, timed := false, show_button_icons := true) -> void:
	if _subtitle_tween != null:
		_subtitle_tween.kill()
		_subtitle_tween = null
	set_subtitle(subtitle, show_button_icons)
	visible = not subtitle.is_empty()
	modulate.a = 1.0
	if timed and visible:
		modulate.a = 0.0
		_subtitle_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		_subtitle_tween.tween_property(self, "modulate:a", 1.0, subtitle_fade_seconds)
		_subtitle_tween.tween_interval(subtitle_hold_seconds)
		_queue_fade_out()


func fade_out_subtitle() -> void:
	if _subtitle_tween == null:
		return
	_subtitle_tween.kill()
	_subtitle_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	_queue_fade_out()


func _queue_fade_out() -> void:
	_subtitle_tween.tween_property(self, "modulate:a", 0.0, subtitle_fade_seconds)
	_subtitle_tween.tween_callback(_finish_timed_subtitle)


func _finish_timed_subtitle() -> void:
	_subtitle_tween = null
	set_subtitle("")
	hide()


func set_subtitle(subtitle: String, show_button_icons: bool = true) -> void:
	text = subtitle
	var pair := _button_pair.search(subtitle) if show_button_icons else null
	if pair != null:
		var left := _load_button(pair.get_string(1))
		var right := _load_button(pair.get_string(2))
		if left != null and right != null:
			_show_icon_subtitle(subtitle, pair, left, right)
			return
	if _icon_subtitle != null:
		_icon_subtitle.hide()
		self_modulate.a = 1.0


func _show_icon_subtitle(subtitle: String, pair: RegExMatch, left: Texture2D, right: Texture2D) -> void:
	if _icon_subtitle == null:
		_icon_subtitle = RichTextLabel.new()
		_icon_subtitle.name = "ButtonSubtitle"
		_icon_subtitle.fit_content = true
		_icon_subtitle.scroll_active = false
		_icon_subtitle.focus_mode = Control.FOCUS_NONE
		_icon_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_icon_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		add_child(_icon_subtitle)
		_icon_subtitle.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		_icon_subtitle.grow_vertical = Control.GROW_DIRECTION_BEGIN
		resized.connect(_fit_icon_width)
		_fit_icon_width()
	var font_size := get_theme_font_size("font_size")
	_icon_subtitle.horizontal_alignment = horizontal_alignment
	_icon_subtitle.autowrap_mode = autowrap_mode
	_icon_subtitle.add_theme_font_override("normal_font", get_theme_font("font"))
	_icon_subtitle.add_theme_font_size_override("normal_font_size", font_size)
	_icon_subtitle.add_theme_color_override("default_color", get_theme_color("font_color"))
	_icon_subtitle.add_theme_color_override("font_outline_color", get_theme_color("font_outline_color"))
	_icon_subtitle.add_theme_constant_override("outline_size", get_theme_constant("outline_size"))
	_icon_subtitle.clear()
	_icon_subtitle.add_text(subtitle.left(pair.get_start()))
	_icon_subtitle.add_image(left, 0, font_size, Color.WHITE, INLINE_ALIGNMENT_CENTER,
		Rect2(), null, false, "", RichTextLabel.IMAGE_UNIT_PIXEL, RichTextLabel.IMAGE_UNIT_PIXEL, pair.get_string(1))
	_icon_subtitle.add_text("\u00a0+\u00a0")
	_icon_subtitle.add_image(right, 0, font_size, Color.WHITE, INLINE_ALIGNMENT_CENTER,
		Rect2(), null, false, "", RichTextLabel.IMAGE_UNIT_PIXEL, RichTextLabel.IMAGE_UNIT_PIXEL, pair.get_string(2))
	_icon_subtitle.add_text(subtitle.substr(pair.get_end()))
	self_modulate.a = 0.0
	_icon_subtitle.show()


func _fit_icon_width() -> void:
	_icon_subtitle.custom_maximum_size.x = size.x


func _load_button(button: String) -> Texture2D:
	for extension in [".png", ".svg"]:
		var path: String = ICON_DIRECTORY + button + extension
		if ResourceLoader.exists(path, "Texture2D"):
			return load(path) as Texture2D
	return null
