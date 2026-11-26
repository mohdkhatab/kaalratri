class_name CameraRig
extends Node3D
## Collision-aware third-person orbit camera with touch drag, mouse look and shake.

var target: Player
var yaw := 0.0
var pitch := -0.16
var sensitivity := 0.42
var invert_y := false
var _pitch_pivot: Node3D
var _spring: SpringArm3D
var _camera: Camera3D
var _shake_amount := 0.0
var _mouse_captured := false


func _ready() -> void:
	_pitch_pivot = Node3D.new()
	_pitch_pivot.name = "Pitch"
	add_child(_pitch_pivot)
	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.position = Vector3(0.0, 0.15, 4.6)
	_pitch_pivot.add_child(_camera)
	_camera.fov = 58.0
	_camera.current = true
	_camera.near = 0.08
	_camera.far = 160.0
	set_process_input(true)


func setup(p_target: Player) -> void:
	target = p_target
	global_position = target.global_position + Vector3(0, 1.20, 0)
	_apply_rotation()
	await get_tree().physics_frame


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var desired := target.global_position + Vector3(0, 1.20, 0)
	global_position = global_position.lerp(desired, clampf(delta * 14.0, 0.0, 1.0))
	target.camera_yaw = yaw
	_shake_amount = maxf(0.0, _shake_amount - delta * 2.2)
	_apply_rotation(delta)
	_update_camera_collision()


func _update_camera_collision() -> void:
	if target == null or _camera == null:
		return
	var pivot := _pitch_pivot.global_position
	var back := _pitch_pivot.global_transform.basis.z
	var want := 4.6
	var query := PhysicsRayQueryParameters3D.create(pivot, pivot + back * (want + 0.5), 1)
	query.exclude = [target.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var length := want
	if not hit.is_empty():
		length = clampf(pivot.distance_to(hit["position"]) - 0.30, 1.55, want)
	if _camera.position.z == 0.0:
		_camera.position.z = want
	_camera.position.z = lerpf(_camera.position.z, length, 0.4)
	var s := _shake_amount * 0.14
	_camera.position.x = 0.0 + randf_range(-s, s)
	_camera.position.y = 0.15 + randf_range(-s, s)


func _apply_rotation(_delta: float = 0.0) -> void:
	rotation.y = yaw
	_pitch_pivot.rotation.x = pitch


func _input(event: InputEvent) -> void:
	if target == null or not is_instance_valid(target) or target.dead:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := sensitivity * 0.0026
		yaw -= event.relative.x * sens
		pitch -= event.relative.y * sens * (-1.0 if invert_y else 1.0)
		pitch = clampf(pitch, -1.0, 0.38)


func apply_look(delta_px: Vector2) -> void:
	var sens := sensitivity * 0.0042
	yaw -= delta_px.x * sens
	pitch -= delta_px.y * sens * (-1.0 if invert_y else 1.0)
	pitch = clampf(pitch, -1.0, 0.38)


func shake(amount: float) -> void:
	_shake_amount = maxf(_shake_amount, amount)


func camera() -> Camera3D:
	return _camera


func forward() -> Vector3:
	return Vector3(-sin(yaw), 0, -cos(yaw))


func capture_mouse(state: bool) -> void:
	_mouse_captured = state
	if OS.has_feature("mobile"):
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if state else Input.MOUSE_MODE_VISIBLE
