class_name MapPanel
extends Control

signal closed

var data: Dictionary = {}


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
	panel.custom_minimum_size = Vector2(880, 620)
	center.add_child(panel)
	var v := UIKit.vbox(8)
	panel.add_child(v)
	var head := UIKit.hbox(10)
	head.add_child(UIKit.title("DEVRAJPUR", 26, UIKit.GOLD))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(UIKit.label(String(data.get("chapter_title", "")).to_upper(), 12, UIKit.ASH))
	head.add_child(UIKit.button("CLOSE  ✕", _close, Vector2(140, 42)))
	v.add_child(head)
	var canvas := MapCanvas.new()
	canvas.level_bounds = data.get("bounds", Rect2(-50, -50, 100, 100))
	canvas.obstacles = data.get("obstacles", [])
	canvas.anchors = data.get("anchors", {})
	canvas.objectives = data.get("objectives", [])
	canvas.player_pos = data.get("player_pos", Vector3.ZERO)
	canvas.player_rot = data.get("player_rot", 0.0)
	canvas.trail = data.get("trail", [])
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas.custom_minimum_size = Vector2(820, 490)
	v.add_child(canvas)
	var legend := UIKit.label("◆ objective    ▲ you    ░ structures", 12, UIKit.ASH)
	v.add_child(legend)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.16)


func _close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("map") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
