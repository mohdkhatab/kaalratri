extends Node3D

func _ready() -> void:
	var view := "foyer"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--view="):
			view = arg.substr(7)
	var anchors := {
		"foyer": "path_south",
		"aangan": "courtyard",
		"hall": "hall",
		"library": "page1",
		"temple": "altar",
		"conservatory": "forest_center",
		"undercroft": "pyre",
		"school": "class7",
		"shrine": "shrine_top",
		"mirror": "mirror_room",
	}
	var facings := {
		"school": PI,
		"mirror": PI,
		"library": PI * 0.5,
		"conservatory": 0.0,
		"undercroft": 0.0,
	}
	var data := Levels.build("mahal")
	add_child(data["root"])
	var env := EnvironmentRig.new()
	env.name = "Environment"
	add_child(env)
	env.build({"time": 1.0, "weather": "none", "music": "explore"}, "mahal")

	var player: Player = load("res://scenes/player/player.tscn").instantiate()
	add_child(player)
	var ap: Vector3 = data["anchors"].get(anchors.get(view, "path_south"), data["player_spawn"])
	player.global_position = ap + Vector3(0, 0.2, 0)
	player.rotation.y = float(facings.get(view, 0.0))
	var cam := CameraRig.new()
	cam.name = "CameraRig"
	add_child(cam)
	cam.setup(player)
	cam.yaw = player.rotation.y
	cam.pitch = -0.12
	env.setup_camera(cam.camera())
	var lamps: Array = data["root"].find_children("*", "OmniLight3D", true, false)
	print("[MAHAL] view=", view, " pos=", ap, " anchors=", data["anchors"].size(), " obstacles=", data["obstacles"].size(), " lights=", lamps.size())
