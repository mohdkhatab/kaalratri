extends Node3D
## Development preview for imported GLB characters and the shared animation library.

var _anim: AnimationPlayer


func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.03, 0.025, 0.02)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.32, 0.3)
	e.ambient_light_energy = 0.7
	e.fog_enabled = true
	e.fog_density = 0.01
	env.environment = e
	add_child(env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-40, 25, 0)
	key.light_energy = 1.4
	key.shadow_enabled = true
	add_child(key)
	var warm := OmniLight3D.new()
	warm.position = Vector3(2.4, 2.3, 2.0)
	warm.light_color = Color(1.0, 0.55, 0.25)
	warm.light_energy = 2.2
	warm.omni_range = 7.0
	add_child(warm)

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(14, 14)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.15, 0.12)
	mat.roughness = 0.95
	floor_mesh.material_override = mat
	add_child(floor_mesh)

	var cam := Camera3D.new()
	cam.position = Vector3(2.35, 1.55, 3.4)
	cam.look_at_from_position(cam.position, Vector3(0, 1.02, 0), Vector3.UP)
	cam.fov = 45
	add_child(cam)

	var model: Node3D = load("res://assets/models/characters/arjun.glb").instantiate()
	model.name = "Arjun"
	add_child(model)
	print("[PREVIEW] model=", model.name, " children=", model.get_child_count())
	_dump(model, 0)

	# shared UAL animation library (CC0 Quaternius) - copy clips, hide the mannequin
	var ual: Node3D = load("res://assets/models/anim/UAL1.glb").instantiate()
	ual.name = "UAL"
	add_child(ual)
	var src: AnimationPlayer = _find_ap(ual)
	_anim = AnimationPlayer.new()
	_anim.name = "AnimationPlayer"
	model.add_child(_anim)
	if src != null:
		print("[PREVIEW] clips=", src.get_animation_list().size(), " names=", src.get_animation_list())
		var lib := AnimationLibrary.new()
		for clip in src.get_animation_list():
			var anim: Animation = src.get_animation(clip).duplicate(true)
			lib.add_animation(clip, anim)
		_anim.add_animation_library("", lib)
		var first: Animation = src.get_animation(src.get_animation_list()[0])
		print("[PREVIEW] path0=", first.track_get_path(0), " tracks=", first.get_track_count())
		if _anim.has_animation("Idle"):
			_anim.play("Idle")
			print("[PREVIEW] playing Idle")
		elif _anim.get_animation_list().size() > 0:
			_anim.play(_anim.get_animation_list()[0])
	for m in ual.find_children("*", "MeshInstance3D", true, false):
		(m as MeshInstance3D).visible = false
	var skel := _find_skel(model)
	if skel != null:
		print("[PREVIEW] skeleton bones=", skel.get_bone_count(), " first=", skel.get_bone_name(0))
	await get_tree().create_timer(1.0).timeout
	if skel != null:
		var b := skel.find_bone("Head")
		var ua := skel.find_bone("upperarm_l")
		if b >= 0:
			print("[PREVIEW] head pose=", skel.get_bone_pose_position(b))
		if ua >= 0:
			print("[PREVIEW] arm rest=", skel.get_bone_rest(ua).basis.get_euler(), " pose=", skel.get_bone_pose_rotation(ua).get_euler())
	if _anim != null:
		print("[PREVIEW] has=", _anim.has_animation("Idle"), " playing=", _anim.is_playing(), " anim=", _anim.current_animation, " root=", _anim.root_node, " pos=", _anim.current_animation_position)
		print("[PREVIEW] track0=", _anim.get_animation("Idle").track_get_path(0), " track1=", _anim.get_animation("Idle").track_get_path(1))
		print("[PREVIEW] ap_parent=", _anim.get_parent().name, " skelpath=", skel.get_path())
		_anim.seek(1.0, true)
	if src != null:
		src.play("Idle")
		var uskel := _find_skel(ual)
		await get_tree().create_timer(0.8).timeout
		if uskel != null:
			var ub := uskel.find_bone("upperarm_l")
			print("[PREVIEW] UAL arm pose=", uskel.get_bone_pose_rotation(ub).get_euler())


func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r != null:
			return r
	return null


func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null


func _dump(n: Node, d: int) -> void:
	if n is MeshInstance3D or n is Skeleton3D or n is AnimationPlayer:
		print("[PREVIEW] ", "  ".repeat(d), n.get_class(), " ", n.name)
	for c in n.get_children():
		_dump(c, d + 1)
