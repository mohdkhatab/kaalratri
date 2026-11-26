class_name EndingScreen
extends Control

signal menu_requested

var ending_id := "sacrifice"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.008, 0.006, 0.005, 0.97)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var info := ChapterDefs.ending(ending_id)
	var v := UIKit.vbox(12)
	v.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	v.offset_left = -430
	v.offset_right = 430
	v.offset_top = -240
	v.offset_bottom = 240
	add_child(v)
	var kicker := UIKit.label("KAALRATRI · THE CURSE OF INDIA", 12, UIKit.GOLD)
	kicker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kicker)
	var title := UIKit.title(String(info.get("title", "THE END")), 52, UIKit.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var hi := UIKit.label(String(info.get("title_hi", "")), 26, Color(0.72, 0.58, 0.4))
	hi.add_theme_font_override("font", UIKit.hindi_font())
	hi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hi)
	v.add_child(UIKit.divider())
	var desc := UIKit.label(String(info.get("desc", "")), 19, UIKit.BONE, false, true)
	desc.custom_minimum_size = Vector2(760, 0)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(desc)
	v.add_child(UIKit.spacer(20))
	var row := UIKit.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var b := UIKit.button("RETURN TO MAIN MENU", func() -> void:
		AudioManager.ui_click()
		menu_requested.emit(), Vector2(320, 52))
	row.add_child(b)
	v.add_child(row)
	var col := UIKit.label("Secrets gathered: %d / 8" % (GameState.profile.get("collectibles", []) as Array).size(), 12, UIKit.ASH)
	col.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(col)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 1.2)
