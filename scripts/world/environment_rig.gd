class_name EnvironmentRig
extends Node3D
## Weather, sky, fog, shadows, rain, lightning, day/night and adaptive resolution.

var chapter: Dictionary = {}
var level_id := "village"
var env: Environment
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var rain: CPUParticles3D
var fireflies: CPUParticles3D
var dust: CPUParticles3D
var preset := 1
var time := 0.8
var _thunder_t := 6.0
var _cycle_t := 0.0
var _update_t := 0.0
var _base_density := 0.02
var _storm := false
var _rain_enabled := false
var _night := false
var _adaptive_t := 0.0
var _low_fps_frames := 0
var _high_fps_frames := 0
var camera: Camera3D


func build(p_chapter: Dictionary, p_level: String) -> void:
	chapter = p_chapter
	level_id = p_level
	preset = GameState.graphics_preset()
	time = float(chapter.get("time", 0.8))
	var weather := String(chapter.get("weather", "none"))
	_storm = weather == "storm"
	_rain_enabled = weather in ["rain", "storm"] and level_id != "mahal"
	_build_environment(weather)
	_build_light()
	if _rain_enabled:
		_build_rain()
	if level_id in ["forest", "village", "ghat", "finale"]:
		_build_fireflies()
	if level_id == "mahal":
		_build_dust()
	if level_id not in ["tunnels", "mahal"]:
		_build_sky_details()
	_apply_viewport_scale()


func _build_environment(weather: String) -> void:
	world_env = WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.01, 0.012, 0.026)
	sky.sky_horizon_color = Color(0.12, 0.075, 0.055)
	sky.ground_horizon_color = Color(0.1, 0.065, 0.05)
	sky.ground_bottom_color = Color(0.01, 0.008, 0.007)
	sky.sky_curve = 0.13
	sky.sun_angle_max = 0.0
	sky.energy_multiplier = 0.4
	var sky_res := Sky.new()
	sky_res.sky_material = sky
	env.sky = sky_res
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.28, 0.33, 0.46)
	env.ambient_light_energy = 0.6
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.15
	env.fog_enabled = true
	env.fog_light_color = _fog_color()
	env.fog_density = 0.018
	env.fog_sky_affect = 0.5
	env.fog_aerial_perspective = 0.3
	env.glow_enabled = preset >= 1
	env.glow_intensity = 0.55
	env.glow_bloom = 0.1
	env.glow_hdr_threshold = 1.1
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 0.95
	if level_id == "tunnels":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.005, 0.005, 0.006)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.05, 0.05, 0.06)
		env.ambient_light_energy = 0.35
		env.fog_density = 0.05
		env.fog_light_color = Color(0.02, 0.02, 0.02)
		env.glow_enabled = false
	elif level_id == "mahal":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.008, 0.007, 0.006)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.27, 0.29, 0.34)
		env.ambient_light_energy = 0.42
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		env.fog_enabled = true
		env.fog_light_color = Color(0.08, 0.055, 0.04)
		env.fog_density = 0.009
		env.glow_enabled = preset >= 1
		env.glow_intensity = 0.7
		env.glow_bloom = 0.18
		env.glow_hdr_threshold = 0.9
		env.adjustment_enabled = true
		env.adjustment_contrast = 1.1
		env.adjustment_saturation = 1.05
	world_env.environment = env
	add_child(world_env)
	_update_sky()


func _fog_color() -> Color:
	match level_id:
		"village": return Color(0.16, 0.12, 0.09)
		"haveli": return Color(0.08, 0.09, 0.12)
		"mahal": return Color(0.08, 0.055, 0.04)
		"temple": return Color(0.18, 0.14, 0.1)
		"forest": return Color(0.07, 0.1, 0.08)
		"ghat": return Color(0.1, 0.1, 0.11)
		"school": return Color(0.07, 0.08, 0.11)
		"shrine": return Color(0.09, 0.09, 0.12)
		"finale": return Color(0.14, 0.06, 0.05)
		_: return Color(0.05, 0.05, 0.05)


func _build_light() -> void:
	sun = DirectionalLight3D.new()
	sun.name = "MoonSun"
	sun.shadow_enabled = preset >= 1
	sun.directional_shadow_max_distance = 55.0 if preset < 3 else 90.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if preset < 3 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.shadow_bias = 0.06
	add_child(sun)
	_update_sky()


func _update_sky() -> void:
	if env == null:
		return
	var daylight := clampf(1.0 - abs(time - 0.25) * 1.3, 0.0, 1.0)
	_night = daylight < 0.2
	var sun_color := Color(1.0, 0.55, 0.28).lerp(Color(0.62, 0.72, 1.0), 1.0 - daylight)
	var energy := 0.25 + daylight * 1.25
	if sun == null:
		return
	if level_id in ["tunnels", "mahal"]:
		sun.visible = false
	else:
		sun.visible = true
		sun.light_color = sun_color if not _night else Color(0.5, 0.62, 0.95)
		sun.light_energy = energy if not _night else 0.62
		sun.rotation_degrees = Vector3(-24.0 - daylight * 42.0, 145.0 + time * 60.0, 0.0)
	if env != null:
		if level_id == "mahal":
			env.ambient_light_energy = 0.42
			env.ambient_light_color = Color(0.27, 0.29, 0.34)
			env.tonemap_exposure = 1.0
			env.tonemap_white = 2.2
			env.fog_density = 0.006 if preset >= 2 else 0.009
			env.fog_light_color = _fog_color()
		else:
			env.tonemap_white = 1.0
			env.ambient_light_energy = 0.5 + daylight * 0.5
			env.ambient_light_color = Color(0.24, 0.29, 0.42).lerp(Color(0.55, 0.6, 0.7), daylight)
			env.tonemap_exposure = 1.15 + daylight * 0.25
			var base := 0.034 if preset == 0 else (0.022 if preset == 1 else (0.016 if preset == 2 else 0.012))
			if _rain_enabled:
				base *= 1.35
			if level_id in ["village", "finale"]:
				base *= 1.0
			env.fog_density = base
			env.fog_light_color = _fog_color().lerp(Color(0.03, 0.035, 0.06), 1.0 - daylight)
			if _storm:
				env.fog_density *= 1.25
	# rain intensity by preset
	if rain != null:
		rain.amount = [90, 180, 300, 420][clampi(preset, 0, 3)]


func _build_rain() -> void:
	rain = CPUParticles3D.new()
	rain.name = "Rain"
	rain.amount = [90, 180, 300, 420][clampi(preset, 0, 3)]
	rain.lifetime = 1.1
	rain.preprocess = 1.0
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(30, 1, 30)
	rain.direction = Vector3(0.15, -1, 0)
	rain.spread = 3.0
	rain.initial_velocity_min = 17.0
	rain.initial_velocity_max = 24.0
	rain.gravity = Vector3(0, -3, 0)
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.016, 0.5)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.55, 0.62, 0.72, 0.25)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mesh.material = mat
	rain.mesh = mesh
	add_child(rain)


func _dot_texture() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var d := Vector2(x - 15.5, y - 15.5).length() / 15.5
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)


func _build_sky_details() -> void:
	# moon disc
	var moon := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 3.6
	m.height = 7.2
	m.radial_segments = 20
	m.rings = 10
	moon.mesh = m
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.95, 0.96, 1.0)
	mat.emission_enabled = true
	mat.emission = Color(0.8, 0.86, 1.0)
	mat.emission_energy_multiplier = 4.5
	mat.disable_fog = true
	moon.material_override = mat
	moon.position = Vector3(58, 66, -118)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)
	# stars
	var stars := CPUParticles3D.new()
	stars.amount = 140
	stars.lifetime = 900.0
	stars.preprocess = 0.0
	stars.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	stars.emission_box_extents = Vector3(160, 60, 160)
	stars.position = Vector3(0, 75, 0)
	stars.direction = Vector3(0, 1, 0)
	stars.spread = 180.0
	stars.initial_velocity_min = 0.0
	stars.initial_velocity_max = 0.0
	stars.gravity = Vector3.ZERO
	stars.scale_amount_min = 0.5
	stars.scale_amount_max = 1.4
	var q := QuadMesh.new()
	q.size = Vector2(0.55, 0.55)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smat.albedo_color = Color(0.8, 0.85, 1.0, 0.75)
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.emission_enabled = true
	smat.emission = Color(0.75, 0.82, 1.0)
	smat.emission_energy_multiplier = 1.4
	q.material = smat
	stars.mesh = q
	add_child(stars)


func _build_dust() -> void:
	dust = CPUParticles3D.new()
	dust.name = "Dust"
	dust.amount = [30, 60, 100, 150][clampi(preset, 0, 3)]
	dust.lifetime = 11.0
	dust.preprocess = 4.0
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(9, 2.6, 9)
	dust.direction = Vector3(0.1, 1, 0)
	dust.spread = 65.0
	dust.initial_velocity_min = 0.03
	dust.initial_velocity_max = 0.22
	dust.gravity = Vector3(0, -0.015, 0)
	dust.scale_amount_min = 0.3
	dust.scale_amount_max = 0.8
	var q := QuadMesh.new()
	q.size = Vector2(0.035, 0.035)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.85, 0.6, 0.5)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.72, 0.38)
	m.emission_energy_multiplier = 1.6
	m.disable_fog = false
	q.material = m
	dust.mesh = q
	add_child(dust)


func _build_fireflies() -> void:
	fireflies = CPUParticles3D.new()
	fireflies.amount = 48
	fireflies.lifetime = 8.0
	fireflies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fireflies.emission_box_extents = Vector3(26, 3, 26)
	fireflies.position = Vector3(0, 2.5, 0)
	fireflies.direction = Vector3(0, 1, 0)
	fireflies.spread = 180.0
	fireflies.initial_velocity_min = 0.05
	fireflies.initial_velocity_max = 0.4
	fireflies.gravity = Vector3(0, 0.02, 0)
	fireflies.scale_amount_min = 0.5
	fireflies.scale_amount_max = 1.0
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.07, 0.07)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1.0, 0.7, 0.28, 0.85)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.55, 0.16)
	mat.emission_energy_multiplier = 4.0
	mesh.material = mat
	fireflies.mesh = mesh
	add_child(fireflies)


func setup_camera(cam: Camera3D) -> void:
	camera = cam


func _process(delta: float) -> void:
	if _rain_enabled:
		_thunder_t -= delta
		if _thunder_t <= 0.0 and _storm:
			_thunder_t = randf_range(9.0, 22.0)
			_lightning()
	if rain != null and camera != null:
		rain.global_position = camera.global_position + Vector3(0, 10, 0)
	if fireflies != null and camera != null:
		fireflies.global_position = Vector3(camera.global_position.x, 2.4, camera.global_position.z)
	if dust != null and camera != null:
		dust.global_position = camera.global_position + Vector3(0, 1.5, -3.0)
	# day/night cycle for surface locations
	if level_id in ["village", "forest"] and chapter.get("cycle", true):
		_cycle_t += delta
		if _cycle_t > 1.0:
			_cycle_t = 0.0
			time = fmod(time + 0.0012, 1.0)
			_update_sky()
	_update_t += delta
	if _update_t > 2.5:
		_update_t = 0.0
		_adaptive_update()


func _lightning() -> void:
	if sun == null:
		return
	var base := sun.light_energy
	var tw := create_tween()
	tw.tween_property(sun, "light_energy", 5.0, 0.05)
	tw.tween_property(sun, "light_energy", base, 0.12)
	tw.tween_interval(0.08)
	tw.tween_property(sun, "light_energy", 3.2, 0.05)
	tw.tween_property(sun, "light_energy", base, 0.5)
	AudioManager.play_sfx("thunder_%d" % randi_range(1, 2), -3.0, randf_range(0.8, 1.0))


func _apply_viewport_scale() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	var scale := float(GameState.settings.get("render_scale", 0.85))
	if preset == 0:
		scale = minf(scale, 0.7)
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = scale


func _adaptive_update() -> void:
	if not bool(GameState.settings.get("adaptive_quality", true)):
		return
	if OS.has_feature("editor"):
		return
	var vp := get_viewport()
	if vp == null:
		return
	var fps := Engine.get_frames_per_second()
	var current := vp.scaling_3d_scale
	var target := float(GameState.settings.get("render_scale", 0.85))
	if fps < 27:
		_low_fps_frames += 1
		_high_fps_frames = 0
	else:
		_low_fps_frames = 0
	if fps > 55:
		_high_fps_frames += 1
	else:
		_high_fps_frames = 0
	if _low_fps_frames >= 2 and current > 0.55:
		vp.scaling_3d_scale = maxf(0.55, current - 0.08)
		_low_fps_frames = 0
	elif _high_fps_frames >= 3 and current < target:
		vp.scaling_3d_scale = minf(target, current + 0.04)
		_high_fps_frames = 0
