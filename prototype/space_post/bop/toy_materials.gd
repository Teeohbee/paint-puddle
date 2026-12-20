class_name ToyMaterials
extends RefCounted

static var _soft_dot_texture: GradientTexture2D


static func glossy_plastic(color: Color, emission_energy: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.12
	material.metallic_specular = 0.9
	material.clearcoat_enabled = true
	material.clearcoat = 1.0
	material.clearcoat_roughness = 0.05
	material.rim_enabled = true
	material.rim = 0.5
	material.rim_tint = 0.6
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission_energy
	return material


static func body_material(style: String, color: Color, emission_energy: float = 0.0) -> Material:
	match style:
		"clay":
			return clay(color)
		"wool":
			return _shader_material("res://prototype/space_post/bop/shaders/wool.gdshader", "yarn_color", color)
		"flat":
			return flat_toon(color)
		"foil":
			return foil(color)
		_:
			return glossy_plastic(color, emission_energy)


static func gilt(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.7
	material.roughness = 0.3
	return holds_colour(material, 0.35)


static func foil(color: Color) -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = 0.025
	var crinkle_texture := NoiseTexture2D.new()
	crinkle_texture.noise = noise
	crinkle_texture.width = 512
	crinkle_texture.height = 512
	crinkle_texture.seamless = true
	crinkle_texture.as_normal_map = true
	crinkle_texture.bump_strength = 2.5
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 1.0
	material.roughness = 0.12
	material.normal_enabled = true
	material.normal_texture = crinkle_texture
	material.normal_scale = 0.6
	material.uv1_scale = Vector3(3, 2, 1)
	return material


static func clay(color: Color) -> StandardMaterial3D:
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 0.05
	var normal_texture := NoiseTexture2D.new()
	normal_texture.noise = noise
	normal_texture.width = 512
	normal_texture.height = 512
	normal_texture.seamless = true
	normal_texture.as_normal_map = true
	normal_texture.bump_strength = 9.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.75
	material.metallic_specular = 0.35
	material.normal_enabled = true
	material.normal_texture = normal_texture
	material.normal_scale = 1.2
	material.uv1_scale = Vector3(3, 2, 1)
	material.rim_enabled = true
	material.rim = 0.3
	material.rim_tint = 0.5
	return material


static func holds_colour(material: StandardMaterial3D, share: float = 0.5) -> StandardMaterial3D:
	var colour := material.albedo_color
	material.albedo_color = Color(colour.r * (1.0 - share), colour.g * (1.0 - share), colour.b * (1.0 - share), colour.a)
	material.emission_enabled = true
	material.emission = colour
	material.emission_energy_multiplier = share
	return material


static func _shader_material(shader_path: String, color_parameter: String, color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(shader_path)
	material.set_shader_parameter(color_parameter, color)
	return material


static func flat_toon(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://prototype/space_post/bop/shaders/flat_toon.gdshader")
	material.set_shader_parameter("base_color", color)
	material.set_shader_parameter("shade_color", color.darkened(0.22))
	return material


static func flat_toon_gradient(color: Color, tip_color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://prototype/space_post/bop/shaders/flat_toon_gradient.gdshader")
	material.set_shader_parameter("base_color", color)
	material.set_shader_parameter("shade_color", color.darkened(0.22))
	material.set_shader_parameter("tip_color", tip_color)
	material.set_shader_parameter("tip_shade_color", tip_color.darkened(0.22))
	return material


static func flat_black() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.03, 0.02, 0.04)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


static func glossy_black() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.01, 0.01, 0.015)
	material.roughness = 0.05
	material.metallic_specular = 1.0
	material.clearcoat_enabled = true
	material.clearcoat = 1.0
	material.clearcoat_roughness = 0.02
	return material


static func bright_white_highlight() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color.WHITE
	return material


static func soft_dot_texture() -> GradientTexture2D:
	if _soft_dot_texture == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
		gradient.colors = PackedColorArray([
			Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0.0)])
		_soft_dot_texture = GradientTexture2D.new()
		_soft_dot_texture.gradient = gradient
		_soft_dot_texture.fill = GradientTexture2D.FILL_RADIAL
		_soft_dot_texture.fill_from = Vector2(0.5, 0.5)
		_soft_dot_texture.fill_to = Vector2(1.0, 0.5)
		_soft_dot_texture.width = 128
		_soft_dot_texture.height = 128
	return _soft_dot_texture


static func additive_glow_sprite(tint: Color, use_particle_billboard: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.albedo_texture = soft_dot_texture()
	material.albedo_color = tint
	material.vertex_color_use_as_albedo = use_particle_billboard
	material.billboard_mode = (BaseMaterial3D.BILLBOARD_PARTICLES
		if use_particle_billboard else BaseMaterial3D.BILLBOARD_ENABLED)
	material.billboard_keep_scale = true
	return material
