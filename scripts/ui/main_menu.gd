extends Node3D
## Main menu: cinematic diorama + fully functional navigation and save management.

const GAME_SCENE := "res://scenes/game_world.tscn"
const LOBBY_SCENE := "res://scenes/ui/multiplayer_lobby.tscn"

var _ui_root: Control
var _modal_root: Control
var _modal_body: VBoxContainer
var _modal_title: Label
var _continue: Button
var _title_hint: Label
var _toast: Label
var _fade: ColorRect
var _starting := false
var _t := 0.0
var _whisper_timer: Timer
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	DisplayServer.screen_set_keep_on(false)
	_rng.randomize()
	GameState.apply_all_settings()
	var backdrop: Node = load("res://scripts/ui/menu_backdrop.gd").new()
	add_child(backdrop)
	_build_ui()
	AudioManager.play_music("menu", 2.8)
	AudioManager.play_ambience("wind_loop", 3.0)
	_whisper_timer = Timer.new()
	_whisper_timer.wait_time = _rng.randf_range(14.0, 26.0)
	_whisper_timer.autostart = true
	_whisper_timer.timeout.connect(_ambient_scare)
	add_child(_whisper_timer)
	_refresh_continue()
	create_tween().tween_property(_ui_root, "modulate:a", 1.0, 1.2).from(0.0)


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(_title_hint):
		_title_hint.modulate.a = 0.55 + sin(_t * 1.4) * 0.2


func _ambient_scare() -> void:
	AudioManager.play_sfx("whisper_%d" % _rng.randi_range(1, 3), -22.0, _rng.randf_range(0.85, 1.1))
	_whisper_timer.wait_time = _rng.randf_range(14.0, 30.0)


func _build_ui() -> void:
	var layer: CanvasLayer = $UI
	_ui_root = Control.new()
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.theme = UIKit.theme()
	_ui_root.modulate.a = 0.0
	layer.add_child(_ui_root)

	# left readability gradient
	var shade := TextureRect.new()
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	grad.colors = PackedColorArray([Color(0.01, 0.008, 0.006, 0.9), Color(0.01, 0.008, 0.006, 0.55), Color(0, 0, 0, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 0)
	gt.width = 256
	gt.height = 4
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.anchor_right = 0.78
	shade.anchor_bottom = 1.0
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(shade)

	var vig := ColorRect.new()
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vm := ShaderMaterial.new()
	vm.shader = load("res://resources/shaders/vignette.gdshader")
	vm.set_shader_parameter("strength", 0.6)
	vig.material = vm
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_root.add_child(vig)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 62)
	margin.add_theme_constant_override("margin_right", 62)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_bottom", 26)
	_ui_root.add_child(margin)

	var col := UIKit.vbox(0)
	margin.add_child(col)

	# top bar
	var top := UIKit.hbox(12)
	top.add_child(UIKit.label("DEVRAJPUR · 26°N 79°E", 12, Color(0.55, 0.48, 0.36, 0.9)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	var lang_btn := UIKit.button("EN  ·  हिं", _toggle_language, Vector2(120, 38))
	lang_btn.add_theme_font_size_override("font_size", 14)
	top.add_child(lang_btn)
	top.add_child(UIKit.label("v1.0.0", 12, Color(0.55, 0.48, 0.36, 0.9)))
	col.add_child(top)

	col.add_child(UIKit.spacer(0, true))

	var kicker := UIKit.label("· A N   O R I G I N A L   I N D I A N   H O R R O R ·", 12, UIKit.GOLD_DIM)
	kicker.add_theme_constant_override("line_spacing", 0)
	col.add_child(kicker)

	var big := UIKit.title("KAALRATRI", 74, UIKit.GOLD)
	big.add_theme_constant_override("outline_size", 10)
	big.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02, 0.9))
	big.add_theme_constant_override("shadow_offset_x", 2)
	big.add_theme_constant_override("shadow_offset_y", 4)
	col.add_child(big)

	var line := UIKit.label("T H E   C U R S E   O F   I N D I A", 16, UIKit.BONE)
	col.add_child(line)
	var hindi := UIKit.label("कालरात्रि — भारत का श्राप", 20, Color(0.72, 0.62, 0.42, 1.0))
	hindi.add_theme_font_override("font", UIKit.hindi_font())
	col.add_child(hindi)

	col.add_child(UIKit.spacer(14))
	_title_hint = UIKit.label("A night that remembers your name. A village that will not let you leave.", 14, Color(0.68, 0.64, 0.58, 0.9))
	col.add_child(_title_hint)
	col.add_child(UIKit.spacer(22))

	var menu := UIKit.vbox(4)
	menu.custom_minimum_size = Vector2(340, 0)
	menu.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_continue = _menu_button(Strings.t("continue"), _on_continue)
	menu.add_child(_continue)
	menu.add_child(_menu_button(Strings.t("new_game"), _open_new_game))
	menu.add_child(_menu_button(Strings.t("chapters"), _open_chapters))
	menu.add_child(_menu_button(Strings.t("multiplayer"), _open_multiplayer))
	menu.add_child(_menu_button(Strings.t("settings"), _open_settings))
	menu.add_child(_menu_button(Strings.t("credits"), _open_credits))
	menu.add_child(_menu_button(Strings.t("quit"), _confirm_quit))
	col.add_child(menu)
	col.add_child(UIKit.spacer(12))

	var bottom := UIKit.hbox(14)
	bottom.add_child(UIKit.label("GODOT 4.7.2 · MOBILE RENDERER · ORIGINAL SCORE", 11, Color(0.5, 0.45, 0.38, 0.9)))
	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(sp2)
	bottom.add_child(UIKit.label("WASD / TOUCH · 30–60 FPS TARGET", 11, Color(0.5, 0.45, 0.38, 0.9)))
	col.add_child(bottom)

	_toast = UIKit.label("", 15, UIKit.GOLD)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.offset_top = -108
	_toast.offset_bottom = -78
	_toast.offset_left = -300
	_toast.offset_right = 300
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	_ui_root.add_child(_toast)

	_fade = ColorRect.new()
	_fade.color = Color(0.005, 0.004, 0.004, 1.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	_ui_root.add_child(_fade)

	_modal_root = null


func _menu_button(text: String, cb: Callable) -> Button:
	var b := UIKit.button(text, Callable(), Vector2(340, 42))
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 15)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := UIKit.theme().get_stylebox(state, "Button").duplicate() as StyleBoxFlat
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		b.add_theme_stylebox_override(state, sb)
	b.pressed.connect(func() -> void: AudioManager.ui_click())
	b.pressed.connect(cb)
	b.mouse_entered.connect(func() -> void: AudioManager.play_sfx("ui_hover", -20.0))
	return b


func _toggle_language() -> void:
	var next := "hi" if GameState.language() == "en" else "en"
	GameState.set_setting("language", next)
	AudioManager.ui_click()
	_fade.modulate.a = 1.0
	await get_tree().process_frame
	get_tree().reload_current_scene()


func _refresh_continue() -> void:
	if not is_instance_valid(_continue):
		return
	var info := _latest_save()
	if GameState.is_playing and GameState.has_profile():
		var idx := GameState.chapter()
		var ch := ChapterDefs.get_chapter(idx)
		_continue.text = "%s — %s" % [Strings.t("continue"), String(ch.get("title", "Chapter")).to_upper()]
		_continue.disabled = false
	elif not info.is_empty():
		var ch := ChapterDefs.get_chapter(int(info.get("chapter", 0)))
		_continue.text = "%s — %s" % [Strings.t("continue"), String(ch.get("title", "Chapter")).to_upper()]
		_continue.disabled = false
	else:
		_continue.text = Strings.t("continue")
		_continue.disabled = true


func _latest_save() -> Dictionary:
	var best := {}
	var best_stamp := ""
	for slot in range(0, SaveManager.MAX_SLOT + 1):
		var d := SaveManager.load_slot(slot)
		if d.is_empty():
			continue
		var stamp := String(d.get("updated", d.get("saved_at", "")))
		if stamp > best_stamp:
			best_stamp = stamp
			best = d
			best["slot"] = slot
	return best


func _on_continue() -> void:
	AudioManager.ui_click()
	if GameState.is_playing and GameState.has_profile():
		_go_game()
		return
	var info := _latest_save()
	if info.is_empty():
		_toast_message("No saved journey found. Start a new game.")
		return
	if not GameState.load_profile(int(info.get("slot", 1))):
		_toast_message("Save data could not be read.")
		return
	_go_game()


func _go_game() -> void:
	if _starting:
		return
	_starting = true
	AudioManager.stop_ambience(0.6)
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.65)
	await tw.finished
	get_tree().change_scene_to_file(GAME_SCENE)


func _go_lobby() -> void:
	if _starting:
		return
	_starting = true
	var tw := create_tween()
	tw.tween_property(_fade, "modulate:a", 1.0, 0.5)
	await tw.finished
	get_tree().change_scene_to_file(LOBBY_SCENE)


func _open_multiplayer() -> void:
	if ResourceLoader.exists(LOBBY_SCENE):
		_go_lobby()
	else:
		_toast_message("Multiplayer lobby unavailable in this build.")


# -------------------------------------------------------------------- modals
func _open_modal(title_text: String, subtitle: String = "") -> VBoxContainer:
	_close_modal()
	_modal_root = Control.new()
	_modal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_modal_root.modulate.a = 0.0
	_ui_root.add_child(_modal_root)
	var dim := ColorRect.new()
	dim.color = Color(0.012, 0.01, 0.008, 0.86)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_modal_root.add_child(center)
	var panel := UIKit.panel()
	panel.custom_minimum_size = Vector2(830, 570)
	center.add_child(panel)
	var outer := UIKit.vbox(12)
	panel.add_child(outer)

	var head := UIKit.hbox(12)
	var titles := UIKit.vbox(0)
	_modal_title = UIKit.title(title_text, 30, UIKit.GOLD)
	titles.add_child(_modal_title)
	if not subtitle.is_empty():
		titles.add_child(UIKit.label(subtitle, 13, UIKit.ASH))
	head.add_child(titles)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var close_b := UIKit.button("CLOSE  ✕", _close_modal, Vector2(140, 40))
	close_b.add_theme_font_size_override("font_size", 14)
	close_b.pressed.connect(func() -> void: AudioManager.ui_click())
	head.add_child(close_b)
	outer.add_child(head)
	outer.add_child(UIKit.divider())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	_modal_body = UIKit.vbox(10)
	_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_body.custom_minimum_size = Vector2(760, 0)
	scroll.add_child(_modal_body)
	create_tween().tween_property(_modal_root, "modulate:a", 1.0, 0.16)
	return _modal_body


func _close_modal() -> void:
	if is_instance_valid(_modal_root):
		_modal_root.queue_free()
	_modal_root = null


func _open_new_game() -> void:
	var body := _open_modal(Strings.t("new_game"), "Choose a slot. Your journey is saved at every chapter checkpoint.")
	var diff_row := UIKit.hbox(12)
	diff_row.add_child(UIKit.label(Strings.t("difficulty"), 16, UIKit.BONE))
	var diff_btn := UIKit.button("", Callable(), Vector2(220, 42))
	var diff_names := ["STORY", "SURVIVAL", "NIGHTMARE"]
	var diff := clampi(int(GameState.settings.get("difficulty", 1)), 0, 2)
	diff_btn.text = diff_names[diff]
	diff_btn.pressed.connect(func() -> void:
		diff = (diff + 1) % 3
		diff_btn.text = diff_names[diff]
		AudioManager.ui_click())
	diff_row.add_child(diff_btn)
	diff_row.add_child(UIKit.label("Enemies, damage and resources scale with difficulty.", 12, UIKit.ASH))
	body.add_child(diff_row)
	body.add_child(UIKit.divider())

	for slot in range(1, SaveManager.MAX_SLOT + 1):
		var info := SaveManager.slot_info(slot)
		var row := UIKit.hbox(10)
		var b := UIKit.button("", Callable(), Vector2(620, 84))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 16)
		if info.is_empty():
			b.text = "SLOT %d\n%s" % [slot, Strings.t("empty_slot")]
			b.pressed.connect(func() -> void:
				_start_new(slot, diff))
		else:
			var ch := ChapterDefs.get_chapter(int(info.get("chapter", 0)))
			var mins := int(float(info.get("playtime", 0.0)) / 60.0)
			b.text = "SLOT %d  ·  %s\n%s  ·  %s  ·  %s  ·  %d min  ·  %d secrets" % [
				slot, String(ch.get("subtitle", "")).to_upper(),
				String(ch.get("title", "")),
				ChapterDefs.preset_name(int(info.get("difficulty", 1))),
				String(info.get("updated", "")).substr(0, 10), mins, int(info.get("collectibles", 0))]
			b.pressed.connect(func() -> void:
				_confirm("Overwrite slot %d? The existing journey will be lost." % slot, func() -> void: _start_new(slot, diff)))
		row.add_child(b)
		if not info.is_empty():
			var del := UIKit.button(Strings.t("delete"), Callable(), Vector2(150, 84))
			del.add_theme_font_size_override("font_size", 14)
			del.pressed.connect(func() -> void:
				_confirm("Delete slot %d permanently?" % slot, func() -> void:
					SaveManager.delete_slot(slot)
					AudioManager.play_sfx("ui_back", -6.0)
					_open_new_game()))
			row.add_child(del)
		body.add_child(row)
	body.add_child(UIKit.spacer(10))
	if SaveManager.slot_info(SaveManager.AUTO_SLOT).is_empty():
		body.add_child(UIKit.label("Automatic checkpoints are stored separately in slot AUTO.", 12, UIKit.ASH))


func _start_new(slot: int, difficulty: int) -> void:
	GameState.settings["difficulty"] = difficulty
	SaveManager.save_settings(GameState.settings)
	GameState.new_profile(slot, 0)
	GameState.save_profile()
	_go_game()


func _open_chapters() -> void:
	if not GameState.has_profile():
		GameState.new_profile(1, 0)
		GameState.save_profile()
	var body := _open_modal(Strings.t("chapters"), "Replay any chapter you have reached. Progress is saved to this journey.")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	var unlocked: Array = GameState.profile.get("unlocked", [0])
	var completed: Array = GameState.profile.get("completed", [])
	for i in ChapterDefs.count():
		var ch := ChapterDefs.get_chapter(i)
		var is_unlocked: bool = unlocked.has(i)
		var b := UIKit.button("", Callable(), Vector2(372, 82))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 15)
		var mark := "✓  " if completed.has(i) else ""
		b.text = "%s%s  ·  %s\n%s" % [mark, String(ch.get("subtitle", "")), String(ch.get("title", "")), String(ch.get("title_hi", ""))]
		if not is_unlocked:
			b.text = "%s — %s\n%s" % [String(ch.get("subtitle", "")), Strings.t("locked"), String(ch.get("title", ""))]
			b.disabled = true
		else:
			b.pressed.connect(func() -> void:
				GameState.profile["position_chapter"] = -1
				GameState.profile["mission_step"] = -1
				GameState.profile["mission_counts"] = {}
				GameState.profile["position"] = []
				GameState.profile["health"] = 100.0
				GameState.profile["battery"] = 100.0
				GameState.set_chapter(i)
				_go_game())
		grid.add_child(b)
	body.add_child(UIKit.spacer(8))
	var collected := (GameState.profile.get("collectibles", []) as Array).size()
	body.add_child(UIKit.label("Secrets found: %d / %d" % [collected, ChapterDefs.COLLECTIBLES.size()], 13, UIKit.ASH))


func _open_settings() -> void:
	var panel := SettingsPanel.new()
	_ui_root.add_child(panel)
	panel.closed.connect(func() -> void: AudioManager.ui_click())


func _open_credits() -> void:
	var body := _open_modal(Strings.t("credits"), "KAALRATRI · v1.0.0")
	var cred := UIKit.rich("", 16, UIKit.BONE)
	cred.custom_minimum_size = Vector2(750, 360)
	var lang_idx := 0 if GameState.language() == "en" else 1
	cred.text = Strings.TEXT["credits_body"][lang_idx]
	body.add_child(cred)
	body.add_child(UIKit.spacer(8))
	body.add_child(UIKit.label("All content original or licensed. No copyrighted assets were used.", 12, UIKit.ASH))


func _confirm_quit() -> void:
	_confirm("Leave Devrajpur and close the game?", func() -> void: get_tree().quit())


func _confirm(message: String, on_yes: Callable) -> void:
	var body := _open_modal("CONFIRM", "")
	body.add_child(UIKit.wrapped(message, 17, UIKit.BONE, 740))
	body.add_child(UIKit.spacer(14))
	var row := UIKit.hbox(10)
	var yes := UIKit.button(Strings.t("confirm"), func() -> void:
		AudioManager.ui_click()
		_close_modal()
		on_yes.call(), Vector2(240, 48))
	var no := UIKit.button(Strings.t("cancel"), func() -> void:
		AudioManager.ui_click()
		_close_modal(), Vector2(240, 48))
	row.add_child(yes)
	row.add_child(no)
	body.add_child(row)


func _toast_message(text: String) -> void:
	_toast.text = text
	var tw := create_tween()
	tw.tween_property(_toast, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.6)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.5)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		if is_instance_valid(_modal_root):
			_close_modal()
			get_viewport().set_input_as_handled()
		else:
			_confirm_quit()
			get_viewport().set_input_as_handled()
