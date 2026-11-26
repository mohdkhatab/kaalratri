class_name GameWorld
extends Node3D
## Runtime orchestrator: builds a chapter, spawns actors, runs missions, checkpoints,
## cutscenes, puzzles, death/ending flow and all in-game UI.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const NPC_LINES := {
	"meera": ["दीये जलाओ। अंधेरा सुन रहा है।", "Light the lamps. The dark is listening."],
	"baba": ["पेड़ों को नाम से मत बुलाओ।", "Do not call the trees by name."],
	"vikram": ["जो कुआँ में रहती है, वह इंसान नहीं है।", "Whatever lives in the well is not human."],
}
const TARGET_IDOLS := [2, 1, 3]

var chapter_index := 0
var chapter: Dictionary = {}
var level_data: Dictionary = {}
var level_root: Node3D
var player: Player
var cam_rig: CameraRig
var hud: GameHUD
var mission: MissionManager
var env_rig: EnvironmentRig
var ui_layer: CanvasLayer
var _fade: ColorRect
var _trail: Array = []
var _trail_t := 0.0
var _resume_step := -1
var _resume_counts: Dictionary = {}
var _fresh := true
var _intro_done := false
var _chapter_done := false
var _ending := false
var _paused := false
var _active_panel: Control = null
var _death_ui: Control = null
var _enemies_spawned := false
var _puzzle_nodes: Dictionary = {}
var _idol_states := [0, 0, 0]
var _bell_seq: Array[int] = []
var _bell_clue_shown := false
var _ending_choice_open := false
var _rng := RandomNumberGenerator.new()
var _remote_avatars: Dictionary = {}
var _net_send_t := 0.0


func _ready() -> void:
	_rng.randomize()
	add_to_group("game_world")
	DisplayServer.screen_set_keep_on(true)
	if GameState.profile.is_empty():
		GameState.new_profile(1, 0)
	chapter_index = clampi(int(GameState.profile.get("chapter", 0)), 0, ChapterDefs.count() - 1)
	chapter = ChapterDefs.get_chapter(chapter_index)
	var same_level := int(GameState.profile.get("position_chapter", -1)) == chapter_index
	_resume_step = int(GameState.profile.get("mission_step", -1)) if same_level else -1
	_resume_counts = GameState.profile.get("mission_counts", {}) if same_level else {}
	_fresh = not same_level or _resume_step < 0
	if _fresh:
		GameState.profile["mission_step"] = -1
		GameState.profile["mission_counts"] = {}
		GameState.profile["position_chapter"] = chapter_index
		GameState.profile["health"] = Player.MAX_HEALTH
		GameState.profile["battery"] = Player.MAX_BATTERY
		GameState.profile["position"] = []
		GameState.profile["chapter"] = chapter_index
	_build_level()
	_build_environment()
	_spawn_player()
	_build_camera()
	_build_hud()
	_connect_bus()
	_setup_coop()
	_spawn_pickups()
	_spawn_secrets()
	_spawn_npcs()
	_spawn_story_objects()
	_build_mission()
	_setup_audio()
	_build_ui_layer()
	if _fresh:
		_start_intro()
	else:
		_resume_play()


func _build_level() -> void:
	level_data = Levels.build(String(chapter.get("level", "village")))
	level_root = level_data["root"]
	add_child(level_root)


func _build_environment() -> void:
	env_rig = EnvironmentRig.new()
	env_rig.name = "Environment"
	add_child(env_rig)
	env_rig.build(chapter, String(chapter.get("level", "village")))


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	add_child(player)
	var spawn: Vector3 = level_data.get("player_spawn", Vector3(0, 1, 0))
	var spawn_anchor := String(chapter.get("spawn", ""))
	if not spawn_anchor.is_empty():
		var ap := _anchor(spawn_anchor)
		if ap != Vector3.ZERO:
			spawn = ap
	if not _fresh:
		var p: Array = GameState.profile.get("position", [])
		if p.size() == 3:
			var saved := Vector3(float(p[0]), float(p[1]), float(p[2]))
			if saved.y > -10.0:
				spawn = saved
	player.global_position = spawn + Vector3(0, 0.15, 0)
	player.surface_kind = _surface_for(String(chapter.get("level", "")))
	player.died.connect(_on_player_died)
	if not _fresh:
		player.health = clampf(float(GameState.profile.get("health", Player.MAX_HEALTH)), 25.0, Player.MAX_HEALTH)
		player.battery = clampf(float(GameState.profile.get("battery", Player.MAX_BATTERY)), 15.0, Player.MAX_BATTERY)
		player._emit_all()


func _surface_for(level: String) -> String:
	match level:
		"forest": return "grass"
		"ghat": return "mud"
		"haveli", "temple", "school", "tunnels", "shrine", "mahal": return "stone"
		_: return "dirt"


func _build_camera() -> void:
	cam_rig = CameraRig.new()
	cam_rig.name = "CameraRig"
	add_child(cam_rig)
	cam_rig.setup(player)
	cam_rig.add_to_group("camera_rig")
	cam_rig.sensitivity = float(GameState.settings.get("look_sensitivity", 0.42))
	cam_rig.invert_y = bool(GameState.settings.get("invert_y", false))
	env_rig.setup_camera(cam_rig.camera())


func _build_hud() -> void:
	hud = GameHUD.new()
	add_child(hud)
	hud.bind_player(player)
	hud.set_chapter(chapter_index)
	hud.action.connect(_on_hud_action)
	hud.sprint_held.connect(func(state: bool) -> void: player.set_sprint(state))
	hud.pause_pressed.connect(_open_pause)
	hud.inventory_pressed.connect(_open_inventory)
	hud.map_pressed.connect(_open_map)


func _connect_bus() -> void:
	GameState.toast.connect(_on_toast)
	GameState.subtitle_requested.connect(_on_subtitle)
	GameState.boss_engaged.connect(_on_boss_engaged)
	GameState.boss_health.connect(func(f: float) -> void: hud.set_boss_health(f))
	GameState.boss_defeated.connect(_on_boss_defeated)
	GameState.object_interacted.connect(_on_object_interacted)


func _setup_coop() -> void:
	if Net.multiplayer.multiplayer_peer == null:
		return
	Net.remote_transform.connect(_on_remote_transform)
	Net.player_list_changed.connect(_rebuild_remote_avatars)
	_rebuild_remote_avatars()
	if Net.is_host and not OS.has_feature("editor"):
		pass


func _rebuild_remote_avatars() -> void:
	if Net.multiplayer.multiplayer_peer == null:
		return
	for id in _remote_avatars.keys():
		if not Net.players.has(id):
			var old = _remote_avatars[id]
			if is_instance_valid(old):
				old.queue_free()
			_remote_avatars.erase(id)
	for id in Net.players.keys():
		if int(id) == multiplayer.get_unique_id():
			continue
		if _remote_avatars.has(id):
			continue
		var rig := CharacterRig.create("arjun" if int(id) == 1 else "meera")
		rig.name = "Survivor_%d" % id
		level_root.add_child(rig)
		rig.global_position = player.global_position + Vector3(1.5, 0, 0)
		var label := Label3D.new()
		label.text = String(Net.players[id].get("name", "Survivor"))
		label.font_size = 36
		label.outline_size = 8
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color(0.9, 0.85, 0.7)
		label.position = Vector3(0, 2.25, 0)
		rig.add_child(label)
		_remote_avatars[id] = rig


func _on_remote_transform(id: int, pos: Vector3, rot: float) -> void:
	if id == multiplayer.get_unique_id():
		return
	if not _remote_avatars.has(id):
		_rebuild_remote_avatars()
	if not _remote_avatars.has(id):
		return
	var rig: CharacterRig = _remote_avatars[id]
	var dist := rig.global_position.distance_to(pos)
	rig.global_position = rig.global_position.lerp(pos, 0.45)
	rig.rotation.y = lerp_angle(rig.rotation.y, rot, 0.4)
	rig.set_locomotion(clampf(dist / 0.1, 0.0, 6.0), 6.0, false, false)


func _setup_audio() -> void:
	AudioManager.play_music(String(chapter.get("music", "explore")), 3.0)
	var amb := "wind_loop"
	if String(chapter.get("level", "")) == "tunnels":
		amb = "drip_loop"
	elif String(chapter.get("weather", "")) in ["rain", "storm"]:
		amb = "rain_loop"
	AudioManager.play_ambience(amb, 3.0)


func _build_ui_layer() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 30
	add_child(ui_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 1)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(_fade)
	create_tween().tween_property(_fade, "color:a", 0.0, 1.2)


func _start_intro() -> void:
	player.set_physics_process(false)
	player.set_process(false)
	hud.set_visible_ui(false)
	var cs := CutsceneOverlay.new()
	ui_layer.add_child(cs)
	cs.play(chapter.get("intro", []), String(chapter.get("title", "")), String(chapter.get("subtitle", "")))
	cs.finished.connect(_on_intro_finished)
	AudioManager.play_sfx("cinematic_rise", -8.0)
	if OS.get_cmdline_user_args().has("--skipintro") or bool(GameState.settings.get("dev_skip_intro", false)):
		await get_tree().create_timer(0.9).timeout
		if is_instance_valid(cs):
			cs.skip_now()


func _on_intro_finished() -> void:
	hud.set_visible_ui(true)
	player.set_physics_process(true)
	player.set_process(true)
	cam_rig.capture_mouse(not GameState.is_mobile())
	_spawn_enemies_once()
	mission.start()
	_intro_done = true
	GameState.set_flag("intro_seen_%d" % chapter_index, true)
	save_checkpoint(false)
	hud.toast(String(chapter.get("objective", "")))


func _resume_play() -> void:
	_intro_done = true
	cam_rig.capture_mouse(not GameState.is_mobile())
	_spawn_enemies_once()
	mission.start()


func _spawn_enemies_once() -> void:
	if _enemies_spawned:
		return
	_enemies_spawned = true
	for e in chapter.get("enemies", []):
		var pos: Vector3 = _anchor(String(e[1]))
		if pos == Vector3.ZERO:
			continue
		_spawn_enemy(String(e[0]), pos)


func _build_mission() -> void:
	mission = MissionManager.new()
	mission.name = "Mission"
	add_child(mission)
	var resume := _resume_step if not _fresh else -1
	var counts := _resume_counts if not _fresh else {}
	mission.setup(chapter, self, hud, player, resume, counts)


# ------------------------------------------------------------------- content
func _spawn_pickups() -> void:
	var resume := _resume_step if not _fresh else -1
	for entry in chapter.get("pickups", []):
		var item := String(entry[0])
		var anchor_name := String(entry[1])
		# Skip pickups whose collect step was already passed on resume.
		var step_i := _collect_step_index(item)
		if resume >= 0 and step_i >= 0 and step_i < resume:
			continue
		var pos := _anchor(anchor_name)
		if pos == Vector3.ZERO:
			continue
		var pickup := ItemPickup.new()
		pickup.setup(item, pos + Vector3(_rng.randf_range(-0.5, 0.5), 0.1, _rng.randf_range(-0.5, 0.5)))
		level_root.add_child(pickup)


func _collect_step_index(item: String) -> int:
	var steps: Array = chapter.get("steps", [])
	for i in steps.size():
		var s: Dictionary = steps[i]
		if String(s.get("type", "")) == "collect" and String(s.get("item", "")) == item:
			return i
	return -1


func _spawn_secrets() -> void:
	var col: Array = chapter.get("collectible", [])
	if col.size() < 2:
		return
	var sid := String(col[0])
	var anchor_name := String(col[1])
	if (GameState.profile.get("collectibles", []) as Array).has(sid):
		return
	var pos := _anchor(anchor_name)
	if pos == Vector3.ZERO:
		return
	var sp := SecretPickup.new()
	sp.setup(sid, pos + Vector3(0, 0.15, 0))
	level_root.add_child(sp)


func _spawn_npcs() -> void:
	for entry in chapter.get("npcs", []):
		var npc_id := String(entry[0])
		var anchor_name := String(entry[1])
		var pos := _anchor(anchor_name)
		if pos == Vector3.ZERO:
			continue
		var npc := WorldNPC.new()
		var line: Array = NPC_LINES.get(npc_id, ["", ""])
		if npc_id == "meera" and chapter_index == 0:
			line = ["तुम देर से आए। दीये जलाओ।", "You are late. Light the lamps."]
		elif npc_id == "baba" and chapter_index == 3:
			line = ["जंगल तुम्हें जानता है, अर्जुन।", "The forest knows you, Arjun."]
		elif npc_id == "vikram":
			line = ["मेरी बेटी वहीं आखिरी बार देखी गई थी।", "My daughter was last seen there."]
		npc.setup(npc_id, pos, String(line[0]), String(line[1]))
		level_root.add_child(npc)


func _spawn_story_objects() -> void:
	for step in chapter.get("steps", []):
		var kind := String(step.get("type", ""))
		var target := String(step.get("target", ""))
		match kind:
			"interact":
				var count := int(step.get("count", 1))
				var positions := _anchors_for_count(target, count)
				var obj_kind := _kind_for(target)
				for i in positions.size():
					var obj := WorldInteractable.new()
					obj.setup(target, obj_kind, positions[i] + Vector3(0, 0.05, 0), String(step.get("text", "Interact")), true)
					obj.usable_when = _make_usable_check(target, "")
					level_root.add_child(obj)
			"reach":
				var pos := _anchor(target)
				if pos != Vector3.ZERO:
					var zone := ReachZone.new()
					zone.setup(target, pos, Vector3(5, 4, 5))
					level_root.add_child(zone)
			"puzzle":
				var pid := String(step.get("puzzle", ""))
				_spawn_puzzle(pid)
			"choice":
				pass


func _spawn_puzzle(pid: String) -> void:
	match pid:
		"haveli_seal":
			var pos := _anchor("hall_door")
			if pos == Vector3.ZERO:
				pos = _anchor("hall")
			var blocker := StaticBody3D.new()
			blocker.collision_layer = 1
			blocker.collision_mask = 0
			blocker.position = pos + Vector3(0, 2.2, 0)
			var bshape := CollisionShape3D.new()
			var bbox := BoxShape3D.new()
			bbox.size = Vector3(2.3, 4.2, 0.6)
			bshape.shape = bbox
			blocker.add_child(bshape)
			level_root.add_child(blocker)
			_puzzle_nodes["haveli_seal_block"] = blocker
			var door := WorldInteractable.new()
			door.setup("haveli_seal", "door", pos + Vector3(0, 0.05, 0), "Study the sealed door", false)
			door.puzzle = "haveli_seal"
			door.usable_when = _make_usable_check("", "haveli_seal")
			level_root.add_child(door)
			_puzzle_nodes["haveli_seal"] = door
		"temple_idols":
			for i in 3:
				var pos := _anchor("idol%d" % (i + 1))
				if pos == Vector3.ZERO:
					continue
				var idol := WorldInteractable.new()
				idol.setup("idol%d" % (i + 1), "idol", pos + Vector3(0, 0.05, 0), "Turn the idol", false)
				idol.usable_when = _make_usable_check("", "temple_idols")
				level_root.add_child(idol)
				_puzzle_nodes["idol%d" % (i + 1)] = idol
		"school_bells":
			for i in 4:
				var pos := _anchor("bell%d" % (i + 1))
				if pos == Vector3.ZERO:
					continue
				var bell := WorldInteractable.new()
				bell.setup("bell%d" % (i + 1), "lever", pos + Vector3(0, 0.05, 0), "Ring bell %d" % (i + 1), false)
				bell.usable_when = _make_usable_check("", "school_bells")
				level_root.add_child(bell)
				_puzzle_nodes["bell%d" % (i + 1)] = bell


func _make_usable_check(id: String, puzzle_id: String) -> Callable:
	return func() -> bool:
		if mission == null or not mission.active:
			return false
		var s := mission.current_step()
		if s.is_empty():
			return false
		if not puzzle_id.is_empty():
			return String(s.get("type", "")) == "puzzle" and String(s.get("puzzle", "")) == puzzle_id
		return String(s.get("type", "")) == "interact" and String(s.get("target", "")) == id


func _anchors_for_count(target: String, count: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var base := _anchor(target)
	if count <= 1:
		if base != Vector3.ZERO:
			out.append(base)
		return out
	var named := true
	for i in count:
		if _anchor("%s%d" % [target, i + 1]) == Vector3.ZERO:
			named = false
	if named:
		for i in count:
			out.append(_anchor("%s%d" % [target, i + 1]))
	else:
		for i in count:
			var a := TAU * float(i) / float(count)
			out.append(base + Vector3(cos(a) * 1.6, 0, sin(a) * 1.6))
	return out


func _kind_for(target: String) -> String:
	match target:
		"valve": return "valve"
		"floodgate": return "floodgate"
		"trishul": return "trishul"
		"pyre", "pyre_fire": return "pyre"
		"anchor": return "anchor"
		"altar": return "shrine"
		"shrine": return "altar"
		_: return "generic"


func _spawn_enemy(type: String, pos: Vector3, patrol: Array = []) -> EnemyBase:
	var e := EnemyBase.new()
	e.enemy_type = type
	e.position = pos + Vector3(0, 0.1, 0)
	level_root.add_child(e)
	if patrol.is_empty():
		var pts: Array = []
		for i in 3:
			var a := TAU * float(i) / 3.0 + _rng.randf()
			pts.append(pos + Vector3(cos(a) * 5.0, 0, sin(a) * 5.0))
		e.patrol_points = pts
	else:
		e.patrol_points = patrol
	return e


func _anchor(id: String) -> Vector3:
	return level_data.get("anchors", {}).get(id, Vector3.ZERO)


func anchor_position(id: String) -> Vector3:
	return _anchor(id)


# ------------------------------------------------------------------ actions
func handle_action(action: Dictionary) -> void:
	match String(action.get("action", "")):
		"spawn":
			var type := String(action.get("enemy", "shadow"))
			var anchors: Array = action.get("at", [])
			var count := int(action.get("count", 1))
			for i in count:
				var an := String(anchors[i % anchors.size()]) if not anchors.is_empty() else ""
				var pos := _anchor(an)
				if pos == Vector3.ZERO:
					pos = player.global_position + Vector3(_rng.randf_range(-6, 6), 0, _rng.randf_range(-6, 6))
				_spawn_enemy(type, pos)
		"subtitle":
			GameState.subtitle_requested.emit(String(action.get("speaker", "")), String(action.get("hi", "")), String(action.get("en", "")))
		"music":
			AudioManager.play_music(String(action.get("track", "explore")), 1.5)
		"give_weapon":
			var w := String(action.get("weapon", "trishul"))
			GameState.set_flag("weapon", w)
			GameState.add_item(w, 1)
			player.weapon_id = w
			player.rig.set_weapon(w)
			hud.toast("TRISHUL OF KALI ACQUIRED")
			AudioManager.play_sfx("weapon_gain", -2.0)
		"chapter_end":
			call_deferred("on_chapter_complete")


# ------------------------------------------------------------------ puzzles
func open_puzzle(pid: String, node: Node) -> void:
	if pid != "haveli_seal":
		return
	_pause_world()
	var overlay := PuzzleOverlay.new()
	overlay.setup(pid)
	ui_layer.add_child(overlay)
	overlay.solved.connect(func(_id: String) -> void:
		if is_instance_valid(node):
			node.queue_free()
		if _puzzle_nodes.has("haveli_seal_block"):
			var blk = _puzzle_nodes["haveli_seal_block"]
			if is_instance_valid(blk):
				blk.queue_free()
			_puzzle_nodes.erase("haveli_seal_block")
		_puzzle_nodes.erase(pid)
		_close_panel())
	overlay.closed.connect(_close_panel)


func _on_object_interacted(id: String) -> void:
	if id.begins_with("idol"):
		var idx := int(id.substr(4)) - 1
		if idx < 0 or idx > 2:
			return
		_idol_states[idx] = (int(_idol_states[idx]) + 1) % 4
		var states := ["north", "east", "south", "west"]
		if _puzzle_nodes.has(id):
			_puzzle_nodes[id].rotate_visual(PI * 0.5)
		hud.toast("The idol turns %s." % states[_idol_states[idx]])
		AudioManager.play_sfx("stone_click", -4.0, _rng.randf_range(0.8, 1.0))
		_check_idols()
	elif id.begins_with("bell"):
		var idx := int(id.substr(4)) - 1
		_bell_seq.append(idx)
		if not _bell_clue_shown:
			_bell_clue_shown = true
			hud.toast("The register reads: III · I · IV · II")
		var answer := ChapterDefs.BELL_ANSWER
		var ok := true
		for i in _bell_seq.size():
			if _bell_seq[i] != answer[i]:
				ok = false
				break
		if not ok:
			_bell_seq.clear()
			AudioManager.play_sfx("puzzle_fail", -4.0)
			hud.toast("The bells clash. Start again.")
		elif _bell_seq.size() == answer.size():
			GameState.puzzle_solved.emit("school_bells")
			hud.toast("The basement lock opens.")
			AudioManager.play_sfx("puzzle_solved", -2.0)
			_bell_seq.clear()


func _check_idols() -> void:
	if _idol_states == TARGET_IDOLS:
		GameState.puzzle_solved.emit("temple_idols")
		hud.toast("The three faces meet the flame.")
		AudioManager.play_sfx("puzzle_solved", -2.0)
		for i in 3:
			var key := "idol%d" % (i + 1)
			if _puzzle_nodes.has(key):
				_puzzle_nodes[key].used = true


# --------------------------------------------------------------- progression
func save_checkpoint(show_toast: bool = true) -> void:
	if player == null or not is_instance_valid(player):
		return
	player.save_state()
	GameState.profile["position_chapter"] = chapter_index
	if mission != null:
		GameState.profile["mission_step"] = mission.step_idx
		GameState.profile["mission_counts"] = mission.counts.duplicate(true)
	GameState.profile["health"] = player.health
	GameState.profile["battery"] = player.battery
	GameState.save_profile()
	SaveManager.autosave(GameState.profile)
	if show_toast and hud != null:
		hud.toast("◈  CHECKPOINT")


func on_chapter_complete() -> void:
	if _chapter_done or _ending:
		return
	_chapter_done = true
	if mission != null:
		mission.active = false
	player.set_physics_process(false)
	player.set_process(false)
	hud.set_visible_ui(false)
	hud.set_timer(0.0)
	GameState.complete_chapter(chapter_index)
	GameState.profile["mission_step"] = -1
	GameState.profile["mission_counts"] = {}
	GameState.profile["position"] = []
	GameState.profile["position_chapter"] = -1
	GameState.profile["health"] = Player.MAX_HEALTH
	GameState.profile["battery"] = Player.MAX_BATTERY
	GameState.save_profile()
	SaveManager.autosave(GameState.profile)
	AudioManager.stop_music(1.2)
	cam_rig.capture_mouse(false)
	_show_outro()


func _show_outro() -> void:
	var outro: Array = chapter.get("outro", [])
	if outro.is_empty():
		_advance_chapter()
		return
	var cs := CutsceneOverlay.new()
	ui_layer.add_child(cs)
	cs.play(outro, "", "")
	cs.finished.connect(_advance_chapter)


func _advance_chapter() -> void:
	if chapter_index >= ChapterDefs.count() - 1:
		_go_menu()
		return
	GameState.profile["chapter"] = chapter_index + 1
	GameState.profile["mission_step"] = -1
	GameState.profile["position_chapter"] = -1
	GameState.profile["position"] = []
	GameState.profile["health"] = Player.MAX_HEALTH
	GameState.profile["battery"] = Player.MAX_BATTERY
	GameState.save_profile()
	SaveManager.autosave(GameState.profile)
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game_world.tscn")


func show_ending_choice() -> void:
	if _ending_choice_open or _ending:
		return
	_ending_choice_open = true
	get_tree().paused = true
	player.set_physics_process(false)
	player.set_process(false)
	hud.set_visible_ui(false)
	AudioManager.stop_music(1.5)
	AudioManager.stop_ambience(1.5)
	cam_rig.capture_mouse(false)
	var ec := EndingChoice.new()
	ec.secrets = (GameState.profile.get("collectibles", []) as Array).size()
	ui_layer.add_child(ec)
	ec.chosen.connect(_on_ending_chosen)


func _on_ending_chosen(id: String) -> void:
	_ending = true
	_ending_choice_open = false
	GameState.register_ending(id)
	GameState.complete_chapter(8)
	GameState.profile["mission_step"] = -1
	GameState.profile["position"] = []
	GameState.profile["position_chapter"] = -1
	GameState.save_profile()
	SaveManager.autosave(GameState.profile)
	AudioManager.stop_music(1.0)
	var outro: Array = chapter.get("outro", [])
	get_tree().paused = true
	if outro.is_empty():
		_show_ending_screen(id)
	else:
		var cs := CutsceneOverlay.new()
		ui_layer.add_child(cs)
		cs.play(outro, "", "")
		cs.finished.connect(func() -> void: _show_ending_screen(id))


func _show_ending_screen(id: String) -> void:
	hud.set_visible_ui(false)
	var screen := EndingScreen.new()
	screen.ending_id = id
	ui_layer.add_child(screen)
	screen.menu_requested.connect(func() -> void:
		get_tree().paused = false
		_go_menu())


func _go_menu() -> void:
	get_tree().paused = false
	AudioManager.stop_music(0.5)
	AudioManager.stop_ambience(0.5)
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")


# ---------------------------------------------------------------- death flow
func _on_player_died() -> void:
	hud.reset_input()
	hud.hide_boss()
	cam_rig.capture_mouse(false)
	AudioManager.set_heartbeat(0.0)
	AudioManager.stop_music(0.5)
	await get_tree().create_timer(1.6).timeout
	if not is_inside_tree():
		return
	get_tree().paused = true
	_death_ui = Control.new()
	_death_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	_death_ui.theme = UIKit.theme()
	_death_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(_death_ui)
	var dim := ColorRect.new()
	dim.color = Color(0.06, 0.005, 0.005, 0.88)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death_ui.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death_ui.add_child(center)
	var v := UIKit.vbox(12)
	center.add_child(v)
	var t := UIKit.title("THE NIGHT TAKES YOU", 44, UIKit.BLOOD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var hi := UIKit.label("रात तुम्हें ले गई", 24, Color(0.75, 0.6, 0.5))
	hi.add_theme_font_override("font", UIKit.hindi_font())
	hi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hi)
	v.add_child(UIKit.label("Your last checkpoint is waiting.", 15, UIKit.ASH))
	v.add_child(UIKit.spacer(16))
	var row := UIKit.hbox(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(UIKit.button("RETRY FROM CHECKPOINT", _retry_checkpoint, Vector2(300, 52)))
	row.add_child(UIKit.button("MAIN MENU", _death_to_menu, Vector2(220, 52)))
	v.add_child(row)


func _retry_checkpoint() -> void:
	get_tree().paused = false
	GameState.profile["health"] = 55.0
	GameState.profile["battery"] = maxf(45.0, float(GameState.profile.get("battery", 45.0)))
	if (GameState.profile.get("position", []) as Array).is_empty():
		GameState.profile["position"] = [player.global_position.x, player.global_position.y, player.global_position.z]
	GameState.profile["position_chapter"] = chapter_index
	GameState.save_profile()
	get_tree().reload_current_scene()


func _death_to_menu() -> void:
	get_tree().paused = false
	GameState.save_profile()
	_go_menu()


# ---------------------------------------------------------------------- UI
func _on_hud_action(kind: String) -> void:
	if player == null or player.dead:
		return
	match kind:
		"attack":
			player.attack()
		"interact":
			player.interact()
		"jump":
			player.request_jump()
		"crouch":
			player.set_crouch(not player.is_crouched)
		"flashlight":
			player.toggle_flashlight()


func _on_toast(text: String) -> void:
	if hud != null:
		hud.toast(text)


func _on_subtitle(speaker: String, hi: String, en: String) -> void:
	if hud != null:
		hud.subtitle(speaker, hi, en, 5.5)


func _on_boss_engaged(boss_name: String) -> void:
	if hud != null:
		hud.show_boss(boss_name)
	AudioManager.play_music("boss", 1.5)
	AudioManager.play_sfx("boss_roar", -4.0)
	player.camera_shake(0.6)


func _on_boss_defeated() -> void:
	if hud != null:
		hud.hide_boss()
	hud.toast("THE WEIGHT LIFTS")
	if player != null:
		var drop := ItemPickup.new()
		drop.setup("battery", player.global_position + Vector3(1.2, 0.15, 0))
		level_root.add_child(drop)


func _open_pause() -> void:
	if _paused or _chapter_done or _ending or _death_ui != null:
		return
	_paused = true
	get_tree().paused = true
	cam_rig.capture_mouse(false)
	hud.reset_input()
	var pm := PauseMenu.new()
	var ch_name := String(chapter.get("title", ""))
	pm.chapter_text = "%s · %s" % [String(chapter.get("subtitle", "")), ch_name]
	var st := mission.current_step() if mission != null else {}
	pm.objective_text = String(st.get("text", "")) if not st.is_empty() else "Free roam"
	ui_layer.add_child(pm)
	pm.resumed.connect(_close_pause)
	pm.save_requested.connect(func() -> void:
		save_checkpoint(true))
	pm.restart_requested.connect(func() -> void:
		get_tree().paused = false
		GameState.profile["health"] = 55.0
		GameState.profile["position_chapter"] = chapter_index
		GameState.save_profile()
		get_tree().reload_current_scene())
	pm.menu_requested.connect(func() -> void:
		save_checkpoint(false)
		get_tree().paused = false
		_go_menu())


func _close_pause() -> void:
	if is_instance_valid(_active_panel):
		_active_panel.queue_free()
		_active_panel = null
	for c in ui_layer.get_children():
		if c is PauseMenu:
			c.queue_free()
	_paused = false
	get_tree().paused = false
	if not player.dead:
		cam_rig.capture_mouse(not GameState.is_mobile())


func _pause_world() -> void:
	cam_rig.capture_mouse(false)
	hud.reset_input()
	get_tree().paused = true


func _close_panel() -> void:
	if is_instance_valid(_active_panel):
		_active_panel.queue_free()
		_active_panel = null
	for c in ui_layer.get_children():
		if c is PuzzleOverlay or c is InventoryPanel or c is MapPanel:
			c.queue_free()
	if not _paused:
		get_tree().paused = false
		if not player.dead:
			cam_rig.capture_mouse(not GameState.is_mobile())


func _open_inventory() -> void:
	if _active_panel != null or _death_ui != null or _chapter_done:
		return
	_pause_world()
	var ip := InventoryPanel.new()
	ip.player = player
	_active_panel = ip
	ui_layer.add_child(ip)
	ip.closed.connect(_close_panel)


func _open_map() -> void:
	if _active_panel != null or _death_ui != null or _chapter_done:
		return
	_pause_world()
	var mp := MapPanel.new()
	_active_panel = mp
	var obj: Array = []
	var st := mission.current_step() if mission != null else {}
	if not st.is_empty():
		var target := String(st.get("target", ""))
		if not target.is_empty():
			var p := _anchor(target)
			if p != Vector3.ZERO:
				obj.append(p)
	mp.data = {
		"bounds": level_data.get("bounds", Rect2(-50, -50, 100, 100)),
		"obstacles": level_data.get("obstacles", []),
		"anchors": level_data.get("anchors", {}),
		"objectives": obj,
		"player_pos": player.global_position,
		"player_rot": player.rotation.y,
		"trail": _trail,
		"chapter_title": String(chapter.get("title", "")),
	}
	ui_layer.add_child(mp)
	mp.closed.connect(_close_panel)


func refresh_hud() -> void:
	if player != null:
		player._emit_all()


# -------------------------------------------------------------------- input
func _unhandled_input(event: InputEvent) -> void:
	if _chapter_done or _ending or _death_ui != null or _intro_done == false:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_open_pause()
	elif event.is_action_pressed("inventory"):
		get_viewport().set_input_as_handled()
		_open_inventory()
	elif event.is_action_pressed("map"):
		get_viewport().set_input_as_handled()
		_open_map()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST]:
		if mission != null and player != null and is_instance_valid(player) and not player.dead and not _chapter_done and not _ending:
			save_checkpoint(false)
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not _chapter_done and not _ending and _death_ui == null and _intro_done:
			_open_pause()


func _process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	if Net.multiplayer.multiplayer_peer != null:
		_net_send_t += delta
		if _net_send_t > 0.08:
			_net_send_t = 0.0
			Net.sync_transform.rpc(global_position, rotation.y)
	_trail_t += delta
	if _trail_t > 1.0:
		_trail_t = 0.0
		_trail.append(player.global_position)
		if _trail.size() > 70:
			_trail.pop_front()
	if player.health <= 25.0 and not player.dead:
		AudioManager.set_heartbeat(1.0)
	elif mission != null and mission.current_step().get("type", "") == "survive":
		AudioManager.set_heartbeat(0.55)
	else:
		AudioManager.set_heartbeat(0.0)
