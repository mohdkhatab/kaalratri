class_name Player
extends CharacterBody3D
## Third-person survivor controller: movement, stamina, stealth, melee, torch,
## interaction and mobile/desktop input.

signal health_changed(value: float, maximum: float)
signal stamina_changed(value: float, maximum: float)
signal battery_changed(value: float, maximum: float)
signal prompt_changed(text: String)
signal damaged(amount: float)
signal died
signal flashlight_changed(on: bool)
signal attack_started

const WALK_SPEED := 3.3
const RUN_SPEED := 6.0
const CROUCH_SPEED := 1.55
const ACCEL := 16.0
const JUMP_VELOCITY := 6.2
const MAX_HEALTH := 100.0
const MAX_STAMINA := 100.0
const MAX_BATTERY := 100.0

var camera_yaw := 0.0
var health := MAX_HEALTH
var stamina := MAX_STAMINA
var battery := MAX_BATTERY
var flashlight_on := true
var is_crouched := false
var sprint_held := false
var dead := false
var surface_kind := "dirt"
var touch_move := Vector2.ZERO
var weapon_id := "knife"
var damage_multiplier := 1.0

var rig: CharacterRig
var flashlight: SpotLight3D
var _collision: CollisionShape3D
var _invuln := 0.0
var _attack_cd := 0.0
var _noise_cd := 0.0
var _prompt_cd := 0.0
var _step_accum := 0.0
var _closest: Node = null
var _bob_phase := 0.0
var _shake := 0.0
var _gravity := 18.0
var _was_on_floor := true
var _death_sent := false


func _ready() -> void:
	add_to_group("player")
	collision_layer = 2
	collision_mask = 9
	floor_max_angle = deg_to_rad(55.0)
	floor_snap_length = 0.35
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 18.0))
	_build_body()
	weapon_id = String(GameState.get_flag("weapon", "knife"))
	match int(GameState.profile.get("difficulty", GameState.settings.get("difficulty", 1))):
		0: damage_multiplier = 0.55
		2: damage_multiplier = 1.8
		_: damage_multiplier = 1.0
	health = clampf(float(GameState.profile.get("health", MAX_HEALTH)), 8.0, MAX_HEALTH)
	battery = clampf(float(GameState.profile.get("battery", MAX_BATTERY)), 10.0, MAX_BATTERY)
	_emit_all()
	update_flashlight()


func _build_body() -> void:
	_collision = CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.72
	_collision.shape = shape
	_collision.position = Vector3(0, 0.88, 0)
	add_child(_collision)
	rig = CharacterRig.create("arjun")
	rig.name = "Arjun"
	add_child(rig)
	rig.set_weapon(weapon_id)

	flashlight = SpotLight3D.new()
	flashlight.name = "Flashlight"
	flashlight.top_level = true
	flashlight.spot_range = 22.0
	flashlight.spot_angle = 36.0
	flashlight.spot_angle_attenuation = 1.3
	flashlight.spot_attenuation = 1.2
	flashlight.light_energy = 4.0
	flashlight.light_color = Color(1.0, 0.92, 0.78)
	flashlight.shadow_enabled = GameState.graphics_preset() >= 2
	add_child(flashlight)
	var fill := OmniLight3D.new()
	fill.name = "PlayerFill"
	fill.light_color = Color(0.5, 0.6, 0.8)
	fill.light_energy = 0.5
	fill.omni_range = 4.0
	fill.position = Vector3(0, 1.2, 0)
	add_child(fill)


func _emit_all() -> void:
	health_changed.emit(health, MAX_HEALTH)
	stamina_changed.emit(stamina, MAX_STAMINA)
	battery_changed.emit(battery, MAX_BATTERY)


func _physics_process(delta: float) -> void:
	if dead:
		velocity = Vector3.ZERO
		return
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_invuln = maxf(0.0, _invuln - delta)
	_prompt_cd -= delta

	var input := _read_move()
	# sprint requires stamina and forward intent
	var wants_sprint := sprint_held and input.length() > 0.15 and not is_crouched and stamina > 2.0
	var speed := WALK_SPEED
	if is_crouched:
		speed = CROUCH_SPEED
	elif wants_sprint:
		speed = RUN_SPEED
	var basis := Basis(Vector3.UP, camera_yaw)
	var dir := basis * Vector3(input.x, 0.0, input.y)
	if dir.length() > 1.0:
		dir = dir.normalized()
	var horiz := Vector3(velocity.x, 0, velocity.z)
	horiz = horiz.lerp(dir * speed, clampf(ACCEL * delta, 0.0, 1.0))
	velocity.x = horiz.x
	velocity.z = horiz.z

	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump") or _jump_queued:
		_jump_queued = false
		velocity.y = JUMP_VELOCITY
		AudioManager.play_sfx("jump", -8.0)
		GameState.noise_made.emit(global_position, 6.0)
	elif _was_on_floor == false:
		AudioManager.play_sfx("land", -6.0, _rand_pitch())
		GameState.noise_made.emit(global_position, 8.0)
	_was_on_floor = is_on_floor()
	_jump_queued = false

	move_and_slide()

	# rotate / animate
	var planar_speed := Vector2(velocity.x, velocity.z).length()
	if dir.length() > 0.2 and planar_speed > 0.2:
		var target_yaw := atan2(-dir.x, -dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 11.0, 0.0, 1.0))
	rig.set_locomotion(planar_speed, RUN_SPEED, wants_sprint, is_crouched)

	# stamina
	if wants_sprint:
		stamina = maxf(0.0, stamina - 17.0 * delta)
		if stamina <= 0.0:
			sprint_held = false
	else:
		stamina = minf(MAX_STAMINA, stamina + (11.0 if is_crouched else 8.0) * delta)
	stamina_changed.emit(stamina, MAX_STAMINA)

	# torch battery
	if flashlight_on:
		battery = maxf(0.0, battery - 0.75 * delta)
		battery_changed.emit(battery, MAX_BATTERY)
		if battery <= 0.0:
			flashlight_on = false
			update_flashlight()
	update_torch_transform()

	# noise while moving
	_noise_cd -= delta
	if planar_speed > 0.4 and _noise_cd <= 0.0:
		_noise_cd = 0.45
		var radius := 2.2 if is_crouched else (14.0 if wants_sprint else 7.0)
		GameState.noise_made.emit(global_position, radius)

	# footsteps
	if is_on_floor() and planar_speed > 0.6:
		_step_accum += delta * planar_speed
		if _step_accum > (2.6 if not wants_sprint else 1.7):
			_step_accum = 0.0
			AudioManager.footstep(surface_kind, wants_sprint)

	# interact prompt
	if _prompt_cd <= 0.0:
		_prompt_cd = 0.15
		_scan_interactables()

	# fall out of world safety
	if global_position.y < -25.0:
		die()


var _jump_queued := false


func _read_move() -> Vector2:
	if touch_move.length() > 0.08:
		return touch_move.limit_length(1.0)
	var x := Input.get_axis("move_left", "move_right")
	var y := Input.get_axis("move_forward", "move_back")
	return Vector2(x, y).limit_length(1.0)


func _process(delta: float) -> void:
	# Interaction via keyboard action is handled here so UI buttons can also call it.
	if dead:
		return
	if Input.is_action_just_pressed("interact"):
		interact()
	if Input.is_action_just_pressed("attack"):
		var hovered := get_viewport().gui_get_hovered_control()
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or hovered == null:
			attack()
	if Input.is_action_just_pressed("flashlight"):
		toggle_flashlight()
	if Input.is_action_just_pressed("crouch"):
		set_crouch(not is_crouched)
	if Input.is_action_just_pressed("sprint"):
		sprint_held = not sprint_held
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 2.4)


func _scan_interactables() -> void:
	_closest = null
	var best := 3.0
	for node in get_tree().get_nodes_in_group("interactable"):
		if not is_instance_valid(node) or not node.has_method("can_interact"):
			continue
		if not node.can_interact(self):
			continue
		var d: float = global_position.distance_to((node as Node3D).global_position)
		if d < best:
			best = d
			_closest = node
	if _closest != null and _closest.has_method("get_prompt"):
		prompt_changed.emit(String(_closest.get_prompt()))
	else:
		prompt_changed.emit("")


func interact() -> void:
	if _closest != null and is_instance_valid(_closest) and _closest.has_method("interact"):
		_closest.interact(self)
		_flashlight_flash()
		AudioManager.play_sfx("ui_click", -12.0)


func attack() -> void:
	if dead or _attack_cd > 0.0:
		return
	_attack_cd = 0.52 if weapon_id == "knife" else 0.68
	var stamina_cost := 9.0
	if stamina < stamina_cost:
		AudioManager.play_sfx("breath", -8.0)
		return
	stamina = maxf(0.0, stamina - stamina_cost)
	stamina_changed.emit(stamina, MAX_STAMINA)
	attack_started.emit()
	rig.play_attack()
	AudioManager.play_sfx("swing", -5.0, _rand_pitch())
	GameState.noise_made.emit(global_position, 11.0)
	var dmg := 24.0 if weapon_id == "knife" else 42.0
	var reach := 1.9 if weapon_id == "knife" else 2.35
	var forward := -global_transform.basis.z
	await get_tree().create_timer(0.16).timeout
	if dead:
		return
	_apply_melee(forward, reach, dmg)


func _apply_melee(forward: Vector3, reach: float, dmg: float) -> void:
	var space := get_world_3d().direct_space_state
	var params := PhysicsShapeQueryParameters3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.05 if weapon_id == "knife" else 1.35
	params.shape = shape
	params.collision_mask = 4
	params.collide_with_bodies = true
	params.transform = Transform3D(Basis(), global_position + Vector3(0, 1.0, 0) + forward * reach * 0.6)
	var hits := space.intersect_shape(params, 12)
	var hit_any := false
	for h in hits:
		var body = h.get("collider")
		if body == null or not is_instance_valid(body):
			continue
		if body.has_method("take_damage"):
			body.take_damage(dmg, self)
			hit_any = true
	if hit_any:
		AudioManager.play_sfx("hit_flesh", -3.0, _rand_pitch())
		if GameState.settings.get("vibration", true) and OS.has_feature("mobile"):
			Input.vibrate_handheld(35)


func take_damage(amount: float, _source: Node = null) -> void:
	if dead or _invuln > 0.0:
		return
	_invuln = 1.05
	health = maxf(0.0, health - amount * damage_multiplier)
	health_changed.emit(health, MAX_HEALTH)
	damaged.emit(amount * damage_multiplier)
	_shake = 1.0
	AudioManager.play_sfx("player_hurt", -3.0, _rand_pitch())
	if GameState.settings.get("vibration", true) and OS.has_feature("mobile"):
		Input.vibrate_handheld(60)
	GameState.noise_made.emit(global_position, 9.0)
	if health <= 0.0:
		die()


func heal(amount: float) -> void:
	health = minf(MAX_HEALTH, health + amount)
	health_changed.emit(health, MAX_HEALTH)
	AudioManager.play_sfx("heal", -6.0)


func add_battery(amount: float) -> void:
	battery = minf(MAX_BATTERY, battery + amount)
	battery_changed.emit(battery, MAX_BATTERY)
	if not flashlight_on:
		flashlight_on = true
		update_flashlight()
	AudioManager.play_sfx("battery", -6.0)


func use_item(id: String) -> bool:
	if id == "bandage" and GameState.remove_item("bandage"):
		heal(40.0)
		return true
	if id == "battery" and GameState.remove_item("battery"):
		add_battery(50.0)
		return true
	return false


func die() -> void:
	if _death_sent:
		return
	_death_sent = true
	dead = true
	flashlight_on = false
	update_flashlight()
	rig.play_death()
	AudioManager.play_sfx("player_death", -2.0)
	GameState.profile["health"] = 0.0
	GameState.player_died.emit()
	died.emit()


func toggle_flashlight() -> void:
	if battery <= 0.0:
		AudioManager.play_sfx("ui_back", -10.0)
		return
	flashlight_on = not flashlight_on
	update_flashlight()
	AudioManager.play_sfx("torch_click", -8.0)


func update_flashlight() -> void:
	if flashlight == null:
		return
	flashlight.visible = flashlight_on
	flashlight.shadow_enabled = flashlight_on and GameState.graphics_preset() >= 2
	flashlight_changed.emit(flashlight_on)


func update_torch_transform() -> void:
	if flashlight == null:
		return
	var fwd := Vector3(-sin(camera_yaw), 0.0, -cos(camera_yaw))
	flashlight.global_position = global_position + Vector3(0, 1.42, 0) + fwd * 0.28
	if flashlight_on:
		flashlight.look_at(global_position + fwd * 10.0 + Vector3(0, 0.9, 0), Vector3.UP)


func set_crouch(state: bool) -> void:
	is_crouched = state
	var shape := _collision.shape as CapsuleShape3D
	_collision.position.y = 0.62 if state else 0.88
	if shape:
		shape.height = 1.2 if state else 1.72
	rig.crouched = state
	AudioManager.play_sfx("cloth", -14.0)


func set_sprint(state: bool) -> void:
	sprint_held = state


func request_jump() -> void:
	if is_on_floor() and not dead:
		velocity.y = JUMP_VELOCITY
		AudioManager.play_sfx("jump", -8.0)


func camera_shake(amount: float) -> void:
	_shake = maxf(_shake, amount)


func shake_amount() -> float:
	return _shake


func _rand_pitch() -> float:
	return randf_range(0.92, 1.07)


func _flashlight_flash() -> void:
	if flashlight == null:
		return
	var base := flashlight.light_energy
	var tw := create_tween()
	tw.tween_property(flashlight, "light_energy", base * 1.25, 0.06)
	tw.tween_property(flashlight, "light_energy", base, 0.18)


func save_state() -> void:
	GameState.profile["health"] = health
	GameState.profile["battery"] = battery
	GameState.profile["position"] = [global_position.x, global_position.y, global_position.z]
	GameState.profile["position_chapter"] = int(GameState.profile.get("chapter", 0))
