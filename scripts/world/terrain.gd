class_name Terrain
extends RefCounted
## Procedural heightfield terrain with real mesh + HeightMapShape3D collision.

var size := 140.0
var cells := 140
var amplitude := 1.6
var noise_seed := 1
var origin := Vector2(-70, -70)
var heights := PackedFloat32Array()
var flatten_zones: Array = []
var rng := RandomNumberGenerator.new()
var node: MeshInstance3D
var collision: StaticBody3D


func setup(size_m: float, cell_count: int, amp: float, p_seed: int) -> void:
	size = size_m
	cells = cell_count
	amplitude = amp
	noise_seed = p_seed
	origin = Vector2(-size * 0.5, -size * 0.5)
	rng.seed = p_seed


func add_flatten(world_pos: Vector3, radius: float, falloff: float = 6.0) -> void:
	flatten_zones.append({"pos": Vector2(world_pos.x, world_pos.z), "radius": radius, "falloff": falloff, "height": world_pos.y})


func generate() -> void:
	var n := FastNoiseLite.new()
	n.seed = noise_seed
	n.frequency = 0.012
	n.fractal_octaves = 4
	n.fractal_lacunarity = 2.1
	n.fractal_gain = 0.45
	var n2 := FastNoiseLite.new()
	n2.seed = noise_seed + 17
	n2.frequency = 0.05
	var side := cells + 1
	heights.resize(side * side)
	for z in side:
		for x in side:
			var wx := origin.x + float(x)
			var wz := origin.y + float(z)
			var h := n.get_noise_2d(wx, wz) * amplitude
			h += n2.get_noise_2d(wx, wz) * amplitude * 0.22
			for zone in flatten_zones:
				var c: Vector2 = zone["pos"]
				var d := Vector2(wx, wz).distance_to(c)
				var r: float = zone["radius"]
				var f: float = zone["falloff"]
				if d < r + f:
					var w := 1.0 - smoothstep(r, r + f, d)
					h = lerp(h, float(zone["height"]), w)
			heights[z * side + x] = h


func height_at(world_x: float, world_z: float) -> float:
	var side := cells + 1
	var fx := clampf((world_x - origin.x) / size * float(cells), 0.0, float(cells) - 0.001)
	var fz := clampf((world_z - origin.y) / size * float(cells), 0.0, float(cells) - 0.001)
	var x0 := int(fx)
	var z0 := int(fz)
	var tx := fx - float(x0)
	var tz := fz - float(z0)
	var h00 := heights[z0 * side + x0]
	var h10 := heights[z0 * side + x0 + 1]
	var h01 := heights[(z0 + 1) * side + x0]
	var h11 := heights[(z0 + 1) * side + x0 + 1]
	return lerp(lerp(h00, h10, tx), lerp(h01, h11, tx), tz)


func build(parent: Node3D, material: Material, cast_shadows: bool = false) -> void:
	generate()
	var side := cells + 1
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in cells:
		for x in cells:
			var x0 := origin.x + float(x)
			var z0 := origin.y + float(z)
			var x1 := x0 + 1.0
			var z1 := z0 + 1.0
			var h00 := heights[z * side + x]
			var h10 := heights[z * side + x + 1]
			var h01 := heights[(z + 1) * side + x]
			var h11 := heights[(z + 1) * side + x + 1]
			var v00 := Vector3(x0, h00, z0)
			var v10 := Vector3(x1, h10, z0)
			var v01 := Vector3(x0, h01, z1)
			var v11 := Vector3(x1, h11, z1)
			var nrm := _normal(v00, v11, v10)
			var tint := 0.88 + rng.randf() * 0.12
			_tri(st, v00, v11, v10, nrm, Color(tint, tint, tint), x0, z0)
			_tri(st, v00, v01, v11, nrm, Color(tint, tint, tint), x0, z0)
	st.generate_tangents()
	var mesh := st.commit()
	node = MeshInstance3D.new()
	node.name = "Terrain"
	node.mesh = mesh
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group("nav_source")
	parent.add_child(node)

	collision = StaticBody3D.new()
	collision.name = "TerrainCollision"
	collision.collision_layer = 1
	collision.collision_mask = 0
	var cs := CollisionShape3D.new()
	var shape := HeightMapShape3D.new()
	shape.map_width = side
	shape.map_depth = side
	shape.map_data = heights
	cs.shape = shape
	collision.add_child(cs)
	parent.add_child(collision)


func _normal(a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	return (b - a).cross(c - a).normalized()


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color, u: float, v: float) -> void:
	st.set_normal(n)
	st.set_color(col)
	st.set_uv(Vector2(u * 0.12, v * 0.12))
	st.add_vertex(a)
	st.set_normal(n)
	st.set_color(col)
	st.set_uv(Vector2((u + 1.0) * 0.12, v * 0.12))
	st.add_vertex(b)
	st.set_normal(n)
	st.set_color(col)
	st.set_uv(Vector2((u + 1.0) * 0.12, (v + 1.0) * 0.12))
	st.add_vertex(c)


func random_point(margin: float = 8.0) -> Vector3:
	var x := rng.randf_range(origin.x + margin, origin.x + size - margin)
	var z := rng.randf_range(origin.y + margin, origin.y + size - margin)
	return Vector3(x, height_at(x, z), z)
