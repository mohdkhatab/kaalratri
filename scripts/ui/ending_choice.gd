class_name EndingChoice
extends Control
## Final choice: three endings, one of which requires enough hidden secrets.

signal chosen(id: String)

var secrets := 0
var _selected := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.005, 0.005, 0.94)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var v := UIKit.vbox(14)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 120
	v.offset_right = -120
	v.offset_top = 70
	v.offset_bottom = -60
	add_child(v)
	var head := UIKit.title("THE NIGHT ASKS ITS PRICE", 40, UIKit.GOLD)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var sub := UIKit.label("कालरात्रि अपना दाम माँगती है", 20, Color(0.7, 0.58, 0.4))
	sub.add_theme_font_override("font", UIKit.hindi_font())
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	v.add_child(UIKit.divider())
	var cards := UIKit.hbox(16)
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(cards)
	cards.add_child(_card("SACRIFICE", "बलिदान", "Bind the curse to your own name. Devrajpur will see morning; you will not.", "sacrifice", true, "Always available"))
	cards.add_child(_card("SEVERANCE", "विच्छेद", "Cut the banyan's heart with every relic you have gathered. The village is freed — and emptied.", "severance", secrets >= 6, "Requires 6 secrets (%d/8)" % secrets))
	cards.add_child(_card("EMBRACE", "नई रक्त चुड़ैल", "Take Meera's hand. Let the banyan bloom again. Devrajpur will have a new guardian.", "embrace", true, "Always available"))


func _card(title: String, hindi: String, desc: String, id: String, enabled: bool, requirement: String) -> Control:
	var panel := UIKit.panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UIKit.vbox(8)
	panel.add_child(v)
	var t := UIKit.title(title, 22, UIKit.GOLD if enabled else UIKit.ASH)
	v.add_child(t)
	var h := UIKit.label(hindi, 18, Color(0.7, 0.58, 0.4))
	h.add_theme_font_override("font", UIKit.hindi_font())
	v.add_child(h)
	var d := UIKit.label(desc, 14, UIKit.BONE, false, true)
	d.custom_minimum_size = Vector2(280, 110)
	v.add_child(d)
	var req := UIKit.label(requirement, 11, UIKit.ASH if enabled else UIKit.BLOOD)
	v.add_child(req)
	var b := UIKit.button("CHOOSE" if enabled else "LOCKED", func() -> void: _choose(id), Vector2(0, 50))
	b.disabled = not enabled
	v.add_child(b)
	return panel


func _choose(id: String) -> void:
	_selected = id
	AudioManager.play_sfx("ending_sting", -2.0)
	chosen.emit(id)
	queue_free()
