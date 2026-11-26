class_name MissionManager
extends Node
## Data-driven mission progression with checkpoints, objective HUD and scripted actions.

var chapter: Dictionary
var world: Node
var hud: GameHUD
var player: Player
var step_idx := -1
var counts: Dictionary = {}
var active := false
var timer_left := 0.0
var _timer_active := false
var _step_completed := false


func setup(p_chapter: Dictionary, p_world: Node, p_hud: GameHUD, p_player: Player, resume_index: int = -1, resume_counts: Dictionary = {}) -> void:
	chapter = p_chapter
	world = p_world
	hud = p_hud
	player = p_player
	counts = resume_counts.duplicate(true)
	step_idx = resume_index
	GameState.item_collected.connect(_on_item)
	GameState.npc_talked.connect(_on_npc)
	GameState.object_interacted.connect(_on_interact)
	GameState.puzzle_solved.connect(_on_puzzle)
	GameState.anchor_reached.connect(_on_reach)
	GameState.enemy_killed.connect(_on_kill)


func start() -> void:
	active = true
	if step_idx < 0:
		step_idx = -1
		_advance()
	else:
		_enter_step(true)


func steps() -> Array:
	return chapter.get("steps", [])


func current_step() -> Dictionary:
	var s := steps()
	if step_idx < 0 or step_idx >= s.size():
		return {}
	return s[step_idx]


func _advance() -> void:
	_timer_active = false
	_step_completed = false
	step_idx += 1
	if step_idx >= steps().size():
		active = false
		world.on_chapter_complete()
		return
	_enter_step(false)


func _enter_step(resumed: bool) -> void:
	_step_completed = false
	var step := current_step()
	var sid := String(step.get("id", "step"))
	if not counts.has(sid):
		counts[sid] = 0
	GameState.profile["mission_step"] = step_idx
	GameState.profile["mission_counts"] = counts.duplicate(true)
	_update_objective()
	var kind := String(step.get("type", ""))
	if kind == "collect":
		var item := String(step.get("item", ""))
		var need := int(step.get("count", 1))
		counts[sid] = min(GameState.item_count(item), need)
		_update_objective()
		if counts[sid] >= need:
			_complete_step()
			return
	elif kind == "talk":
		if bool(GameState.get_flag("talked_" + String(step.get("target", "")), false)):
			_complete_step()
			return
	if kind == "survive":
		timer_left = float(step.get("seconds", 30.0))
		_timer_active = true
	elif kind == "choice":
		world.show_ending_choice()
	elif kind == "reach":
		var p: Vector3 = world.anchor_position(String(step.get("target", "")))
		if player != null and player.global_position.distance_to(p) < 2.5 and p != Vector3.ZERO:
			_complete_step()
	# play a short narration on entering a new step
	if not resumed:
		AudioManager.play_sfx("objective", -12.0)
		var hint := String(step.get("hint", ""))
		if not hint.is_empty():
			hud.toast(hint)


func _update_objective() -> void:
	var step := current_step()
	if step.is_empty():
		return
	var text := String(step.get("text", ""))
	if GameState.language() == "hi":
		var hi := String(step.get("text_hi", ""))
		if not hi.is_empty():
			text = hi
	var progress := ""
	var count := int(step.get("count", 1))
	var sid := String(step.get("id", ""))
	if count > 1:
		progress = "%d / %d" % [int(counts.get(sid, 0)), count]
	var target := String(step.get("target", ""))
	if String(step.get("type", "")) == "survive" and _timer_active:
		progress = "%ds remaining" % int(timer_left)
	hud.set_objective(text, progress)
	GameState.objective_changed.emit(text, progress)


func _on_item(id: String, _total: int) -> void:
	if not active:
		return
	var step := current_step()
	if String(step.get("type", "")) != "collect":
		return
	if String(step.get("item", "")) != id:
		return
	_bump()


func _on_npc(id: String) -> void:
	if not active:
		return
	var step := current_step()
	if String(step.get("type", "")) != "talk":
		return
	if String(step.get("target", "")) != id:
		return
	_bump()


func _on_interact(id: String) -> void:
	if not active:
		return
	var step := current_step()
	if String(step.get("type", "")) != "interact":
		return
	if String(step.get("target", "")) != id:
		return
	_bump()


func _on_puzzle(id: String) -> void:
	if not active:
		return
	var step := current_step()
	if String(step.get("type", "")) != "puzzle":
		return
	if String(step.get("puzzle", "")) != id:
		return
	_complete_step()


func _on_reach(id: String) -> void:
	if not active:
		return
	var step := current_step()
	if String(step.get("type", "")) != "reach":
		return
	if String(step.get("target", "")) != id:
		return
	_complete_step()


func _on_kill(tag: String) -> void:
	if not active:
		return
	var step := current_step()
	if String(step.get("type", "")) != "kill":
		return
	if String(step.get("tag", "enemy")) != tag:
		return
	_bump()


func _bump() -> void:
	if _step_completed:
		return
	var step := current_step()
	var sid := String(step.get("id", ""))
	counts[sid] = int(counts.get(sid, 0)) + 1
	GameState.profile["mission_counts"] = counts.duplicate(true)
	_update_objective()
	if counts[sid] >= int(step.get("count", 1)):
		_complete_step()


func _complete_step() -> void:
	if _step_completed:
		return
	_step_completed = true
	var step := current_step()
	var sid := String(step.get("id", ""))
	counts[sid] = max(int(step.get("count", 1)), int(counts.get(sid, 0)))
	AudioManager.play_sfx("objective_complete", -6.0)
	if is_instance_valid(hud):
		hud.toast("✓  " + String(step.get("text", "")))
	GameState.profile["mission_counts"] = counts.duplicate(true)
	# world actions (spawns, subtitles, music, weapons) happen before the next step begins
	for act in step.get("on_complete", []):
		world.handle_action(act)
	step_idx += 1
	GameState.profile["mission_step"] = step_idx
	world.save_checkpoint()
	if step_idx >= steps().size():
		active = false
		world.on_chapter_complete()
	else:
		_enter_step(false)


func _process(delta: float) -> void:
	if not active or not _timer_active:
		return
	timer_left -= delta
	if hud != null:
		hud.set_timer(timer_left)
	if timer_left <= 0.0:
		_timer_active = false
		if hud != null:
			hud.set_timer(0.0)
		_complete_step()


func fail_and_retry() -> void:
	pass
