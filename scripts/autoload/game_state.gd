extends Node
## Central runtime state: settings, current profile, graphics/audio application.
## Everything stored here is JSON-safe (Vector3 is packed as [x,y,z]).

signal settings_changed
signal profile_changed
signal chapter_started(index)
signal toast(text)
signal noise_made(pos: Vector3, radius: float)
signal item_collected(id: String, total: int)
signal npc_talked(id: String)
signal object_interacted(id: String)
signal puzzle_solved(id: String)
signal anchor_reached(id: String)
signal enemy_killed(tag: String)
signal player_died
signal damage_taken(amount: float)
signal subtitle_requested(speaker: String, hi: String, en: String)
signal boss_engaged(boss_name: String)
signal boss_health(fraction: float)
signal boss_defeated
signal boss_disengaged
signal objective_changed(text: String, progress: String)

const DEFAULT_SETTINGS := {
	"graphics_preset": 1,          # 0 LOW, 1 MEDIUM, 2 HIGH, 3 ULTRA
	"adaptive_quality": true,
	"render_scale": 0.85,
	"master": 0.9,
	"music": 0.8,
	"sfx": 0.9,
	"voice": 1.0,
	"environment": 0.8,
	"look_sensitivity": 0.42,
	"invert_y": false,
	"deadzone": 0.18,
	"language": "en",              # en | hi
	"subtitles": true,
	"voice_over": true,
	"button_scale": 1.0,
	"left_handed": false,
	"show_fps": false,
	"vibration": true,
	"blood": true,
	"difficulty": 1,               # 0 STORY, 1 SURVIVAL, 2 NIGHTMARE
}

const DIFFICULTY_NAMES := ["Story", "Survival", "Nightmare"]
const PRESET_NAMES := ["Low", "Medium", "High", "Ultra"]

var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)
var profile: Dictionary = {}
var is_playing := false
var current_level: Node = null
var pending_checkpoint: Dictionary = {}
var session_start_ms := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func load_from_disk() -> void:
	settings = SaveManager.load_settings(DEFAULT_SETTINGS)
	apply_all_settings()
	settings_changed.emit()


func new_profile(slot: int, chapter_index: int = 0) -> Dictionary:
	profile = {
		"version": 2,
		"slot": slot,
		"chapter": chapter_index,
		"flags": {},
		"inventory": [{"id": "knife", "count": 1}],
		"unlocked": [0],
		"completed": [],
		"collectibles": [],
		"endings": [],
		"choices": {},
		"playtime": 0.0,
		"created": Time.get_datetime_string_from_system(),
		"updated": Time.get_datetime_string_from_system(),
		"health": 100.0,
		"battery": 100.0,
		"position": [0.0, 1.2, 0.0],
		"difficulty": settings.get("difficulty", 1),
	}
	session_start_ms = Time.get_ticks_msec()
	is_playing = true
	return profile


func load_profile(p_slot: int) -> bool:
	var data := SaveManager.load_slot(p_slot)
	if data.is_empty():
		return false
	# migration / defaults
	for k in ["flags", "inventory", "unlocked", "completed", "collectibles", "endings", "choices"]:
		if not data.has(k):
			data[k] = {} if k == "flags" or k == "choices" else []
	profile = data
	session_start_ms = Time.get_ticks_msec()
	is_playing = true
	current_level = null
	return true


func save_profile() -> bool:
	if profile.is_empty():
		return false
	profile["updated"] = Time.get_datetime_string_from_system()
	return SaveManager.save_slot(int(profile.get("slot", 1)), profile)


func has_profile() -> bool:
	return not profile.is_empty()


func chapter() -> int:
	return int(profile.get("chapter", 0))


func set_chapter(index: int) -> void:
	profile["chapter"] = index
	var unlocked: Array = profile.get("unlocked", [])
	if not unlocked.has(index):
		unlocked.append(index)
		unlocked.sort()
	profile["unlocked"] = unlocked
	current_level = null
	chapter_started.emit(index)
	save_profile()


func complete_chapter(index: int) -> void:
	var completed: Array = profile.get("completed", [])
	if not completed.has(index):
		completed.append(index)
		completed.sort()
	profile["completed"] = completed
	var unlocked: Array = profile.get("unlocked", [])
	if not unlocked.has(index + 1) and index + 1 <= 8:
		unlocked.append(index + 1)
		unlocked.sort()
	profile["unlocked"] = unlocked


func set_flag(key: String, value: Variant) -> void:
	profile["flags"][key] = value
	profile_changed.emit()


func get_flag(key: String, fallback: Variant = null) -> Variant:
	return profile.get("flags", {}).get(key, fallback)


func add_to_flag(key: String, amount: int = 1) -> int:
	var v := int(get_flag(key, 0)) + amount
	set_flag(key, v)
	return v


func add_item(id: String, count: int = 1) -> void:
	var inv: Array = profile.get("inventory", [])
	for entry in inv:
		if entry.get("id", "") == id:
			entry["count"] = int(entry.get("count", 1)) + count
			profile_changed.emit()
			return
	inv.append({"id": id, "count": count})
	profile["inventory"] = inv
	profile_changed.emit()


func remove_item(id: String, count: int = 1) -> bool:
	var inv: Array = profile.get("inventory", [])
	for i in range(inv.size()):
		if inv[i].get("id", "") == id:
			var c := int(inv[i].get("count", 1)) - count
			if c <= 0:
				inv.remove_at(i)
			else:
				inv[i]["count"] = c
			profile["inventory"] = inv
			profile_changed.emit()
			return true
	return false


func item_count(id: String) -> int:
	for entry in profile.get("inventory", []):
		if entry.get("id", "") == id:
			return int(entry.get("count", 0))
	return 0


func add_collectible(id: String) -> void:
	var c: Array = profile.get("collectibles", [])
	if not c.has(id):
		c.append(id)
		profile["collectibles"] = c
		profile_changed.emit()


func register_ending(id: String) -> void:
	var e: Array = profile.get("endings", [])
	if not e.has(id):
		e.append(id)
		profile["endings"] = e
		profile_changed.emit()


# ------------------------------------------------------------------ settings
func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	SaveManager.save_settings(settings)
	apply_all_settings()
	settings_changed.emit()


func reset_settings() -> void:
	settings = DEFAULT_SETTINGS.duplicate(true)
	SaveManager.save_settings(settings)
	apply_all_settings()
	settings_changed.emit()


func apply_all_settings() -> void:
	if is_instance_valid(AudioManager):
		AudioManager.apply_volumes(settings)
	_apply_window_settings()


func _apply_window_settings() -> void:
	if Engine.is_editor_hint():
		return
	var vp := get_viewport()
	if vp == null:
		return
	var scale := float(settings.get("render_scale", 0.85))
	if scale < 0.45 or scale > 1.0:
		scale = 0.85
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = scale


func graphics_preset() -> int:
	return int(settings.get("graphics_preset", 1))


func language() -> String:
	return String(settings.get("language", "en"))


func is_mobile() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")


func playtime_add(delta: float) -> void:
	if profile.is_empty():
		return
	profile["playtime"] = float(profile.get("playtime", 0.0)) + delta
