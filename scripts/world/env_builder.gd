class_name EnvBuilder
extends RefCounted
## Modular level construction kit: batched PBR geometry, collision, props,
## practical lights, anchors and a generated NavigationMesh.

var level_id := ""
var root: Node3D
var terrain: Terrain
var rng := RandomNumberGenerator.new()
var anchors: Dictionary = {}
var obstacles: Array = []
var lights: Array[OmniLight3D] = []
var nav_region: NavigationRegion3D
var bounds := Rect2(-58, -58, 116, 116)
var player_spawn := Vector3(0, 1.2, 8)
var ground_kind := "dirt"

var _body: StaticBody3D
var _prop_body: StaticBody3D
var _batch: Dictionary = {}
var _materials: Dictionary = {}
var _box_mesh: BoxMesh
var _sphere_mesh: SphereMesh
var _cyl_mesh: CylinderMesh
var _cone_mesh: CylinderMesh
var _rng_seed := 7719


func _init(p_level: String) -> void:
	level_id = p_level
	rng.seed = hash(p_level) & 0x7fffffff
	root = Node3D.new()
	root.name = "Level_" + p_level
	_body = StaticBody3D.new()
	_body.name = "StaticCollision"
	_body.collision_layer = 1
	_body.collision_mask = 0
	root.add_child(_body)
	_prop_body = StaticBody3D.new()
	_prop_body.name = "PropCollision"
	_prop_body.collision_layer = 8
	_prop_body.collision_mask = 0
	root.add_child(_prop_body)
	_box_mesh = BoxMesh.new()
	_box_mesh.size = Vector3.ONE
	_sphere_mesh = SphereMesh.new()
	_sphere_mesh.radius = 0.5
	_sphere_mesh.height = 1.0
	_sphere_mesh.radial_segments = 14
	_sphere_mesh.rings = 7
	_cyl_mesh = CylinderMesh.new()
	_cyl_mesh.top_radius = 0.5
	_cyl_mesh.bottom_radius = 0.5
	_cyl_mesh.height = 1.0
	_cyl_mesh.radial_segments = 12
	_cyl_mesh.rings = 1
	_cone_mesh = CylinderMesh.new()
	_cone_mesh.top_radius = 0.0
	_cone_mesh.bottom_radius = 0.5
	_cone_mesh.height = 1.0
	_cone_mesh.radial_segments = 12


# ------------------------------------------------------------------ terrain
func make_terrain(size_m: float, cells: int, amp: float, ground: String, wet: bool = false, flats: Array = []) -> void:
	ground_kind = ground
	terrain = Terrain.new()
	terrain.setup(size_m, cells, amp, hash(level_id) & 0xffff)
	for flat in flats:
		terrain.add_flatten(flat[0], float(flat[1]), float(flat[2]))
	var mat := MatLib.surface(ground)
	mat.vertex_color_use_as_albedo = true
	if wet:
		mat = MatLib.wet(mat)
		mat.vertex_color_use_as_albedo = true
	terrain.build(root, mat, amp > 0.5)
	bounds = Rect2(-size_m * 0.5 + 6.0, -size_m * 0.5 + 6.0, size_m - 12.0, size_m - 12.0)


func flatten(pos: Vector3, radius: float, falloff: float = 4.0) -> void:
	if terrain != null:
		terrain.add_flatten(pos, radius, falloff)


func ground_height(x: float, z: float) -> float:
	return terrain.height_at(x, z) if terrain != null else 0.0


# ---------------------------------------------------------------- materials
func material(name: String) -> Material:
	if _materials.has(name):
		return _materials[name]
	var m: Material
	match name:
		"dirt": m = MatLib.surface("dirt")
		"mud": m = MatLib.surface("mud")
		"grass": m = MatLib.surface("grass")
		"stone": m = MatLib.surface("stone")
		"paving": m = MatLib.surface("paving")
		"rock": m = MatLib.surface("rock")
		"brick": m = MatLib.surface("brick")
		"brick_dark": m = MatLib.surface("brick_dark")
		"plaster": m = MatLib.surface("plaster")
		"plaster_ochre": m = MatLib.surface("plaster", Color(0.72, 0.55, 0.34))
		"plaster_teal": m = MatLib.surface("plaster", Color(0.36, 0.48, 0.46))
		"plaster_rose": m = MatLib.surface("plaster", Color(0.55, 0.36, 0.33))
		"plaster_old": m = MatLib.surface("plaster_old")
		"wood": m = MatLib.surface("wood")
		"wood_dark": m = MatLib.surface("wood_dark")
		"roof": m = MatLib.surface("roof")
		"roof_dark": m = MatLib.surface("roof", Color(0.22, 0.15, 0.13))
		"bark": m = MatLib.surface("bark")
		"concrete": m = MatLib.surface("concrete")
		"cloth": m = MatLib.surface("cloth")
		"cloth_red": m = MatLib.surface("cloth", Color(0.5, 0.08, 0.07))
		"cloth_saffron": m = MatLib.surface("cloth", Color(0.85, 0.42, 0.08))
		"metal": m = MatLib.flat(Color(0.2, 0.21, 0.22), 0.45, 0.85)
		"rust": m = MatLib.flat(Color(0.28, 0.14, 0.07), 0.8, 0.3)
		"gold": m = MatLib.gold()
		"bone": m = MatLib.flat(Color(0.78, 0.74, 0.62), 0.85)
		"blood": m = MatLib.flat(Color(0.19, 0.015, 0.02), 0.55)
		"water": m = MatLib.flat(Color(0.03, 0.055, 0.06), 0.12, 0.4)
		"emissive_warm": m = MatLib.flat(Color(0.95, 0.6, 0.22), 0.7, 0.0, Color(1.0, 0.5, 0.13), 3.2)
		"emissive_red": m = MatLib.flat(Color(0.7, 0.06, 0.05), 0.7, 0.0, Color(0.95, 0.05, 0.03), 3.4)
		"emissive_ghost": m = MatLib.flat(Color(0.35, 0.65, 0.62), 0.7, 0.0, Color(0.2, 0.85, 0.75), 2.0)
		"window": m = MatLib.flat(Color(0.03, 0.06, 0.12), 0.08, 0.25, Color(0.16, 0.32, 0.62), 1.5)
		"window_warm": m = MatLib.flat(Color(0.2, 0.1, 0.03), 0.1, 0.2, Color(0.8, 0.38, 0.1), 1.2)
		"moss": m = MatLib.surface("stone", Color(0.36, 0.46, 0.32))
		"black_stone": m = MatLib.surface("stone", Color(0.2, 0.19, 0.18))
		"marble": m = MatLib.surface("stone", Color(0.78, 0.74, 0.66))
		"brass": m = MatLib.flat(Color(0.55, 0.4, 0.16), 0.35, 0.85)
		"paint_red": m = MatLib.flat(Color(0.42, 0.04, 0.035), 0.8)
		"paint_ochre": m = MatLib.flat(Color(0.72, 0.38, 0.05), 0.8)
		"paint_white": m = MatLib.flat(Color(0.78, 0.72, 0.6), 0.85)
		"paint_green": m = MatLib.flat(Color(0.12, 0.28, 0.13), 0.85)
		"chalkboard": m = MatLib.flat(Color(0.045, 0.07, 0.055), 0.9)
		"furniture_wood": m = MatLib.surface("wood", Color(0.8, 0.58, 0.4))
		"furniture_dark": m = MatLib.surface("wood", Color(0.48, 0.34, 0.24))
		"furniture_fabric": m = MatLib.surface("cloth", Color(0.55, 0.2, 0.17))
		"fire": m = MatLib.fire()
		"foliage_a": m = MatLib.flat(Color(0.075, 0.115, 0.06), 1.0)
		"foliage_b": m = MatLib.flat(Color(0.11, 0.14, 0.07), 1.0)
		"foliage_c": m = MatLib.flat(Color(0.055, 0.085, 0.055), 1.0)
		"foliage_dead": m = MatLib.flat(Color(0.16, 0.13, 0.09), 1.0)
		_: m = MatLib.flat(Color(0.5, 0.5, 0.5))
	_materials[name] = m
	return m


# ------------------------------------------------------------------ batching
func add_mesh(mesh: Mesh, mat_name: String, xf: Transform3D) -> void:
	var mat := material(mat_name)
	if not _batch.has(mat):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_batch[mat] = st
	var st: SurfaceTool = _batch[mat]
	st.append_from(mesh, 0, xf)


func box(pos: Vector3, size: Vector3, mat: String, rot_y: float = 0.0, collide: bool = true, tilt: Vector3 = Vector3.ZERO) -> void:
	var basis := Basis(Vector3.UP, rot_y)
	if tilt != Vector3.ZERO:
		basis = Basis(Vector3.RIGHT, tilt.x) * Basis(Vector3.FORWARD, tilt.z) * basis
	basis = basis * Basis.from_scale(size)
	add_mesh(_box_mesh, mat, Transform3D(basis, pos))
	if collide:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		cs.position = pos
		cs.rotation.y = rot_y
		_body.add_child(cs)


func sphere(pos: Vector3, diameter: float, mat: String, collide: bool = false, squash: float = 1.0) -> void:
	add_mesh(_sphere_mesh, mat, Transform3D(Basis.from_scale(Vector3(diameter, diameter * squash, diameter)), pos))
	if collide:
		_add_cylinder_collision(pos, diameter * 0.5, diameter, pos.y - diameter * 0.5)


func cylinder(pos: Vector3, radius: float, height: float, mat: String, rot_y: float = 0.0, collide: bool = true) -> void:
	add_mesh(_cyl_mesh, mat, Transform3D(Basis(Vector3.UP, rot_y) * Basis.from_scale(Vector3(radius * 2.0, height, radius * 2.0)), pos))
	if collide:
		_add_cylinder_collision(pos, radius, height, pos.y - height * 0.5)


func cone(pos: Vector3, radius: float, height: float, mat: String, rot_y: float = 0.0) -> void:
	add_mesh(_cone_mesh, mat, Transform3D(Basis(Vector3.UP, rot_y) * Basis.from_scale(Vector3(radius * 2.0, height, radius * 2.0)), pos))


func _add_cylinder_collision(pos: Vector3, radius: float, height: float, bottom_y: float) -> void:
	var cs := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	cs.position = Vector3(pos.x, bottom_y + height * 0.5, pos.z)
	_body.add_child(cs)


func block(x: float, z: float, w: float, d: float, margin: float = 0.6) -> void:
	obstacles.append(Rect2(x - w * 0.5 - margin, z - d * 0.5 - margin, w + margin * 2.0, d + margin * 2.0))


func anchor(name: String, pos: Vector3) -> void:
	anchors[name] = pos
	var marker := Marker3D.new()
	marker.name = "A_" + name
	marker.position = pos
	root.add_child(marker)


func y(x: float, z: float) -> float:
	return ground_height(x, z)


# --------------------------------------------------------------- lighting
func light(pos: Vector3, color: Color = Color(1.0, 0.55, 0.2), energy: float = 1.4, range_m: float = 9.0, shadow: bool = false) -> OmniLight3D:
	if lights.size() >= 20:
		return null
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	l.omni_attenuation = 1.1
	l.shadow_enabled = shadow
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45.0
	l.distance_fade_length = 12.0
	root.add_child(l)
	lights.append(l)
	return l


func fire(pos: Vector3, size: float = 1.0, with_light: bool = true) -> void:
	var base := Vector3(pos.x, y(pos.x, pos.z) + 0.15, pos.z)
	cone(base + Vector3(0, 0.55 * size, 0), 0.42 * size, 1.1 * size, "fire")
	cone(base + Vector3(0.18, 0.35 * size, 0.05), 0.22 * size, 0.7 * size, "fire")
	if with_light:
		light(base + Vector3(0, 1.0, 0), Color(1.0, 0.52, 0.16), 2.4 * size, 10.0 * size)
	var p := CPUParticles3D.new()
	p.amount = 16
	p.lifetime = 1.8
	p.position = base + Vector3(0, 0.6, 0)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.35 * size
	p.direction = Vector3(0, 1, 0)
	p.spread = 18.0
	p.initial_velocity_min = 0.5
	p.initial_velocity_max = 1.6
	p.gravity = Vector3(0, 0.5, 0)
	p.scale_amount_min = 0.02
	p.scale_amount_max = 0.055
	p.color = Color(1.0, 0.55, 0.16)
	var q := QuadMesh.new()
	q.size = Vector2(0.06, 0.06)
	var m := MatLib.unshaded(Color(1.0, 0.55, 0.15), 0.9)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.emission_enabled = true
	m.emission = Color(1.0, 0.4, 0.05)
	m.emission_energy_multiplier = 5.0
	q.material = m
	p.mesh = q
	root.add_child(p)


# ------------------------------------------------------------------ props
func house(pos: Vector3, rot: float, w: float, d: float, h: float, style: String = "ochre", lit: bool = true) -> void:
	var wall_mat := "plaster_ochre"
	var roof_mat := "roof"
	match style:
		"teal": wall_mat = "plaster_teal"
		"rose": wall_mat = "plaster_rose"
		"brick": wall_mat = "brick"
		"mud": wall_mat = "plaster_old"
		"wood": wall_mat = "wood_dark"
	var gy := y(pos.x, pos.z)
	var c := Vector3(pos.x, gy, pos.z)
	var wall_h := h - 0.6
	box(c + Vector3(0, 0.3, 0), Vector3(w + 0.6, 0.6, d + 0.6), "concrete", rot)
	box(c + Vector3(0, 0.6 + wall_h * 0.5, 0), Vector3(w, wall_h, d), wall_mat, rot)
	# gable roof
	var pitch := 0.52
	var roof_w := w + 1.4
	var half := d * 0.5 + 0.7
	var roof_y := gy + h + 0.1
	var dir := Vector3(cos(rot), 0, -sin(rot))
	var side := Vector3(-sin(rot), 0, -cos(rot))
	box(c + Vector3(0, roof_y + 0.35, 0) + side * (half * 0.5), Vector3(roof_w, 0.22, half), roof_mat, rot, true, Vector3(-pitch, 0, 0))
	box(c + Vector3(0, roof_y + 0.35, 0) - side * (half * 0.5), Vector3(roof_w, 0.22, half), roof_mat, rot, true, Vector3(pitch, 0, 0))
	# door
	var front := dir * (d * 0.5 + 0.06)
	box(c + front + Vector3(0, 1.2, 0), Vector3(1.15, 2.2, 0.14), "wood_dark", rot, false)
	# windows
	if lit:
		for wx in [-1.0, 1.0]:
			box(c + front + Vector3(cos(rot) * wx * w * 0.28, 2.35, -sin(rot) * wx * w * 0.28), Vector3(0.75, 0.9, 0.1), "emissive_warm", rot, false)
	# veranda
	var veranda := dir * (d * 0.5 + 1.25)
	box(c + veranda + Vector3(0, 2.55, 0), Vector3(w + 1.0, 0.18, 2.5), "wood_dark", rot, true)
	for px in [-0.42, 0.42]:
		cylinder(c + veranda + Vector3(cos(rot) * w * px, 1.3, -sin(rot) * w * px), 0.1, 2.5, "wood", rot, false)
	# parapet / pot details
	box(c + Vector3(0, h + 1.35, 0), Vector3(w * 0.28, 0.5, d * 0.28), wall_mat, rot, false)
	block(pos.x, pos.z, w, d, 0.8)
	if lit and rng.randf() < 0.55:
		light(c + front + Vector3(0, 1.8, 0), Color(1.0, 0.5, 0.18), 1.4, 7.0)


func hut(pos: Vector3, rot: float, r: float, h: float) -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.1, pos.z), Vector3(r * 1.7, 0.2, r * 1.7), "mud", rot)
	cylinder(Vector3(pos.x, gy + h * 0.45, pos.z), r, h * 0.9, "plaster_old", rot)
	cone(Vector3(pos.x, gy + h * 0.95 + r * 0.45, pos.z), r * 1.35, r * 0.9, "roof_dark", rot)
	box(Vector3(pos.x + cos(rot) * r * 0.95, gy + 1.05, pos.z - sin(rot) * r * 0.95), Vector3(1.0, 1.9, 0.12), "wood_dark", rot, false)
	block(pos.x, pos.z, r * 2.0, r * 2.0, 0.6)


func tree(pos: Vector3, height: float = 6.0, canopy: float = 1.0, kind: String = "leafy") -> void:
	var gy := y(pos.x, pos.z)
	var leaf: String = ["foliage_a", "foliage_b", "foliage_c"][rng.randi() % 3]
	if kind == "dead":
		leaf = "foliage_dead"
	cylinder(Vector3(pos.x, gy + height * 0.35, pos.z), 0.28 * canopy, height * 0.7, "bark", rng.randf() * TAU, false)
	var hh := height * 0.7
	if kind == "dead":
		for i in 4:
			var a := rng.randf() * TAU
			var br := CylinderMesh.new()
			br.top_radius = 0.02
			br.bottom_radius = 0.12
			br.height = height * 0.5
			br.radial_segments = 5
			var xf := Transform3D(Basis(Vector3(cos(a), 0, sin(a)), 0.8) * Basis.from_scale(Vector3(1, 1, 1)), Vector3(pos.x, gy + hh * 0.8, pos.z))
			add_mesh(br, "bark", xf)
	else:
		var count := 3
		for i in count:
			var a := TAU * float(i) / float(count) + rng.randf() * 0.6
			var ox := cos(a) * height * 0.13 * canopy
			var oz := sin(a) * height * 0.13 * canopy
			sphere(Vector3(pos.x + ox, gy + hh + rng.randf_range(-0.3, 0.7), pos.z + oz), height * 0.52 * canopy, leaf, false, 0.72)
		sphere(Vector3(pos.x, gy + hh + height * 0.28, pos.z), height * 0.45 * canopy, leaf, false, 0.7)
	_add_cylinder_collision(pos, 0.4 * canopy, height, gy)
	block(pos.x, pos.z, 0.8, 0.8, 0.2)


func banyan(pos: Vector3, scale_v: float = 1.0) -> void:
	var gy := y(pos.x, pos.z)
	var trunk_h := 11.0 * scale_v
	cylinder(Vector3(pos.x, gy + trunk_h * 0.5, pos.z), 2.0 * scale_v, trunk_h, "bark", 0.0, true)
	for i in 8:
		var a := TAU * float(i) / 8.0
		var root_mesh := CylinderMesh.new()
		root_mesh.top_radius = 0.12 * scale_v
		root_mesh.bottom_radius = 0.6 * scale_v
		root_mesh.height = 8.0 * scale_v
		root_mesh.radial_segments = 6
		var base := Vector3(pos.x + cos(a) * 3.5 * scale_v, gy + 1.0, pos.z + sin(a) * 3.5 * scale_v)
		var b := Basis(Vector3.FORWARD, 0.42).rotated(Vector3.UP, -a)
		add_mesh(root_mesh, "bark", Transform3D(b * Basis.from_scale(Vector3(1, 1, 1)), base + Vector3(0, 3.2 * scale_v, 0)))
	for i in 14:
		var a := TAU * float(i) / 14.0
		var r := rng.randf_range(2.0, 9.0) * scale_v
		sphere(Vector3(pos.x + cos(a) * r, gy + trunk_h + rng.randf_range(-1.5, 2.0) * scale_v, pos.z + sin(a) * r), rng.randf_range(7.0, 11.0) * scale_v, "foliage_c", false, 0.6)
	for i in 18:
		var a := rng.randf() * TAU
		var r := rng.randf_range(1.5, 8.0) * scale_v
		var l := rng.randf_range(2.0, 8.0) * scale_v
		var thin := CylinderMesh.new()
		thin.top_radius = 0.02
		thin.bottom_radius = 0.09 * scale_v
		thin.height = l
		thin.radial_segments = 4
		add_mesh(thin, "bark", Transform3D(Basis(), Vector3(pos.x + cos(a) * r, gy + trunk_h - l * 0.5, pos.z + sin(a) * r)))
	block(pos.x, pos.z, 4.0, 4.0, 0.8)
	light(Vector3(pos.x, gy + 2.0, pos.z), Color(0.7, 0.06, 0.04), 1.3, 10.0, false)


func rock(pos: Vector3, size_v: float = 1.0, collide: bool = true) -> void:
	var gy := y(pos.x, pos.z)
	for i in 2:
		var s := size_v * rng.randf_range(0.55, 1.0)
		sphere(Vector3(pos.x + rng.randf_range(-0.4, 0.4) * size_v, gy + s * 0.28, pos.z + rng.randf_range(-0.4, 0.4) * size_v), s * 1.5, "rock", false, 0.65)
	if collide:
		_add_cylinder_collision(pos, size_v * 0.7, size_v * 0.9, gy)
		block(pos.x, pos.z, size_v * 1.4, size_v * 1.4, 0.2)


func lamp_post(pos: Vector3, lit: bool = true) -> void:
	var gy := y(pos.x, pos.z)
	cylinder(Vector3(pos.x, gy + 1.5, pos.z), 0.07, 3.0, "metal", 0, false)
	box(Vector3(pos.x, gy + 3.0, pos.z), Vector3(0.4, 0.45, 0.4), "metal", 0, false)
	if lit:
		box(Vector3(pos.x, gy + 2.82, pos.z), Vector3(0.24, 0.3, 0.24), "emissive_warm", 0, false)
		light(Vector3(pos.x, gy + 2.7, pos.z), Color(1.0, 0.55, 0.2), 1.6, 8.0)
	block(pos.x, pos.z, 0.4, 0.4, 0.1)


func diya(pos: Vector3, lit: bool = true) -> void:
	var gy := y(pos.x, pos.z)
	cylinder(Vector3(pos.x, gy + 0.08, pos.z), 0.11, 0.12, "brass", 0, false)
	if lit:
		sphere(Vector3(pos.x, gy + 0.2, pos.z), 0.1, "fire", false)


func well(pos: Vector3, radius: float = 1.6) -> void:
	var gy := y(pos.x, pos.z)
	cylinder(Vector3(pos.x, gy + 0.55, pos.z), radius, 1.1, "stone", 0, true)
	cylinder(Vector3(pos.x, gy + 0.42, pos.z), radius * 0.78, 0.9, "water", 0, false)
	for i in 6:
		var a := TAU * float(i) / 6.0
		cylinder(Vector3(pos.x + cos(a) * radius * 0.85, gy + 0.6, pos.z + sin(a) * radius * 0.85), 0.12, 1.1, "brick", 0, false)
	box(Vector3(pos.x, gy + 2.4, pos.z), Vector3(radius * 2.4, 0.16, radius * 2.4), "wood_dark", 0, true)
	for sx in [-1.0, 1.0]:
		cylinder(Vector3(pos.x + sx * radius * 0.9, gy + 1.3, pos.z), 0.1, 2.6, "wood", 0, false)
	block(pos.x, pos.z, radius * 2.2, radius * 2.2, 0.4)
	light(Vector3(pos.x, gy + 1.4, pos.z), Color(0.3, 0.55, 0.5), 0.6, 5.0)


func fence(a: Vector3, b: Vector3) -> void:
	var d := a.distance_to(b)
	var dir := (b - a).normalized()
	var rot := atan2(dir.x, dir.z)
	var count := int(d / 1.8) + 1
	for i in count:
		var p := a.lerp(b, float(i) / float(max(count - 1, 1)))
		cylinder(Vector3(p.x, y(p.x, p.z) + 0.65, p.z), 0.07, 1.3, "wood", rot, false)
	if count > 1:
		var mid := a.lerp(b, 0.5)
		box(Vector3(mid.x, y(mid.x, mid.z) + 0.9, mid.z), Vector3(0.06, 0.12, d), "wood", rot + 0.0, false)
		box(Vector3(mid.x, y(mid.x, mid.z) + 0.45, mid.z), Vector3(0.06, 0.1, d), "wood", rot, false)
		block(mid.x, mid.z, max(abs(b.x - a.x), 0.4), max(abs(b.z - a.z), 0.4), 0.1)


func arch(pos: Vector3, rot: float, width: float, height: float, mat: String = "stone") -> void:
	var gy := y(pos.x, pos.z)
	var dir := Vector3(cos(rot), 0, -sin(rot))
	var side := Vector3(-sin(rot), 0, -cos(rot))
	for s in [-1.0, 1.0]:
		box(Vector3(pos.x, gy, pos.z) + side * s * width * 0.5 + Vector3(0, height * 0.4, 0), Vector3(0.7, height * 0.8, 0.8), mat, rot)
	box(Vector3(pos.x, gy + height * 0.86, pos.z), Vector3(width + 1.0, 0.55, 0.9), mat, rot)
	box(Vector3(pos.x, gy + height * 0.98, pos.z), Vector3(width * 0.7, 0.3, 0.5), mat, rot, false)
	block(pos.x, pos.z, abs(side.x * width) + 0.6, abs(side.z * width) + 0.6, 0.3)


func statue(pos: Vector3, rot: float, kind: String = "deity") -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.35, pos.z), Vector3(1.4, 0.7, 1.4), "stone", rot, true)
	if kind == "guardian":
		cylinder(Vector3(pos.x, gy + 1.55, pos.z), 0.42, 1.8, "stone", rot, false)
		sphere(Vector3(pos.x, gy + 2.7, pos.z), 0.62, "stone", false)
		box(Vector3(pos.x, gy + 2.95, pos.z), Vector3(0.75, 0.22, 0.35), "stone", rot, false)
		for s in [-1.0, 1.0]:
			box(Vector3(pos.x, gy + 1.55, pos.z) + Vector3(cos(rot), 0, -sin(rot)) * 0.1 + Vector3(-sin(rot), 0, -cos(rot)) * s * 0.6, Vector3(0.22, 1.4, 0.22), "stone", rot, false)
	else:
		cylinder(Vector3(pos.x, gy + 1.35, pos.z), 0.5, 1.4, "gold", rot, false)
		sphere(Vector3(pos.x, gy + 2.35, pos.z), 0.55, "gold", false)
		for i in 4:
			var a := TAU * float(i) / 4.0 + rot
			box(Vector3(pos.x + cos(a) * 0.55, gy + 1.6, pos.z + sin(a) * 0.55), Vector3(0.18, 0.7, 0.18), "gold", rot, false)
		light(Vector3(pos.x, gy + 2.0, pos.z), Color(1.0, 0.7, 0.3), 0.7, 5.0)
	block(pos.x, pos.z, 1.6, 1.6, 0.4)


func pyre(pos: Vector3, built: bool = true) -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.22, pos.z), Vector3(3.4, 0.4, 2.2), "stone", 0, true)
	if built:
		for i in 5:
			box(Vector3(pos.x, gy + 0.55 + i * 0.22, pos.z), Vector3(2.7, 0.18, 0.18), "wood_dark", 0.2 * i, false)
			box(Vector3(pos.x, gy + 0.6 + i * 0.22, pos.z), Vector3(0.18, 0.18, 1.8), "wood", -0.15 * i, false)
		sphere(Vector3(pos.x, gy + 1.1, pos.z), 0.9, "cloth", false)
	block(pos.x, pos.z, 3.4, 2.2, 0.5)


func grave(pos: Vector3, rot: float) -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.55, pos.z), Vector3(0.7, 1.1, 0.18), "stone", rot, true, Vector3(rng.randf_range(-0.16, 0.16), 0, rng.randf_range(-0.16, 0.16)))
	sphere(Vector3(pos.x, gy + 0.12, pos.z - 0.3), 0.8, "mud", false, 0.3)


func desk(pos: Vector3, rot: float) -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.75, pos.z), Vector3(1.3, 0.09, 0.6), "wood", rot, true)
	for sx in [-0.55, 0.55]:
		for sz in [-0.22, 0.22]:
			box(Vector3(pos.x, gy + 0.38, pos.z) + Vector3(cos(rot) * sx - sin(rot) * sz, 0, -sin(rot) * sx - cos(rot) * sz), Vector3(0.07, 0.75, 0.07), "metal", rot, false)


func bench(pos: Vector3, rot: float) -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.48, pos.z), Vector3(1.8, 0.1, 0.45), "wood", rot, true)
	for sx in [-0.75, 0.75]:
		box(Vector3(pos.x, gy + 0.24, pos.z) + Vector3(cos(rot) * sx, 0, -sin(rot) * sx), Vector3(0.1, 0.48, 0.4), "metal", rot, false)


func bell(pos: Vector3, size_v: float = 1.0) -> void:
	var gy := y(pos.x, pos.z)
	var bm := CylinderMesh.new()
	bm.top_radius = 0.18 * size_v
	bm.bottom_radius = 0.5 * size_v
	bm.height = 0.9 * size_v
	bm.radial_segments = 12
	add_mesh(bm, "gold", Transform3D(Basis(), Vector3(pos.x, gy + 2.3 * size_v, pos.z)))
	sphere(Vector3(pos.x, gy + 2.78 * size_v, pos.z), 0.16 * size_v, "gold", false)
	box(Vector3(pos.x, gy + 2.9 * size_v, pos.z), Vector3(1.6 * size_v, 0.14, 0.14), "wood_dark", 0, false)
	for sx in [-0.72, 0.72]:
		cylinder(Vector3(pos.x + sx * size_v, gy + 1.6 * size_v, pos.z), 0.06, 3.2 * size_v, "wood_dark", 0, false)


func banner(pos: Vector3, rot: float, color: String = "cloth_red") -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 3.0, pos.z), Vector3(1.4, 0.08, 0.08), "wood", rot, false)
	var q := QuadMesh.new()
	q.size = Vector2(1.1, 2.2)
	add_mesh(q, color, Transform3D(Basis(Vector3.UP, rot), Vector3(pos.x, gy + 1.9, pos.z)))
	block(pos.x, pos.z, 0.8, 0.8, 0.1)


func stairs(pos: Vector3, rot: float, width: float, steps: int, rise: float, run: float, mat: String = "stone") -> void:
	var gy := y(pos.x, pos.z)
	for i in steps:
		var dir := Vector3(cos(rot), 0, -sin(rot))
		var p := Vector3(pos.x, gy, pos.z) + dir * (float(i) * run)
		box(p + Vector3(0, rise * 0.5 + float(i) * rise * 0.5, 0), Vector3(width, rise * (i + 1), run + 0.05), mat, rot)


func water_pool(pos: Vector3, sx: float, sz: float) -> void:
	var gy := y(pos.x, pos.z)
	box(Vector3(pos.x, gy + 0.02, pos.z), Vector3(sx, 0.06, sz), "water", 0, false)


func tunnel_corridor(start: Vector3, end: Vector3, width: float = 4.0, height: float = 3.2) -> void:
	var delta := end - start
	var length := Vector2(delta.x, delta.z).length()
	var rot := atan2(delta.x, delta.z)
	var steps := int(length / 4.0) + 1
	for i in steps:
		var t := float(i) / float(max(steps - 1, 1))
		var p := start.lerp(end, t)
		var gy := y(p.x, p.z)
		box(Vector3(p.x, gy - 0.1, p.z), Vector3(width, 0.3, length / float(steps) + 0.4), "paving", rot, true)
		box(Vector3(p.x, gy + height, p.z), Vector3(width + 0.6, 0.4, length / float(steps) + 0.4), "concrete", rot, true)
		for s in [-1.0, 1.0]:
			var side: Vector3 = Vector3(-sin(rot), 0, -cos(rot)) * s * (width * 0.5 + 0.25)
			box(Vector3(p.x, gy, p.z) + side + Vector3(0, height * 0.5, 0), Vector3(0.5, height, length / float(steps) + 0.4), "brick_dark", rot, true)
		if i % 2 == 0:
			box(Vector3(p.x, gy + height - 0.05, p.z), Vector3(width, 0.12, 0.35), "wood_dark", rot, false)
		for s in [-1.0, 1.0]:
			var side_pos: Vector3 = Vector3(p.x, 0, p.z) + Vector3(-sin(rot), 0, -cos(rot)) * s * (width * 0.5 + 0.3)
			block(side_pos.x, side_pos.z, 0.8, length / float(steps) + 1.0, 0.15)


func ruin_column(pos: Vector3, height: float = 4.0, broken: bool = true) -> void:
	var gy := y(pos.x, pos.z)
	var h := height * (rng.randf_range(0.45, 0.9) if broken else 1.0)
	cylinder(Vector3(pos.x, gy + h * 0.5, pos.z), 0.48, h, "stone", 0, true)
	if not broken:
		box(Vector3(pos.x, gy + h + 0.15, pos.z), Vector3(1.4, 0.3, 1.4), "stone", 0, false)
	block(pos.x, pos.z, 1.2, 1.2, 0.2)


func shrine(pos: Vector3, rot: float, small: bool = true) -> void:
	var gy := y(pos.x, pos.z)
	var s := 1.0 if small else 1.8
	box(Vector3(pos.x, gy + 0.35 * s, pos.z), Vector3(2.4 * s, 0.7 * s, 1.9 * s), "stone", rot, true)
	box(Vector3(pos.x, gy + 1.15 * s, pos.z), Vector3(1.5 * s, 1.3 * s, 1.2 * s), "stone", rot, true)
	cone(Vector3(pos.x, gy + 2.4 * s, pos.z), 1.05 * s, 1.6 * s, "stone", rot)
	box(Vector3(pos.x, gy + 0.85 * s, pos.z), Vector3(0.9 * s, 0.55 * s, 0.1), "wood_dark", rot, false)
	diya(Vector3(pos.x + cos(rot) * 1.2 * s, gy + 1.6 * s, pos.z - sin(rot) * 1.2 * s))
	block(pos.x, pos.z, 2.6 * s, 2.2 * s, 0.4)


# ------------------------------------------------------------------ finish
# ------------------------------------------------------------------ props
func prop(path: String, pos: Vector3, rot_y: float = 0.0, scale_v: float = 1.0, scale3: Vector3 = Vector3.ZERO, collide: bool = false, nav_block: bool = false, restyle: bool = false) -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("Missing prop: " + path)
		return null
	var n := packed.instantiate() as Node3D
	if n == null:
		return null
	n.position = pos
	n.rotation.y = rot_y
	n.scale = scale3 if scale3 != Vector3.ZERO else Vector3.ONE * scale_v
	root.add_child(n)
	if restyle:
		_restyle_furniture(n)
	if collide:
		var bounds_world := _prop_world_aabb(n)
		if bounds_world.size.length() > 0.05:
			var cs := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(maxf(bounds_world.size.x, 0.1), maxf(bounds_world.size.y, 0.1), maxf(bounds_world.size.z, 0.1))
			cs.shape = shape
			cs.position = bounds_world.get_center()
			_prop_body.add_child(cs)
	if nav_block:
		var nb := _prop_world_aabb(n)
		if nb.size.length() > 0.05:
			obstacles.append(Rect2(nb.position.x - 0.1, nb.position.z - 0.1, nb.size.x + 0.2, nb.size.z + 0.2))
	return n


func _prop_world_aabb(n: Node3D) -> AABB:
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	var found := false
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var mesh_inst := mi as MeshInstance3D
		if mesh_inst == null:
			continue
		var aabb := mesh_inst.get_aabb()
		var rel := Transform3D.IDENTITY
		var cur: Node = mesh_inst
		while cur != null and cur != n:
			if cur is Node3D:
				rel = (cur as Node3D).transform * rel
			cur = cur.get_parent()
		var xf := n.transform * rel
		for i in 8:
			var corner := aabb.get_endpoint(i)
			var w := xf * corner
			mn = mn.min(w)
			mx = mx.max(w)
			found = true
	if not found:
		return AABB()
	return AABB(mn, mx - mn)


func _restyle_furniture(n: Node3D) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var mesh_inst := mi as MeshInstance3D
		if mesh_inst.mesh == null:
			continue
		for i in mesh_inst.mesh.get_surface_count():
			var src := mesh_inst.mesh.surface_get_material(i)
			var src_name := src.resource_name.to_lower() if src != null else ""
			var mapped: Material = null
			if src_name.contains("wood"):
				mapped = material("furniture_dark" if src_name.contains("dark") else "furniture_wood")
			elif src_name.contains("carpet") or src_name.contains("rug"):
				mapped = material("furniture_fabric")
			elif src_name.contains("metal"):
				mapped = material("metal")
			elif src_name.contains("stone") or src_name.contains("marble"):
				mapped = material("stone")
			elif src_name.contains("fabric") or src_name.contains("cloth"):
				mapped = material("furniture_fabric")
			if mapped != null:
				mesh_inst.set_surface_override_material(i, mapped)


func wall(a: Vector3, b: Vector3, height: float = 4.4, mat: String = "plaster_old", thickness: float = 0.34) -> void:
	var center := (a + b) * 0.5
	center.y = height * 0.5
	var size := Vector3(absf(b.x - a.x), height, absf(b.z - a.z))
	if size.x < 0.01:
		size.x = thickness
	if size.z < 0.01:
		size.z = thickness
	box(center, size, mat, 0.0, true)
	block(center.x, center.z, size.x, size.z, 0.0)
	# wainscot + cornice strips give the flat walls a haveli profile
	var trim_h := 0.72
	box(Vector3(center.x, trim_h * 0.5, center.z), Vector3(size.x + 0.06, trim_h, size.z + 0.06), "wood_dark", 0.0, false)
	box(Vector3(center.x, height - 0.16, center.z), Vector3(size.x + 0.12, 0.22, size.z + 0.12), "wood_dark", 0.0, false)
	box(Vector3(center.x, 0.06, center.z), Vector3(size.x + 0.1, 0.12, size.z + 0.1), "stone", 0.0, false)
	box(Vector3(center.x, 2.55, center.z), Vector3(size.x + 0.05, 0.08, size.z + 0.05), "wood_dark", 0.0, false)


func room_floor(pos: Vector3, size: Vector2, mat: String) -> void:
	box(Vector3(pos.x, 0.015, pos.z), Vector3(size.x, 0.03, size.y), mat, 0.0, false)


func ceiling(pos: Vector3, size: Vector2, height: float, mat: String = "plaster_old", beams: bool = true) -> void:
	box(Vector3(pos.x, height + 0.14, pos.z), Vector3(size.x, 0.28, size.y), mat, 0.0, false)
	if beams:
		var along_x := size.x > size.y
		var span := size.y if along_x else size.x
		var step := 2.8
		var count := int(span / step)
		for i in range(1, count + 1):
			var off := -span * 0.5 + step * i
			if along_x:
				box(Vector3(pos.x, height - 0.1, pos.z + off), Vector3(size.x, 0.22, 0.2), "wood_dark", 0.0, false)
			else:
				box(Vector3(pos.x + off, height - 0.1, pos.z), Vector3(0.2, 0.22, size.y), "wood_dark", 0.0, false)


func archway(pos: Vector3, rot_y: float, width: float = 3.2, height: float = 4.0) -> void:
	var s := Vector3(width / 0.93, height / 1.01, 1.15)
	prop("res://assets/models/haveli/castle/tower-square-arch.glb", pos, rot_y, 0.0, s, false, false)


func pillar(pos: Vector3, height: float = 4.4, radius: float = 0.32, mat: String = "stone") -> void:
	cylinder(pos + Vector3(0, height * 0.5, 0), radius, height, mat, 0.0, false)
	box(pos + Vector3(0, 0.18, 0), Vector3(radius * 2.6, 0.36, radius * 2.6), "stone", 0.0, false)
	box(pos + Vector3(0, height - 0.2, 0), Vector3(radius * 2.8, 0.4, radius * 2.8), "brass", 0.0, false)
	block(pos.x, pos.z, radius * 2.0, radius * 2.0, 0.1)


func chandelier(pos: Vector3, with_light: bool = true, scale_v: float = 1.0, with_shadow: bool = false) -> void:
	cylinder(pos + Vector3(0, 1.0, 0), 0.055, 2.0, "metal", 0.0, false)
	var hoop := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.66 * scale_v
	torus.outer_radius = 0.8 * scale_v
	torus.rings = 24
	torus.ring_segments = 8
	hoop.mesh = torus
	hoop.material_override = material("brass")
	hoop.rotation.x = PI * 0.5
	hoop.position = pos + Vector3(0, -0.1, 0)
	root.add_child(hoop)
	for i in 4:
		var a2 := TAU * float(i) / 4.0
		cylinder(Vector3(pos.x + cos(a2) * 0.38 * scale_v, pos.y, pos.z + sin(a2) * 0.38 * scale_v), 0.022, 0.7 * scale_v, "metal", 0.0, false)
	for i in 8:
		var a := TAU * float(i) / 8.0
		var px := pos.x + cos(a) * 0.78 * scale_v
		var pz := pos.z + sin(a) * 0.78 * scale_v
		cylinder(Vector3(px, pos.y + 0.18, pz), 0.045, 0.48, "bone", 0.0, false)
		sphere(Vector3(px, pos.y + 0.44, pz), 0.09, "fire", false)
	if with_light:
		var lamp := light(pos + Vector3(0, -0.55, 0), Color(1.0, 0.82, 0.64), 1.75, 12.0, with_shadow)
		if lamp != null:
			lamp.omni_attenuation = 1.15


func mirror_frame(pos: Vector3, rot_y: float, size: Vector2 = Vector2(1.2, 2.2)) -> void:
	var normal := Vector3(sin(rot_y), 0, cos(rot_y))
	var right := Vector3(cos(rot_y), 0, -sin(rot_y))
	var c := pos + Vector3(0, size.y * 0.5, 0)
	box(c - right * (size.x * 0.5 - 0.05), Vector3(0.1, size.y, 0.13), "brass", rot_y, false)
	box(c + right * (size.x * 0.5 - 0.05), Vector3(0.1, size.y, 0.13), "brass", rot_y, false)
	box(c + Vector3(0, size.y * 0.5 - 0.05, 0), Vector3(size.x, 0.1, 0.13), "brass", rot_y, false)
	box(c - Vector3(0, size.y * 0.5 - 0.05, 0), Vector3(size.x, 0.1, 0.13), "brass", rot_y, false)
	box(c + normal * 0.02, Vector3(size.x - 0.18, size.y - 0.18, 0.05), "water", rot_y, false)


func portrait(pos: Vector3, rot_y: float, size_v: float = 1.0) -> void:
	var normal := Vector3(sin(rot_y), 0, cos(rot_y))
	box(pos + Vector3(0, 1.7, 0) + normal * 0.03, Vector3(0.85, 1.15, 0.07) * size_v, "brass", rot_y, false)
	box(pos + Vector3(0, 1.7, 0) + normal * 0.07, Vector3(0.68, 0.96, 0.04) * size_v, "wood_dark", rot_y, false)


func scroll_banner(pos: Vector3, height: float = 2.6, color: String = "cloth_red") -> void:
	box(pos + Vector3(0, height * 0.5, 0), Vector3(0.72, height, 0.04), color, 0.0, false)
	cylinder(pos + Vector3(-0.42, height, 0), 0.035, 0.9, "gold", PI * 0.5, false)
	cylinder(pos + Vector3(0.42, height, 0), 0.035, 0.9, "gold", PI * 0.5, false)


func candle_cluster(pos: Vector3, with_light: bool = false) -> void:
	for i in 3:
		var h := 0.18 + i * 0.09
		var off := Vector3((i - 1) * 0.12, 0, (i % 2) * 0.1)
		cylinder(pos + off + Vector3(0, h * 0.5, 0), 0.035, h, "bone", 0.0, false)
		sphere(pos + off + Vector3(0, h + 0.03, 0), 0.06, "fire", false)
	if with_light:
		light(pos + Vector3(0, 0.5, 0), Color(1.0, 0.55, 0.22), 0.8, 4.5)


func window_panel(pos: Vector3, rot_y: float, size: Vector2 = Vector2(1.6, 2.6)) -> void:
	var normal := Vector3(sin(rot_y), 0, cos(rot_y))
	var right := Vector3(cos(rot_y), 0, -sin(rot_y))
	var c := pos + Vector3(0, size.y * 0.5, 0)
	box(c + normal * 0.02, Vector3(size.x, size.y, 0.06), "window", rot_y, false)
	box(c - right * (size.x * 0.5 + 0.05), Vector3(0.12, size.y + 0.2, 0.14), "wood_dark", rot_y, false)
	box(c + right * (size.x * 0.5 + 0.05), Vector3(0.12, size.y + 0.2, 0.14), "wood_dark", rot_y, false)
	box(c + Vector3(0, size.y * 0.5 + 0.04, 0), Vector3(size.x + 0.24, 0.14, 0.16), "wood_dark", rot_y, false)
	box(c - Vector3(0, size.y * 0.5 + 0.04, 0), Vector3(size.x + 0.24, 0.16, 0.2), "stone", rot_y, false)
	box(c + Vector3(0, 0, 0), Vector3(0.07, size.y, 0.1), "wood_dark", rot_y, false)
	box(c + Vector3(0, 0, 0), Vector3(size.x, 0.07, 0.1), "wood_dark", rot_y, false)
	box(c - right * (size.x * 0.5 + 0.4) + normal * 0.18, Vector3(0.6, size.y + 0.5, 0.05), "cloth_red", rot_y, false)
	box(c + right * (size.x * 0.5 + 0.4) + normal * 0.18, Vector3(0.6, size.y + 0.5, 0.05), "cloth_red", rot_y, false)


func sconce(pos: Vector3, rot_y: float, lit: bool = true) -> void:
	var normal := Vector3(sin(rot_y), 0, cos(rot_y))
	var right := Vector3(cos(rot_y), 0, -sin(rot_y))
	var p := pos + normal * 0.1
	box(p, Vector3(0.12, 0.5, 0.08), "metal", rot_y, false)
	box(pos - normal * 0.02, Vector3(0.32, 0.5, 0.1), "brass", rot_y, false)
	cylinder(pos + Vector3(0, 0.25, 0) - normal * 0.04, 0.045, 0.22, "bone", 0.0, false)
	if lit:
		sphere(pos + Vector3(0, 0.42, 0) - normal * 0.04, 0.09, "fire", false)
	box(pos + Vector3(0, -0.32, 0), Vector3(0.4, 0.08, 0.2), "brass", rot_y, false)
	# small decorative frill
	box(pos + right * 0.22 + Vector3(0, -0.18, 0), Vector3(0.06, 0.3, 0.06), "brass", rot_y, false)
	box(pos - right * 0.22 + Vector3(0, -0.18, 0), Vector3(0.06, 0.3, 0.06), "brass", rot_y, false)


func jaali_window(pos: Vector3, rot_y: float, size: Vector2 = Vector2(1.8, 2.8)) -> void:
	var normal := Vector3(sin(rot_y), 0, cos(rot_y))
	var right := Vector3(cos(rot_y), 0, -sin(rot_y))
	var c := pos + Vector3(0, size.y * 0.5, 0)
	box(c + normal * 0.02, Vector3(size.x, size.y, 0.06), "window", rot_y, false)
	box(c + normal * 0.05, Vector3(size.x + 0.28, size.y + 0.28, 0.08), "brass", rot_y, false)
	box(c + normal * 0.08, Vector3(size.x - 0.06, size.y - 0.06, 0.04), "window", rot_y, false)
	for i in 3:
		var off := -size.x * 0.5 + size.x * float(i + 1) / 4.0
		box(c + right * off + normal * 0.11, Vector3(0.06, size.y - 0.1, 0.04), "brass", rot_y, false)
	for j in 4:
		var off2 := -size.y * 0.5 + size.y * float(j + 0.5) / 5.0
		box(c + Vector3(0, off2, 0) + normal * 0.11, Vector3(size.x - 0.1, 0.05, 0.04), "brass", rot_y, false)
	# carved arch crown
	box(c + Vector3(0, size.y * 0.5 + 0.2, 0), Vector3(size.x + 0.5, 0.16, 0.14), "brass", rot_y, false)


func wall_panel(pos: Vector3, rot_y: float, size: Vector2 = Vector2(2.4, 2.6), mat: String = "wood_dark", inner: String = "plaster") -> void:
	var normal := Vector3(sin(rot_y), 0, cos(rot_y))
	var right := Vector3(cos(rot_y), 0, -sin(rot_y))
	var c := pos + Vector3(0, size.y * 0.5 + 0.9, 0)
	box(c + normal * 0.03, Vector3(size.x + 0.22, size.y + 0.22, 0.08), mat, rot_y, false)
	box(c + normal * 0.07, Vector3(size.x, size.y, 0.04), inner, rot_y, false)
	for i in 2:
		var off := (size.x * 0.5 - 0.05) * (1.0 if i == 0 else -1.0)
		box(c + right * off + normal * 0.1, Vector3(0.06, size.y - 0.12, 0.03), "brass", rot_y, false)
	box(c + Vector3(0, size.y * 0.5 - 0.05, 0) + normal * 0.1, Vector3(size.x - 0.12, 0.06, 0.03), "brass", rot_y, false)
	box(c - Vector3(0, size.y * 0.5 - 0.05, 0) + normal * 0.1, Vector3(size.x - 0.12, 0.06, 0.03), "brass", rot_y, false)
	# inner painted border for a framed look
	var inset := Vector2(size.x - 0.34, size.y - 0.34)
	box(c + normal * 0.1, Vector3(inset.x, inset.y, 0.02), inner, rot_y, false)
	box(c + normal * 0.12, Vector3(inset.x - 0.12, 0.035, 0.02), "brass", rot_y, false)


func tube_between(a: Vector3, b: Vector3, radius: float, mat: String) -> void:
	var dir := b - a
	var length := dir.length()
	if length < 0.001:
		return
	var basis := Basis(Quaternion(Vector3.UP, dir.normalized()))
	add_mesh(_cyl_mesh, mat, Transform3D(basis * Basis.from_scale(Vector3(radius * 2.0, length, radius * 2.0)), (a + b) * 0.5))


func garland(a: Vector3, b: Vector3, segments: int = 12, sag: float = 0.8) -> void:
	var prev := a
	for i in range(segments + 1):
		var t := float(i) / float(segments)
		var p := a.lerp(b, t)
		p.y -= sin(t * PI) * sag
		if i > 0:
			tube_between(prev, p, 0.018, "paint_green")
		var d := 0.16 if i % 2 == 0 else 0.12
		sphere(p, d, "paint_ochre" if i % 2 == 0 else "paint_red", false)
		prev = p


func hanging_lamp(pos: Vector3) -> void:
	cylinder(pos + Vector3(0, 1.2, 0), 0.03, 2.4, "metal", 0.0, false)
	cylinder(pos + Vector3(0, 0.2, 0), 0.55, 0.1, "brass", 0.0, false)
	for i in 5:
		var a := TAU * float(i) / 5.0
		var px := pos.x + cos(a) * 0.48
		var pz := pos.z + sin(a) * 0.48
		cylinder(Vector3(px, pos.y + 0.28, pz), 0.04, 0.32, "bone", 0.0, false)
		sphere(Vector3(px, pos.y + 0.46, pz), 0.08, "fire", false)


func kali_statue(pos: Vector3, scale_v: float = 1.0) -> void:
	var s := scale_v
	var gy := y(pos.x, pos.z)
	# plinth
	box(Vector3(pos.x, gy + 0.35 * s, pos.z), Vector3(2.4 * s, 0.7 * s, 1.8 * s), "black_stone", 0.0, true)
	box(Vector3(pos.x, gy + 0.72 * s, pos.z), Vector3(2.7 * s, 0.12 * s, 2.0 * s), "brass", 0.0, false)
	# skirt / torso / head
	cylinder(Vector3(pos.x, gy + 1.25 * s, pos.z), 0.62 * s, 1.05 * s, "black_stone", 0.0, false)
	tube_between(Vector3(pos.x - 0.5 * s, gy + 1.55 * s, pos.z), Vector3(pos.x + 0.5 * s, gy + 1.55 * s, pos.z), 0.28 * s, "black_stone")
	sphere(Vector3(pos.x, gy + 1.58 * s, pos.z), 0.62 * s, "black_stone", false, 0.85)
	sphere(Vector3(pos.x, gy + 2.35 * s, pos.z), 0.38 * s, "black_stone", false, 1.1)
	# crown
	cylinder(Vector3(pos.x, gy + 2.75 * s, pos.z), 0.34 * s, 0.18 * s, "brass", 0.0, false)
	for i in 5:
		var a := TAU * float(i) / 5.0
		cone(Vector3(pos.x + cos(a) * 0.28 * s, gy + 2.98 * s, pos.z + sin(a) * 0.28 * s), 0.09 * s, 0.5 * s, "brass")
	# four arms
	var shoulder := Vector3(pos.x, gy + 1.95 * s, pos.z)
	tube_between(shoulder + Vector3(-0.35 * s, 0, 0), shoulder + Vector3(-1.15 * s, 0.55 * s, -0.05 * s), 0.11 * s, "black_stone")
	tube_between(shoulder + Vector3(0.35 * s, 0, 0), shoulder + Vector3(1.15 * s, 0.55 * s, -0.05 * s), 0.11 * s, "black_stone")
	tube_between(shoulder + Vector3(-0.35 * s, 0, 0), shoulder + Vector3(-0.95 * s, -0.55 * s, -0.15 * s), 0.11 * s, "black_stone")
	tube_between(shoulder + Vector3(0.35 * s, 0, 0), shoulder + Vector3(0.95 * s, -0.55 * s, -0.15 * s), 0.11 * s, "black_stone")
	for sx in [-1.15, 1.15, -0.95, 0.95]:
		sphere(Vector3(pos.x + sx * s, gy + 2.0 * s if absf(sx) > 1.0 else gy + 1.65 * s, pos.z - 0.12 * s), 0.13 * s, "black_stone", false)
	# face: eyes, third eye, tongue, fangs
	for sx in [-1.0, 1.0]:
		sphere(Vector3(pos.x + sx * 0.14 * s, gy + 2.4 * s, pos.z + 0.34 * s), 0.075 * s, "emissive_red", false)
	sphere(Vector3(pos.x, gy + 2.56 * s, pos.z + 0.35 * s), 0.05 * s, "emissive_red", false)
	box(Vector3(pos.x, gy + 2.22 * s, pos.z + 0.38 * s), Vector3(0.12 * s, 0.28 * s, 0.06 * s), "cloth_red", 0.0, false)
	# necklace and belt
	for i in 7:
		var a2 := PI * (0.15 + 0.7 * float(i) / 6.0)
		sphere(Vector3(pos.x - cos(a2) * 0.42 * s, gy + 1.95 * s - sin(a2) * 0.18 * s, pos.z + 0.28 * s), 0.045 * s, "bone", false)
	# trishul in right upper hand
	var hand := Vector3(pos.x + 1.15 * s, gy + 2.0 * s, pos.z - 0.12 * s)
	tube_between(hand + Vector3(0, -1.0 * s, 0), hand + Vector3(0, 1.6 * s, 0), 0.025 * s, "brass")
	for sx2 in [-0.3, 0.0, 0.3]:
		tube_between(hand + Vector3(sx2 * s, 1.5 * s, 0), hand + Vector3(sx2 * s, 1.95 * s, 0), 0.022 * s, "brass")
	# blood pool
	cylinder(Vector3(pos.x, gy + 0.05, pos.z + 0.5 * s), 1.2 * s, 0.03, "blood", 0.0, false)
	block(pos.x, pos.z, 2.6 * s, 2.0 * s, 0.2)


func armor_stand(pos: Vector3, rot_y: float = 0.0) -> void:
	var gy := y(pos.x, pos.z)
	cylinder(Vector3(pos.x, gy + 0.12, pos.z), 0.4, 0.24, "wood_dark", 0.0, false)
	cylinder(Vector3(pos.x, gy + 0.8, pos.z), 0.28, 1.2, "metal", 0.0, false)
	sphere(Vector3(pos.x, gy + 1.55, pos.z), 0.34, "metal", false, 0.9)
	box(Vector3(pos.x, gy + 1.95, pos.z), Vector3(0.55, 0.18, 0.55), "metal", rot_y, false)
	for sx in [-0.35, 0.35]:
		tube_between(Vector3(pos.x + sx, gy + 1.5, pos.z), Vector3(pos.x + sx * 1.8, gy + 0.7, pos.z + 0.1), 0.09, "metal")
	tube_between(Vector3(pos.x + 0.45, gy + 1.0, pos.z), Vector3(pos.x + 0.75, gy + 2.9, pos.z), 0.025, "wood_dark")
	cone(Vector3(pos.x + 0.75, gy + 3.0, pos.z), 0.09, 0.35, "metal")
	block(pos.x, pos.z, 0.9, 0.9, 0.1)


func build_navigation(cell_size: float = 1.5) -> void:
	var nav := NavigationMesh.new()
	nav.agent_radius = 0.55
	nav.agent_height = 1.75
	nav.agent_max_climb = 0.6
	nav.agent_max_slope = 42.0
	nav.cell_size = cell_size
	var verts := PackedVector3Array()
	var polys: Array[PackedInt32Array] = []
	var index := {}
	var x := bounds.position.x
	while x <= bounds.position.x + bounds.size.x:
		var z := bounds.position.y
		while z <= bounds.position.y + bounds.size.y:
			if _nav_cell_free(x, z, cell_size):
				var ids := PackedInt32Array()
				for corner in [Vector2(0, 0), Vector2(cell_size, 0), Vector2(cell_size, cell_size), Vector2(0, cell_size)]:
					var cv: Vector2 = corner
					var vx := x + cv.x
					var vz := z + cv.y
					var key := "%d_%d" % [int(vx * 10.0), int(vz * 10.0)]
					if not index.has(key):
						index[key] = verts.size()
						verts.append(Vector3(vx, ground_height(vx, vz), vz))
					ids.append(int(index[key]))
				polys.append(ids)
			z += cell_size
		x += cell_size
	nav.vertices = verts
	for p in polys:
		nav.add_polygon(p)
	nav_region = NavigationRegion3D.new()
	nav_region.navigation_mesh = nav
	root.add_child(nav_region)


func _nav_cell_free(x: float, z: float, cell: float) -> bool:
	var p := Vector2(x, z) + Vector2(cell, cell) * 0.5
	for rect in obstacles:
		var r: Rect2 = rect
		if r.has_point(p):
			return false
	return true


func finalize() -> Dictionary:
	# Commit all batches into one mesh instance per material.
	for mat in _batch.keys():
		var st: SurfaceTool = _batch[mat]
		var mesh := st.commit()
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.visibility_range_end = 130.0
		mi.visibility_range_end_margin = 12.0
		mi.add_to_group("nav_source")
		root.add_child(mi)
	_batch.clear()
	build_navigation()
	root.add_to_group("level")
	return {
		"root": root,
		"anchors": anchors,
		"obstacles": obstacles,
		"bounds": bounds,
		"terrain": terrain,
		"player_spawn": player_spawn,
	}
