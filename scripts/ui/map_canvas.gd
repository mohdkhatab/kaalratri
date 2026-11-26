class_name MapCanvas
extends Control
## Hand-drawn style top-down map built from the live level data.

var level_bounds := Rect2(-50, -50, 100, 100)
var obstacles: Array = []
var anchors: Dictionary = {}
var objectives: Array = []
var player_pos := Vector3.ZERO
var player_rot := 0.0
var trail: Array = []
var _pad := 26.0


func _ready() -> void:
	custom_minimum_size = Vector2(600, 430)
	clip_contents = true


func _draw() -> void:
	var font := UIKit.body_font()
	var area := Rect2(Vector2(_pad, _pad), size - Vector2(_pad * 2, _pad * 2))
	var sx := area.size.x / level_bounds.size.x
	var sz := area.size.y / level_bounds.size.y
	var sc := minf(sx, sz)
	var off := area.position + (area.size - level_bounds.size * sc) * 0.5

	draw_rect(Rect2(Vector2.ZERO, size), Color(0.035, 0.03, 0.025, 1.0))
	for gx in range(0, 11):
		var x := off.x + level_bounds.size.x * sc * gx / 10.0
		draw_line(Vector2(x, off.y), Vector2(x, off.y + level_bounds.size.y * sc), Color(0.3, 0.24, 0.13, 0.12), 1.0)
	for gz in range(0, 11):
		var y := off.y + level_bounds.size.y * sc * gz / 10.0
		draw_line(Vector2(off.x, y), Vector2(off.x + level_bounds.size.x * sc, y), Color(0.3, 0.24, 0.13, 0.12), 1.0)

	var to_map := func(p: Vector3) -> Vector2:
		return Vector2(off.x + (p.x - level_bounds.position.x) * sc,
			off.y + (p.z - level_bounds.position.y) * sc)
	for r in obstacles:
		var rr: Rect2 = r
		var a := Vector2(off.x + (rr.position.x - level_bounds.position.x) * sc, off.y + (rr.position.y - level_bounds.position.y) * sc)
		draw_rect(Rect2(a, rr.size * sc), Color(0.18, 0.14, 0.1, 0.55))
	# trail
	if trail.size() > 1:
		for i in range(1, trail.size()):
			var p1: Vector2 = to_map.call(trail[i - 1])
			var p2: Vector2 = to_map.call(trail[i])
			draw_line(p1, p2, Color(0.5, 0.42, 0.25, 0.35), 1.5)
	# anchors of interest
	for o in objectives:
		var p: Vector2 = to_map.call(o)
		draw_circle(p, 6.0, Color(0.85, 0.62, 0.2, 0.9))
		draw_arc(p, 11.0, 0, TAU, 20, Color(0.9, 0.65, 0.2, 0.4), 1.5)
	# player
	var pp: Vector2 = to_map.call(player_pos)
	var dir := Vector2(sin(player_rot), cos(player_rot))
	var side := Vector2(-dir.y, dir.x)
	var tri := PackedVector2Array([pp + dir * 10.0, pp - dir * 6.0 + side * 6.0, pp - dir * 6.0 - side * 6.0])
	draw_colored_polygon(tri, Color(0.8, 0.12, 0.1))
	draw_circle(pp, 3.0, Color(0.95, 0.82, 0.6))
	draw_string(font, Vector2(off.x + 4, off.y - 8), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.8, 0.68, 0.4))
	draw_line(Vector2(off.x + 4, off.y - 2), Vector2(off.x + 4, off.y - 22), Color(0.8, 0.68, 0.4), 1.5)
