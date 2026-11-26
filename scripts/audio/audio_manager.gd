extends Node
## Audio direction: 4 mix buses, crossfaded music, ambience beds, pooled 3D SFX,
## heartbeat / chase intensity, and UI feedback. Missing assets fail soft.

const MUSIC_DIR := "res://assets/audio/music/"
const SFX_DIR := "res://assets/audio/sfx/"
const VOICE_DIR := "res://assets/audio/voice/"

var _cache: Dictionary = {}
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _music_active: AudioStreamPlayer
var _ambience: AudioStreamPlayer
var _stingers: Array[AudioStreamPlayer] = []
var _sfx_2d: Array[AudioStreamPlayer] = []
var _sfx_3d: Array[AudioStreamPlayer3D] = []
var _heartbeat: AudioStreamPlayer
var _heartbeat_level := 0.0
var _current_music := ""
var _rng := RandomNumberGenerator.new()
var _last_step_ms := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_build_buses()
	_music_a = _make_player("Music")
	_music_b = _make_player("Music")
	_music_active = _music_a
	_ambience = _make_player("Environment")
	_heartbeat = _make_player("SFX")
	for i in 10:
		_stingers.append(_make_player("SFX"))
	for i in 10:
		_sfx_2d.append(_make_player("SFX"))
	for i in 14:
		var p := AudioStreamPlayer3D.new()
		p.bus = "SFX"
		p.max_distance = 45.0
		p.unit_size = 6.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p)
		_sfx_3d.append(p)
	apply_volumes(GameState.settings if is_instance_valid(GameState) else {})


func _build_buses() -> void:
	for bus_name in ["Music", "SFX", "Voice", "Environment"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


func _make_player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func apply_volumes(s: Dictionary) -> void:
	_set_bus("Master", float(s.get("master", 0.9)))
	_set_bus("Music", float(s.get("music", 0.8)))
	_set_bus("SFX", float(s.get("sfx", 0.9)))
	_set_bus("Voice", float(s.get("voice", 1.0)))
	_set_bus("Environment", float(s.get("environment", 0.8)))


func _set_bus(name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, linear <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(linear, 0.001, 1.0)))


# ------------------------------------------------------------------- music
func play_music(track: String, fade: float = 2.0) -> void:
	if track == _current_music and _music_active.playing:
		return
	_current_music = track
	var stream := _load_stream(MUSIC_DIR + track)
	var incoming := _music_b if _music_active == _music_a else _music_a
	incoming.stream = stream
	incoming.volume_db = -40.0
	incoming.play()
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(incoming, "volume_db", 0.0, fade)
	tween.tween_property(_music_active, "volume_db", -40.0, fade)
	await get_tree().create_timer(fade).timeout
	_music_active.stop()
	_music_active = incoming


func stop_music(fade: float = 2.0) -> void:
	_current_music = ""
	if not _music_active.playing:
		return
	var tween := create_tween()
	tween.tween_property(_music_active, "volume_db", -40.0, fade)
	await get_tree().create_timer(fade).timeout
	_music_active.stop()


func play_ambience(track: String, fade: float = 3.0) -> void:
	if track.is_empty():
		stop_ambience(fade)
		return
	var stream := _load_stream(SFX_DIR + track)
	if stream == null:
		return
	_ambience.stream = stream
	_ambience.volume_db = -40.0
	_ambience.play()
	create_tween().tween_property(_ambience, "volume_db", -4.0, fade)


func stop_ambience(fade: float = 2.0) -> void:
	if not _ambience.playing:
		return
	var tween := create_tween()
	tween.tween_property(_ambience, "volume_db", -40.0, fade)
	await get_tree().create_timer(fade).timeout
	_ambience.stop()


# --------------------------------------------------------------------- sfx
func play_sfx(sfx: String, volume_db: float = 0.0, pitch: float = 1.0, bus: String = "SFX") -> void:
	var stream := _load_stream(SFX_DIR + sfx)
	if stream == null:
		return
	var p := _free_2d()
	p.stream = stream
	p.bus = bus
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()


func play_voice(file: String) -> void:
	if not GameState.settings.get("voice_over", true):
		return
	var stream := _load_stream(VOICE_DIR + file)
	if stream == null:
		return
	var p := _free_2d()
	p.stream = stream
	p.bus = "Voice"
	p.volume_db = 0.0
	p.play()


func play_3d(sfx: String, global_pos: Vector3, volume_db: float = 0.0, pitch: float = 1.0, max_dist: float = 45.0) -> void:
	var stream := _load_stream(SFX_DIR + sfx)
	if stream == null:
		return
	var host := get_tree().current_scene
	if host == null:
		return
	var live := get_tree().get_nodes_in_group("sfx3d")
	if live.size() >= 24:
		(live[0] as Node).queue_free()
	var p := AudioStreamPlayer3D.new()
	p.add_to_group("sfx3d")
	p.stream = stream
	p.bus = "SFX"
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.max_distance = max_dist
	p.unit_size = 5.0
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	host.add_child(p)
	p.global_position = global_pos
	p.finished.connect(p.queue_free)
	p.play()


func footstep(surface: String = "dirt", sprinting: bool = false) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_step_ms < 210:
		return
	_last_step_ms = now
	var idx := _rng.randi_range(1, 4)
	var path := "footstep_%s_%d" % [surface, idx]
	if not _has_sfx(path):
		path = "footstep_dirt_%d" % idx
	if not _has_sfx(path):
		path = "footstep_1"
	play_sfx(path, -9.0 if not sprinting else -5.0, _rng.randf_range(0.92, 1.08))


func ui_click() -> void:
	play_sfx("ui_click", -8.0)
	if GameState.settings.get("vibration", true) and OS.has_feature("mobile"):
		Input.vibrate_handheld(12)


func ui_back() -> void:
	play_sfx("ui_back", -9.0)
	if GameState.settings.get("vibration", true) and OS.has_feature("mobile"):
		Input.vibrate_handheld(10)


func set_heartbeat(level: float) -> void:
	_heartbeat_level = clampf(level, 0.0, 1.0)
	if _heartbeat_level <= 0.01:
		if _heartbeat.playing:
			_heartbeat.stop()
		return
	if not _heartbeat.playing:
		var stream := _load_stream(SFX_DIR + "heartbeat")
		if stream == null:
			return
		_heartbeat.stream = stream
		_heartbeat.volume_db = -18.0
		_heartbeat.play()
	_heartbeat.volume_db = lerpf(-26.0, -4.0, _heartbeat_level)
	_heartbeat.pitch_scale = lerpf(0.9, 1.45, _heartbeat_level)


func stinger(sfx: String, volume_db: float = -2.0) -> void:
	for p in _stingers:
		if not p.playing:
			var stream := _load_stream(SFX_DIR + sfx)
			if stream == null:
				return
			p.stream = stream
			p.volume_db = volume_db
			p.play()
			return


# ------------------------------------------------------------------ helpers
func _load_stream(base_path: String) -> AudioStream:
	if _cache.has(base_path):
		return _cache[base_path]
	for ext in [".ogg", ".wav", ".mp3"]:
		if ResourceLoader.exists(base_path + ext):
			var s := load(base_path + ext)
			if s is AudioStream:
				if s is AudioStreamOggVorbis:
					var ogg := s as AudioStreamOggVorbis
					ogg.loop = base_path.contains("/music/") or base_path.ends_with("_loop")
				elif s is AudioStreamWAV:
					var wav := s as AudioStreamWAV
					if base_path.ends_with("_loop"):
						wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
						wav.loop_begin = 0
						wav.loop_end = int(wav.get_length() * wav.mix_rate)
				_cache[base_path] = s
				return s
	_cache[base_path] = null
	return null


func _has_sfx(name: String) -> bool:
	return _load_stream(SFX_DIR + name) != null


func _free_2d() -> AudioStreamPlayer:
	for p in _sfx_2d:
		if not p.playing:
			return p
	return _sfx_2d[0]


func bus_peak(name: String) -> float:
	var idx := AudioServer.get_bus_index(name)
	if idx < 0:
		return 0.0
	return AudioServer.get_bus_peak_volume_left_db(idx, 0)


func current_music() -> String:
	return _current_music
