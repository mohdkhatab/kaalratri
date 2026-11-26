class_name GameHUD
extends CanvasLayer
## Mobile-first cinematic HUD: survival bars, objectives, subtitles, virtual stick,
## action cluster and contextual prompts.

signal action(kind: String)
signal sprint_held(state: bool)
signal pause_pressed
signal inventory_pressed
signal map_pressed

var player: Player = null
var _root: Control
var _look_area: Control
var _joystick: TouchStick
var _health_bar: ProgressBar
var _stamina_bar: ProgressBar
var _battery_bar: ProgressBar
var _health_label: Label
var _objective_label: RichTextLabel
var _chapter_label: Label
var _boss_panel: PanelContainer
var _boss_bar: ProgressBar
var _boss_name: Label
var _prompt_panel: PanelContainer
var _prompt_label: Label
var _sub_panel: PanelContainer
var _sub_speaker: Label
var _sub_hi: Label
var _sub_en: Label
var _toast: Label
var _timer_label: Label
var _fps_label: Label
var _damage: ColorRect
var _interact_btn: Button
var _torch_btn: Button
var _sprint_btn: Button
var _damage_flash := 0.0
var _sub_timer := 0.0
var _toast_tween: Tween
var _low_health_pulse := 0.0
var _scale := 1.0
var _lefty := false


func _ready() -> void:
	layer = 10
	_scale = clampf(float(GameState.settings.get("button_scale", 1.0)), 0.8, 1.4)
	_lefty = bool(GameState.settings.get("left_handed", false))
	_build()


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIKit.theme()
	add_child(_root)

	# look / drag layer (behind all buttons)
	_look_area = Control.new()
	_look_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_look_area.mouse_filter = Control.MOUSE_FILTER_STOP
	_look_area.gui_input.connect(_on_look_input)
	_root.add_child(_look_area)

	# damage / low-health vignette
	_damage = ColorRect.new()
	_damage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://resources/shaders/vignette.gdshader")
	mat.set_shader_parameter("strength", 0.9)
	mat.set_shader_parameter("redness", 0.85)
	mat.set_shader_parameter("grain", 0.0)
	_damage.material = mat
	_damage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_damage.modulate.a = 0.0
	_root.add_child(_damage)

	_build_stats()
	_build_objective()
	_build_boss_bar()
	_build_top_right()
	_build_joystick()
	_build_actions()
	_build_prompt_and_subtitles()
	_build_toast()
	_fps_label = UIKit.label("", 12, UIKit.GOLD)
	_fps_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_fps_label.offset_top = 12
	_fps_label.offset_left = -80
	_fps_label.offset_right = 80
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fps_label.visible = bool(GameState.settings.get("show_fps", false))
	_root.add_child(_fps_label)


func _build_stats() -> void:
	var panel := UIKit.panel()
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = 22
	panel.offset_top = 20
	panel.custom_minimum_size = Vector2(292, 0)
	_root.add_child(panel)
	var v := UIKit.vbox(6)
	panel.add_child(v)
	var head := UIKit.hbox(8)
	head.add_child(UIKit.label("ARJUN", 18, UIKit.GOLD, true))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	var ch := UIKit.label("I", 12, UIKit.ASH)
	ch.name = "ChapterMark"
	head.add_child(ch)
	v.add_child(head)
	var rows := [
		["HP", Color(0.72, 0.12, 0.12)],
		["STA", Color(0.35, 0.55, 0.28)],
		["TORCH", Color(0.65, 0.5, 0.16)],
	]
	var bars: Array[ProgressBar] = []
	for row in rows:
		var h := UIKit.hbox(8)
		var l := UIKit.label(String(row[0]), 11, UIKit.ASH)
		l.custom_minimum_size = Vector2(40, 0)
		h.add_child(l)
		var bar := ProgressBar.new()
		bar.min_value = 0
		bar.max_value = 100
		bar.value = 100
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(196, 10)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var fill := StyleBoxFlat.new()
		fill.bg_color = row[1]
		fill.corner_radius_top_left = 2
		fill.corner_radius_top_right = 2
		fill.corner_radius_bottom_left = 2
		fill.corner_radius_bottom_right = 2
		bar.add_theme_stylebox_override("fill", fill)
		h.add_child(bar)
		bars.append(bar)
		v.add_child(h)
	_health_bar = bars[0]
	_stamina_bar = bars[1]
	_battery_bar = bars[2]
	_health_label = UIKit.label("100", 11, UIKit.BONE)
	v.add_child(_health_label)
	_health_label.visible = false


func _build_objective() -> void:
	var panel := UIKit.panel()
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = 22
	panel.offset_top = 158
	panel.custom_minimum_size = Vector2(340, 0)
	_root.add_child(panel)
	var v := UIKit.vbox(4)
	panel.add_child(v)
	var head := UIKit.hbox(6)
	head.add_child(UIKit.label("◆", 12, UIKit.GOLD))
	head.add_child(UIKit.label(Strings.t("objective").to_upper(), 11, UIKit.GOLD))
	v.add_child(head)
	_objective_label = UIKit.wrapped("", 15, UIKit.BONE, 300)
	v.add_child(_objective_label)
	_timer_label = UIKit.label("", 16, UIKit.BLOOD)
	v.add_child(_timer_label)

	_chapter_label = UIKit.label("", 11, UIKit.ASH)
	_chapter_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_chapter_label.offset_left = -360
	_chapter_label.offset_right = -96
	_chapter_label.offset_top = 22
	_chapter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(_chapter_label)


func _build_boss_bar() -> void:
	_boss_panel = UIKit.panel()
	_boss_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_boss_panel.offset_left = -300
	_boss_panel.offset_right = 300
	_boss_panel.offset_top = 66
	_boss_panel.offset_bottom = 132
	_boss_panel.visible = false
	_root.add_child(_boss_panel)
	var v := UIKit.vbox(4)
	_boss_panel.add_child(v)
	_boss_name = UIKit.label("", 14, UIKit.BLOOD, true)
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_boss_name)
	_boss_bar = ProgressBar.new()
	_boss_bar.min_value = 0
	_boss_bar.max_value = 100
	_boss_bar.value = 100
	_boss_bar.show_percentage = false
	_boss_bar.custom_minimum_size = Vector2(540, 12)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.66, 0.05, 0.04)
	fill.corner_radius_top_left = 2
	fill.corner_radius_top_right = 2
	fill.corner_radius_bottom_left = 2
	fill.corner_radius_bottom_right = 2
	_boss_bar.add_theme_stylebox_override("fill", fill)
	v.add_child(_boss_bar)


func show_boss(boss_name: String) -> void:
	if not is_instance_valid(_boss_panel):
		return
	_boss_name.text = boss_name.to_upper()
	_boss_bar.value = 100.0
	_boss_panel.visible = true
	_boss_panel.modulate.a = 0.0
	create_tween().tween_property(_boss_panel, "modulate:a", 1.0, 0.4)


func set_boss_health(fraction: float) -> void:
	if _boss_bar:
		_boss_bar.value = clampf(fraction, 0.0, 1.0) * 100.0


func hide_boss() -> void:
	if _boss_panel:
		_boss_panel.visible = false


func _build_top_right() -> void:
	var row := UIKit.hbox(6)
	row.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	row.offset_left = -290
	row.offset_right = -22
	row.offset_top = 44
	row.alignment = BoxContainer.ALIGNMENT_END
	_root.add_child(row)
	var mk := func(t: String, sig: Signal) -> void:
		var b := UIKit.button(t, Callable(), Vector2(72, 38))
		b.add_theme_font_size_override("font_size", 11)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			AudioManager.ui_click()
			sig.emit())
		row.add_child(b)
	mk.call("MAP", map_pressed)
	mk.call("BAG", inventory_pressed)
	mk.call("II", pause_pressed)


func _build_joystick() -> void:
	_joystick = TouchStick.new()
	_joystick.deadzone = float(GameState.settings.get("deadzone", 0.18))
	var s := int(230 * _scale)
	var m := int(24 * _scale)
	if _lefty:
		_joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		_joystick.offset_right = -m
		_joystick.offset_left = -m - s
	else:
		_joystick.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		_joystick.offset_left = m
		_joystick.offset_right = m + s
	_joystick.offset_top = -m - s
	_joystick.offset_bottom = -m
	_joystick.size = Vector2(s, s)
	_joystick.moved.connect(func(v: Vector2) -> void:
		if is_instance_valid(player):
			player.touch_move = v)
	_root.add_child(_joystick)


func _circle_button(text: String, px: int, cb: Callable, accent: Color = UIKit.GOLD) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(px, px)
	b.size = Vector2(px, px)
	b.add_theme_font_size_override("font_size", max(11, int(px * 0.16)))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.042, 0.038, 0.68)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.75)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.corner_radius_top_left = px / 2
	sb.corner_radius_top_right = px / 2
	sb.corner_radius_bottom_left = px / 2
	sb.corner_radius_bottom_right = px / 2
	b.add_theme_stylebox_override("normal", sb)
	var hov := sb.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.2, 0.16, 0.07, 0.85)
	hov.border_color = accent
	b.add_theme_stylebox_override("hover", hov)
	var pr := sb.duplicate() as StyleBoxFlat
	pr.bg_color = Color(0.3, 0.09, 0.06, 0.9)
	pr.border_color = UIKit.BLOOD
	b.add_theme_stylebox_override("pressed", pr)
	if cb.is_valid():
		b.pressed.connect(cb)
	return b


func _build_actions() -> void:
	var s := _scale
	var right := 1.0 if not _lefty else -1.0
	var cluster := Control.new()
	cluster.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cluster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(cluster)

	var attack := _circle_button("HIT", int(104 * s), func() -> void: action.emit("attack"), UIKit.BLOOD)
	_place_bottom(attack, -150.0 * right, -168.0 * s, 104.0 * s)
	cluster.add_child(attack)

	_interact_btn = _circle_button("USE", int(86 * s), func() -> void: action.emit("interact"), UIKit.GOLD)
	_place_bottom(_interact_btn, -286.0 * right, -118.0 * s, 86.0 * s)
	cluster.add_child(_interact_btn)

	var jump := _circle_button("JUMP", int(80 * s), func() -> void: action.emit("jump"))
	_place_bottom(jump, -118.0 * right, -304.0 * s, 80.0 * s)
	cluster.add_child(jump)

	var crouch := _circle_button("DUCK", int(70 * s), func() -> void: action.emit("crouch"))
	_place_bottom(crouch, -296.0 * right, -260.0 * s, 70.0 * s)
	cluster.add_child(crouch)

	_sprint_btn = _circle_button("RUN", int(74 * s), Callable())
	_place_bottom(_sprint_btn, -206.0 * right, -296.0 * s, 74.0 * s)
	_sprint_btn.button_down.connect(func() -> void:
		_sprint_btn.modulate = UIKit.GOLD
		sprint_held.emit(true))
	_sprint_btn.button_up.connect(func() -> void:
		_sprint_btn.modulate = Color.WHITE
		sprint_held.emit(false))
	cluster.add_child(_sprint_btn)

	_torch_btn = _circle_button("LAMP", int(70 * s), func() -> void: action.emit("flashlight"), UIKit.TEAL)
	_place_bottom(_torch_btn, -374.0 * right, -190.0 * s, 70.0 * s)
	cluster.add_child(_torch_btn)



func _place_bottom(c: Control, x_from_right: float, y_from_bottom: float, size_px: float) -> void:
	if _lefty:
		c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		c.offset_left = -x_from_right
		c.offset_right = -x_from_right + size_px
	else:
		c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		c.offset_right = x_from_right
		c.offset_left = x_from_right - size_px
	c.offset_bottom = y_from_bottom
	c.offset_top = y_from_bottom - size_px


func _build_prompt_and_subtitles() -> void:
	_prompt_panel = UIKit.panel()
	_prompt_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt_panel.offset_left = -230
	_prompt_panel.offset_right = 230
	_prompt_panel.offset_top = -238
	_prompt_panel.offset_bottom = -192
	_prompt_panel.modulate.a = 0.0
	_root.add_child(_prompt_panel)
	_prompt_label = UIKit.label("", 15, UIKit.GOLD)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_prompt_panel.add_child(_prompt_label)

	_sub_panel = UIKit.panel()
	_sub_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_sub_panel.offset_left = -420
	_sub_panel.offset_right = 420
	_sub_panel.offset_top = -176
	_sub_panel.offset_bottom = -104
	_sub_panel.modulate.a = 0.0
	_root.add_child(_sub_panel)
	var sv := UIKit.vbox(2)
	_sub_panel.add_child(sv)
	_sub_speaker = UIKit.label("", 12, UIKit.GOLD)
	sv.add_child(_sub_speaker)
	_sub_hi = UIKit.label("", 19, UIKit.BONE, false, true)
	_sub_hi.add_theme_font_override("font", UIKit.hindi_font())
	sv.add_child(_sub_hi)
	_sub_en = UIKit.label("", 14, UIKit.ASH, false, true)
	sv.add_child(_sub_en)


func _build_toast() -> void:
	_toast = UIKit.label("", 16, UIKit.GOLD, false, true)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_left = -350
	_toast.offset_right = 350
	_toast.offset_top = 84
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func bind_player(p: Player) -> void:
	player = p
	p.health_changed.connect(_on_health)
	p.stamina_changed.connect(_on_stamina)
	p.battery_changed.connect(_on_battery)
	p.prompt_changed.connect(set_prompt)
	p.damaged.connect(_on_damaged)
	p.flashlight_changed.connect(_on_torch)
	_on_health(p.health, Player.MAX_HEALTH)
	_on_stamina(p.stamina, Player.MAX_STAMINA)
	_on_battery(p.battery, Player.MAX_BATTERY)
	_on_torch(p.flashlight_on)


func _on_health(v: float, max_v: float) -> void:
	if _health_bar:
		_health_bar.value = v / max_v * 100.0


func _on_stamina(v: float, max_v: float) -> void:
	if _stamina_bar:
		_stamina_bar.value = v / max_v * 100.0


func _on_battery(v: float, max_v: float) -> void:
	if _battery_bar:
		_battery_bar.value = v / max_v * 100.0


func _on_torch(on: bool) -> void:
	if _torch_btn:
		_torch_btn.modulate = UIKit.GOLD if on else Color(0.65, 0.65, 0.65, 0.8)


func _on_damaged(_amount: float) -> void:
	_damage_flash = 1.0
	if is_instance_valid(player):
		var cam := get_tree().get_first_node_in_group("camera_rig")
		if cam != null and cam.has_method("shake"):
			cam.shake(0.9)


func set_prompt(text: String) -> void:
	if not is_instance_valid(_prompt_panel):
		return
	if text.is_empty():
		_prompt_panel.modulate.a = 0.0
		if _interact_btn:
			_interact_btn.modulate = Color(0.6, 0.6, 0.6, 0.55)
	else:
		_prompt_label.text = text
		_prompt_panel.modulate.a = 1.0
		if _interact_btn:
			_interact_btn.modulate = Color.WHITE
			_interact_btn.text = "USE"


func set_objective(text: String, progress: String = "") -> void:
	if not is_instance_valid(_objective_label):
		return
	_objective_label.text = text + ("\n" + progress if not progress.is_empty() else "")


func set_chapter(index: int) -> void:
	var ch := ChapterDefs.get_chapter(index)
	if ch.is_empty():
		return
	_chapter_label.text = "%s  ·  %s" % [String(ch.get("subtitle", "")).to_upper(), String(ch.get("title", "")).to_upper()]
	_chapter_label.visible = true


func set_timer(seconds: float) -> void:
	if seconds <= 0.0:
		_timer_label.text = ""
	else:
		_timer_label.text = "SURVIVE  %02d:%02d" % [int(seconds) / 60, int(seconds) % 60]


func toast(text: String) -> void:
	_toast.text = text
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.8)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.6)


func subtitle(speaker: String, hi: String, en: String, duration: float = 5.0) -> void:
	_sub_speaker.text = speaker
	_sub_hi.text = hi
	_sub_en.text = en if bool(GameState.settings.get("subtitles", true)) else ""
	_sub_panel.modulate.a = 1.0
	_sub_timer = duration
	if _sub_timer > 0.0 and not is_instance_valid(_sub_panel):
		return


func _process(delta: float) -> void:
	if _sub_timer > 0.0:
		_sub_timer -= delta
		if _sub_timer <= 0.0 and is_instance_valid(_sub_panel):
			_sub_panel.modulate.a = 0.0
	_damage_flash = maxf(0.0, _damage_flash - delta * 1.9)
	var low := 0.0
	if is_instance_valid(player) and player.health < 32.0 and not player.dead:
		_low_health_pulse += delta * 3.2
		low = 0.16 + (sin(_low_health_pulse) * 0.5 + 0.5) * 0.16
	if is_instance_valid(_damage):
		_damage.modulate.a = clampf(maxf(_damage_flash * 0.75, low), 0.0, 1.0)
	if _fps_label.visible:
		_fps_label.text = "%d FPS · %d draws" % [Engine.get_frames_per_second(),
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]


func _on_look_input(event: InputEvent) -> void:
	if player == null or not is_instance_valid(player):
		return
	var cam := get_tree().get_first_node_in_group("camera_rig")
	if cam == null:
		return
	if event is InputEventScreenDrag:
		cam.apply_look((event as InputEventScreenDrag).relative)
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT:
		cam.apply_look((event as InputEventMouseMotion).relative)


func reset_input() -> void:
	if _joystick:
		_joystick.reset()
	if is_instance_valid(player):
		player.touch_move = Vector2.ZERO
	if _sprint_btn:
		_sprint_btn.modulate = Color.WHITE


func set_visible_ui(state: bool) -> void:
	_root.visible = state
