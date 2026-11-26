extends Node3D

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.03, 0.025, 0.02)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.4, 0.36, 0.32)
	e.ambient_light_energy = 0.85
	e.fog_enabled = true
	e.fog_density = 0.008
	env.environment = e
	add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-38, 20, 0)
	key.light_energy = 1.6
	key.shadow_enabled = true
	add_child(key)
	var warm := OmniLight3D.new()
	warm.position = Vector3(0, 3.2, 5.2)
	warm.light_color = Color(1.0, 0.6, 0.32)
	warm.light_energy = 2.4
	warm.omni_range = 12.0
	add_child(warm)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(16, 10)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.13, 0.1, 0.075)
	mat.roughness = 0.95
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.75, 7.4)
	cam.look_at_from_position(cam.position, Vector3(0, 1.05, 0), Vector3.UP)
	cam.fov = 42
	add_child(cam)
	var kinds := ["arjun", "meera", "baba", "vikram", "chudail", "villager", "shadow", "pishach", "temple_guardian"]
	for i in kinds.size():
		var row := i / 3
		var col := i % 3
		var rig := CharacterRig.create(kinds[i])
		rig.position = Vector3(-2.7 + col * 2.7, 0, -1.6 + row * 1.7)
		add_child(rig)
		var label := Label3D.new()
		label.text = kinds[i]
		label.font_size = 30
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = Vector3(0, 2.4, 0)
		rig.add_child(label)
		print("[RIG] ", kinds[i], " glb=", rig._glb, " skel=", rig._skeleton != null, " clips=", rig._ap.get_animation_list().size() if rig._ap else 0)
	print("[RIG] camera ready")
