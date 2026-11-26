class_name MultiplayerLobby
extends Control
## Real ENet LAN lobby: host/join, player roster, chat, ready state and session start.
## The host is authoritative for the shared session chapter.

var _status: Label
var _roster: VBoxContainer
var _chat_log: RichTextLabel
var _chat_input: LineEdit
var _name_input: LineEdit
var _addr_input: LineEdit
var _host_btn: Button
var _join_btn: Button
var _start_btn: Button
var _leave_btn: Button
var _panel: PanelContainer
var _connecting := false


func _ready() -> void:
	theme = UIKit.theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()
	Net.lobby_changed.connect(_refresh)
	Net.player_list_changed.connect(_refresh)
	Net.chat_message.connect(_on_chat)
	Net.connection_failed.connect(_on_error)
	Net.server_disconnected.connect(_on_disconnect)
	Net.connected_ok.connect(func() -> void:
		_connecting = false
		_refresh())
	Net.session_started.connect(func(_c: int) -> void: _connecting = false)
	_refresh()


func _build() -> void:
	var bg := UIKit.gradient_rect(Color(0.05, 0.012, 0.01), Color(0.005, 0.004, 0.004))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var vig := ColorRect.new()
	vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vm := ShaderMaterial.new()
	vm.shader = load("res://resources/shaders/vignette.gdshader")
	vm.set_shader_parameter("strength", 0.7)
	vig.material = vm
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vig)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 70)
	margin.add_theme_constant_override("margin_right", 70)
	margin.add_theme_constant_override("margin_top", 42)
	margin.add_theme_constant_override("margin_bottom", 34)
	add_child(margin)
	var v := UIKit.vbox(10)
	margin.add_child(v)
	var head := UIKit.hbox(12)
	head.add_child(UIKit.title("LAN RITUAL", 36, UIKit.GOLD))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(UIKit.label("ENET · PORT 24671 · DEVRAJPUR LOCAL CO-OP", 12, UIKit.ASH))
	_leave_btn = UIKit.button("BACK", _back, Vector2(120, 42))
	head.add_child(_leave_btn)
	v.add_child(head)
	v.add_child(UIKit.label("LAN co-op shares the chapter, world and live avatars. Story progress is kept per player; cloud saves and matchmaking require the Nakama service.", 13, UIKit.ASH, false, true))
	v.add_child(UIKit.divider())

	var body := UIKit.hbox(14)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body)
	# left controls
	var left := UIKit.panel()
	left.custom_minimum_size = Vector2(380, 0)
	body.add_child(left)
	var lv := UIKit.vbox(10)
	left.add_child(lv)
	lv.add_child(UIKit.label("RITUAL NAME", 11, UIKit.GOLD))
	_name_input = LineEdit.new()
	_name_input.text = "Arjun" if GameState.chapter() % 2 == 0 else "Meera"
	_name_input.custom_minimum_size = Vector2(320, 42)
	lv.add_child(_name_input)
	lv.add_child(UIKit.label("HOST ADDRESS", 11, UIKit.GOLD))
	_addr_input = LineEdit.new()
	_addr_input.text = "127.0.0.1"
	_addr_input.custom_minimum_size = Vector2(320, 42)
	lv.add_child(_addr_input)
	_host_btn = UIKit.button("HOST GAME", _host, Vector2(320, 48))
	lv.add_child(_host_btn)
	_join_btn = UIKit.button("JOIN GAME", _join, Vector2(320, 48))
	lv.add_child(_join_btn)
	_start_btn = UIKit.button("BEGIN RITUAL", _start, Vector2(320, 52))
	_start_btn.disabled = true
	lv.add_child(_start_btn)
	_status = UIKit.label("Offline. Host a ritual or join a friend.", 13, UIKit.ASH, false, true)
	_status.custom_minimum_size = Vector2(320, 0)
	lv.add_child(_status)
	var ip_label := UIKit.label("This device: " + _local_ip(), 11, UIKit.ASH)
	lv.add_child(ip_label)
	lv.add_child(UIKit.spacer(0, true))
	lv.add_child(UIKit.label("Only players on the same network (or a forwarded port) can join. No account data leaves the device.", 11, UIKit.ASH, false, true))

	# roster
	var mid := UIKit.panel()
	mid.custom_minimum_size = Vector2(300, 0)
	body.add_child(mid)
	var mv := UIKit.vbox(8)
	mid.add_child(mv)
	mv.add_child(UIKit.label("SURVIVORS", 12, UIKit.GOLD))
	_roster = UIKit.vbox(6)
	mv.add_child(_roster)
	mv.add_child(UIKit.spacer(0, true))
	var glitch := UIKit.label("“Do not let go of the torch.”", 12, Color(0.55, 0.45, 0.35))
	mv.add_child(glitch)

	# chat
	var right := UIKit.panel()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	var rv := UIKit.vbox(8)
	right.add_child(rv)
	rv.add_child(UIKit.label("WHISPERS", 12, UIKit.GOLD))
	_chat_log = UIKit.rich("", 14, UIKit.BONE)
	_chat_log.custom_minimum_size = Vector2(420, 320)
	_chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(_chat_log)
	var chat_row := UIKit.hbox(8)
	_chat_input = LineEdit.new()
	_chat_input.placeholder_text = "Speak into the dark..."
	_chat_input.custom_minimum_size = Vector2(300, 42)
	_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_input.text_submitted.connect(func(_t: String) -> void: _send_chat())
	chat_row.add_child(_chat_input)
	chat_row.add_child(UIKit.button("SEND", _send_chat, Vector2(100, 42)))
	rv.add_child(chat_row)


func _local_ip() -> String:
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254"):
			return a
	return "127.0.0.1"


func _host() -> void:
	var name := _name_input.text.strip_edges()
	if name.is_empty():
		name = "Arjun"
	AudioManager.ui_click()
	_status.text = "Opening the ritual..."
	var err := Net.host(Net.DEFAULT_PORT, name)
	if err != OK:
		_status.text = "Could not host. Port %d may be in use." % Net.DEFAULT_PORT
	else:
		_status.text = "Hosting on %s:%d" % [_local_ip(), Net.DEFAULT_PORT]
		_chat_log.text = "[color=#b89a52]The ritual circle is open.[/color]\n"
	_refresh()


func _join() -> void:
	AudioManager.ui_click()
	var addr := _addr_input.text.strip_edges()
	if addr.is_empty():
		addr = "127.0.0.1"
	_status.text = "Reaching %s..." % addr
	_connecting = true
	var err := Net.join(addr, Net.DEFAULT_PORT, _name_input.text.strip_edges())
	if err != OK:
		_status.text = "Could not reach %s." % addr
		_connecting = false
	_refresh()


func _start() -> void:
	if not Net.is_host:
		return
	AudioManager.ui_click()
	Net.start_session(GameState.chapter())


func _send_chat() -> void:
	var text := _chat_input.text.strip_edges()
	if text.is_empty() or multiplayer.multiplayer_peer == null:
		return
	_chat_input.text = ""
	Net.send_chat(text)


func _on_chat(from_id: int, from_name: String, text: String) -> void:
	var col := "#d9b45b" if from_id == multiplayer.get_unique_id() else "#ece2cc"
	_chat_log.text += "[color=%s]%s:[/color] %s\n" % [col, from_name, text]
	AudioManager.play_sfx("dialogue", -18.0)


func _on_error(reason: String) -> void:
	_status.text = reason
	_connecting = false
	_refresh()


func _on_disconnect() -> void:
	_status.text = "The host left the ritual."
	_chat_log.text += "[color=#a3262b]Connection lost.[/color]\n"
	_refresh()


func _refresh() -> void:
	if _status == null:
		return
	var active := Net.lobby_status != "offline"
	_host_btn.disabled = active
	_join_btn.disabled = active
	_start_btn.disabled = not Net.is_host or Net.players.size() < 1
	_start_btn.visible = Net.is_host
	_name_input.editable = not active
	_addr_input.editable = not active
	if active:
		var n: int = Net.players.size()
		_status.text = ("HOSTING" if Net.is_host else "CONNECTED") + " · %d survivor%s · port %d" % [n, "" if n == 1 else "s", Net.DEFAULT_PORT]
	else:
		if not _connecting:
			_status.text = "Offline. Host a ritual or join a friend."
	for c in _roster.get_children():
		c.queue_free()
	if Net.players.is_empty():
		_roster.add_child(UIKit.label("No one yet.", 13, UIKit.ASH))
	else:
		for id in Net.players.keys():
			var p: Dictionary = Net.players[id]
			var row := UIKit.hbox(8)
			row.add_child(UIKit.label("◆", 12, UIKit.GOLD))
			var nm := String(p.get("name", "Survivor"))
			if id == multiplayer.get_unique_id():
				nm += "  (you)"
			row.add_child(UIKit.label(nm, 14, UIKit.BONE))
			_roster.add_child(row)


func _back() -> void:
	Net.close()
	AudioManager.ui_click()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_back()
