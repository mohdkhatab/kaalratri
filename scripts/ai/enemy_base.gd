class_name EnemyBase
extends CharacterBody3D
## Horror enemy AI: patrol → investigate → chase → attack → search, plus unique
## supernatural abilities for the Chudail, Pishach and bosses.

enum State { IDLE, PATROL, INVESTIGATE, CHASE, ATTACK, SEARCH, RETREAT, DEAD }

var enemy_type := "villager"
var display_name := "Villager"
var max_health := 70.0
var health := 70.0
var walk_speed := 1.8
var run_speed := 3.6
var damage := 12.0
var sight_range := 17.0
var fov := 110.0
var hearing_range := 13.0
var attack_range := 2.1
var attack_cooldown := 1.7
var is_boss := false
var tag := "enemy"
var patrol_points: Array = []
var home := Vector3.ZERO
var state: int = State.PATROL

var player: Player = null
var rig: CharacterRig
var nav: NavigationAgent3D
var _collision: CollisionShape3D
var _perception_cd := 0.0
var _attack_cd := 0.0
var _windup := 0.0
var _lost_t = 0.0
var _search_t = 0.0
var _idle_t := 0.0
var _patrol_i := 0
var _last_seen := Vector3.ZERO
var _sees := false
var _ability_cd := 0.0
var _retreated := false
var _phase := 0
var _special_cd := 5.0
var _spawn_t := 0.0
var _hp_fg: MeshInstance3D
var _hp_bg: MeshInstance3D
var _hp_root: Node3D
var _speed_mult := 1.0
var _damage_mult := 1.0
var _stagger := 0.0
var _rng := RandomNumberGenerator.new()
var _accel := 7.0


func _ready() -> void:
	_rng.randomize()
	add_to_group("enemy")
	collision_layer = 4
	collision_mask = 9
	floor_max_angle = deg_to_rad(55.0)
	_configure_type()
	_apply_difficulty()
	health = max_health
	home = global_position
	if patrol_points.is_empty():
		patrol_points = [home]
	_build_body()
	GameState.noise_made.connect(_on_noise)
	_spawn_t = 0.4
	if is_boss:
		GameState.boss_engaged.emit(display_name)


func _configure_type() -> void:
	match enemy_type:
		"chudail":
			display_name = "Chudail"
			max_health = 180.0
			walk_speed = 1.6
			run_speed = 4.4
			damage = 18.0
			sight_range = 22.0
			attack_range = 2.4
			attack_cooldown = 1.4
			tag = "chudail"
		"rakt_chudail":
			display_name = "Rakt Chudail"
			max_health = 620.0
			walk_speed = 1.7
			run_speed = 4.8
			damage = 26.0
			sight_range = 28.0
			attack_range = 2.8
			attack_cooldown = 1.3
			is_boss = true
			tag = "boss"
		"pishach":
			display_name = "Pishach"
			max_health = 110.0
			walk_speed = 2.0
			run_speed = 4.2
			damage = 16.0
			attack_cooldown = 1.5
			tag = "pishach"
		"pishach_alpha":
			display_name = "Pishach Alpha"
			max_health = 360.0
			walk_speed = 2.2
			run_speed = 4.6
			damage = 24.0
			attack_range = 2.8
			is_boss = true
			tag = "boss"
		"shadow":
			display_name = "Shadow"
			max_health = 55.0
			walk_speed = 2.6
			run_speed = 5.2
			damage = 11.0
			attack_cooldown = 1.2
		"forest_spirit":
			display_name = "Forest Spirit"
			max_health = 90.0
			walk_speed = 1.5
			run_speed = 3.8
			damage = 13.0
			sight_range = 20.0
		"temple_guardian":
			display_name = "Temple Guardian"
			max_health = 160.0
			walk_speed = 1.3
			run_speed = 2.7
			damage = 22.0
			attack_cooldown = 2.2
		"haunted_child":
			display_name = "Haunted Child"
			max_health = 40.0
			walk_speed = 2.4
			run_speed = 4.4
			damage = 8.0
			attack_cooldown = 1.0
		"villager":
			display_name = "Haunted Villager"
			max_health = 65.0
			walk_speed = 1.4
			run_speed = 3.0
			damage = 10.0
		_:
			display_name = enemy_type.capitalize()


func _apply_difficulty() -> void:
	match int(GameState.profile.get("difficulty", GameState.settings.get("difficulty", 1))):
		0:
			_damage_mult = 0.6
			_speed_mult = 0.9
			sight_range *= 0.9
		2:
			_damage_mult = 1.7
			_speed_mult = 1.15
			sight_range *= 1.2
		_:
			_damage_mult = 1.0
			_speed_mult = 1.0


func _build_body() -> void:
	_collision = CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42 if is_boss else 0.34
	shape.height = 1.8 if is_boss else 1.65
	_collision.shape = shape
	_collision.position = Vector3(0, 0.86, 0)
	add_child(_collision)
	rig = CharacterRig.create(enemy_type)
	rig.name = "Rig"
	add_child(rig)
	nav = NavigationAgent3D.new()
	nav.path_desired_distance = 0.9
	nav.target_desired_distance = 1.4
	nav.avoidance_enabled = true
	nav.radius = 0.5
	nav.height = 1.7
	nav.neighbor_distance = 6.0
	nav.max_neighbors = 6
	nav.max_speed = run_speed * _speed_mult
	add_child(nav)
	_build_healthbar()


func _build_healthbar() -> void:
	_hp_root = Node3D.new()
	_hp_root.position = Vector3(0, 2.25 if not is_boss else 3.1, 0)
	_hp_root.visible = false
	add_child(_hp_root)
	var bg_mesh := QuadMesh.new()
	bg_mesh.size = Vector2(1.0, 0.09)
	var bg_mat := StandardMaterial3D.new()
	bg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	bg_mat.albedo_color = Color(0.02, 0.02, 0.02, 0.8)
	bg_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bg_mesh.material = bg_mat
	_hp_bg = MeshInstance3D.new()
	_hp_bg.mesh = bg_mesh
	_hp_root.add_child(_hp_bg)
	var fg_mesh := QuadMesh.new()
	fg_mesh.size = Vector2(0.96, 0.055)
	var fg_mat := StandardMaterial3D.new()
	fg_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fg_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	fg_mat.albedo_color = Color(0.62, 0.05, 0.04)
	fg_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fg_mesh.material = fg_mat
	_hp_fg = MeshInstance3D.new()
	_hp_fg.mesh = fg_mesh
	_hp_fg.position = Vector3(0, 0, 0.002)
	_hp_root.add_child(_hp_fg)


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	_spawn_t = maxf(0.0, _spawn_t - delta)
	_ability_cd = maxf(0.0, _ability_cd - delta)
	_special_cd = maxf(0.0, _special_cd - delta)
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_stagger = maxf(0.0, _stagger - delta)
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Player
	if player != null and player.dead:
		_sees = false
		_change_state(State.PATROL)
	if _spawn_t > 0.0:
		return
	_perception_cd -= delta
	if _perception_cd <= 0.0:
		_perception_cd = 0.22
		_sees = _can_see_player()
		if _sees:
			_last_seen = player.global_position
			_lost_t = 0.0
	if _sees and state in [State.PATROL, State.IDLE, State.INVESTIGATE, State.SEARCH, State.RETREAT]:
		_change_state(State.CHASE)
		AudioManager.play_3d("enemy_alert", global_position, -8.0, _rng.randf_range(0.9, 1.1))
	match state:
		State.IDLE:
			_tick_idle(delta)
		State.PATROL:
			_tick_patrol(delta)
		State.INVESTIGATE:
			_tick_investigate(delta)
		State.CHASE:
			_tick_chase(delta)
		State.ATTACK:
			_tick_attack(delta)
		State.SEARCH:
			_tick_search(delta)
		State.RETREAT:
			_tick_retreat(delta)
	_update_healthbar()
	_animate()


func _tick_idle(delta: float) -> void:
	_idle_t -= delta
	_decelerate(delta)
	if _idle_t <= 0.0:
		_change_state(State.PATROL)


func _tick_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		_change_state(State.IDLE)
		return
	var target: Vector3 = patrol_points[_patrol_i % patrol_points.size()]
	_move_to(target, walk_speed, delta)
	if global_position.distance_to(target) < 1.5:
		_patrol_i += 1
		if _patrol_i >= patrol_points.size():
			_idle_t = _rng.randf_range(1.2, 2.8)
			_patrol_i = 0
			_change_state(State.IDLE)


func _tick_investigate(delta: float) -> void:
	_move_to(_last_seen, walk_speed * 1.35, delta)
	if global_position.distance_to(_last_seen) < 1.8:
		_search_t = 5.0
		_change_state(State.SEARCH)


func _tick_chase(delta: float) -> void:
	if not _sees:
		_lost_t += delta
		if _lost_t > 3.4:
			_search_t = 6.0
			_change_state(State.SEARCH)
			return
	var d := global_position.distance_to(player.global_position)
	if d <= attack_range and _can_see_player():
		_change_state(State.ATTACK)
		return
	_use_abilities(delta, d)
	_move_to(player.global_position, run_speed, delta)
	_face(player.global_position, delta, 10.0)
	AudioManager.play_3d("chase_breath", global_position, -20.0, _rng.randf_range(0.8, 1.0), 20.0) if _rng.randf() < 0.02 else null


func _tick_attack(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		_change_state(State.PATROL)
		return
	_decelerate(delta)
	_face(player.global_position, delta, 12.0)
	var d := global_position.distance_to(player.global_position)
	if d > attack_range * 1.35:
		_change_state(State.CHASE)
		return
	if _windup > 0.0:
		_windup -= delta
		if _windup <= 0.0:
			_strike()
		return
	if _attack_cd <= 0.0:
		_windup = 0.38 if not is_boss else 0.32
		_attack_cd = attack_cooldown
		rig.play_attack()
		AudioManager.play_3d("enemy_swing", global_position, -6.0, 0.9)
		GameState.noise_made.emit(global_position, 10.0)


func _strike() -> void:
	if player == null or not is_instance_valid(player) or player.dead:
		return
	var d := global_position.distance_to(player.global_position)
	if d <= attack_range + 0.5:
		player.take_damage(damage * _damage_mult, self)
		if enemy_type in ["chudail", "rakt_chudail"]:
			player.camera_shake(0.6)
		AudioManager.play_sfx("hit_flesh", -4.0)
	# boss slam
	if enemy_type == "pishach_alpha":
		_slam()


func _tick_search(delta: float) -> void:
	_search_t -= delta
	var jitter := Vector3(sin(_search_t * 2.2) * 2.5, 0, cos(_search_t * 1.7) * 2.5)
	_move_to(_last_seen + jitter, walk_speed * 1.1, delta)
	if _sees:
		_change_state(State.CHASE)
	elif _search_t <= 0.0:
		_change_state(State.PATROL)
		_idle_t = 1.5


func _tick_retreat(delta: float) -> void:
	_search_t -= delta
	var away := (global_position - player.global_position).normalized() * 8.0
	_move_to(global_position + away, run_speed, delta)
	if _search_t <= 0.0:
		_change_state(State.CHASE)


func _move_to(target: Vector3, speed: float, delta: float) -> void:
	if _stagger > 0.0:
		_decelerate(delta)
		return
	var next := target
	if nav != null and is_inside_tree():
		var map_rid := nav.get_navigation_map()
		var iteration := NavigationServer3D.map_get_iteration_id(map_rid)
		nav.target_position = target
		if iteration > 0:
			var np := nav.get_next_path_position()
			if np.distance_to(global_position) > 0.05:
				next = np
	var dir := (next - global_position)
	dir.y = 0
	if dir.length() > 0.1:
		dir = dir.normalized()
	var desired := dir * speed * _speed_mult
	velocity.x = lerpf(velocity.x, desired.x, clampf(_accel * delta, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, desired.z, clampf(_accel * delta, 0.0, 1.0))
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = maxf(velocity.y, -0.5)
	move_and_slide()
	if dir.length() > 0.1:
		_face(global_position + dir, delta, 8.0)


func _decelerate(delta: float) -> void:
	velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 9.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 9.0, 0.0, 1.0))
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	move_and_slide()


func _face(target: Vector3, delta: float, speed: float) -> void:
	var d := target - global_position
	d.y = 0
	if d.length() < 0.05:
		return
	var yaw := atan2(-d.x, -d.z)
	rotation.y = lerp_angle(rotation.y, yaw, clampf(delta * speed, 0.0, 1.0))


func _animate() -> void:
	if rig == null:
		return
	var sp := Vector2(velocity.x, velocity.z).length()
	var chasing := state == State.CHASE or state == State.INVESTIGATE
	rig.set_locomotion(sp, run_speed, chasing, false)
	if enemy_type in ["chudail", "rakt_chudail", "shadow", "forest_spirit"]:
		rig.play_float()


func _can_see_player() -> bool:
	if player == null or not is_instance_valid(player) or player.dead:
		return false
	var eye := global_position + Vector3(0, 1.6, 0)
	var target := player.global_position + Vector3(0, 1.15, 0)
	var to := target - eye
	var dist := to.length()
	var effective := sight_range * (0.62 if player.is_crouched else 1.0)
	if dist > effective:
		return false
	var fwd := -global_transform.basis.z
	var dot := fwd.dot(to.normalized())
	if dot < cos(deg_to_rad(fov * 0.5)) and dist > 4.0:
		return false
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(eye, target, 1)
	q.exclude = [get_rid()]
	var hit := space.intersect_ray(q)
	return hit.is_empty()


func _on_noise(pos: Vector3, radius: float) -> void:
	if state == State.DEAD:
		return
	var d := global_position.distance_to(pos)
	if d > maxf(radius, hearing_range):
		return
	if state in [State.IDLE, State.PATROL, State.SEARCH]:
		_last_seen = pos
		_change_state(State.INVESTIGATE)
	elif state == State.INVESTIGATE:
		_last_seen = pos


func take_damage(amount: float, _source: Node = null) -> void:
	if state == State.DEAD:
		return
	health -= amount
	_stagger = 0.28
	rig.play_hit()
	_hp_root.visible = true
	GameState.noise_made.emit(global_position, 8.0)
	AudioManager.play_3d("enemy_hurt", global_position, -4.0, _rng.randf_range(0.85, 1.15))
	if is_boss:
		GameState.boss_health.emit(clampf(health / max_health, 0.0, 1.0))
	if enemy_type == "pishach" and health < max_health * 0.25 and not _retreated:
		_retreated = true
		_search_t = 3.0
		_change_state(State.RETREAT)
	if enemy_type == "chudail" and _ability_cd <= 0.0 and _rng.randf() < 0.28:
		_teleport_near_player()
	if enemy_type in ["rakt_chudail"]:
		_check_boss_phase()
	if health <= 0.0:
		_die()


func _die() -> void:
	state = State.DEAD
	health = 0.0
	_collision.set_deferred("disabled", true)
	_hp_root.visible = false
	rig.play_death()
	AudioManager.play_3d("enemy_death", global_position, -3.0, _rng.randf_range(0.8, 1.1))
	GameState.enemy_killed.emit(tag)
	if is_boss:
		GameState.boss_defeated.emit()
		GameState.boss_disengaged.emit()
	create_tween().tween_callback(queue_free).set_delay(4.0)


func _change_state(new_state: int) -> void:
	if state == new_state:
		return
	state = new_state
	if new_state == State.CHASE:
		AudioManager.play_3d("enemy_scream", global_position, -10.0, _rng.randf_range(0.85, 1.2))


func _update_healthbar() -> void:
	if _hp_root == null:
		return
	if not _hp_root.visible:
		return
	var frac := clampf(health / max_health, 0.0, 1.0)
	_hp_fg.scale.x = frac
	_hp_fg.position.x = -(0.5 - frac * 0.5) * 0.96


# --------------------------------------------------------------- abilities
func _use_abilities(delta: float, distance: float) -> void:
	if enemy_type == "chudail" or enemy_type == "rakt_chudail":
		if distance > 7.0 and _ability_cd <= 0.0:
			_teleport_near_player()
		if enemy_type == "rakt_chudail":
			if _special_cd <= 0.0:
				_special_cd = 5.5
				_cast_blood_bolt()
			if _phase >= 1 and _rng.randf() < 0.004:
				_summon_minion()
	elif enemy_type == "pishach_alpha":
		if distance < 6.0 and _special_cd <= 0.0:
			_special_cd = 6.0
			_slam()
	elif enemy_type == "shadow":
		if distance > 9.0 and _ability_cd <= 0.0:
			_shadow_dash()
	_ability_cd = maxf(_ability_cd, 0.0)


func _teleport_near_player() -> void:
	if player == null or not is_instance_valid(player):
		return
	_ability_cd = _rng.randf_range(7.0, 11.0)
	AudioManager.play_3d("chudail_laugh", global_position, -3.0, _rng.randf_range(0.9, 1.1), 34.0)
	rig.scale = Vector3(0.2, 0.2, 0.2)
	var tw := create_tween()
	tw.tween_property(self, "global_position", _spot_behind_player(), 0.28)
	tw.tween_property(rig, "scale", Vector3.ONE, 0.34)
	tw.tween_callback(func() -> void:
		if is_inside_tree():
			AudioManager.play_sfx("teleport", -7.0, 1.05)
			GameState.noise_made.emit(global_position, 6.0))
	if player:
		player.camera_shake(0.35)


func _spot_behind_player() -> Vector3:
	var fwd := -player.global_transform.basis.z
	var side := player.global_transform.basis.x
	var offset := -fwd * 3.8 + side * _rng.randf_range(-1.5, 1.5)
	var target := player.global_position + offset
	target.y = player.global_position.y + 0.1
	return target


func _shadow_dash() -> void:
	_ability_cd = 4.0
	if player == null:
		return
	var target := player.global_position + (-player.global_transform.basis.z) * 2.4
	target.y = player.global_position.y
	global_position = global_position.lerp(target, 0.75)
	AudioManager.play_sfx("whoosh", -9.0)


func _slam() -> void:
	if player == null:
		return
	var d := global_position.distance_to(player.global_position)
	if d < 5.5:
		player.take_damage(damage * 0.8 * _damage_mult, self)
		player.camera_shake(1.1)
	AudioManager.play_3d("slam", global_position, -2.0, 0.8)


func root_effect(node: Node3D) -> void:
	add_child(node)
	if node is GPUParticles3D or node is CPUParticles3D:
		var p := node as CPUParticles3D
		p.finished.connect(p.queue_free)
	create_tween().tween_callback(node.queue_free).set_delay(1.4)


func _cast_blood_bolt() -> void:
	if player == null:
		return
	var bolt := BloodBolt.new()
	bolt.position = global_position + Vector3(0, 1.6, 0)
	var dir := (player.global_position + Vector3(0, 1.0, 0) - bolt.position).normalized()
	get_parent().add_child(bolt)
	bolt.launch(dir, 16.0, damage * 0.65 * _damage_mult)
	AudioManager.play_3d("blood_cast", global_position, -4.0)


func _summon_minion() -> void:
	if player == null:
		return
	for i in 2:
		var e := EnemyBase.new()
		e.enemy_type = "shadow"
		var ang := _rng.randf() * TAU
		e.position = global_position + Vector3(cos(ang) * 3.0, 0, sin(ang) * 3.0)
		get_parent().add_child(e)
	AudioManager.play_3d("boss_roar", global_position, -5.0)


func _check_boss_phase() -> void:
	var frac := health / max_health
	if frac < 0.66 and _phase == 0:
		_phase = 1
		attack_cooldown = 1.0
		run_speed *= 1.12
		_summon_minion()
		GameState.toast.emit("THE CHUDAIL'S VEIL TEARS")
	elif frac < 0.33 and _phase == 1:
		_phase = 2
		attack_cooldown = 0.8
		run_speed *= 1.15
		_summon_minion()
		GameState.toast.emit("SHE IS NO LONGER AFRAID OF YOU")
		AudioManager.play_sfx("boss_roar", -2.0)


func configure(p_type: String, p_patrol: Array = []) -> void:
	enemy_type = p_type
	patrol_points = p_patrol
