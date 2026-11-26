class_name SettingsPanel
extends Control
## Reusable settings overlay (main menu + pause menu).

signal closed

const TABS := ["GRAPHICS", "AUDIO", "CONTROLS", "GAME"]

var _tab := 0
var _tab_buttons: Array[Button] = []
var _content: VBoxContainer
var _panel: PanelContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.18)


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.012, 0.01, 0.86)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_panel = UIKit.panel()
	_panel.custom_minimum_size = Vector2(820, 640)
	center.add_child(_panel)
	var outer := UIKit.vbox(14)
	_panel.add_child(outer)

	var header := UIKit.hbox(12)
	header.add_child(UIKit.label(Strings.t("settings"), 30, UIKit.GOLD, true))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(sp)
	var close_btn := UIKit.button("CLOSE  ✕", _close, Vector2(150, 44))
	close_btn.add_theme_font_size_override("font_size", 16)
	header.add_child(close_btn)
	outer.add_child(header)
	outer.add_child(UIKit.divider())

	var tabs := UIKit.hbox(8)
	for i in TABS.size():
		var b := UIKit.button(TABS[i], _set_tab.bind(i), Vector2(170, 42))
		b.add_theme_font_size_override("font_size", 15)
		tabs.add_child(b)
		_tab_buttons.append(b)
	outer.add_child(tabs)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	_content = UIKit.vbox(10)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.custom_minimum_size = Vector2(740, 0)
	scroll.add_child(_content)

	outer.add_child(UIKit.divider())
	var footer := UIKit.hbox(10)
	footer.add_child(UIKit.label(Strings.t("language_note"), 13, UIKit.ASH))
	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(sp2)
	footer.add_child(UIKit.button("RESET DEFAULTS", _reset, Vector2(190, 42)))
	outer.add_child(footer)
	_set_tab(0)


func _set_tab(index: int) -> void:
	_tab = index
	for i in _tab_buttons.size():
		_tab_buttons[i].modulate = Color(1, 1, 1, 1) if i == index else Color(0.62, 0.58, 0.52, 1)
		_tab_buttons[i].add_theme_color_override("font_color", UIKit.GOLD if i == index else UIKit.ASH)
		_tab_buttons[i].add_theme_color_override("font_hover_color", UIKit.GOLD)
	_clear(_content)
	match index:
		0:
			_build_graphics()
		1:
			_build_audio()
		2:
			_build_controls()
		3:
			_build_game()


func _build_graphics() -> void:
	_add_cycle(Strings.t("preset"), GameState.PRESET_NAMES, "graphics_preset",
		func(v: int) -> void:
			GameState.set_setting("graphics_preset", v)
			AudioManager.ui_click())
	_add_slider(Strings.t("render_scale"), 50, 100, int(float(GameState.settings.get("render_scale", 0.85)) * 100.0), "%",
		func(v: float) -> void:
			GameState.settings["render_scale"] = v / 100.0
			SaveManager.save_settings(GameState.settings)
			GameState.apply_all_settings())
	_add_toggle(Strings.t("adaptive"), "adaptive_quality")
	_add_toggle(Strings.t("show_fps"), "show_fps")
	_add_toggle(Strings.t("blood"), "blood")
	_add_note("Quality presets tune shadows, fog, particles, draw distance and render scale at runtime. Adaptive quality lowers resolution before it drops frames.")


func _build_audio() -> void:
	for entry in [["master", Strings.t("master")], ["music", Strings.t("music")], ["sfx", Strings.t("sfx")], ["voice", Strings.t("voice")], ["environment", Strings.t("environment")]]:
		var key: String = entry[0]
		_add_slider(entry[1], 0, 100, int(float(GameState.settings.get(key, 0.8)) * 100.0), "%",
			func(v: float) -> void:
				GameState.settings[key] = v / 100.0
				SaveManager.save_settings(GameState.settings)
				AudioManager.apply_volumes(GameState.settings))
	_add_toggle(Strings.t("voice_over"), "voice_over")
	_add_toggle(Strings.t("subtitles"), "subtitles")
	_add_note("Hindi voice performance with English subtitles. All audio is an original synthesized score.")


func _build_controls() -> void:
	_add_slider(Strings.t("sensitivity"), 10, 100, int(float(GameState.settings.get("look_sensitivity", 0.42)) * 100.0), "%",
		func(v: float) -> void:
			GameState.settings["look_sensitivity"] = v / 100.0
			SaveManager.save_settings(GameState.settings))
	_add_toggle(Strings.t("invert_y"), "invert_y")
	_add_toggle(Strings.t("left_handed"), "left_handed")
	_add_slider(Strings.t("button_scale"), 80, 140, int(float(GameState.settings.get("button_scale", 1.0)) * 100.0), "%",
		func(v: float) -> void:
			GameState.settings["button_scale"] = v / 100.0
			SaveManager.save_settings(GameState.settings))
	_add_toggle(Strings.t("vibration"), "vibration")
	_add_note("Keyboard / mouse is supported on desktop: WASD move, Shift sprint, C crouch, Space jump, Left Click attack, E interact, F torch, I inventory, M map, Esc pause.")


func _build_game() -> void:
	_add_language()
	_add_cycle(Strings.t("difficulty"), ["Story", "Survival", "Nightmare"], "difficulty",
		func(v: int) -> void:
			GameState.set_setting("difficulty", v))
	_add_note("Story: generous health and enemy damage. Survival: intended experience. Nightmare: enemies hunt faster and hit twice as hard.")


func _add_language() -> void:
	var row := _row(Strings.t("language"))
	var b := UIKit.button("ENGLISH" if GameState.language() == "en" else "हिन्दी", func() -> void:
		var world := get_tree().get_first_node_in_group("game_world")
		if world != null and world.has_method("save_checkpoint"):
			world.save_checkpoint(false)
		GameState.set_setting("language", "hi" if GameState.language() == "en" else "en")
		get_tree().paused = false
		get_tree().reload_current_scene(), Vector2(220, 42))
	row.add_child(b)


func _add_note(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", UIKit.body_font())
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", UIKit.ASH)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# A wrapped label inside a ScrollContainer is measured before its final width,
	# so reserve height per estimated line instead of letting the second line clip.
	var lines := maxi(1, ceili(float(text.length()) / 80.0))
	l.custom_minimum_size = Vector2(660, maxf(36.0, float(lines) * 22.0))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(l)
	_content.add_child(UIKit.divider())


func _add_toggle(label_text: String, key: String) -> void:
	var row := _row(label_text)
	var b := UIKit.button("", Callable(), Vector2(130, 42))
	var refresh := func() -> void:
		var on := bool(GameState.settings.get(key, false))
		b.text = "ON" if on else "OFF"
		b.modulate = UIKit.GOLD if on else Color(0.7, 0.68, 0.65, 1)
	refresh.call()
	b.pressed.connect(func() -> void:
		GameState.settings[key] = not bool(GameState.settings.get(key, false))
		SaveManager.save_settings(GameState.settings)
		refresh.call()
		AudioManager.ui_click()
		GameState.apply_all_settings())
	row.add_child(b)


func _add_cycle(label_text: String, options: Array, key: String, on_change: Callable) -> void:
	var row := _row(label_text)
	var current := int(GameState.settings.get(key, 0))
	if current < 0 or current >= options.size():
		current = 0
	var b := UIKit.button("", Callable(), Vector2(240, 42))
	b.text = String(options[current]).to_upper()
	b.pressed.connect(func() -> void:
		var v := (int(GameState.settings.get(key, 0)) + 1) % options.size()
		GameState.settings[key] = v
		SaveManager.save_settings(GameState.settings)
		b.text = String(options[v]).to_upper()
		on_change.call(v))
	row.add_child(b)


func _add_slider(label_text: String, min_v: int, max_v: int, value: int, suffix: String, on_change: Callable) -> void:
	var row := _row(label_text)
	var h := UIKit.hbox(10)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.alignment = BoxContainer.ALIGNMENT_END
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = 1
	slider.value = value
	slider.custom_minimum_size = Vector2(240, 32)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(slider)
	var val := UIKit.label(str(value) + suffix, 15, UIKit.GOLD)
	val.custom_minimum_size = Vector2(56, 0)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(val)
	slider.value_changed.connect(func(v: float) -> void:
		val.text = str(int(v)) + suffix
		on_change.call(v))
	row.add_child(h)


func _row(label_text: String) -> HBoxContainer:
	var row := UIKit.hbox(12)
	row.custom_minimum_size = Vector2(700, 46)
	var l := UIKit.label(label_text, 17, UIKit.BONE)
	l.custom_minimum_size = Vector2(320, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	_content.add_child(row)
	return row


func _reset() -> void:
	GameState.reset_settings()
	_clear(_content)
	_set_tab(_tab)
	AudioManager.ui_click()


func _close() -> void:
	AudioManager.ui_back()
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		accept_event()
		_close()


func _clear(node: Node) -> void:
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()
