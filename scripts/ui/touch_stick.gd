class_name TouchStick
extends Control
## Multi-touch virtual stick with visual dead-zone feedback.

signal moved(value: Vector2)
signal released

var radius := 92.0
var knob_radius := 36.0
var deadzone := 0.18
var _touch := -1
var _center := Vector2.ZERO
var _knob := Vector2.ZERO
var _value := Vector2.ZERO
var _active := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(230, 230)
	set_process_unhandled_input(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_center = size * 0.5
		_knob = _center
		queue_redraw()


func _draw() -> void:
	_center = size * 0.5
	var base_col := Color(0.04, 0.035, 0.03, 0.42)
	var ring_col := Color(0.72, 0.58, 0.28, 0.55 if not _active else 0.9)
	draw_circle(_center, radius, base_col)
	draw_arc(_center, radius, 0, TAU, 48, ring_col, 2.0, true)
	draw_arc(_center, radius * 0.62, 0, TAU, 40, Color(0.7, 0.58, 0.3, 0.18), 1.0, true)
	var kp := _knob if _active else _center
	var k_col := Color(0.78, 0.63, 0.3, 0.85) if _active else Color(0.55, 0.45, 0.24, 0.55)
	draw_circle(kp, knob_radius, Color(0.06, 0.05, 0.04, 0.75))
	draw_arc(kp, knob_radius, 0, TAU, 32, k_col, 2.4, true)
	if _active:
		draw_line(_center, kp, Color(0.7, 0.56, 0.28, 0.28), 2.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and not _active:
			_active = true
			_touch = t.index
			_center = size * 0.5
			_update(t.position)
		elif not t.pressed and t.index == _touch:
			_reset()
		accept_event()
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if _active and d.index == _touch:
			_update(d.position)
			accept_event()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and not _active:
				_active = true
				_touch = -2
				_update(mb.position)
			elif not mb.pressed and _touch == -2:
				_reset()
			accept_event()
	elif event is InputEventMouseMotion and _active and _touch == -2:
		_update((event as InputEventMouseMotion).position)


func _update(local_pos: Vector2) -> void:
	var v := local_pos - _center
	if v.length() > radius:
		v = v.normalized() * radius
	_knob = _center + v
	var out := v / radius
	if out.length() < deadzone:
		out = Vector2.ZERO
	_value = out
	moved.emit(_value)
	queue_redraw()


func _reset() -> void:
	_active = false
	_touch = -1
	_value = Vector2.ZERO
	_knob = size * 0.5
	moved.emit(Vector2.ZERO)
	released.emit()
	queue_redraw()


func reset() -> void:
	_reset()


func value() -> Vector2:
	return _value
