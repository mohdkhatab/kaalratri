class_name WorldNPC
extends Node3D
## Interactive story character with a procedural rig and subtitle line.

var npc_id := "meera"
var display := "Meera"
var line_hi := ""
var line_en := ""
var talked := false
var rig: CharacterRig
var _player: Player
var _t := 0.0


func setup(p_id: String, pos: Vector3, p_hi: String = "", p_en: String = "") -> void:
	npc_id = p_id
	position = pos
	line_hi = p_hi
	line_en = p_en
	match npc_id:
		"meera": display = "Meera"
		"baba": display = "Baba Rudranath"
		"vikram": display = "Inspector Vikram"
		_: display = npc_id.capitalize()


func _ready() -> void:
	add_to_group("interactable")
	rig = CharacterRig.create(npc_id)
	add_child(rig)
	var marker := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.09
	mesh.height = 0.18
	mesh.radial_segments = 4
	mesh.rings = 2
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.75, 0.3)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.65, 0.22)
	mat.emission_energy_multiplier = 3.0
	marker.mesh = mesh
	marker.material_override = mat
	marker.position.y = 2.15
	marker.name = "Marker"
	add_child(marker)


func _process(delta: float) -> void:
	_t += delta
	if rig != null:
		rig.set_locomotion(0.0, 1.0, false, false)
	var marker := get_node_or_null("Marker") as Node3D
	if marker:
		marker.position.y = 2.15 + sin(_t * 2.0) * 0.06
		marker.rotation.y += delta * 2.0
	if _player != null and is_instance_valid(_player):
		var d := _player.global_position - global_position
		d.y = 0
		if d.length() < 6.0:
			rotation.y = lerp_angle(rotation.y, atan2(-d.x, -d.z), delta * 3.0)


func can_interact(_p: Player) -> bool:
	return true


func get_prompt() -> String:
	return "Talk to " + display


func interact(p: Player) -> void:
	_player = p
	if not talked:
		talked = true
		GameState.set_flag("talked_" + npc_id, true)
		GameState.npc_talked.emit(npc_id)
	# Dialogue can repeat; mission progress only counts once.
	if not line_en.is_empty():
		GameState.subtitle_requested.emit(display.to_upper(), line_hi, line_en)
		if GameState.settings.get("voice_over", true):
			AudioManager.play_voice("npc_" + npc_id)
	AudioManager.play_sfx("dialogue", -14.0)
