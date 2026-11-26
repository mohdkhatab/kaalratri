extends Node
## Boot: load persistent settings, then enter the main menu.

func _ready() -> void:
	GameState.load_from_disk()
	await get_tree().process_frame
	var err := get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	if err != OK:
		push_error("Boot: failed to load main menu: %s" % error_string(err))
