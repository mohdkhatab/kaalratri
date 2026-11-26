extends Node3D

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.035, 0.03, 0.025)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.4, 0.36, 0.32)
	e.ambient_light_energy = 0.8
	e.fog_enabled = true
	e.fog_density = 0.008
	env.environment = e
	add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 18, 0)
	key.light_energy = 1.5
	key.shadow_enabled = true
	add_child(key)
	var warm := OmniLight3D.new()
	warm.position = Vector3(0, 2.4, 2.6)
	warm.light_color = Color(1.0, 0.58, 0.3)
	warm.light_energy = 2.0
	warm.omni_range = 8.0
	add_child(warm)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(16, 8)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.14, 0.11, 0.08)
	mat.roughness = 0.95
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.55, 5.4)
	cam.look_at_from_position(cam.position, Vector3(0, 1.0, 0), Vector3.UP)
	cam.fov = 40
	add_child(cam)
	var src: AnimationPlayer = null
	var ual: Node3D = load("res://assets/models/anim/UAL1.glb").instantiate()
	add_child(ual)
	src = _find_ap(ual)
	var lib := AnimationLibrary.new()
	for clip in src.get_animation_list():
		lib.add_animation(clip, src.get_animation(clip).duplicate(true))
	for m in ual.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).visible = false
	var names := ["arjun", "meera", "rudra", "vikram"]
	for i in names.size():
		var model: Node3D = load("res://assets/models/characters/%s.glb" % names[i]).instantiate()
		model.position = Vector3(-2.55 + i * 1.7, 0, 0)
		model.rotation_degrees.y = 15
		add_child(model)
		var ap := AnimationPlayer.new()
		ap.add_animation_library("", lib)
		model.add_child(ap)
		ap.play("Idle")
		print("[LINEUP] ", names[i], " meshes=", model.find_children("*", "MeshInstance3D", true, false).size())


func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer: return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r != null: return r
	return null
