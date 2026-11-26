class_name PauseMenu
extends Control
## In-game pause: resume, save, settings, restart checkpoint, return to menu.

signal resumed
signal save_requested
signal restart_requested
signal menu_requested

var chapter_text := ""
var objective_text := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.008, 0.006, 0.005, 0.9)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := UIKit.panel()
	panel.custom_minimum_size = Vector2(640, 560)
	center.add_child(panel)
	var v := UIKit.vbox(10)
	panel.add_child(v)
	v.add_child(UIKit.title("KAALRATRI", 28, UIKit.GOLD))
	v.add_child(UIKit.label(chapter_text, 18, UIKit.BONE))
	v.add_child(UIKit.wrapped(objective_text, 14, UIKit.ASH, 540))
	v.add_child(UIKit.divider())
	v.add_child(UIKit.label("PAUSED", 12, UIKit.GOLD))
	var buttons := [
		["RESUME", func() -> void: resumed.emit()],
		["SAVE GAME", func() -> void: save_requested.emit()],
		["SETTINGS", _open_settings],
		["RESTART FROM CHECKPOINT", func() -> void: restart_requested.emit()],
		["RETURN TO MAIN MENU", func() -> void: menu_requested.emit()],
	]
	for b in buttons:
		var btn := UIKit.button(String(b[0]), Callable(), Vector2(520, 50))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void: AudioManager.ui_click())
		btn.pressed.connect(b[1])
		v.add_child(btn)
	v.add_child(UIKit.spacer(4))
	v.add_child(UIKit.label("Progress is saved automatically at every objective.", 12, UIKit.ASH))


func _open_settings() -> void:
	var sp := SettingsPanel.new()
	add_child(sp)
	sp.closed.connect(func() -> void: AudioManager.ui_click())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resumed.emit()
