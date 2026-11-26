class_name InventoryPanel
extends Control
## Inventory + discovered secrets. Consumables are usable here.

signal closed

var player: Player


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
	panel.custom_minimum_size = Vector2(840, 580)
	center.add_child(panel)
	var v := UIKit.vbox(10)
	panel.add_child(v)
	var head := UIKit.hbox(10)
	head.add_child(UIKit.title("JOURNEY BAG", 28, UIKit.GOLD))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(UIKit.button("CLOSE  ✕", _close, Vector2(150, 44)))
	v.add_child(head)
	v.add_child(UIKit.divider())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := UIKit.vbox(6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.custom_minimum_size = Vector2(780, 0)
	scroll.add_child(list)
	var inv: Array = GameState.profile.get("inventory", [])
	if inv.is_empty():
		list.add_child(UIKit.label("Empty. The village gives little.", 15, UIKit.ASH))
	for entry in inv:
		list.add_child(_item_row(String(entry.get("id", "")), int(entry.get("count", 1))))
	list.add_child(UIKit.spacer(8))
	list.add_child(UIKit.divider())
	list.add_child(UIKit.label("SECRETS  ·  %d / %d" % [(GameState.profile.get("collectibles", []) as Array).size(), ChapterDefs.COLLECTIBLES.size()], 14, UIKit.GOLD))
	var secrets: Array = GameState.profile.get("collectibles", [])
	if secrets.is_empty():
		list.add_child(UIKit.label("None found yet. Look behind the obvious.", 13, UIKit.ASH))
	for sid in secrets:
		var info := ChapterDefs.collectible(String(sid))
		list.add_child(UIKit.label("◆  " + String(info.get("name", sid)), 14, UIKit.BONE))
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.16)


func _item_row(id: String, count: int) -> Control:
	var info := ChapterDefs.item(id)
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.032, 0.028, 0.8)
	sb.border_color = Color(0.4, 0.33, 0.18, 0.6)
	sb.border_width_bottom = 1
	sb.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	var h := UIKit.hbox(12)
	panel.add_child(h)
	var icon := UIKit.label("◆", 20, UIKit.GOLD)
	icon.custom_minimum_size = Vector2(30, 0)
	h.add_child(icon)
	var txt := UIKit.vbox(0)
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt.add_child(UIKit.label("%s  ×%d" % [String(info.get("name", id)), count], 16, UIKit.BONE))
	txt.add_child(UIKit.wrapped(String(info.get("desc", "")), 12, UIKit.ASH, 520))
	h.add_child(txt)
	var use := String(info.get("use", ""))
	if not use.is_empty() and player != null:
		var b := UIKit.button("USE", Callable(), Vector2(90, 40))
		b.pressed.connect(func() -> void:
			AudioManager.ui_click()
			if player.use_item(id):
				_close()
				var w := get_tree().get_first_node_in_group("game_world")
				if w != null and w.has_method("refresh_hud"):
					w.refresh_hud())
		h.add_child(b)
	return panel


func _close() -> void:
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
