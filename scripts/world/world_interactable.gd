class_name WorldInteractable
extends Node3D
## Physical interactive object: shrine, valve, altar, door, anchor, trishul, etc.

var id := "object"
var prompt_text := "Interact"
var kind := "generic"
var puzzle := ""
var used := false
var one_shot := true
var usable_when: Callable = Callable()
var _visual: Node3D
var _marker: Node3D
var _t := 0.0


func setup(p_id: String, p_kind: String, pos: Vector3, prompt: String, p_one_shot: bool = true) -> void:
	id = p_id
	kind = p_kind
	prompt_text = prompt
	position = pos
	one_shot = p_one_shot


func _ready() -> void:
	add_to_group("interactable")
	_visual = Node3D.new()
	add_child(_visual)
	_build_visual()
	_marker = Node3D.new()
	_marker.position.y = 1.70
	add_child(_marker)
	var gem := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.075
	mesh.height = 0.15
	mesh.radial_segments = 4
	mesh.rings = 2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.98, 0.78, 0.32)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.66, 0.2)
	mat.emission_energy_multiplier = 4.0
	gem.mesh = mesh
	gem.material_override = mat
	_marker.add_child(gem)
	if kind in ["anchor", "trishul", "door"]:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.35, 0.2) if kind == "anchor" else Color(1.0, 0.7, 0.3)
		l.light_energy = 1.0
		l.omni_range = 4.0
		l.position.y = 0.8
		add_child(l)


func _build_visual() -> void:
	match kind:
		"altar":
			_box(Vector3(2.2, 0.9, 1.2), Vector3(0, 0.45, 0), "stone")
			_box(Vector3(2.6, 0.12, 1.4), Vector3(0, 0.94, 0), "gold")
			_diya(Vector3(0, 1.12, 0))
		"trishul":
			_var_cyl(0.04, 2.0, Vector3(0, 1.0, 0), "gold")
			_box(Vector3(0.9, 0.06, 0.06), Vector3(0, 2.05, 0), "gold")
			for sx in [-0.4, 0.0, 0.4]:
				_var_cyl(0.025, 0.55, Vector3(sx, 2.3, 0), "gold")
				_sphere(Vector3(sx, 2.6, 0), 0.07, "gold")
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.7, 0.25)
			l.light_energy = 1.4
			l.omni_range = 5.0
			l.position.y = 1.6
			add_child(l)
		"valve":
			_var_cyl(0.3, 1.6, Vector3(0, 0.8, 0), "rust")
			var wheel := MeshInstance3D.new()
			var torus := TorusMesh.new()
			torus.inner_radius = 0.3
			torus.outer_radius = 0.44
			torus.rings = 16
			torus.ring_segments = 6
			wheel.mesh = torus
			wheel.material_override = MatLib.flat(Color(0.45, 0.08, 0.06), 0.6, 0.5)
			wheel.position = Vector3(0, 1.15, 0.34)
			wheel.name = "Wheel"
			_visual.add_child(wheel)
			_box(Vector3(0.06, 0.8, 0.06), Vector3(0, 1.15, 0.34), "rust")
		"anchor":
			var spike := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.32
			cone.height = 1.8
			cone.radial_segments = 7
			spike.mesh = cone
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.09, 0.02, 0.02)
			mat.emission_enabled = true
			mat.emission = Color(0.6, 0.03, 0.02)
			mat.emission_energy_multiplier = 1.6
			spike.material_override = mat
			spike.position.y = 0.9
			_visual.add_child(spike)
			_sphere(Vector3(0, 0.18, 0), 0.5, "blood")
		"door", "seal":
			_box(Vector3(2.4, 4.4, 0.35), Vector3(0, 2.2, 0), "wood_dark")
			_box(Vector3(2.7, 0.25, 0.5), Vector3(0, 4.45, 0), "gold")
			for i in 4:
				_box(Vector3(0.42, 0.42, 0.06), Vector3(-0.75 + i * 0.5, 2.6, -0.2), "gold")
		"pyre":
			_box(Vector3(2.6, 0.22, 2.0), Vector3(0, 0.2, 0), "stone")
			for i in 4:
				_box(Vector3(2.2, 0.16, 0.16), Vector3(0, 0.45 + i * 0.14, 0), "wood")
		"shrine":
			_box(Vector3(1.2, 0.6, 1.0), Vector3(0, 0.3, 0), "stone")
			_diya(Vector3(0, 0.7, 0))
		"floodgate":
			for i in 5:
				_box(Vector3(0.18, 3.2, 0.18), Vector3(-1.6 + i * 0.8, 1.6, 0), "rust")
			_box(Vector3(3.6, 0.25, 0.3), Vector3(0, 3.1, 0), "rust")
		"bell":
			_var_cyl(0.22, 0.8, Vector3(0, 2.0, 0), "gold")
			_sphere(Vector3(0, 1.55, 0), 0.16, "gold")
			_box(Vector3(1.4, 0.12, 0.12), Vector3(0, 2.6, 0), "wood_dark")
		"idol":
			_box(Vector3(0.9, 0.5, 0.9), Vector3(0, 0.25, 0), "stone")
			_box(Vector3(0.28, 0.7, 0.28), Vector3(0, 0.85, 0), "gold")
			_sphere(Vector3(0, 1.32, 0), 0.22, "gold")
		"basement":
			_box(Vector3(2.2, 0.12, 2.2), Vector3(0, 0.06, 0), "metal")
		"lever":
			_box(Vector3(0.5, 0.2, 0.5), Vector3(0, 0.15, 0), "metal")
			_var_cyl(0.04, 0.9, Vector3(0, 0.65, 0), "metal")
		_:
			_sphere(Vector3(0, 0.6, 0), 0.3, "gold")


func _box(size: Vector3, pos: Vector3, mat_name: String) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(mat_name)
	mi.position = pos
	_visual.add_child(mi)


func _var_cyl(radius: float, height: float, pos: Vector3, mat_name: String) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = _mat(mat_name)
	mi.position = pos
	_visual.add_child(mi)


func _sphere(pos: Vector3, radius: float, mat_name: String) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	mi.mesh = sm
	mi.material_override = _mat(mat_name)
	mi.position = pos
	_visual.add_child(mi)


func _diya(pos: Vector3) -> void:
	_sphere(pos + Vector3(0, 0.06, 0), 0.09, "fire")
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.55, 0.2)
	l.light_energy = 0.8
	l.omni_range = 3.5
	l.position = pos + Vector3(0, 0.4, 0)
	add_child(l)


func _mat(kind_name: String) -> StandardMaterial3D:
	match kind_name:
		"gold": return MatLib.gold()
		"fire": return MatLib.fire()
		"blood": return MatLib.flat(Color(0.15, 0.01, 0.01), 0.5)
		"water": return MatLib.flat(Color(0.04, 0.06, 0.06), 0.2, 0.3)
		"stone": return MatLib.surface("stone")
		"wood": return MatLib.surface("wood")
		"wood_dark": return MatLib.surface("wood_dark")
		"rust": return MatLib.flat(Color(0.25, 0.13, 0.07), 0.85, 0.4)
		"metal": return MatLib.flat(Color(0.24, 0.25, 0.27), 0.4, 0.8)
		_: return MatLib.flat(Color(0.5, 0.5, 0.5))


func _process(delta: float) -> void:
	_t += delta
	if _marker != null and _marker.visible:
		_marker.position.y = 1.70 + sin(_t * 2.2) * 0.08
		_marker.rotation.y += delta * 1.8
	if kind == "trishul":
		_visual.rotation.y += delta * 0.6


func can_interact(_p: Player) -> bool:
	if used and one_shot:
		return false
	if usable_when.is_valid() and not bool(usable_when.call()):
		return false
	return true


func get_prompt() -> String:
	return prompt_text


func rotate_visual(radians: float) -> void:
	if _visual != null:
		create_tween().tween_property(_visual, "rotation:y", _visual.rotation.y + radians, 0.45).set_trans(Tween.TRANS_BACK)


func interact(_p: Player) -> void:
	if used and one_shot:
		return
	if not puzzle.is_empty():
		GameState.object_interacted.emit(id)
		var w := get_tree().get_first_node_in_group("game_world")
		if w != null and w.has_method("open_puzzle"):
			w.open_puzzle(puzzle, self)
		return
	used = true
	if _marker:
		_marker.visible = false
	if kind == "valve":
		var wheel := _visual.get_node_or_null("Wheel") as MeshInstance3D
		if wheel:
			create_tween().tween_property(wheel, "rotation:z", wheel.rotation.z + TAU, 0.6)
		AudioManager.play_sfx("valve", -4.0)
	elif kind == "trishul":
		AudioManager.play_sfx("trishul_pickup", -2.0)
		create_tween().tween_callback(queue_free).set_delay(0.2)
	elif kind == "bell":
		AudioManager.play_sfx("bell_small", -3.0, randf_range(0.95, 1.05))
	GameState.object_interacted.emit(id)
	AudioManager.play_sfx("interact_heavy", -8.0)
