class_name CharacterRig
extends Node3D
## Rigged 3D character wrapper. Hero characters use the CC0 Quaternius/KayKit
## GLB bodies with the shared UAL animation library; monsters use their own
## embedded GLB clips. A procedural fallback keeps the game bootable if a model
## is missing.

const HERO_MODELS := {
	"arjun": "res://assets/models/characters/arjun.glb",
	"meera": "res://assets/models/characters/meera.glb",
	"baba": "res://assets/models/characters/baba.glb",
	"vikram": "res://assets/models/characters/vikram.glb",
	"villager": "res://assets/models/characters/villager.glb",
	"chudail": "res://assets/models/characters/chudail.glb",
	"rakt_chudail": "res://assets/models/characters/chudail.glb",
	"haunted_child": "res://assets/models/characters/meera.glb",
}
const ENEMY_MODELS := {
	"shadow": "res://assets/models/enemies/ghost.glb",
	"forest_spirit": "res://assets/models/enemies/ghost.glb",
	"pishach": "res://assets/models/enemies/orc.glb",
	"pishach_alpha": "res://assets/models/enemies/orc.glb",
	"temple_guardian": "res://assets/models/enemies/skeleton_warrior.glb",
}
const UAL_PATH := "res://assets/models/anim/UAL1.glb"

static var _ual_library: AnimationLibrary

var kind := "arjun"
var dead := false
var phase := 0.0
var move_ratio := 0.0
var sprinting := false
var crouched := false
var _hips: Node3D
var _torso: Node3D
var _head: Node3D
var _arm_l: Node3D
var _arm_r: Node3D
var _fore_r: Node3D
var _weapon: Node3D
var _leg_l: Node3D
var _leg_r: Node3D
var _attack_tw: Tween
var _base_hip_y := 0.92
var _skin: StandardMaterial3D
var _cloth: StandardMaterial3D
var _accent: StandardMaterial3D
var _emissive: StandardMaterial3D
var _breath := 0.0
var _glb := false
var _model: Node3D
var _ap: AnimationPlayer
var _skeleton: Skeleton3D
var _anim_state := ""
var _action_time := 0.0
var _weapon_id := ""
var _weapon_bone: BoneAttachment3D
var _weapon_scale := 1.0
var _aura_light: OmniLight3D
var _float_mode := false
var _speed := 0.0


static func create(p_kind: String) -> CharacterRig:
	var rig := CharacterRig.new()
	rig.kind = p_kind
	rig._build()
	return rig


func _build() -> void:
	if _build_glb():
		return
	_build_procedural()


func _build_glb() -> bool:
	var path := ""
	var is_enemy := false
	if HERO_MODELS.has(kind):
		path = HERO_MODELS[kind]
	elif ENEMY_MODELS.has(kind):
		path = ENEMY_MODELS[kind]
		is_enemy = true
	if path.is_empty() or not ResourceLoader.exists(path):
		return false
	var packed := load(path) as PackedScene
	if packed == null:
		return false
	_model = packed.instantiate() as Node3D
	if _model == null:
		return false
	# The Moorfall packs include a preview icosphere; strip it out.
	for junk in _model.find_children("Icosphere*", "MeshInstance3D", true, false):
		junk.get_parent().remove_child(junk)
		junk.queue_free()
	add_child(_model)
	_model.name = "Model"
	_model.rotation.y = PI  # glTF forward (+Z) -> Godot forward (-Z)
	_model_scale()
	_collect_skeleton(_model)
	_glb = true
	_breath = randf() * 10.0
	if is_enemy:
		var src := _find_ap(_model)
		if src == null:
			return false
		_ap = src
		_ap.root_node = NodePath("..")
		_select_enemy_animation("idle", true)
	else:
		_ap = AnimationPlayer.new()
		_ap.name = "AnimationPlayer"
		_model.add_child(_ap)
		_ap.root_node = NodePath("..")
		if _ual_library == null:
			_ual_library = _load_ual_library()
		if _ual_library == null:
			return false
		_ap.add_animation_library("", _ual_library)
		_play_clip("Idle", 0.0)
	_build_glb_aura()
	_build_glb_weapon_anchor()
	return true


func _model_scale() -> void:
	var s := 1.0
	match kind:
		"baba":
			s = 0.98
		"chudail":
			s = 1.06
		"rakt_chudail":
			s = 1.28
		"haunted_child":
			s = 0.56
		"villager":
			s = 1.0
		"shadow":
			s = 0.48
		"forest_spirit":
			s = 0.48
		"pishach":
			s = 0.48
		"pishach_alpha":
			s = 0.6
		"temple_guardian":
			s = 0.76
	if _model != null:
		_model.scale = Vector3.ONE * s
		# Some packs export feet below the origin; lift them onto the floor.
		if kind in ["pishach", "pishach_alpha"]:
			_model.position.y = 0.29 * s
	_tint_enemy_model()


func _tint_enemy_model() -> void:
	if _model == null:
		return
	var tint := Color.TRANSPARENT
	var rough := -1.0
	match kind:
		"shadow":
			tint = Color(0.11, 0.12, 0.17)
		"forest_spirit":
			tint = Color(0.2, 0.32, 0.24)
		"pishach", "pishach_alpha":
			tint = Color(0.36, 0.32, 0.27)
			rough = 0.98
		"temple_guardian":
			tint = Color(0.42, 0.39, 0.33)
			rough = 0.9
	if tint.a == 0.0 and rough < 0.0:
		return
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var mm := mi as MeshInstance3D
		for i in mm.mesh.get_surface_count():
			var src := mm.get_active_material(i)
			if src == null:
				continue
			var dup := src.duplicate() as StandardMaterial3D
			if dup == null:
				continue
			if tint.a > 0.0:
				dup.albedo_color = tint
			if rough >= 0.0:
				dup.roughness = rough
			mm.set_surface_override_material(i, dup)


func _collect_skeleton(n: Node) -> void:
	if n is Skeleton3D and _skeleton == null:
		_skeleton = n
	for c in n.get_children():
		_collect_skeleton(c)


func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r != null:
			return r
	return null


func _load_ual_library() -> AnimationLibrary:
	if not ResourceLoader.exists(UAL_PATH):
		return null
	var scene := load(UAL_PATH) as PackedScene
	if scene == null:
		return null
	var ual := scene.instantiate()
	var src := _find_ap(ual)
	if src == null:
		ual.queue_free()
		return null
	var lib := AnimationLibrary.new()
	for clip in src.get_animation_list():
		lib.add_animation(clip, src.get_animation(clip).duplicate(true))
	ual.queue_free()
	return lib


func _play_clip(clip: String, blend: float = 0.22, speed: float = 1.0) -> void:
	if _ap == null or not _ap.has_animation(clip):
		return
	_ap.play(clip, blend, speed)
	_anim_state = clip
	_action_time = 0.0


func _select_enemy_animation(role: String, force: bool = false) -> void:
	if _ap == null:
		return
	var want: Array = []
	match role:
		"idle":
			want = ["Flying_Idle", "Idle_Combat", "Idle_Rig", "Idle"]
		"walk":
			want = ["Walking_A", "Walk", "Flying_Idle"]
		"run":
			want = ["Running_A", "Run", "Fast_Flying", "Flying_Idle"]
		"attack":
			want = ["1H_Melee_Attack_Chop", "Punch", "Headbutt", "Spellcast_Shoot", "Weapon"]
		"hit":
			want = ["Hit_A", "HitReact", "Hit_B"]
		"death":
			want = ["Death_A", "Death", "Death_B"]
	for token in want:
		for clip in _ap.get_animation_list():
			if String(clip).find(token) >= 0:
				if force or _anim_state != clip:
					_ap.play(clip, 0.2)
					_anim_state = clip
				return


func _build_glb_aura() -> void:
	if kind in ["rakt_chudail", "chudail", "shadow", "forest_spirit", "pishach_alpha"]:
		_aura_light = OmniLight3D.new()
		_aura_light.name = "Aura"
		_aura_light.position = Vector3(0, 1.25, 0)
		_aura_light.omni_range = 4.6
		_aura_light.light_energy = 0.55
		if kind == "forest_spirit":
			_aura_light.light_color = Color(0.3, 0.9, 0.55)
		elif kind == "shadow":
			_aura_light.light_color = Color(0.55, 0.08, 0.05)
		else:
			_aura_light.light_color = Color(0.95, 0.07, 0.03)
			_aura_light.light_energy = 0.9
			_aura_light.omni_range = 5.4
		add_child(_aura_light)


func _build_glb_weapon_anchor() -> void:
	if _skeleton == null or _skeleton.find_bone("hand_r") < 0:
		return
	_weapon_bone = BoneAttachment3D.new()
	_weapon_bone.name = "WeaponHand"
	_skeleton.add_child(_weapon_bone)
	_weapon_bone.bone_name = "hand_r"


func _m(color: Color, rough: float = 0.85, emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	if energy > 0.0:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = energy
	return m


func _mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


func _build_procedural() -> void:
	var skin_col := Color("8a5a3b")
	var cloth_col := Color("202c3a")
	var accent_col := Color("6b543a")
	var hair_col := Color("0c0a09")
	var scale_v := 1.0
	var hunch := 0.0
	var eye_col := Color(0.05, 0.04, 0.03)
	var eye_energy := 0.0
	var leg_col := Color("3b3328")
	match kind:
		"arjun":
			skin_col = Color("8a5a3b")
			cloth_col = Color("263a4a")
			accent_col = Color("7a2b22")
			leg_col = Color("a08d6a")
		"meera":
			skin_col = Color("9c6a48")
			cloth_col = Color("6d1522")
			accent_col = Color("b8912f")
			leg_col = Color("5a3b30")
		"baba":
			skin_col = Color("7a4f33")
			cloth_col = Color("b26a18")
			accent_col = Color("d8cbb0")
			hair_col = Color("cfc7b6")
		"vikram":
			skin_col = Color("8a5f42")
			cloth_col = Color("4b5236")
			accent_col = Color("2b2b2b")
			leg_col = Color("26231e")
		"chudail", "rakt_chudail":
			skin_col = Color("b9aaa1")
			cloth_col = Color("43070b")
			accent_col = Color("7a0e13")
			hair_col = Color("080506")
			eye_col = Color(1.0, 0.12, 0.05)
			eye_energy = 4.0
			if kind == "rakt_chudail":
				scale_v = 1.22
		"pishach", "pishach_alpha":
			skin_col = Color("5a5f50")
			cloth_col = Color("2a2420")
			accent_col = Color("8a856f")
			hair_col = Color("1a1815")
			eye_col = Color(0.9, 0.3, 0.05)
			eye_energy = 3.0
			hunch = 0.22
			if kind == "pishach_alpha":
				scale_v = 1.55
		"villager":
			skin_col = Color("7b766a")
			cloth_col = Color("8a8477")
			accent_col = Color("5c5348")
			hair_col = Color("2a2622")
			eye_col = Color(0.9, 0.9, 0.8)
			eye_energy = 1.5
		"shadow":
			skin_col = Color("050505")
			cloth_col = Color("080808")
			accent_col = Color("141414")
			hair_col = Color("000000")
			eye_col = Color(1.0, 0.08, 0.04)
			eye_energy = 5.0
		"forest_spirit":
			skin_col = Color(0.25, 0.45, 0.36, 0.72)
			cloth_col = Color(0.08, 0.2, 0.14, 0.68)
			accent_col = Color(0.55, 0.8, 0.6, 0.7)
			hair_col = Color(0.05, 0.12, 0.08, 0.7)
			eye_col = Color(0.4, 1.0, 0.7)
			eye_energy = 3.0
		"haunted_child":
			skin_col = Color("a9a296")
			cloth_col = Color("b9b2a2")
			accent_col = Color("6b6154")
			eye_col = Color(1.0, 0.2, 0.1)
			eye_energy = 3.0
			scale_v = 0.68
		"temple_guardian":
			skin_col = Color("6f6a60")
			cloth_col = Color("4a463f")
			accent_col = Color("8f8a7c")
			hair_col = Color("3a3833")
			eye_col = Color(1.0, 0.55, 0.1)
			eye_energy = 3.5
			scale_v = 1.18
	_skin = _m(skin_col, 0.9)
	_cloth = _m(cloth_col, 0.95)
	_accent = _m(accent_col, 0.9)
	if skin_col.a < 1.0 or cloth_col.a < 1.0:
		for mm in [_skin, _cloth, _accent]:
			mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if kind == "shadow" else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_emissive = _m(eye_col, 0.4, eye_col, eye_energy)
	_hips = Node3D.new()
	_hips.name = "Hips"
	_hips.position = Vector3(0, _base_hip_y, 0)
	_hips.scale = Vector3.ONE * scale_v
	add_child(_hips)

	var pelvis := CapsuleMesh.new()
	pelvis.radius = 0.19
	pelvis.height = 0.32
	_mesh(_hips, pelvis, _cloth, Vector3(0, 0.02, 0))

	_torso = Node3D.new()
	_torso.name = "Torso"
	_torso.position = Vector3(0, 0.16, 0)
	_torso.rotation.x = -hunch
	_hips.add_child(_torso)
	var chest := CapsuleMesh.new()
	chest.radius = 0.215
	chest.height = 0.6
	_mesh(_torso, chest, _cloth, Vector3(0, 0.26, 0))
	var sash := BoxMesh.new()
	sash.size = Vector3(0.36, 0.12, 0.28)
	_mesh(_torso, sash, _accent, Vector3(0, 0.05, 0))

	_head = Node3D.new()
	_head.name = "Head"
	_head.position = Vector3(0, 0.66, 0)
	_torso.add_child(_head)
	var skull := SphereMesh.new()
	skull.radius = 0.16
	skull.height = 0.34
	_mesh(_head, skull, _skin, Vector3(0, 0.08, 0))
	# eyes
	for sx in [-1.0, 1.0]:
		var eye := SphereMesh.new()
		eye.radius = 0.026
		eye.height = 0.05
		_mesh(_head, eye, _emissive, Vector3(sx * 0.06, 0.1, -0.145))
	# hair
	var hair := SphereMesh.new()
	hair.radius = 0.165
	hair.height = 0.22
	_mesh(_head, hair, _m(hair_col, 1.0), Vector3(0, 0.17, 0.01))
	if kind in ["chudail", "rakt_chudail", "meera"]:
		var lh := CylinderMesh.new()
		lh.top_radius = 0.1
		lh.bottom_radius = 0.22
		lh.height = 0.9
		lh.radial_segments = 8
		_mesh(_head, lh, _m(hair_col, 1.0), Vector3(0, -0.28, 0.14))
	if kind == "baba":
		var beard := SphereMesh.new()
		beard.radius = 0.12
		beard.height = 0.24
		_mesh(_head, beard, _accent, Vector3(0, -0.06, -0.1))
	if kind in ["chudail", "rakt_chudail"]:
		var bindi := SphereMesh.new()
		bindi.radius = 0.018
		bindi.height = 0.02
		_mesh(_head, bindi, _m(Color(0.8, 0.05, 0.05), 0.4, Color(0.9, 0.05, 0.02), 3.0), Vector3(0, 0.12, -0.16))

	# arms
	for side in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(side * 0.3, 0.48, 0)
		_torso.add_child(pivot)
		var upper := CapsuleMesh.new()
		upper.radius = 0.075
		upper.height = 0.4
		_mesh(pivot, upper, _skin if kind not in ["villager", "baba"] else _cloth, Vector3(0, -0.16, 0))
		var fore := Node3D.new()
		fore.position = Vector3(0, -0.34, 0)
		pivot.add_child(fore)
		var lower := CapsuleMesh.new()
		lower.radius = 0.062
		lower.height = 0.34
		_mesh(fore, lower, _skin, Vector3(0, -0.14, 0))
		var hand := SphereMesh.new()
		hand.radius = 0.07
		hand.height = 0.11
		_mesh(fore, hand, _skin, Vector3(0, -0.32, 0))
		if kind in ["pishach", "pishach_alpha"]:
			for c in 3:
				var claw := BoxMesh.new()
				claw.size = Vector3(0.016, 0.13, 0.016)
				_mesh(fore, claw, _m(Color(0.8, 0.78, 0.68), 0.5), Vector3((c - 1) * 0.035, -0.4, -0.02), Vector3(-0.2, 0, 0))
		if side < 0:
			_arm_l = pivot
		else:
			_arm_r = pivot
			_fore_r = fore

	# legs
	for side in [-1.0, 1.0]:
		var pivot := Node3D.new()
		pivot.position = Vector3(side * 0.13, -0.08, 0)
		_hips.add_child(pivot)
		var thigh := CapsuleMesh.new()
		thigh.radius = 0.09
		thigh.height = 0.46
		_mesh(pivot, thigh, _m(leg_col, 0.95), Vector3(0, -0.2, 0))
		var knee := Node3D.new()
		knee.position = Vector3(0, -0.42, 0)
		pivot.add_child(knee)
		var shin := CapsuleMesh.new()
		shin.radius = 0.075
		shin.height = 0.42
		_mesh(knee, shin, _m(leg_col, 0.95), Vector3(0, -0.18, 0))
		var foot := BoxMesh.new()
		foot.size = Vector3(0.13, 0.08, 0.26)
		_mesh(knee, foot, _m(Color(0.12, 0.1, 0.08), 0.9), Vector3(0, -0.4, -0.06))
		if side < 0:
			_leg_l = pivot
		else:
			_leg_r = pivot

	# robes / saris
	if kind in ["chudail", "rakt_chudail", "meera", "baba", "villager", "haunted_child"]:
		var robe := CylinderMesh.new()
		robe.top_radius = 0.22
		robe.bottom_radius = 0.46
		robe.height = 1.05
		robe.radial_segments = 10
		robe.cap_top = false
		_mesh(_hips, robe, _cloth, Vector3(0, -0.42, 0))
	if kind == "temple_guardian":
		var skirt := BoxMesh.new()
		skirt.size = Vector3(0.62, 0.8, 0.44)
		_mesh(_hips, skirt, _accent, Vector3(0, -0.35, 0))
		var crown := CylinderMesh.new()
		crown.top_radius = 0.05
		crown.bottom_radius = 0.2
		crown.height = 0.3
		crown.radial_segments = 8
		_mesh(_head, crown, _m(Color(0.72, 0.55, 0.2), 0.4, Color(0.9, 0.6, 0.15), 1.2), Vector3(0, 0.32, 0))
	_build_details(cloth_col, accent_col, hair_col)
	if kind == "rakt_chudail":
		var aura := OmniLight3D.new()
		aura.light_color = Color(0.9, 0.06, 0.03)
		aura.light_energy = 1.8
		aura.omni_range = 7.0
		aura.position = Vector3(0, 1.2, 0)
		add_child(aura)


func _build_details(cloth_col: Color, accent_col: Color, hair_col: Color) -> void:
	if kind in ["arjun", "meera", "baba", "vikram", "chudail", "rakt_chudail"]:
		# neck
		var neck := CylinderMesh.new()
		neck.top_radius = 0.07
		neck.bottom_radius = 0.085
		neck.height = 0.12
		_mesh(_torso, neck, _skin, Vector3(0, 0.62, 0))
		# kurta skirt / sari drape
		var skirt := CylinderMesh.new()
		skirt.top_radius = 0.2
		skirt.bottom_radius = 0.4 if kind in ["meera", "chudail", "rakt_chudail"] else 0.25
		skirt.height = 0.62 if kind not in ["meera", "chudail", "rakt_chudail"] else 0.82
		skirt.radial_segments = 12
		skirt.cap_top = false
		_mesh(_hips, skirt, _cloth, Vector3(0, -0.25, 0))
		# chest panel & collar
		var panel := BoxMesh.new()
		panel.size = Vector3(0.3, 0.42, 0.05)
		_mesh(_torso, panel, _accent, Vector3(0, 0.28, -0.2))
		var collar := BoxMesh.new()
		collar.size = Vector3(0.34, 0.07, 0.24)
		_mesh(_torso, collar, _accent, Vector3(0, 0.56, 0))
		# sash
		var sash := BoxMesh.new()
		sash.size = Vector3(0.07, 0.62, 0.03)
		_mesh(_torso, sash, _accent, Vector3(0, 0.26, -0.235), Vector3(0, 0, 0.6))
		# shoulders
		for sx in [-1.0, 1.0]:
			var sh := SphereMesh.new()
			sh.radius = 0.09
			sh.height = 0.16
			_mesh(_torso, sh, _cloth, Vector3(sx * 0.26, 0.49, 0))
		# face
		var nose := BoxMesh.new()
		nose.size = Vector3(0.045, 0.09, 0.06)
		_mesh(_head, nose, _skin, Vector3(0, 0.04, -0.16))
		var mouth := BoxMesh.new()
		mouth.size = Vector3(0.08, 0.012, 0.02)
		_mesh(_head, mouth, _m(Color(0.25, 0.1, 0.09), 0.8), Vector3(0, -0.045, -0.158))
		for sx in [-1.0, 1.0]:
			var ear := SphereMesh.new()
			ear.radius = 0.035
			ear.height = 0.07
			_mesh(_head, ear, _skin, Vector3(sx * 0.16, 0.07, 0))
			var brow := BoxMesh.new()
			brow.size = Vector3(0.06, 0.012, 0.015)
			_mesh(_head, brow, _m(hair_col, 1.0), Vector3(sx * 0.06, 0.135, -0.145))
		# hair shape depends on character
		if kind == "baba":
			var turban := CylinderMesh.new()
			turban.top_radius = 0.14
			turban.bottom_radius = 0.18
			turban.height = 0.18
			turban.radial_segments = 12
			_mesh(_head, turban, _m(Color(0.85, 0.52, 0.12), 0.9), Vector3(0, 0.24, 0))
		elif kind == "vikram":
			var cap := CylinderMesh.new()
			cap.top_radius = 0.14
			cap.bottom_radius = 0.155
			cap.height = 0.1
			cap.radial_segments = 12
			_mesh(_head, cap, _m(Color(0.16, 0.15, 0.12), 0.9), Vector3(0, 0.245, 0))
			var brim := BoxMesh.new()
			brim.size = Vector3(0.3, 0.025, 0.14)
			_mesh(_head, brim, _m(Color(0.12, 0.11, 0.09), 0.9), Vector3(0, 0.2, -0.13))
		elif kind in ["chudail", "rakt_chudail"]:
			# wild hair mass
			for i in 5:
				var hm := SphereMesh.new()
				hm.radius = 0.12
				hm.height = 0.24
				_mesh(_head, hm, _m(hair_col, 1.0), Vector3(sin(i * 1.7) * 0.14, -0.08 - i * 0.02, 0.12 + cos(i * 1.3) * 0.05))
		elif kind == "meera":
			var bun := SphereMesh.new()
			bun.radius = 0.09
			bun.height = 0.16
			_mesh(_head, bun, _m(hair_col, 1.0), Vector3(0, 0.17, 0.15))
		# feet / dhoti hem
		var hem := CylinderMesh.new()
		hem.top_radius = 0.2
		hem.bottom_radius = 0.26
		hem.height = 0.25
		hem.radial_segments = 10
		hem.cap_top = false
		_mesh(_hips, hem, _accent, Vector3(0, -0.72, 0))
	# angavastram / shoulder cloth
	if kind in ["arjun", "baba"]:
		var scarf := BoxMesh.new()
		scarf.size = Vector3(0.14, 0.52, 0.03)
		_mesh(_torso, scarf, _accent, Vector3(-0.16, 0.18, -0.21), Vector3(0.1, 0, 0.12))
	# sleeves
	if kind in ["arjun", "vikram", "meera"]:
		for side in [-1.0, 1.0]:
			var pivot := _arm_l if side < 0 else _arm_r
			var sleeve := CapsuleMesh.new()
			sleeve.radius = 0.095
			sleeve.height = 0.34
			_mesh(pivot, sleeve, _cloth, Vector3(0, -0.12, 0))
	# trishul/knife are attached by Player via set_weapon()


func set_weapon(weapon_id: String) -> void:
	_weapon_id = weapon_id
	if _glb:
		_set_glb_weapon(weapon_id)
		return
	if _weapon != null and is_instance_valid(_weapon):
		_weapon.queue_free()
		_weapon = null
	if _fore_r == null:
		return
	var root := Node3D.new()
	root.name = "Weapon"
	root.position = Vector3(0, -0.36, 0)
	_fore_r.add_child(root)
	_weapon = root
	var metal := _m(Color(0.55, 0.56, 0.58), 0.3, Color(0, 0, 0), 0.0)
	metal.metallic = 0.9
	if weapon_id == "trishul":
		var shaft := CylinderMesh.new()
		shaft.top_radius = 0.028
		shaft.bottom_radius = 0.034
		shaft.height = 1.7
		_mesh(root, shaft, _m(Color(0.28, 0.2, 0.12), 0.8), Vector3(0, 0.45, 0))
		var bar := BoxMesh.new()
		bar.size = Vector3(0.52, 0.05, 0.05)
		_mesh(root, bar, _m(Color(0.78, 0.6, 0.2), 0.35), Vector3(0, 1.32, 0))
		for sx in [-1.0, 0.0, 1.0]:
			var prong := CylinderMesh.new()
			prong.top_radius = 0.0
			prong.bottom_radius = 0.03
			prong.height = 0.52 if sx == 0.0 else 0.4
			prong.radial_segments = 8
			_mesh(root, prong, _m(Color(0.85, 0.65, 0.22), 0.3), Vector3(sx * 0.24, 1.55, 0))
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.7, 0.25)
		glow.light_energy = 0.45
		glow.omni_range = 2.2
		glow.position.y = 1.4
		root.add_child(glow)
	else:
		var handle := BoxMesh.new()
		handle.size = Vector3(0.045, 0.22, 0.05)
		_mesh(root, handle, _m(Color(0.2, 0.13, 0.08), 0.9), Vector3(0, 0.05, 0))
		var blade := BoxMesh.new()
		blade.size = Vector3(0.035, 0.42, 0.012)
		_mesh(root, blade, metal, Vector3(0, 0.34, -0.02))
		var guard := BoxMesh.new()
		guard.size = Vector3(0.12, 0.02, 0.04)
		_mesh(root, guard, _m(Color(0.6, 0.45, 0.18), 0.4), Vector3(0, 0.17, 0))


func _set_glb_weapon(weapon_id: String) -> void:
	if _weapon != null and is_instance_valid(_weapon):
		_weapon.queue_free()
		_weapon = null
	if _weapon_bone == null:
		return
	var root := Node3D.new()
	root.name = "Weapon"
	root.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	_weapon_bone.add_child(root)
	_weapon = root
	var metal := _m(Color(0.62, 0.64, 0.66), 0.25)
	metal.metallic = 0.85
	if weapon_id == "trishul":
		var shaft := CylinderMesh.new()
		shaft.top_radius = 0.022
		shaft.bottom_radius = 0.028
		shaft.height = 1.5
		_mesh(root, shaft, _m(Color(0.3, 0.2, 0.1), 0.8), Vector3(0, 0.55, 0))
		var bar := BoxMesh.new()
		bar.size = Vector3(0.42, 0.04, 0.04)
		_mesh(root, bar, _m(Color(0.8, 0.62, 0.2), 0.3), Vector3(0, 1.24, 0))
		for sx in [-1.0, 0.0, 1.0]:
			var prong := CylinderMesh.new()
			prong.top_radius = 0.0
			prong.bottom_radius = 0.026
			prong.height = 0.46 if sx == 0.0 else 0.34
			prong.radial_segments = 8
			_mesh(root, prong, _m(Color(0.86, 0.66, 0.22), 0.25), Vector3(sx * 0.19, 1.45, 0))
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.7, 0.25)
		glow.light_energy = 0.45
		glow.omni_range = 2.2
		glow.position.y = 1.3
		root.add_child(glow)
	else:
		var handle := BoxMesh.new()
		handle.size = Vector3(0.035, 0.18, 0.04)
		_mesh(root, handle, _m(Color(0.22, 0.13, 0.07), 0.9), Vector3(0, 0.02, 0))
		var blade := BoxMesh.new()
		blade.size = Vector3(0.028, 0.34, 0.01)
		_mesh(root, blade, metal, Vector3(0, 0.27, 0))
		var guard := BoxMesh.new()
		guard.size = Vector3(0.1, 0.018, 0.035)
		_mesh(root, guard, _m(Color(0.6, 0.45, 0.18), 0.4), Vector3(0, 0.12, 0))


func _process(delta: float) -> void:
	if _glb:
		_process_glb(delta)
		return
	if dead:
		return
	_breath += delta
	var swing := sin(phase) * (0.1 + move_ratio * 0.75)
	if sprinting:
		swing *= 1.25
	if _leg_l and _leg_r:
		_leg_l.rotation.x = swing
		_leg_r.rotation.x = -swing
	if _arm_l and _arm_r:
		_arm_l.rotation.x = -swing * 0.65
		_arm_r.rotation.x = swing * 0.65
	if _hips:
		var crouch_off := 0.28 if crouched else 0.0
		var bob: float = abs(sin(phase)) * 0.035 * move_ratio
		_hips.position.y = _base_hip_y - crouch_off + bob
		_hips.position.y += sin(_breath * 1.6) * 0.004
	if _torso:
		_torso.rotation.x = -0.22 if crouched else 0.0
		_torso.rotation.z = sin(phase) * 0.03 * move_ratio
	if _head:
		_head.rotation.y = sin(_breath * 0.4) * 0.08 * (1.0 - move_ratio)


func _process_glb(delta: float) -> void:
	_breath += delta
	if dead:
		return
	if _action_time > 0.0:
		_action_time -= delta
		if _action_time <= 0.0:
			_anim_state = ""
			if _ap != null:
				_ap.speed_scale = 1.0
			_animation_locomotion()
	if _aura_light != null:
		_aura_light.light_energy = 1.15 + sin(_breath * 2.7) * 0.25
	if _float_mode and _model != null:
		_model.position.y = 0.12 + sin(_breath * 1.9) * 0.08


func _animation_locomotion() -> void:
	if _ap == null:
		return
	if HERO_MODELS.has(kind):
		var clip := "Idle"
		if crouched:
			clip = "Crouch_Fwd" if _speed > 0.15 else "Crouch_Idle"
		elif _speed > 0.15:
			if sprinting:
				clip = "Sprint"
			elif _speed > 3.7:
				clip = "Jog_Fwd"
			else:
				clip = "Walk"
		if clip != _anim_state:
			_play_clip(clip, 0.24)
		var ref := 1.0
		match clip:
			"Walk": ref = 1.5
			"Jog_Fwd": ref = 4.6
			"Sprint": ref = 6.4
			"Crouch_Fwd": ref = 1.4
		if clip in ["Walk", "Jog_Fwd", "Sprint", "Crouch_Fwd"]:
			_ap.speed_scale = clampf(_speed / ref, 0.7, 1.35)
		else:
			_ap.speed_scale = 1.0
	else:
		if _speed < 0.2:
			_select_enemy_animation("idle")
		elif sprinting or _speed > 3.2:
			_select_enemy_animation("run")
		else:
			_select_enemy_animation("walk")


func set_locomotion(speed: float, max_speed: float, p_sprint: bool, p_crouch: bool) -> void:
	move_ratio = clampf(speed / maxf(max_speed, 0.1), 0.0, 1.4)
	sprinting = p_sprint
	crouched = p_crouch
	_speed = speed
	phase += get_process_delta_time() * (2.0 + move_ratio * 9.0)
	if _glb:
		if not dead and _action_time <= 0.0:
			_animation_locomotion()


func play_attack() -> void:
	if dead:
		return
	if _glb:
		if _action_time > 0.0 or _ap == null:
			return
		var clip := ""
		if HERO_MODELS.has(kind):
			if _weapon_id == "trishul":
				clip = "Sword_Attack"
			elif kind in ["chudail", "rakt_chudail"]:
				clip = "Spell_Simple_Shoot"
			else:
				clip = "Punch_Cross"
		else:
			_select_enemy_animation("attack", true)
			clip = _anim_state
		if clip.is_empty() or not _ap.has_animation(clip):
			return
		_ap.speed_scale = 1.0
		_play_clip(clip, 0.12)
		_action_time = maxf(0.35, _ap.get_animation(clip).length - 0.12)
		return
	if _attack_tw and _attack_tw.is_valid():
		_attack_tw.kill()
	if _arm_r == null:
		return
	_attack_tw = create_tween()
	_attack_tw.tween_property(_arm_r, "rotation:x", -2.3, 0.09)
	_attack_tw.tween_property(_arm_r, "rotation:x", 0.5, 0.08)
	_attack_tw.tween_property(_arm_r, "rotation:x", 0.0, 0.22)
	if _torso:
		var tw2 := create_tween()
		tw2.tween_property(_torso, "rotation:y", 0.4, 0.09)
		tw2.tween_property(_torso, "rotation:y", 0.0, 0.3)


func play_hit() -> void:
	if dead:
		return
	if _glb:
		if HERO_MODELS.has(kind):
			_play_clip("Hit_Chest", 0.06)
			_action_time = 0.28
		else:
			_select_enemy_animation("hit", true)
			_action_time = 0.3
		return
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector3(1.06, 0.94, 1.06), 0.06)
	tw.tween_property(self, "scale", Vector3.ONE, 0.14)


func play_death() -> void:
	if dead:
		return
	dead = true
	if _attack_tw and _attack_tw.is_valid():
		_attack_tw.kill()
	if _glb:
		_action_time = 999.0
		if HERO_MODELS.has(kind):
			_play_clip("Death01", 0.1)
			_action_time = 999.0
		else:
			_select_enemy_animation("death", true)
		if _aura_light != null:
			var lt := create_tween()
			lt.tween_property(_aura_light, "light_energy", 0.0, 1.2)
		if kind in ["shadow", "forest_spirit", "chudail", "rakt_chudail"]:
			var tw := create_tween()
			tw.tween_interval(1.6)
			tw.tween_property(self, "scale", Vector3(0.02, 0.02, 0.02), 0.8)
		return
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "rotation:z", 1.5, 0.7).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(self, "position:y", -0.55, 0.9)
	if kind in ["shadow", "forest_spirit"]:
		tw.tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.8)


func play_float(reset: bool = false) -> void:
	if _glb:
		_float_mode = not reset and not dead
		return
	# Used by spirits/chudail: gentle hover offset.
	if reset:
		position.y = 0.0
	elif not dead:
		position.y = 0.12 + sin(_breath * 1.9) * 0.08
