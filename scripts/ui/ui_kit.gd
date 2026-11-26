class_name UIKit
extends RefCounted
## Shared cinematic UI language: fonts, palette, buttons, panels.

const GOLD := Color("d9b45b")
const GOLD_DIM := Color("8a7136")
const BONE := Color("ece2cc")
const BLOOD := Color("a3262b")
const INK := Color("0a0808")
const ASH := Color("8d8478")
const TEAL := Color("3f7f74")

const FONT_TITLE_PATH := "res://assets/fonts/Cinzel.ttf"
const FONT_BODY_PATH := "res://assets/fonts/NotoSans.ttf"
const FONT_HINDI_PATH := "res://assets/fonts/NotoSansDevanagari.ttf"

static var _theme: Theme = null
static var _title_font: Font = null
static var _body_font: Font = null
static var _hindi_font: Font = null


static func title_font() -> Font:
	if _title_font == null:
		_title_font = _load_font(FONT_TITLE_PATH)
	return _title_font


static func body_font() -> Font:
	if _body_font == null:
		_body_font = _load_font(FONT_BODY_PATH)
	return _body_font


static func hindi_font() -> Font:
	if _hindi_font == null:
		_hindi_font = _load_font(FONT_HINDI_PATH)
	return _hindi_font


static func _load_font(path: String) -> Font:
	var f: Font = load(path) if ResourceLoader.exists(path) else null
	if f == null:
		return ThemeDB.fallback_font
	if f is FontFile:
		var ff: FontFile = f
		if path != FONT_HINDI_PATH:
			var hindi: Font = load(FONT_HINDI_PATH) if ResourceLoader.exists(FONT_HINDI_PATH) else null
			if hindi != null:
				ff.fallbacks = [hindi]
	return f


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = body_font()
	t.default_font_size = 18

	t.set_color("font_color", "Label", BONE)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.7))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 2)

	var normal := _box(Color(0.055, 0.045, 0.045, 0.92), GOLD_DIM, 1, 2)
	normal.set_content_margin_all(14)
	normal.content_margin_left = 20
	normal.content_margin_right = 20
	var hover := _box(Color(0.16, 0.12, 0.06, 0.96), GOLD, 2, 2)
	hover.set_content_margin_all(14)
	hover.content_margin_left = 20
	hover.content_margin_right = 20
	var pressed := _box(Color(0.26, 0.09, 0.06, 0.98), BLOOD, 2, 2)
	pressed.set_content_margin_all(14)
	pressed.content_margin_left = 20
	pressed.content_margin_right = 20
	var disabled := _box(Color(0.04, 0.04, 0.04, 0.6), Color(0.2, 0.2, 0.2, 0.8), 1, 2)
	disabled.set_content_margin_all(14)
	disabled.content_margin_left = 20
	disabled.content_margin_right = 20
	var focus := _box(Color(0, 0, 0, 0), GOLD, 2, 2)
	focus.set_content_margin_all(14)
	focus.content_margin_left = 20
	focus.content_margin_right = 20

	t.set_stylebox("normal", "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("disabled", "Button", disabled)
	t.set_stylebox("focus", "Button", focus)
	t.set_color("font_color", "Button", BONE)
	t.set_color("font_hover_color", "Button", GOLD)
	t.set_color("font_pressed_color", "Button", Color("ffe9c9"))
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.5, 0.5, 0.7))
	t.set_font_size("font_size", "Button", 18)
	t.set_constant("outline_size", "Button", 0)

	var panel := _box(Color(0.035, 0.03, 0.03, 0.94), GOLD_DIM, 1, 3)
	panel.set_content_margin_all(22)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)

	var line := StyleBoxLine.new()
	line.color = Color(0.55, 0.45, 0.22, 0.55)
	line.thickness = 1
	t.set_stylebox("separator", "HSeparator", line)

	t.set_color("default_color", "RichTextLabel", BONE)
	t.set_font("normal_font", "RichTextLabel", body_font())
	t.set_font_size("normal_font_size", "RichTextLabel", 18)

	var scroll_bg := _box(Color(0.03, 0.025, 0.02, 0.65), Color(0.28, 0.24, 0.14, 0.5), 1, 3)
	t.set_stylebox("scroll", "VScrollBar", scroll_bg)
	var grabber := _box(Color(0.45, 0.37, 0.2, 0.9), Color(0.7, 0.57, 0.28, 0.8), 1, 3)
	t.set_stylebox("grabber", "VScrollBar", grabber)
	t.set_stylebox("grabber_highlight", "VScrollBar", grabber)
	t.set_stylebox("grabber_pressed", "VScrollBar", grabber)
	t.set_stylebox("scroll", "HScrollBar", scroll_bg)
	t.set_stylebox("grabber", "HScrollBar", grabber)
	t.set_stylebox("grabber_highlight", "HScrollBar", grabber)
	t.set_stylebox("grabber_pressed", "HScrollBar", grabber)
	var le_normal := _box(Color(0.05, 0.042, 0.035, 0.9), Color(0.36, 0.3, 0.16, 0.8), 1, 2)
	le_normal.set_content_margin_all(8)
	var le_focus := _box(Color(0.07, 0.06, 0.05, 0.95), GOLD, 1, 2)
	le_focus.set_content_margin_all(8)
	t.set_stylebox("normal", "LineEdit", le_normal)
	t.set_stylebox("focus", "LineEdit", le_focus)
	t.set_color("font_color", "LineEdit", BONE)
	t.set_color("font_placeholder_color", "LineEdit", Color(0.55, 0.5, 0.42))

	t.set_stylebox("background", "ProgressBar", _box(Color(0.06, 0.05, 0.05, 0.85), Color(0.3, 0.26, 0.16, 0.9), 1, 2))
	t.set_stylebox("fill", "ProgressBar", _box(GOLD, GOLD, 0, 2))
	t.set_color("font_color", "ProgressBar", BONE)
	t.set_font_size("font_size", "ProgressBar", 12)

	_theme = t
	return t


static func _box(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = width
	sb.border_width_top = width
	sb.border_width_right = width
	sb.border_width_bottom = width
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.anti_aliasing = true
	return sb


static func label(text: String, size: int = 18, color: Color = BONE, title: bool = false, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if title:
		l.add_theme_font_override("font", title_font())
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


static func title(text: String, size: int = 54, color: Color = GOLD) -> Label:
	var l := label(text, size, color, true)
	return l


static func rich(text: String, size: int = 18, color: Color = BONE) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.text = text
	r.add_theme_color_override("default_color", color)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_override("normal_font", body_font())
	return r


static func button(text: String, cb: Callable = Callable(), min_size: Vector2 = Vector2(300, 52)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


static func wrapped(text: String, size: int = 15, color: Color = BONE, width: float = 640.0) -> RichTextLabel:
	var r := rich(text, size, color)
	r.custom_minimum_size = Vector2(width, 0)
	r.fit_content = true
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return r


static func panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", theme().get_stylebox("panel", "PanelContainer"))
	return p


static func vbox(separation: int = 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	return v


static func hbox(separation: int = 10) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", separation)
	return h


static func spacer(min_height: int = 0, expand: bool = false) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, min_height)
	if expand:
		c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func divider(width: float = 0.0) -> Control:
	var line := ColorRect.new()
	line.color = Color(0.55, 0.45, 0.22, 0.45)
	line.custom_minimum_size = Vector2(width, 1)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return line


static func gradient_rect(top: Color, bottom: Color) -> TextureRect:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	grad.colors = PackedColorArray([top, bottom])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 8
	tex.height = 128
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


static func set_anchors_full(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
