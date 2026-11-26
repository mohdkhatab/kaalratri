extends Node
## Development / QA harness. Inert in exported builds unless user args are supplied.
## Usage examples:
##   godot --path . -- --scene=res://scenes/ui/main_menu.tscn --capture=/tmp/menu.png --delay=3
##   godot --path . -- --chapter=3 --capture=/tmp/game.png --delay=6 --fps

var _args := {}
var _fps_accum := 0.0
var _fps_frames := 0
var _capture_path := ""
var _capture_delay := 2.0
var _quit_at := -1.0
var _elapsed := 0.0
var _fps_log := false
var _started := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_user_args():
		var a := String(arg)
		if not a.begins_with("--"):
			continue
		var body := a.substr(2)
		var eq := body.find("=")
		if eq >= 0:
			_args[body.substr(0, eq)] = body.substr(eq + 1)
		else:
			_args[body] = "1"
	_fps_log = _args.has("fps")
	if _args.has("skipintro"):
		GameState.settings["dev_skip_intro"] = true
	_capture_path = String(_args.get("capture", ""))
	_capture_delay = float(_args.get("delay", "2.0"))
	_quit_at = float(_args.get("quit", "-1"))
	if not _args.is_empty():
		print("[DevHarness] args=", _args)
	call_deferred("_boot")


func _boot() -> void:
	if _started:
		return
	_started = true
	if _args.has("scene"):
		await get_tree().process_frame
		get_tree().change_scene_to_file(String(_args["scene"]))
	elif _args.has("chapter"):
		await get_tree().process_frame
		GameState.new_profile(1, int(_args["chapter"]))
		GameState.save_profile()
		get_tree().change_scene_to_file("res://scenes/game_world.tscn")
	if _args.has("openui"):
		_open_ui_later(String(_args.get("openui", "")))
	if _args.has("net-host") or _args.has("net-join"):
		_net_test.call_deferred()
	if _args.has("test"):
		await get_tree().create_timer(0.6).timeout
		var runner: Node = load("res://tests/playtest_runner.gd").new()
		runner.name = "PlaytestRunner"
		get_tree().root.add_child(runner)
	if not _capture_path.is_empty():
		await get_tree().create_timer(_capture_delay).timeout
		if _args.has("dump-ui"):
			_dump_controls(get_tree().root, 0)
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		if img != null and not img.is_empty():
			var err := img.save_png(_capture_path)
			print("[DevHarness] capture %s -> %s (%dx%d)" % [_capture_path, error_string(err), img.get_width(), img.get_height()])
		else:
			push_error("[DevHarness] empty viewport capture")
		if not _args.has("stay"):
			get_tree().quit()


func _process(delta: float) -> void:
	_elapsed += delta
	if _fps_log:
		_fps_accum += delta
		_fps_frames += 1
		if _fps_accum >= 2.0:
			print("[DevHarness] fps=%.1f frame=%.1fms draw_calls=%d objects=%d" % [
				float(_fps_frames) / _fps_accum, 1000.0 * _fps_accum / float(_fps_frames),
				Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)])
			_fps_accum = 0.0
			_fps_frames = 0
	if _quit_at > 0.0 and _elapsed >= _quit_at:
		get_tree().quit()


func _open_ui_later(kind: String) -> void:
	await get_tree().create_timer(3.0).timeout
	var scene := get_tree().current_scene
	if scene == null:
		return
	if kind == "settings_menu" or kind == "chapters" or kind == "newgame":
		var layer := scene.find_child("UI", true, false)
		if kind == "settings_menu":
			var sp := SettingsPanel.new()
			if layer != null:
				layer.add_child(sp)
			else:
				scene.add_child(sp)
		elif kind == "chapters":
			scene._open_chapters()
		elif kind == "newgame":
			scene._open_new_game()
		return
	var world := get_tree().get_first_node_in_group("game_world")
	if world == null:
		return
	match kind:
		"pause":
			world._open_pause()
		"inventory":
			world._open_inventory()
		"map":
			world._open_map()
		"settings_game":
			world._open_pause()
			await get_tree().create_timer(0.5).timeout
			for c in world.ui_layer.get_children():
				if c is PauseMenu:
					c._open_settings()


func _net_test() -> void:
	await get_tree().create_timer(1.5).timeout
	var is_host := _args.has("net-host")
	Net.chat_message.connect(func(_id: int, from_name: String, text: String) -> void:
		print("[NET] chat ", from_name, ": ", text))
	Net.player_list_changed.connect(func() -> void:
		print("[NET] players updated: ", Net.players.keys()))
	if is_host:
		var err := Net.host(Net.DEFAULT_PORT, "HostTest")
		print("[NET] host err=", err, " status=", Net.lobby_status)
	else:
		var addr := String(_args.get("net-join", "127.0.0.1"))
		var err := Net.join(addr, Net.DEFAULT_PORT, "ClientTest")
		print("[NET] join err=", err, " status=", Net.lobby_status)
	await get_tree().create_timer(2.5).timeout
	print("[NET] status=", Net.lobby_status, " host=", Net.is_host, " players=", Net.players.size())
	Net.send_chat("The dark is listening.")
	if is_host:
		await get_tree().create_timer(2.0).timeout
		print("[NET] starting session, players=", Net.players.size())
		Net.start_session(0)
	await get_tree().create_timer(10.0).timeout
	var worlds := get_tree().get_nodes_in_group("game_world")
	print("[NET] worlds=", worlds.size(), " scene=", get_tree().current_scene.name if get_tree().current_scene else "none")
	if worlds.size() > 0:
		var w = worlds[0]
		print("[NET] chapter=", w.chapter_index, " remotes=", w._remote_avatars.size(), " players=", Net.players.size())
	print("[NET] RESULT=", "PASS" if worlds.size() > 0 and Net.players.size() >= 2 else "FAIL")
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()


func _dump_controls(node: Node, depth: int) -> void:
	if node is Control:
		var c := node as Control
		if c.size.y > 80.0 or c.size.x > 900.0:
			print("[UI] %s%s rect=%s size=%s" % ["  ".repeat(depth), c.get_class(), str(c.global_position), str(c.size)])
	for child in node.get_children():
		_dump_controls(child, depth + 1)
