class_name ReachZone
extends Area3D
## Invisible story trigger.

var id := "exit"
var _cooldown := 0.0


func setup(p_id: String, pos: Vector3, size_v: Vector3 = Vector3(4, 4, 4)) -> void:
	id = p_id
	position = pos
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size_v
	shape.shape = box
	shape.position.y = 1.5
	add_child(shape)


func _ready() -> void:
	collision_layer = 5
	collision_mask = 2
	monitoring = true
	body_entered.connect(_on_enter)


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)


func _on_enter(body: Node) -> void:
	if _cooldown > 0.0 or not (body is Player):
		return
	_cooldown = 1.0
	GameState.anchor_reached.emit(id)
	AudioManager.play_sfx("zone", -14.0)
