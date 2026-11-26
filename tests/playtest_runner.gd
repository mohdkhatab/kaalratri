extends Node
## Automated gameplay test: movement, dialogue, pickups, objectives, combat spawns
## and chapter transition. Run with:
##   godot --headless --path . -- --chapter=0 --skipintro --test=basic --quit=60

var failures := 0
var world: GameWorld
var player: Player


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("  PASS: " + msg)
	else:
		failures += 1
		printerr("  FAIL: " + msg)


func _run() -> void:
	await _wait(2.0)
	world = get_tree().get_first_node_in_group("game_world") as GameWorld
	_check(world != null, "game world exists")
	if world == null:
		_finish()
		return
	player = world.player
	var test_arg := ""
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--test="):
			test_arg = String(a).substr(7)
	if test_arg == "combat":
		await _run_combat()
		return
	if test_arg == "temple":
		await _run_temple()
		return
	if test_arg == "school":
		await _run_school()
		return
	if test_arg == "ending":
		await _run_ending()
		return
	if world.chapter_index == 1:
		await _run_haveli()
		return
	_check(player != null, "player spawned")
	_check(world.chapter_index == 0, "chapter 0 loaded")
	_check(world.hud != null, "HUD built")
	_check(world.mission != null, "mission manager built")
	_check(world.level_data.get("anchors", {}).has("meera"), "haveli anchors present")

	# 1. movement
	var start: Vector3 = player.global_position
	Input.action_press("move_forward")
	await _wait(1.4)
	Input.action_release("move_forward")
	await _wait(0.2)
	var moved := start.distance_to(player.global_position)
	_check(moved > 0.8, "WASD/action movement works (moved %.2fm)" % moved)
	_check(player.is_on_floor(), "player is grounded")

	# 2. dialogue with Meera
	_teleport(world, "meera", 1.6)
	await _wait(0.5)
	player._scan_interactables()
	player.interact()
	await _wait(0.6)
	_check(world.mission.current_step().get("id", "") == "lamps", "talking to Meera advances mission (step=%s)" % world.mission.current_step().get("id", "?"))

	# 3. pickups
	for lamp in ["lamp1", "lamp2", "lamp3"]:
		_teleport(world, lamp, 0.6)
		await _wait(0.55)
	var lamp_count := GameState.item_count("oil_lamp")
	_check(lamp_count >= 3, "three oil lamps collected (%d)" % lamp_count)
	_check(world.mission.current_step().get("id", "") == "light", "lamp collection advances mission (step=%s)" % world.mission.current_step().get("id", "?"))

	# 4. interact with shrine
	_teleport(world, "shrine", 1.4)
	await _wait(0.4)
	player._scan_interactables()
	player.interact()
	await _wait(1.0)
	_check(world.mission.current_step().get("id", "") == "escape", "shrine interaction advances mission (step=%s)" % world.mission.current_step().get("id", "?"))
	var enemies := get_tree().get_nodes_in_group("enemy").size()
	_check(enemies >= 2, "haunted villagers spawned after shrine (%d enemies)" % enemies)

	# 5. reach gate to end chapter
	_teleport(world, "gate", 0.5)
	await _wait(1.2)
	_check(world._chapter_done or world.mission.current_step().is_empty(), "gate triggers chapter completion")
	_check(GameState.profile.get("completed", []).has(0), "chapter 0 recorded as complete")
	var save_data := SaveManager.load_slot(0)
	_check(not save_data.is_empty(), "autosave checkpoint exists")

	# 6. verify save/load integrity
	if not save_data.is_empty():
		_check(int(save_data.get("chapter", -1)) >= 0, "save contains chapter data")
	_finish()


func _teleport(p_world: GameWorld, anchor: String, offset: float) -> void:
	var a: Vector3 = p_world._anchor(anchor)
	if a == Vector3.ZERO:
		printerr("missing anchor " + anchor)
		failures += 1
		return
	player.global_position = a + Vector3(offset, 0.5, 0)
	player.velocity = Vector3.ZERO


func _run_haveli() -> void:
	_check(world.chapter_index == 1, "haveli chapter loaded")
	for page in ["page1", "page2", "page3"]:
		_teleport(world, page, 0.5)
		await _wait(0.6)
	_check(GameState.item_count("diary_page") >= 3, "three diary pages collected")
	_check(world.mission.current_step().get("id", "") == "well", "pages advance to the aangan well")
	_teleport(world, "courtyard", 1.0)
	await _wait(0.9)
	_check(world.mission.current_step().get("id", "") == "seal", "well search advances to the seal puzzle")
	# interact with the sealed door
	var door: Node = null
	for n in get_tree().get_nodes_in_group("interactable"):
		if n.get("puzzle") == "haveli_seal":
			door = n
			break
	_check(door != null, "sealed door interactable exists")
	if door != null:
		player.global_position = (door as Node3D).global_position + Vector3(0, 0.6, 2.2)
		player.velocity = Vector3.ZERO
		await _wait(0.5)
		player._scan_interactables()
		player.interact()
		await _wait(0.6)
		var overlay: PuzzleOverlay = null
		for c in world.ui_layer.get_children():
			if c is PuzzleOverlay:
				overlay = c
		_check(overlay != null, "puzzle overlay opened")
		if overlay != null:
			overlay._press(2)
			overlay._press(0)
			overlay._press(3)
			overlay._press(1)
			await _wait(1.4)
	_check(world.mission.current_step().get("id", "") == "escape", "seal puzzle advances to the escape")
	var chudail_found := false
	for e in get_tree().get_nodes_in_group("enemy"):
		if e.get("enemy_type") == "chudail":
			chudail_found = true
	_check(chudail_found, "Chudail spawned after the seal opens")
	_teleport(world, "exit", 1.0)
	await _wait(1.4)
	_check(world._chapter_done, "haveli escape completes the chapter")
	_finish()


func _run_ending() -> void:
	await _wait(0.5)
	world.show_ending_choice()
	await _wait(0.8)
	var choice: EndingChoice = null
	for c in world.ui_layer.get_children():
		if c is EndingChoice:
			choice = c
	_check(choice != null, "ending choice opens")
	if choice != null:
		choice._choose("sacrifice")
	await _wait(1.0)
	_check((GameState.profile.get("endings", []) as Array).has("sacrifice"), "ending recorded in profile")
	var cs: CutsceneOverlay = null
	for c in world.ui_layer.get_children():
		if c is CutsceneOverlay:
			cs = c
	if cs != null:
		cs.skip_now()
	await _wait(1.6)
	var end_screen := false
	for c in world.ui_layer.get_children():
		if c is EndingScreen:
			end_screen = true
	_check(end_screen, "ending screen displayed after outro")
	_finish()


func _run_combat() -> void:
	player.damage_multiplier = 1.0
	GameState.enemy_killed.connect(_on_test_kill)
	GameState.boss_engaged.connect(_on_test_boss)
	_test_kills = 0
	_test_boss_seen = false
	var boss_damaged := false
	var e := world._spawn_enemy("pishach", player.global_position + Vector3(0, 0, -2.2))
	await _wait(1.2)
	_check(e != null and is_instance_valid(e), "enemy spawned")
	_check(e.state in [EnemyBase.State.INVESTIGATE, EnemyBase.State.CHASE, EnemyBase.State.ATTACK, EnemyBase.State.SEARCH], "enemy AI detects the player (state=%d)" % e.state)
	player.rotation.y = 0.0
	e.global_position = player.global_position + Vector3(0, 0, -1.6)
	await _wait(0.1)
	player.attack()
	await _wait(0.7)
	_check(e.health < e.max_health, "melee attack damages enemy (%.0f/%.0f)" % [e.health, e.max_health])
	var hp0 := player.health
	await _wait(3.0)
	_check(player.health < hp0 or player.dead, "enemy attacks reduce player health")
	e.take_damage(999.0)
	await _wait(0.5)
	_check(_test_kills >= 1, "enemy death emits kill signal")
	var boss := world._spawn_enemy("pishach_alpha", player.global_position + Vector3(0, 0, -6.0))
	await _wait(0.6)
	_check(_test_boss_seen, "boss engagement signal fires")
	_check(world.hud._boss_panel.visible, "boss health bar shown")
	boss.take_damage(100.0)
	await _wait(0.2)
	boss_damaged = world.hud._boss_bar.value < 100.0
	_check(boss_damaged, "boss health bar updates")
	# save/load integrity
	world.save_checkpoint(false)
	var info := SaveManager.slot_info(1)
	_check(not info.is_empty(), "save slot readable")
	var loaded := SaveManager.load_slot(1)
	_check(not loaded.is_empty() and int(loaded.get("mission_step", -99)) >= 0, "mission step persisted in save")
	_finish()


func _run_temple() -> void:
	player.damage_multiplier = 0.0
	for item in ["item1", "item2", "item3"]:
		_teleport(world, item, 0.5)
		await _wait(0.5)
	_check(GameState.item_count("offering") >= 3, "three offerings collected")
	_teleport(world, "altar", 1.8)
	await _wait(0.4)
	player._scan_interactables()
	player.interact()
	await _wait(0.6)
	_check(world.mission.current_step().get("type", "") == "puzzle", "altar advances to idol puzzle (step=%s)" % world.mission.current_step().get("id", "?"))
	var presses := {"idol1": 2, "idol2": 1, "idol3": 3}
	for id in presses.keys():
		var node: Node = world._puzzle_nodes.get(id)
		if node == null:
			_fail_missing(id)
			continue
		for i in int(presses[id]):
			node.interact(player)
			await _wait(0.35)
	_check(world.mission.current_step().get("target", "") == "trishul", "idol puzzle advances mission (step=%s)" % world.mission.current_step().get("id", "?"))
	_teleport(world, "trishul", 1.8)
	await _wait(0.5)
	player._scan_interactables()
	player.interact()
	await _wait(1.0)
	_check(world._chapter_done, "temple chapter completes after trishul")
	_check(String(GameState.get_flag("weapon", "")) == "trishul", "trishul weapon unlocked and saved")
	_finish()


func _run_school() -> void:
	player.damage_multiplier = 0.0
	for ev in ["evidence1", "evidence2", "evidence3"]:
		_teleport(world, ev, 0.5)
		await _wait(0.5)
	_check(GameState.item_count("evidence") >= 3, "three evidence items collected")
	_check(world.mission.current_step().get("type", "") == "puzzle", "evidence advances to bell puzzle")
	var order := ["bell3", "bell1", "bell4", "bell2"]
	for id in order:
		var node: Node = world._puzzle_nodes.get(id)
		if node == null:
			_fail_missing(id)
			continue
		node.interact(player)
		await _wait(0.3)
	_check(world.mission.current_step().get("target", "") == "basement", "bell sequence advances mission (step=%s)" % world.mission.current_step().get("id", "?"))
	_teleport(world, "basement", 0.5)
	await _wait(1.2)
	_check(world._chapter_done, "basement completes school chapter")
	_finish()


var _test_kills := 0
var _test_boss_seen := false


func _on_test_kill(_tag: String) -> void:
	_test_kills += 1


func _on_test_boss(_name: String) -> void:
	_test_boss_seen = true


func _fail_missing(id: String) -> void:
	failures += 1
	printerr("  FAIL: missing puzzle node " + id)


func _finish() -> void:
	print("=== PLAYTEST RESULT: %s (%d failures) ===" % ["PASS" if failures == 0 else "FAIL", failures])
	await _wait(0.3)
	get_tree().quit(1 if failures > 0 else 0)
