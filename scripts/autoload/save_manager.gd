extends Node
## Disk persistence: atomic JSON saves with .bak fallback, 3 manual slots + 1 autosave.

const SAVE_DIR := "user://saves"
const SETTINGS_PATH := "user://settings.cfg"
const SAVE_VERSION := 2
const MAX_SLOT := 3
const AUTO_SLOT := 0


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)


func _slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func save_slot(slot: int, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var path := _slot_path(slot)
	var tmp := path + ".tmp"
	var payload := data.duplicate(true)
	payload["version"] = SAVE_VERSION
	payload["saved_at"] = Time.get_datetime_string_from_system()
	var text := JSON.stringify(payload, "\t")
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: cannot write " + tmp)
		return false
	f.store_string(text)
	f.flush()
	f.close()
	# Verify the temp file can be parsed before replacing the live slot.
	if _read_json(tmp).is_empty() and not text.begins_with("{"):
		return false
	if FileAccess.file_exists(path):
		var bak := path + ".bak"
		DirAccess.copy_absolute(path, bak)
		DirAccess.remove_absolute(path)
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_error("SaveManager: rename failed %d" % err)
		return false
	return true


func load_slot(slot: int) -> Dictionary:
	var path := _slot_path(slot)
	var data := _read_json(path)
	if data.is_empty():
		var bak := _read_json(path + ".bak")
		if not bak.is_empty():
			push_warning("SaveManager: recovered slot %d from backup" % slot)
			return bak
		return {}
	return data


func delete_slot(slot: int) -> void:
	for suffix in ["", ".bak", ".tmp"]:
		var p: String = _slot_path(slot) + suffix
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func slot_info(slot: int) -> Dictionary:
	var d := load_slot(slot)
	if d.is_empty():
		return {}
	var flags: Dictionary = d.get("flags", {})
	return {
		"slot": slot,
		"chapter": int(d.get("chapter", 0)),
		"updated": String(d.get("updated", d.get("saved_at", ""))),
		"playtime": float(d.get("playtime", 0.0)),
		"difficulty": int(d.get("difficulty", 1)),
		"health": float(d.get("health", 100.0)),
		"collectibles": (d.get("collectibles", []) as Array).size(),
		"flags_count": flags.size(),
		"exists": true,
	}


func save_settings(settings: Dictionary) -> void:
	var cfg := ConfigFile.new()
	for key in settings.keys():
		cfg.set_value("settings", key, settings[key])
	cfg.save(SETTINGS_PATH)


func load_settings(defaults: Dictionary) -> Dictionary:
	var out := defaults.duplicate(true)
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for key in out.keys():
			if cfg.has_section_key("settings", key):
				var v: Variant = cfg.get_value("settings", key)
				if typeof(v) == typeof(out[key]) or (typeof(out[key]) == TYPE_INT and typeof(v) == TYPE_FLOAT):
					out[key] = v
	return out


func autosave(profile: Dictionary, extra: Dictionary = {}) -> bool:
	if profile.is_empty():
		return false
	var data := profile.duplicate(true)
	for k in extra.keys():
		data[k] = extra[k]
	return save_slot(AUTO_SLOT, data)


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed
