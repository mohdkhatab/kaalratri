class_name MatLib
extends RefCounted
## PBR material library built on ambientCG CC0 texture sets.
## Every texture is optional: the material falls back to a tuned flat colour so the
## game still renders correctly if an asset is missing.

const TEX := "res://assets/textures/"

const SURFACES := {
	"dirt": {"tex": "Ground037", "uv": 8.0, "rough": 1.0, "tint": Color(0.62, 0.55, 0.45)},
	"mud": {"tex": "Ground054", "uv": 7.0, "rough": 1.0, "tint": Color(0.55, 0.5, 0.42)},
	"grass": {"tex": "Ground037", "uv": 16.0, "rough": 1.0, "tint": Color(0.27, 0.36, 0.2)},
	"stone": {"tex": "PavingStones070", "uv": 4.0, "rough": 0.95, "tint": Color(0.62, 0.6, 0.55)},
	"paving": {"tex": "PavingStones070", "uv": 3.0, "rough": 0.9, "tint": Color(0.6, 0.57, 0.52)},
	"rock": {"tex": "Rock030", "uv": 3.0, "rough": 1.0, "tint": Color(0.55, 0.53, 0.5)},
	"brick": {"tex": "Bricks023", "uv": 3.0, "rough": 0.95, "tint": Color(0.72, 0.55, 0.44)},
	"brick_dark": {"tex": "Bricks023", "uv": 3.0, "rough": 0.95, "tint": Color(0.42, 0.32, 0.27)},
	"plaster": {"tex": "Plaster001", "uv": 3.0, "rough": 1.0, "tint": Color(0.62, 0.57, 0.48)},
	"plaster_old": {"tex": "Plaster001", "uv": 3.0, "rough": 1.0, "tint": Color(0.52, 0.48, 0.4)},
	"wood": {"tex": "Wood066", "uv": 3.0, "rough": 0.85, "tint": Color(0.5, 0.38, 0.28)},
	"wood_dark": {"tex": "Wood066", "uv": 3.0, "rough": 0.9, "tint": Color(0.3, 0.23, 0.17)},
	"bark": {"tex": "Bark012", "uv": 3.0, "rough": 1.0, "tint": Color(0.42, 0.36, 0.3)},
	"roof": {"tex": "Bricks023", "uv": 5.0, "rough": 0.9, "tint": Color(0.38, 0.26, 0.22)},
	"concrete": {"tex": "Concrete034", "uv": 4.0, "rough": 0.95, "tint": Color(0.55, 0.54, 0.52)},
	"cloth": {"tex": "Fabric030", "uv": 4.0, "rough": 1.0, "tint": Color(0.55, 0.5, 0.42)},
}

static var _tex_cache: Dictionary = {}


static func surface(kind: String, tint: Color = Color.TRANSPARENT, uv_scale: float = 1.0) -> StandardMaterial3D:
	var def: Dictionary = SURFACES.get(kind, {})
	var m := StandardMaterial3D.new()
	var base_tint := tint if tint.a > 0.0 else Color(def.get("tint", Color(0.6, 0.58, 0.5)))
	m.albedo_color = base_tint
	m.roughness = float(def.get("rough", 0.9))
	m.metallic_specular = 0.35
	var tex_base := String(def.get("tex", ""))
	if not tex_base.is_empty():
		var albedo := _tex(tex_base + "_Color")
		if albedo != null:
			m.albedo_texture = albedo
			m.albedo_color = base_tint
			var uv := float(def.get("uv", 3.0)) * uv_scale
			m.uv1_scale = Vector3(uv, uv, uv)
			var nrm := _tex(tex_base + "_NormalGL")
			if nrm != null:
				m.normal_enabled = true
				m.normal_texture = nrm
				m.normal_scale = 0.65
				m.uv1_scale = Vector3(uv, uv, uv)
			var rough := _tex(tex_base + "_Roughness")
			if rough != null:
				m.roughness_texture = rough
				m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			var ao := _tex(tex_base + "_AmbientOcclusion")
			if ao != null:
				m.ao_enabled = true
				m.ao_texture = ao
				m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
				m.ao_light_affect = 0.25
	return m


static func _tex(name: String) -> Texture2D:
	if _tex_cache.has(name):
		return _tex_cache[name]
	var path := TEX + name + ".jpg"
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		_tex_cache[name] = t
		return t
	_tex_cache[name] = null
	return null


static func flat(color: Color, rough: float = 0.85, metal: float = 0.0, emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if energy > 0.0:
		m.emission_enabled = true
		m.emission = emission if emission.a > 0.0 else color
		m.emission_energy_multiplier = energy
	return m


static func unshaded(color: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if alpha < 1.0 else BaseMaterial3D.TRANSPARENCY_DISABLED
	return m


static func gold(energy: float = 0.0) -> StandardMaterial3D:
	return flat(Color(0.78, 0.6, 0.24), 0.38, 0.85, Color(0.7, 0.5, 0.16), energy)


static func fire() -> StandardMaterial3D:
	var m := flat(Color(1.0, 0.55, 0.12), 0.8, 0.0, Color(1.0, 0.42, 0.06), 7.0)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


static func ember() -> StandardMaterial3D:
	return flat(Color(1.0, 0.42, 0.1), 0.6, 0.0, Color(1.0, 0.35, 0.05), 5.0)


static func wet(m: StandardMaterial3D) -> StandardMaterial3D:
	var copy := m.duplicate() as StandardMaterial3D
	copy.roughness = clampf(copy.roughness * 0.55, 0.08, 1.0)
	copy.uv1_scale *= 1.0
	return copy


static func foliage() -> StandardMaterial3D:
	var m := flat(Color(0.09, 0.14, 0.075), 1.0)
	m.metallic_specular = 0.15
	m.rim_enabled = true
	m.rim = 0.15
	return m


static func trunk() -> StandardMaterial3D:
	var base := surface("bark")
	return base
