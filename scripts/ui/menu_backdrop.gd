extends Node3D
## Cinematic main-menu diorama: cursed banyan, haveli and temple silhouettes,
## rain, mist, fireflies, diyas, heat-lightning.

var _rng := RandomNumberGenerator.new()
var _moon: DirectionalLight3D
var _lightning_timer: Timer
var _cam_base := Vector3(0.0, 3.1, 9.5)
var _cam: Camera3D
var _t := 0.0


func _ready() -> void:
	_rng.seed = 8821
	_cam = get_parent().get_node_or_null("Camera3D") as Camera3D
	_tune_environment()
	_build_ground()
	_build_banyan(Vector3(0, 0, -26))
	_build_haveli(Vector3(-24, 0, -20))
	_build_temple(Vector3(24, 0, -30))
	_build_diyas()
	_build_fireflies()
	_build_rain()
	_build_mist()
	_build_light()
	_lightning_timer = Timer.new()
	_lightning_timer.wait_time = 11.0
	_lightning_timer.autostart = true
	_lightning_timer.timeout.connect(_lightning)
	add_child(_lightning_timer)


func _process(delta: float) -> void:
	_t += delta
	if is_instance_valid(_cam):
		_cam.position = _cam_base + Vector3(sin(_t * 0.13) * 0.55, sin(_t * 0.19) * 0.12, 0.0)
		_cam.rotation.z = sin(_t * 0.11) * 0.006


func _tune_environment() -> void:
	var we := get_parent().get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we == null or we.environment == null:
		return
	var env := we.environment
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.012, 0.014, 0.03)
	sky_mat.sky_horizon_color = Color(0.17, 0.09, 0.055)
	sky_mat.sky_curve = 0.12
	sky_mat.ground_bottom_color = Color(0.015, 0.012, 0.01)
	sky_mat.ground_horizon_color = Color(0.16, 0.09, 0.055)
	sky_mat.sun_angle_max = 0.0
	sky_mat.energy_multiplier = 0.8
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.background_energy_multiplier = 0.75
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.1
	env.ambient_light_color = Color(0.26, 0.29, 0.4)
	env.fog_enabled = true
	env.fog_light_color = Color(0.14, 0.11, 0.095)
	env.fog_density = 0.010
	env.fog_sky_affect = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.3
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.15
	env.fog_aerial_perspective = 0.35


func _mat(color: Color, rough: float = 0.9, metal: float = 0.0, emission: Color = Color.BLACK, e_energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if e_energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = e_energy
	return m


func _mesh_instance(mesh: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO, scale_v: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scale_v
	mi.visibility_range_end = 220.0
	add_child(mi)
	return mi


func _build_ground() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(300, 300)
	var mat := _mat(Color(0.055, 0.05, 0.04), 1.0)
	_mesh_instance(plane, mat, Vector3(0, 0, -40))


func _build_banyan(base: Vector3) -> void:
	var bark := _mat(Color(0.09, 0.075, 0.06), 0.95)
	var leaves := _mat(Color(0.045, 0.075, 0.045), 0.9)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 1.5
	trunk.bottom_radius = 2.6
	trunk.height = 13.0
	trunk.radial_segments = 10
	_mesh_instance(trunk, bark, base + Vector3(0, 6.5, 0))
	for i in 9:
		var a := TAU * float(i) / 9.0 + _rng.randf_range(-0.2, 0.2)
		var root := CylinderMesh.new()
		root.top_radius = 0.12
		root.bottom_radius = 0.55
		root.height = _rng.randf_range(7.5, 11.0)
		root.radial_segments = 6
		var mi := _mesh_instance(root, bark, base + Vector3(cos(a) * 3.4, 0.6, sin(a) * 3.4))
		mi.rotation = Vector3(cos(a) * 0.52, 0, -sin(a) * 0.52)
	var canopy := SphereMesh.new()
	canopy.radius = 6.0
	canopy.height = 8.0
	canopy.radial_segments = 14
	canopy.rings = 8
	for i in 14:
		var a := TAU * float(i) / 14.0
		var r := _rng.randf_range(3.0, 9.0)
		_mesh_instance(canopy, leaves, base + Vector3(cos(a) * r, 14.5 + _rng.randf_range(-1.5, 2.0), sin(a) * r), Vector3.ZERO, Vector3.ONE * _rng.randf_range(0.55, 1.05))
	# hanging roots
	for i in 16:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(2.0, 9.0)
		var h := _rng.randf_range(3.0, 9.0)
		var root := CylinderMesh.new()
		root.top_radius = 0.03
		root.bottom_radius = 0.09
		root.height = h
		root.radial_segments = 4
		_mesh_instance(root, bark, base + Vector3(cos(a) * r, 13.0 - h * 0.5, sin(a) * r))
	# faint red heart glow
	var glow := OmniLight3D.new()
	glow.position = base + Vector3(0, 3.0, 1.5)
	glow.light_color = Color(0.75, 0.12, 0.08)
	glow.light_energy = 1.2
	glow.omni_range = 11.0
	add_child(glow)


func _build_haveli(base: Vector3) -> void:
	var wall := _mat(Color(0.12, 0.1, 0.08), 0.95)
	var dark := _mat(Color(0.03, 0.025, 0.02), 1.0)
	var body := BoxMesh.new()
	body.size = Vector3(15, 10, 11)
	_mesh_instance(body, wall, base + Vector3(0, 5, 0))
	var wing := BoxMesh.new()
	wing.size = Vector3(7, 14, 8)
	_mesh_instance(wing, wall, base + Vector3(-8.5, 7, -1))
	var roof := BoxMesh.new()
	roof.size = Vector3(16.5, 0.6, 12.5)
	_mesh_instance(roof, dark, base + Vector3(0, 10.2, 0))
	# balconies
	for i in 3:
		var b := BoxMesh.new()
		b.size = Vector3(3.6, 0.3, 1.6)
		_mesh_instance(b, dark, base + Vector3(-5 + i * 5.0, 6.4, 5.9))
	# lit windows
	var window_mat := _mat(Color(0.25, 0.15, 0.05), 0.6, 0.0, Color(1.0, 0.55, 0.18), 2.6)
	for i in 4:
		var w := BoxMesh.new()
		w.size = Vector3(0.9, 1.5, 0.1)
		_mesh_instance(w, window_mat, base + Vector3(-5.0 + i * 3.2, 4.2 + (i % 2) * 2.6, 5.55))
	for i in 2:
		var w2 := BoxMesh.new()
		w2.size = Vector3(1.1, 2.2, 0.1)
		_mesh_instance(w2, window_mat, base + Vector3(-9.0, 10.0 + i * 3.0, 3.1))


func _build_temple(base: Vector3) -> void:
	var stone := _mat(Color(0.17, 0.14, 0.11), 0.9)
	var dark := _mat(Color(0.06, 0.045, 0.035), 1.0)
	var plinth := BoxMesh.new()
	plinth.size = Vector3(18, 2.4, 14)
	_mesh_instance(plinth, stone, base + Vector3(0, 1.2, 0))
	var sanctum := BoxMesh.new()
	sanctum.size = Vector3(11, 8, 10)
	_mesh_instance(sanctum, stone, base + Vector3(0, 6.4, 0))
	var tower := CylinderMesh.new()
	tower.top_radius = 1.2
	tower.bottom_radius = 6.6
	tower.height = 12.0
	tower.radial_segments = 8
	_mesh_instance(tower, stone, base + Vector3(0, 15.0, 0))
	var tip := CylinderMesh.new()
	tip.top_radius = 0.0
	tip.bottom_radius = 1.3
	tip.height = 3.5
	tip.radial_segments = 8
	_mesh_instance(tip, dark, base + Vector3(0, 22.5, 0))
	for i in 6:
		var pillar := CylinderMesh.new()
		pillar.top_radius = 0.45
		pillar.bottom_radius = 0.55
		pillar.height = 6.0
		pillar.radial_segments = 8
		_mesh_instance(pillar, stone, base + Vector3(-8.0 + i * 3.2, 4.2, 6.6))
	# door
	var door := BoxMesh.new()
	door.size = Vector3(2.4, 4.4, 0.2)
	_mesh_instance(door, _mat(Color(0.09, 0.05, 0.02), 0.9), base + Vector3(0, 3.4, 5.12))
	var flame := SphereMesh.new()
	flame.radius = 0.16
	flame.height = 0.34
	_mesh_instance(flame, _mat(Color(1.0, 0.6, 0.15), 0.5, 0.0, Color(1.0, 0.45, 0.1), 6.0), base + Vector3(2.0, 3.2, 5.5))
	_mesh_instance(flame, _mat(Color(1.0, 0.6, 0.15), 0.5, 0.0, Color(1.0, 0.45, 0.1), 6.0), base + Vector3(-2.0, 3.2, 5.5))
	var lamp := OmniLight3D.new()
	lamp.position = base + Vector3(0, 4.0, 7.5)
	lamp.light_color = Color(1.0, 0.55, 0.2)
	lamp.light_energy = 1.8
	lamp.omni_range = 14.0
	add_child(lamp)


func _build_diyas() -> void:
	var diya := SphereMesh.new()
	diya.radius = 0.12
	diya.height = 0.16
	var flame := _mat(Color(1.0, 0.7, 0.25), 0.5, 0.0, Color(1.0, 0.55, 0.12), 6.0)
	var positions: Array[Vector3] = []
	for i in 26:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(6.0, 26.0)
		var p := Vector3(cos(a) * r, _rng.randf_range(0.05, 0.25), -8.0 + sin(a) * r * 0.75)
		positions.append(p)
		_mesh_instance(diya, flame, p, Vector3.ZERO, Vector3.ONE * _rng.randf_range(0.6, 1.2))
	for i in 5:
		var l := OmniLight3D.new()
		l.position = positions[i] + Vector3(0, 0.4, 0)
		l.light_color = Color(1.0, 0.58, 0.22)
		l.light_energy = 0.8
		l.omni_range = 4.0
		add_child(l)


func _build_fireflies() -> void:
	var p := CPUParticles3D.new()
	p.amount = 70
	p.lifetime = 7.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(26, 4, 26)
	p.position = Vector3(0, 3.0, -14)
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.1
	p.initial_velocity_max = 0.5
	p.gravity = Vector3(0, 0.03, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var q := QuadMesh.new()
	q.size = Vector2(0.07, 0.07)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.72, 0.3, 0.9)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.6, 0.2)
	m.emission_energy_multiplier = 5.0
	q.material = m
	p.mesh = q
	add_child(p)


func _build_rain() -> void:
	var p := CPUParticles3D.new()
	p.amount = 220
	p.lifetime = 1.3
	p.preprocess = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(34, 1, 34)
	p.position = Vector3(0, 16, -10)
	p.direction = Vector3(0.12, -1, 0)
	p.spread = 3.0
	p.initial_velocity_min = 15.0
	p.initial_velocity_max = 21.0
	p.gravity = Vector3(0, -2.0, 0)
	var q := QuadMesh.new()
	q.size = Vector2(0.018, 0.55)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.55, 0.6, 0.7, 0.22)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = m
	p.mesh = q
	add_child(p)


func _build_mist() -> void:
	for i in 4:
		var q := QuadMesh.new()
		q.size = Vector2(70, 18)
		var mi := MeshInstance3D.new()
		mi.mesh = q
		var mat := ShaderMaterial.new()
		mat.shader = load("res://resources/shaders/mist.gdshader")
		mat.set_shader_parameter("density", 0.55)
		mi.material_override = mat
		mi.position = Vector3(-20 + i * 14, 2.2 + i * 0.4, -14 - i * 3)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


func _build_light() -> void:
	_moon = DirectionalLight3D.new()
	_moon.rotation_degrees = Vector3(-34, 152, 0)
	_moon.light_color = Color(0.55, 0.62, 0.85)
	_moon.light_energy = 0.75
	_moon.shadow_enabled = true
	_moon.directional_shadow_max_distance = 70.0
	add_child(_moon)


func _lightning() -> void:
	if not is_instance_valid(_moon):
		return
	var base := _moon.light_energy
	_moon.light_color = Color(0.85, 0.88, 1.0)
	var tw := create_tween()
	tw.tween_property(_moon, "light_energy", 3.0, 0.04)
	tw.tween_property(_moon, "light_energy", 0.6, 0.09)
	tw.tween_property(_moon, "light_energy", 2.2, 0.05)
	tw.tween_property(_moon, "light_energy", base, 0.7)
	tw.tween_callback(func() -> void: _moon.light_color = Color(0.55, 0.62, 0.85))
	AudioManager.play_sfx("thunder_1", -6.0, 0.8)
	_lightning_timer.wait_time = _rng.randf_range(9.0, 19.0)
