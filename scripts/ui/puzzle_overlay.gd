class_name PuzzleOverlay
extends Control
## Haveli seal puzzle: enter the four symbols in the order written in the diary.

signal solved(puzzle_id: String)
signal closed

var puzzle_id := "haveli_seal"
var sequence: Array[int] = []
var _display: Label
var _feedback: Label
var _buttons: Array[Button] = []


func setup(p_id: String) -> void:
	puzzle_id = p_id


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.008, 0.006, 0.88)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := UIKit.panel()
	panel.custom_minimum_size = Vector2(760, 560)
	center.add_child(panel)
	var v := UIKit.vbox(12)
	panel.add_child(v)
	v.add_child(UIKit.title("THE SEALED DOOR", 32, UIKit.GOLD))
	v.add_child(UIKit.label("The haveli remembers the order of its dead. Complete the inscription.", 14, UIKit.ASH, false, true))
	v.add_child(UIKit.divider())
	var symbols := ChapterDefs.HAVELI_SYMBOLS
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for i in symbols.size():
		var b := UIKit.button(String(symbols[i]), _press.bind(i), Vector2(330, 86))
		b.add_theme_font_override("font", UIKit.hindi_font())
		b.add_theme_font_size_override("font_size", 26)
		grid.add_child(b)
		_buttons.append(b)
	v.add_child(grid)
	_display = UIKit.label("_  _  _  _", 28, UIKit.BONE, true)
	_display.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_display)
	_feedback = UIKit.label("", 14, UIKit.BLOOD, false, true)
	v.add_child(_feedback)
	var row := UIKit.hbox(10)
	var close := UIKit.button("LEAVE", _close, Vector2(220, 48))
	row.add_child(close)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	var hint := UIKit.label("Rakt · Tri · Shool · Kali", 14, UIKit.GOLD)
	row.add_child(hint)
	v.add_child(row)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.16)


func _press(index: int) -> void:
	AudioManager.play_sfx("stone_click", -6.0, randf_range(0.92, 1.05))
	sequence.append(index)
	_refresh()
	if sequence.size() < 4:
		return
	if sequence == ChapterDefs.HAVELI_ANSWER:
		_feedback.text = "The seal yields."
		_feedback.add_theme_color_override("font_color", UIKit.GOLD)
		AudioManager.play_sfx("puzzle_solved", -2.0)
		await get_tree().create_timer(0.8).timeout
		GameState.puzzle_solved.emit(puzzle_id)
		solved.emit(puzzle_id)
		_close()
	else:
		_feedback.text = "The door drinks the wrong name. The symbols reset."
		AudioManager.play_sfx("puzzle_fail", -3.0)
		sequence.clear()
		_refresh()
		if GameState.settings.get("vibration", true) and OS.has_feature("mobile"):
			Input.vibrate_handheld(40)


func _refresh() -> void:
	var parts: Array[String] = []
	for i in sequence.size():
		parts.append(String(ChapterDefs.HAVELI_SYMBOLS[sequence[i]]))
	for i in range(sequence.size(), 4):
		parts.append("_")
	_display.text = "   ".join(parts)


func _close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
