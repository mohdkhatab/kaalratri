class_name ItemPickup
extends Area3D
## Proximity item pickup with a floating, lit 3D token.

var item_id := "bandage"
var _t := 0.0
var _visual: Node3D
var _collected := false


func setup(p_id: String, pos: Vector3) -> void:
	item_id = p_id
	position = pos


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.05
	shape.shape = sphere
	shape.position.y = 0.6
	add_child(shape)
	_visual = Node3D.new()
	_visual.position.y = 0.65
	add_child(_visual)
	var tint := Color(1.0, 0.68, 0.25)
	match item_id:
		"herb": tint = Color(0.35, 0.8, 0.35)
		"bone": tint = Color(0.85, 0.82, 0.7)
		"evidence": tint = Color(0.8, 0.75, 0.55)
		"relic": tint = Color(0.95, 0.75, 0.25)
		"battery": tint = Color(0.4, 0.7, 0.95)
		"bandage": tint = Color(0.85, 0.3, 0.3)
		"matchbox": tint = Color(0.95, 0.45, 0.15)
		"valve_wheel": tint = Color(0.65, 0.4, 0.25)
		"offering": tint = Color(0.9, 0.4, 0.5)
		"oil_lamp": tint = Color(1.0, 0.6, 0.2)
		"diary_page": tint = Color(0.9, 0.85, 0.7)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.emission_enabled = true
	mat.emission = tint
	mat.emission_energy_multiplier = 2.4
	mat.roughness = 0.4
	var mesh := MeshInstance3D.new()
	var sh := SphereMesh.new()
	sh.radius = 0.17
	sh.height = 0.34
	mesh.mesh = sh
	mesh.material_override = mat
	_visual.add_child(mesh)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.28
	torus.outer_radius = 0.32
	torus.rings = 16
	torus.ring_segments = 6
	ring.mesh = torus
	var rm := StandardMaterial3D.new()
	rm.albedo_color = tint
	rm.emission_enabled = true
	rm.emission = tint
	rm.emission_energy_multiplier = 1.3
	ring.material_override = rm
	ring.rotation.x = PI * 0.5
	_visual.add_child(ring)
	var light := OmniLight3D.new()
	light.light_color = tint
	light.light_energy = 0.8
	light.omni_range = 3.0
	light.position.y = 0.1
	_visual.add_child(light)
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	_t += delta
	if _visual != null:
		_visual.position.y = 0.65 + sin(_t * 2.0) * 0.07
		_visual.rotation.y += delta * 1.2


func _on_body(body: Node) -> void:
	if _collected or not (body is Player):
		return
	_collected = true
	GameState.add_item(item_id)
	GameState.item_collected.emit(item_id, GameState.item_count(item_id))
	var info := ChapterDefs.item(item_id)
	GameState.toast.emit("+  " + String(info.get("name", item_id)))
	AudioManager.play_sfx("pickup", -5.0, randf_range(0.94, 1.08))
	# brief rising sparkle
	var tw := create_tween()
	tw.tween_property(_visual, "position:y", 1.6, 0.35)
	tw.parallel().tween_property(_visual, "scale", Vector3(0.01, 0.01, 0.01), 0.4)
	tw.tween_callback(queue_free)
