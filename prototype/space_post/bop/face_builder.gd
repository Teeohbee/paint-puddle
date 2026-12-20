class_name FaceBuilder
extends RefCounted
const ToyMaterials := preload("toy_materials.gd")

const DESIGNS: Dictionary = {
	"classic": {
		"eye_ratio": 0.17, "eye_spacing": 0.33, "eye_height": 0.14, "eye_kind": "black", "mouth_half_width": 0.26, "mouth_top_y": -0.20, "mouth_depth": 0.14,
		"mouth_thickness": 0.03, "brows": false,
	},
	"bold_top": {
		"eye_ratio": 0.22, "eye_spacing": 0.36, "eye_height": 0.26, "eye_kind": "black", "mouth_half_width": 0.2, "mouth_top_y": -0.28, "mouth_depth": 0.12,
		"mouth_thickness": 0.055, "brows": false,
	},
	"sclera": {
		"eye_ratio": 0.21, "eye_spacing": 0.36, "eye_height": 0.2, "eye_kind": "sclera", "mouth_half_width": 0.24, "mouth_top_y": -0.24, "mouth_depth": 0.14,
		"mouth_thickness": 0.05, "brows": false,
	},
	"brows": {
		"eye_ratio": 0.2, "eye_spacing": 0.34, "eye_height": 0.16, "eye_kind": "black", "mouth_half_width": 0.24, "mouth_top_y": -0.22, "mouth_depth": 0.14,
		"mouth_thickness": 0.045, "brows": true,
	},
}


static func build_face(parent: Node3D, head_radius: float, design_name: String = "classic",
		flat_look: bool = false, with_cheeks: bool = true,
		cheek_color: Color = Color("#ff6f9c"), craft: bool = false) -> Node3D:
	var design: Dictionary = DESIGNS.get(design_name, DESIGNS["classic"])
	if craft:
		design = _craft_design(design)
	var face := Node3D.new()
	face.name = "Face"
	parent.add_child(face)
	var dark_material: Material = ToyMaterials.flat_black() if flat_look else ToyMaterials.glossy_black()
	if craft:
		var eye_plastic := ToyMaterials.glossy_black()
		eye_plastic.roughness = 0.25  # a safety eye's dome: one soft sheen, not a mirror's glare
		dark_material = eye_plastic
	var line_material: Material = _thread(head_radius) if craft else dark_material
	for side_sign: float in [-1.0, 1.0]:
		var horizontal: float = side_sign * float(design["eye_spacing"])
		face.add_child(_build_eye(head_radius, design, horizontal, flat_look, dark_material))
		if craft:
			_build_eye_shadow(face, head_radius, design, horizontal)
		if design["brows"]:
			face.add_child(_build_brow(head_radius, design, horizontal, side_sign, dark_material))
	_build_smile(face, head_radius, design, line_material)
	_build_o_mouth(face, head_radius, design, line_material)
	_build_grin(face, head_radius, design, flat_look, dark_material)
	if with_cheeks:
		for side_sign: float in [-1.0, 1.0]:
			var cheek := _build_cheek(head_radius, design, side_sign, cheek_color)
			if craft:
				_felt_cheek(cheek, head_radius, cheek_color)
			face.add_child(cheek)
	return face


static func _craft_design(design: Dictionary) -> Dictionary:
	var craft := design.duplicate()
	craft["eye_ratio"] = float(design["eye_ratio"]) * 0.95
	craft["eye_height"] = float(design["eye_height"]) - 0.04   # a little lower and wider: younger, cuter
	craft["eye_spacing"] = float(design["eye_spacing"]) + 0.02
	craft["mouth_thickness"] = float(design["mouth_thickness"]) * 0.4
	craft["mouth_half_width"] = float(design["mouth_half_width"]) * 0.62
	craft["mouth_depth"] = float(design["mouth_depth"]) * 0.7
	craft["round_eyes"] = true
	return craft


static func _thread(head_radius: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://prototype/space_post/bop/shaders/yarn.gdshader")
	material.set_shader_parameter("twist_frequency", 90.0 / head_radius)
	return material


static func _build_eye_shadow(face: Node3D, head_radius: float, design: Dictionary, horizontal: float) -> void:
	var eye_radius := head_radius * float(design["eye_ratio"])
	var direction := _surface_direction(horizontal, float(design["eye_height"]))
	var side := "L" if horizontal < 0.0 else "R"
	var shadow := MeshInstance3D.new()
	shadow.name = "Shadow" + side
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * eye_radius * 2.9
	shadow.mesh = quad
	var shade := StandardMaterial3D.new()
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_texture = _contact_shadow_texture()
	shade.albedo_color = Color(0.1, 0.0, 0.03, 0.5)
	shadow.material_override = shade
	shadow.transform = Transform3D(Basis.looking_at(-direction, Vector3.UP), direction * head_radius * 1.005
		+ Vector3(eye_radius * 0.08, -eye_radius * 0.14, 0.0))
	face.add_child(shadow)


static var _shadow_texture: GradientTexture2D


static func _contact_shadow_texture() -> GradientTexture2D:
	if _shadow_texture == null:
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.66, 1.0])
		gradient.colors = PackedColorArray([Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.0)])
		_shadow_texture = GradientTexture2D.new()
		_shadow_texture.gradient = gradient
		_shadow_texture.fill = GradientTexture2D.FILL_RADIAL
		_shadow_texture.fill_from = Vector2(0.5, 0.5)
		_shadow_texture.fill_to = Vector2(1.0, 0.5)
	return _shadow_texture


static func _felt_cheek(cheek: MeshInstance3D, head_radius: float, cheek_color: Color) -> void:
	var material := ShaderMaterial.new()
	material.shader = load("res://prototype/space_post/bop/shaders/felt_patch.gdshader")
	material.set_shader_parameter("patch_color", cheek_color.lightened(0.15))
	material.set_shader_parameter("stitch_color", cheek_color.lightened(0.45))
	material.set_shader_parameter("disc_radius", head_radius * 0.14)
	cheek.material_override = material
	cheek.scale = Vector3(0.85, 0.7, 0.3)
	var direction := cheek.position.normalized()
	direction = (direction + Vector3(signf(direction.x) * 0.06, -0.09, 0.0)).normalized()
	cheek.transform = Transform3D(Basis.looking_at(-direction, Vector3.UP), direction * head_radius * 0.99)
	cheek.scale = Vector3(0.85, 0.7, 0.1)   # appliqué lies flat: side-on it must not stand off the body


static func cheek_color_for(body_color: Color) -> Color:
	var is_warm := body_color.h > 0.88 or body_color.h < 0.14
	if is_warm and body_color.s > 0.25:
		return Color("#c4284f")
	return Color("#ff6f9c")


static func _build_cheek(head_radius: float, design: Dictionary, side_sign: float,
		cheek_color: Color) -> MeshInstance3D:
	var horizontal := side_sign * (float(design["eye_spacing"]) + 0.15)
	var vertical := float(design["eye_height"]) - 0.2
	var direction := _surface_direction(horizontal, vertical)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(cheek_color.r, cheek_color.g, cheek_color.b, 0.92)
	var cheek := _sphere(head_radius * 0.14, material)
	cheek.name = "CheekL" if side_sign < 0.0 else "CheekR"
	cheek.transform = Transform3D(Basis.looking_at(-direction, Vector3.UP),
		direction * head_radius * 0.985)
	cheek.scale = Vector3(1.0, 0.8, 0.15)
	return cheek


static func _surface_direction(horizontal: float, vertical: float) -> Vector3:
	var depth := sqrt(maxf(1.0 - horizontal * horizontal - vertical * vertical, 0.01))
	return Vector3(horizontal, vertical, depth).normalized()


static func _sphere(radius: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 32  # small parts: the default 64x32 is wasted on them
	mesh.rings = 16
	instance.mesh = mesh
	instance.material_override = material
	return instance


static func _build_eye(head_radius: float, design: Dictionary, horizontal: float,
		flat_look: bool, dark_material: Material) -> Node3D:
	var eye_radius := head_radius * float(design["eye_ratio"])
	var direction := _surface_direction(horizontal, float(design["eye_height"]))
	var eye := Node3D.new()
	eye.name = "EyeL" if horizontal < 0.0 else "EyeR"
	eye.transform = Transform3D(Basis.looking_at(-direction, Vector3.UP), direction * head_radius * 0.98)

	if design["eye_kind"] == "sclera":
		var white_material: Material = ToyMaterials.bright_white_highlight() if flat_look \
			else ToyMaterials.glossy_plastic(Color.WHITE)
		var white := _sphere(eye_radius, white_material)
		white.scale = Vector3(1.0, 1.1, 0.55)
		eye.add_child(white)
		var pupil := _sphere(eye_radius * 0.62, dark_material)
		pupil.position = Vector3(0, 0, eye_radius * 0.32)
		pupil.scale = Vector3(1.0, 1.0, 0.5)
		eye.add_child(pupil)
		eye.add_child(_highlight(eye_radius * 0.2, Vector3(0.2, 0.25, 0.62) * eye_radius))
	else:
		var ball := _sphere(eye_radius, dark_material)
		ball.scale = Vector3(1.0, 1.08, 0.5) if design.get("round_eyes", false) else Vector3(1.0, 1.15, 0.6)
		eye.add_child(ball)
		if design.get("single_highlight", false):
			eye.add_child(_highlight(eye_radius * 0.16, Vector3(0.32, 0.4, 0.52) * eye_radius))
		elif design.get("round_eyes", false):
			for spec: Array in [[0.28, Vector2(0.3, 0.38)], [0.13, Vector2(-0.3, -0.3)]]:
				var offset: Vector2 = spec[1]
				var dome_z := 0.5 * sqrt(maxf(1.0 - offset.length_squared(), 0.0)) + 0.02
				var spark := _highlight(eye_radius * float(spec[0]), Vector3(offset.x, offset.y, dome_z) * eye_radius)
				spark.scale = Vector3(1.0, 1.0, 0.25)
				eye.add_child(spark)
		else:
			eye.add_child(_highlight(eye_radius * 0.28, Vector3(0.3, 0.38, 0.6) * eye_radius))
			eye.add_child(_highlight(eye_radius * 0.13, Vector3(-0.3, -0.3, 0.6) * eye_radius))
	return eye


static func _highlight(highlight_radius: float, local_position: Vector3) -> MeshInstance3D:
	var highlight := _sphere(highlight_radius, ToyMaterials.bright_white_highlight())
	highlight.position = local_position
	return highlight


static func _build_brow(head_radius: float, design: Dictionary, horizontal: float, side_sign: float,
		dark_material: Material) -> MeshInstance3D:
	var direction := _surface_direction(horizontal, float(design["eye_height"]) + float(design["eye_ratio"]) * 1.5)
	var brow := MeshInstance3D.new()
	var brow_mesh := CapsuleMesh.new()
	brow_mesh.radius = head_radius * 0.035
	brow_mesh.height = head_radius * 0.26
	brow.mesh = brow_mesh
	var brow_basis := Basis.looking_at(-direction, Vector3.UP) \
		* Basis(Vector3.BACK, deg_to_rad(90.0 - side_sign * 12.0))
	brow.transform = Transform3D(brow_basis, direction * head_radius * 0.99)
	brow.material_override = dark_material
	return brow


static func _build_smile(face: Node3D, head_radius: float, design: Dictionary, dark_material: Material) -> void:
	var step_count := 24
	var half_width: float = design["mouth_half_width"]
	var top_y: float = design["mouth_top_y"]
	var depth: float = design["mouth_depth"]
	var tube_radius := head_radius * float(design["mouth_thickness"])
	var ring_segments := 8

	var surface_points: Array[Vector3] = []
	for step_index in range(step_count + 1):
		var t := float(step_index) / step_count * 2.0 - 1.0
		var smile_y := top_y - depth * (1.0 - t * t)
		surface_points.append(_surface_direction(t * half_width, smile_y) * head_radius * 1.0)

	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for point_index in range(surface_points.size()):
		var previous_point := surface_points[maxi(point_index - 1, 0)]
		var next_point := surface_points[mini(point_index + 1, surface_points.size() - 1)]
		var tangent := (next_point - previous_point).normalized()
		var outward := surface_points[point_index].normalized()
		var binormal := tangent.cross(outward).normalized()
		var ring: Array = []
		for segment in range(ring_segments + 1):
			var angle := float(segment) / ring_segments * TAU
			var ring_normal := cos(angle) * outward + sin(angle) * binormal
			ring.append([surface_points[point_index] + ring_normal * tube_radius, ring_normal])
		rings.append(ring)

	for ring_index in range(rings.size() - 1):
		for segment in range(ring_segments):
			var a: Array = rings[ring_index][segment]
			var b: Array = rings[ring_index][segment + 1]
			var c: Array = rings[ring_index + 1][segment]
			var d: Array = rings[ring_index + 1][segment + 1]
			for corner: Array in [a, c, b, b, c, d]:
				surface_tool.set_normal(corner[1])
				surface_tool.add_vertex(corner[0])

	var smile := MeshInstance3D.new()
	smile.name = "Smile"
	smile.mesh = surface_tool.commit()
	smile.material_override = dark_material
	face.add_child(smile)

	var cap_names := ["SmileCapA", "SmileCapB"]
	var end_points: Array = [surface_points[0], surface_points[surface_points.size() - 1]]
	for cap_index in range(2):
		var end_cap := _sphere(tube_radius, dark_material)
		end_cap.name = cap_names[cap_index]
		end_cap.position = end_points[cap_index]
		face.add_child(end_cap)


static func _build_o_mouth(face: Node3D, head_radius: float, design: Dictionary,
		dark_material: Material) -> void:
	var mouth_y := float(design["mouth_top_y"]) - float(design["mouth_depth"]) * 0.5 - 0.02
	var direction := _surface_direction(0.0, mouth_y)
	var mouth := _sphere(head_radius * 0.09, dark_material)
	mouth.name = "MouthO"
	mouth.transform = Transform3D(Basis.looking_at(-direction, Vector3.UP), direction * head_radius * 0.985)
	mouth.set_meta("base_scale", Vector3(1.0, 1.2, 0.3))
	mouth.scale = Vector3(1.0, 1.2, 0.3) * 0.001
	mouth.visible = false
	face.add_child(mouth)


static func _build_grin(face: Node3D, head_radius: float, design: Dictionary, flat_look: bool,
		dark_material: Material) -> void:
	var half_width := 0.22
	var top_y := float(design["mouth_top_y"])
	var centre_y := top_y - 0.1
	var centre_direction := _surface_direction(0.0, centre_y)
	var centre_world := centre_direction * head_radius * 1.004  # a flat mesh must sit on the surface, not inside it
	var mouth_basis := Basis.looking_at(-centre_direction, Vector3.UP)
	var to_local := mouth_basis.inverse()

	var surface_tool := SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step_count := 16
	var top_points: Array[Vector3] = []
	var bottom_points: Array[Vector3] = []
	for step_index in range(step_count + 1):
		var t := float(step_index) / step_count * 2.0 - 1.0
		var bowl := 1.0 - t * t
		for edge in range(2):
			var y := top_y - 0.04 * bowl - (0.16 * bowl if edge == 1 else 0.0)
			var world_point := _surface_direction(t * half_width, y) * head_radius * 1.004
			(top_points if edge == 0 else bottom_points).append(to_local * (world_point - centre_world))
	for step_index in range(step_count):
		for corner: Vector3 in [top_points[step_index], top_points[step_index + 1], bottom_points[step_index],
				top_points[step_index + 1], bottom_points[step_index + 1], bottom_points[step_index]]:
			surface_tool.set_normal(Vector3.BACK)
			surface_tool.add_vertex(corner)

	var grin := MeshInstance3D.new()
	grin.name = "MouthGrin"
	grin.mesh = surface_tool.commit()
	grin.material_override = dark_material
	grin.transform = Transform3D(mouth_basis, centre_world)
	grin.set_meta("base_scale", Vector3.ONE)
	var tongue_material: Material = ToyMaterials.flat_toon(Color("#ff6f9c")) if flat_look \
		else ToyMaterials.glossy_plastic(Color("#ff6f9c"))
	var tongue := _sphere(head_radius * 0.07, tongue_material)
	tongue.position = Vector3(0.0, -head_radius * 0.07, head_radius * 0.004)
	tongue.scale = Vector3(1.3, 0.6, 0.25)
	grin.add_child(tongue)
	grin.scale = Vector3.ONE * 0.001
	grin.visible = false
	face.add_child(grin)
