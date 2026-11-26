extends Node3D

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.02, 0.018, 0.015)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.3, 0.25)
	e.ambient_light_energy = 0.7
	e.fog_enabled = true
	e.fog_density = 0.015
	env.environment = e
	add_child(env)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50, 35, 0)
	key.light_energy = 1.1
	key.shadow_enabled = true
	add_child(key)
	for lx in [-2.5, 3.0]:
		var l := OmniLight3D.new()
		l.position = Vector3(lx, 3.0, 3.0)
		l.light_color = Color(1.0, 0.55, 0.25)
		l.light_energy = 2.0
		l.omni_range = 9.0
		add_child(l)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(14, 14)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.13, 0.1, 0.075)
	mat.roughness = 0.9
	floor_mesh.material_override = mat
	add_child(floor_mesh)
	var cam := Camera3D.new()
	cam.position = Vector3(6.4, 4.2, 8.4)
	cam.look_at_from_position(cam.position, Vector3(0, 1.5, -1.0), Vector3.UP)
	cam.fov = 55
	add_child(cam)
	_add("res://assets/models/haveli/castle/wall.glb", Vector3(-3.0, 0, -4.0), 0.0, Vector3(3, 3.2, 0.8))
	_add("res://assets/models/haveli/castle/wall.glb", Vector3(0.0, 0, -4.0), 0.0, Vector3(3, 3.2, 0.8))
	_add("res://assets/models/haveli/castle/wall-doorway.glb", Vector3(3.0, 0, -4.0), 0.0, Vector3(3, 3.2, 0.8))
	_add("res://assets/models/haveli/castle/wall.glb", Vector3(-4.0, 0, -1.0), PI * 0.5, Vector3(3, 3.2, 0.8))
	_add("res://assets/models/haveli/castle/tower-square-arch.glb", Vector3(4.8, 0, -2.4), 0.0, Vector3(3.2, 3.2, 3.2))
	_add("res://assets/models/haveli/castle/door.glb", Vector3(3.0, 0, -3.9), 0.0, Vector3(2.4, 2.8, 1.0))
	_add("res://assets/models/haveli/furniture/bedDouble.glb", Vector3(-2.2, 0, 1.2), 0.0, Vector3(2.1, 2.1, 2.1))
	_add("res://assets/models/haveli/furniture/bookcaseClosed.glb", Vector3(0.6, 0, 2.2), PI * 0.5, Vector3(2.1, 2.1, 2.1))
	_add("res://assets/models/haveli/furniture/table.glb", Vector3(2.4, 0, 1.4), 0.0, Vector3(1.6, 1.6, 1.6))
	_add("res://assets/models/haveli/furniture/chair.glb", Vector3(2.0, 0, 2.1), PI, Vector3(2.0, 2.0, 2.0))
	_add("res://assets/models/haveli/furniture/rugRectangle.glb", Vector3(0.5, 0.01, 0.2), 0.0, Vector3(2.0, 2.0, 2.0))
	_add("res://assets/models/haveli/castle/stairs-stone.glb", Vector3(-4.6, 0, 2.0), 0.0, Vector3(3.0, 3.0, 3.0))


func _add(path: String, pos: Vector3, rot: float, scl: Vector3) -> void:
	var n: Node3D = load(path).instantiate()
	n.position = pos
	n.rotation.y = rot
	n.scale = scl
	add_child(n)
