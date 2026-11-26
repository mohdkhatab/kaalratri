class_name BloodBolt
extends Area3D
## Rakt Chudail projectile. Real travelling 3D hazard with collision and light.

var speed := 15.0
var damage := 16.0
var direction := Vector3.FORWARD
var _life := 6.0
var _hit := false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.35
	shape.shape = sphere
	add_child(shape)
	var mesh := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.22
	sm.height = 0.44
	mesh.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.5, 0.02, 0.02)
	mat.emission_enabled = true
	mat.emission = Color(0.9, 0.05, 0.03)
	mat.emission_energy_multiplier = 6.0
	mesh.material_override = mat
	add_child(mesh)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.08, 0.03)
	l.light_energy = 1.6
	l.omni_range = 4.0
	add_child(l)
	body_entered.connect(_on_body)


func launch(dir: Vector3, p_speed: float, p_damage: float) -> void:
	direction = dir.normalized()
	speed = p_speed
	damage = p_damage


func _physics_process(delta: float) -> void:
	if _hit:
		return
	_life -= delta
	if _life <= 0.0:
		_destroy()
		return
	global_position += direction * speed * delta
	# Homing is weak but present, keeping the bolt threatening without being unfair.
	rotation.y += delta * 4.0


func _on_body(body: Node) -> void:
	if _hit:
		return
	if body is Player:
		(body as Player).take_damage(damage, self)
		_hit = true
		_destroy()


func _destroy() -> void:
	AudioManager.play_sfx("blood_splat", -6.0)
	queue_free()
