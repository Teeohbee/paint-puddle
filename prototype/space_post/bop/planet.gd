extends Node3D

const ToyMaterials := preload("toy_materials.gd")
const FaceBuilder := preload("face_builder.gd")
const CraterLayout := preload("crater_layout.gd")
const EarthMap := preload("earth_map.gd")
const Palette := preload("palette.gd")
const FaceRig := preload("face_rig.gd")

const RAY_COUNT := 12
const RAY_COLOUR := Color("#ff9a1f")

var body_radius := 1.0
var rays: Node3D
var face: FaceRig


func build_body(world: Dictionary) -> void:
	var name_key: String = world["name"].to_lower()
	var colour := Palette.body(name_key) if Palette.PLANETS.has(name_key) else Color(world["col"])
	var body := MeshInstance3D.new()
	var globe := SphereMesh.new()
	globe.radius = body_radius
	globe.height = body_radius * 2.0
	globe.radial_segments = 48
	globe.rings = 24
	body.mesh = globe
	body.material_override = make_body_material(name_key, colour)
	add_child(body)
	face = FaceRig.new(FaceBuilder.build_face(self, body_radius, "classic", false, true, FaceBuilder.cheek_color_for(colour)), name_key)
	if name_key == "saturn":
		var ring_pivot := add_ring(1.35, 1.65, 0.12, Color("#46e8c8"))
		add_ring_band(ring_pivot, 1.72, 1.98, 0.12, Color("#2a9c9c"), 0.9)
		ring_pivot.rotation = Vector3(0.5, 0.0, 0.2)
	elif name_key == "sun":
		add_rays()
	elif name_key == "uranus":
		# Darker than Bop's own pinks: the light here is brighter and washes them out
		var ring_pivot := add_ring(1.3, 1.45, 0.4, Color("#ff9fdc").darkened(0.4))
		add_ring_band(ring_pivot, 1.52, 1.58, 0.4, Color("#d46fb0").darkened(0.4), 0.9)
		ring_pivot.rotation = Vector3(deg_to_rad(75.0), 0.0, deg_to_rad(10.0))


func grin(seconds: float) -> void:
	face.show_grin(seconds)


## Turns its face towards `ship` (global) by `nearness`, 0 to 1.
func react(ship: Vector3, nearness: float, delta: float) -> void:
	var towards := to_local(ship)
	face.update(delta, Vector3(towards.x, towards.y, 0.0).normalized(), nearness)


func make_body_material(name_key: String, colour: Color) -> Material:
	match name_key:
		"earth":
			return make_shader_material("earth", {"land_mask": EarthMap.land_mask_texture(), "ocean_color": colour})
		"saturn", "uranus":
			var parameters := Palette.shader_parameters(name_key)
			parameters.merge({"base_color": colour, "band_frequency": 14.0 if name_key == "saturn" else 7.0, "band_strength": 0.8})
			return make_shader_material("bands", parameters)
		"mercury", "moon", "ceres", "triton":
			var crater_colour: Color = Palette.shader_parameters("mercury")["crater_color"] if name_key == "mercury" else colour.darkened(0.22)
			return make_shader_material("mercury", CraterLayout.with_craters({"base_color": colour, "crater_color": crater_colour}))
		"sun":
			return make_shader_material("sun", {"base_color": colour})
		"venus", "mars", "neptune":
			var parameters := Palette.shader_parameters(name_key)
			parameters["base_color"] = colour
			return make_shader_material(name_key, parameters)
		"jupiter":
			return make_shader_material(name_key, Palette.shader_parameters(name_key))
	return make_shader_material("bands", {"base_color": colour, "band_strength": 0.0})


func make_shader_material(shader_name: String, parameters: Dictionary) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://prototype/space_post/bop/shaders/%s.gdshader" % shader_name)
	material.set_shader_parameter("knit", true)
	material.set_shader_parameter("knit_yarn", load("res://prototype/space_post/bop/knit_yarn.jpg"))
	for parameter: String in parameters:
		material.set_shader_parameter(parameter, parameters[parameter])
	return material


func add_rays() -> void:
	rays = Node3D.new()
	rays.position.z = -body_radius * 0.25
	add_child(rays)
	var felt := make_shader_material("felt_plain", {"felt_color": RAY_COLOUR, "wool_value": 1.0, "felt_scale": 0.13,
		"wool_sheen": 0.0, "glow": 0.4, "glow_color": RAY_COLOUR})
	var capsule := CapsuleMesh.new()
	capsule.radius = body_radius * 0.13
	capsule.height = body_radius * 0.55
	for k in RAY_COUNT:
		var angle := TAU * k / RAY_COUNT
		var ray := MeshInstance3D.new()
		ray.mesh = capsule
		ray.material_override = felt
		ray.position = Vector3(cos(angle), sin(angle), 0.0) * body_radius * 1.32
		ray.rotation.z = angle - PI * 0.5
		rays.add_child(ray)


func add_ring(inner_ratio: float, outer_ratio: float, thickness_ratio: float, color: Color,
		alpha: float = 1.0) -> Node3D:
	var ring_pivot := Node3D.new()
	ring_pivot.name = "RingPivot"
	add_child(ring_pivot)
	add_ring_band(ring_pivot, inner_ratio, outer_ratio, thickness_ratio, color, alpha)
	return ring_pivot


func add_ring_band(ring_pivot: Node3D, inner_ratio: float, outer_ratio: float,
		thickness_ratio: float, color: Color, _alpha: float = 1.0) -> MeshInstance3D:
	var ring := MeshInstance3D.new()
	ring.name = "RingBand"
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = body_radius * inner_ratio
	ring_mesh.outer_radius = body_radius * outer_ratio
	ring_mesh.rings = 64
	ring.mesh = ring_mesh
	ring.scale = Vector3(1.0, thickness_ratio, 1.0)
	var ring_material := ShaderMaterial.new()
	ring_material.shader = load("res://prototype/space_post/bop/shaders/ring_knit.gdshader")
	ring_material.set_shader_parameter("yarn_color", color)
	ring_material.set_shader_parameter("inner_radius", ring_mesh.inner_radius)
	ring_material.set_shader_parameter("outer_radius", ring_mesh.outer_radius)
	ring_material.set_shader_parameter("body_radius", body_radius)
	ring_material.set_shader_parameter("thickness", thickness_ratio)
	ring_material.set_shader_parameter("knit_yarn", load("res://prototype/space_post/bop/knit_yarn.jpg"))
	ring.material_override = ring_material
	ring_pivot.add_child(ring)
	return ring
