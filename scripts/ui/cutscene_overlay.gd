class_name CutsceneOverlay
extends Control
## Letterboxed dialogue player with chapter title card, Hindi performance text and
## English subtitles. Tap anywhere to advance.

signal finished

var lines: Array = []
var index := -1
var title_text := ""
var subtitle_text := ""
var _title_box: VBoxContainer
var _dialogue: VBoxContainer
var _speaker: Label
var _hi: Label
var _en: Label
var _counter: Label
var _busy := false
var _done := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.008, 0.006, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	# letterbox
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color(0, 0, 0, 1)
		if top:
			bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
			bar.offset_bottom = 74
		else:
			bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
			bar.offset_top = -74
		add_child(bar)

	_title_box = UIKit.vbox(8)
	_title_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_title_box.offset_left = -520
	_title_box.offset_right = 520
	_title_box.offset_top = -130
	_title_box.offset_bottom = 130
	_title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_title_box)

	_dialogue = UIKit.vbox(6)
	_dialogue.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_dialogue.offset_left = -520
	_dialogue.offset_right = 520
	_dialogue.offset_top = -300
	_dialogue.offset_bottom = -110
	_dialogue.modulate.a = 0.0
	add_child(_dialogue)
	_speaker = UIKit.label("", 13, UIKit.GOLD)
	_dialogue.add_child(_speaker)
	_hi = UIKit.label("", 25, UIKit.BONE, false, true)
	_hi.add_theme_font_override("font", UIKit.hindi_font())
	_dialogue.add_child(_hi)
	_en = UIKit.label("", 17, UIKit.ASH, false, true)
	_dialogue.add_child(_en)
	var hint_row := UIKit.hbox(8)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_row.add_child(sp)
	_counter = UIKit.label("", 11, Color(0.6, 0.55, 0.45))
	hint_row.add_child(_counter)
	hint_row.add_child(UIKit.label("TAP TO CONTINUE", 11, UIKit.GOLD))
	_dialogue.add_child(hint_row)
	var skip := UIKit.button("SKIP", _finish, Vector2(110, 38))
	skip.add_theme_font_size_override("font_size", 12)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left = -140
	skip.offset_right = -26
	skip.offset_top = 20
	add_child(skip)


func play(p_lines: Array, p_title: String = "", p_subtitle: String = "") -> void:
	lines = p_lines
	title_text = p_title
	subtitle_text = p_subtitle
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.4)
	if title_text.is_empty():
		_begin_lines()
	else:
		_show_title()


func _show_title() -> void:
	var l1 := UIKit.title(title_text, 54, UIKit.GOLD)
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(l1)
	var l2 := UIKit.label(subtitle_text, 22, UIKit.BONE, true)
	l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(l2)
	var h := UIKit.label("कालरात्रि", 26, Color(0.7, 0.6, 0.4))
	h.add_theme_font_override("font", UIKit.hindi_font())
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(h)
	_title_box.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_title_box, "modulate:a", 1.0, 0.7)
	tw.tween_interval(2.4)
	tw.tween_property(_title_box, "modulate:a", 0.0, 0.6)
	tw.tween_callback(func() -> void:
		for c in _title_box.get_children():
			c.queue_free()
		_begin_lines())


func _begin_lines() -> void:
	index = 0
	_dialogue.modulate.a = 1.0
	_show_line()


func _show_line() -> void:
	if index >= lines.size():
		_finish()
		return
	var line: Array = lines[index]
	var speaker := String(line[0])
	var hi := String(line[1])
	var en := String(line[2])
	_speaker.text = speaker
	_hi.text = hi
	_en.text = en if bool(GameState.settings.get("subtitles", true)) else ""
	_en.visible = bool(GameState.settings.get("subtitles", true))
	_counter.text = "%d / %d" % [index + 1, lines.size()]
	_dialogue.modulate.a = 0.0
	create_tween().tween_property(_dialogue, "modulate:a", 1.0, 0.25)
	AudioManager.play_sfx("cinematic", -16.0)
	if GameState.settings.get("voice_over", true) and not hi.is_empty():
		var key := hi.md5_text().substr(0, 12)
		AudioManager.play_voice("line_" + key)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		advance()
	elif event is InputEventScreenTouch and event.pressed:
		advance()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("attack"):
		if event is InputEventMouseButton:
			return
		advance()
		get_viewport().set_input_as_handled()


func advance() -> void:
	if _busy or index < 0:
		return
	_busy = true
	index += 1
	if index >= lines.size():
		_finish()
		return
	_show_line()
	await get_tree().create_timer(0.16).timeout
	_busy = false


func skip_now() -> void:
	_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	set_process_unhandled_input(false)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func() -> void:
		finished.emit()
		queue_free())
