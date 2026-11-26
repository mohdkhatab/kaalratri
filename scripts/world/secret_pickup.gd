class_name SecretPickup
extends Area3D
## Hidden collectible. Adds to the profile, persists across saves.

var secret_id := "locket"
var _t := 0.0
var _collected := false
var _visual: Node3D


func setup(p_id: String, pos: Vector3) -> void:
	secret_id = p_id
	position = pos


func _ready() -> void:
	collision_layer = 4
	collision_mask = 2
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 1.0
	shape.shape = sphere
	shape.position.y = 0.7
	add_child(shape)
	_visual = Node3D.new()
	_visual.position.y = 0.8
	add_child(_visual)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.8, 0.62, 0.24)
	mat.metallic = 0.8
	mat.roughness = 0.25
	mat.emission_enabled = true
	mat.emission = Color(0.9, 0.6, 0.15)
	mat.emission_energy_multiplier = 0.9
	var mesh := MeshInstance3D.new()
	var oct := SphereMesh.new()
	oct.radius = 0.2
	oct.height = 0.4
	oct.radial_segments = 4
	oct.rings = 2
	mesh.mesh = oct
	mesh.material_override = mat
	_visual.add_child(mesh)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.7, 0.28)
	l.light_energy = 0.9
	l.omni_range = 3.5
	add_child(l)
	body_entered.connect(_on_body)


func _process(delta: float) -> void:
	_t += delta
	if _visual:
		_visual.rotation.y += delta * 1.6
		_visual.position.y = 0.8 + sin(_t * 1.7) * 0.1


func _on_body(body: Node) -> void:
	if _collected or not (body is Player):
		return
	_collected = true
	GameState.add_collectible(secret_id)
	var info := ChapterDefs.collectible(secret_id)
	GameState.toast.emit("SECRET: " + String(info.get("name", secret_id)))
	AudioManager.play_sfx("secret", -4.0)
	var tw := create_tween()
	tw.tween_property(_visual, "scale", Vector3(0.01, 0.01, 0.01), 0.5)
	tw.tween_callback(queue_free)
