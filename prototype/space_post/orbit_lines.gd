extends Node3D

const SpacePost := preload("space_post.gd")

const UNIT := 0.01
const HEIGHT := -0.06
const DASH_SPACING := 30.0
const NAME_SPACING := 1500.0
const LINE_ALPHA := 0.6
const NAME_ALPHA := 0.9
const ARROW_GAP := 0.16
const FADE_SECONDS := 0.4

var font: Font
var names: Array[Dictionary] = []
var names_shown := 1.0
var arrow_materials: Array[StandardMaterial3D] = []
var gap_material: StandardMaterial3D


func _init(name_font: Font) -> void:
	font = name_font


func _ready() -> void:
	var line: Array[Transform3D] = []
	var line_colours: Array[Color] = []
	var gaps: Array[Transform3D] = []
	var gap_colours: Array[Color] = []
	for world in SpacePost.WORLDS.size():
		var radii := SpacePost.orbit_radii(SpacePost.WORLDS[world])
		var length := TAU * (radii.x + radii.y) * 0.5
		var count := int(length / DASH_SPACING)
		var in_gap := _build_names(world, count, maxi(2, roundi(length / NAME_SPACING)))
		for k in count:
			var angle := TAU * k / count
			var dash := Transform3D(Basis(Vector3.UP, -_along(world, angle).angle()), _place(world, angle))
			(gaps if in_gap.has(k) else line).append(dash)
			(gap_colours if in_gap.has(k) else line_colours).append(_tint(world))
	_add_dashes(line, line_colours, _flat_material(LINE_ALPHA))
	gap_material = _flat_material(0.0)
	_add_dashes(gaps, gap_colours, gap_material)


## Points every arrow the shorter way round to its planet, and fades the names out when `shows` is false.
func update(worlds: PackedVector2Array, shows: bool, delta: float) -> void:
	for entry in names:
		var planet := SpacePost.orbit_angle_of(entry["world"], worlds[entry["world"]])
		var way := signf(wrapf(planet - float(entry["angle"]), -PI, PI))
		if way != entry["way"]:
			entry["way"] = way
			var side: float = way * entry["reads"]
			var arrow: MeshInstance3D = entry["arrow"]
			arrow.position.x = side * (float(entry["half_width"]) + ARROW_GAP)
			arrow.rotation.z = 0.0 if side > 0.0 else PI
	var shown := move_toward(names_shown, 1.0 if shows else 0.0, delta / FADE_SECONDS)
	if shown == names_shown:
		return
	names_shown = shown
	for entry in names:
		(entry["label"] as Label3D).modulate.a = NAME_ALPHA * shown
		(entry["label"] as Label3D).visible = shown > 0.0
	for material in arrow_materials:
		material.albedo_color.a = NAME_ALPHA * shown
	gap_material.albedo_color.a = LINE_ALPHA * (1.0 - shown)


## Returns the dashes to leave out so the line makes room for its names.
func _build_names(world: int, dash_count: int, name_count: int) -> Dictionary:
	var word: String = SpacePost.WORLDS[world]["name"]
	var material := _flat_material(NAME_ALPHA)
	material.albedo_color = Color(_tint(world), NAME_ALPHA)
	arrow_materials.append(material)
	var in_gap := {}
	for n in name_count:
		var middle := int(dash_count * (0.25 + (n + 0.25 * (world % 2)) / name_count)) % dash_count
		var angle := TAU * middle / dash_count
		var along := _along(world, angle).normalized()
		var reads := 1.0 if along.x >= 0.0 else -1.0
		var right := Vector3(along.x, 0.0, along.y) * reads
		var label := Label3D.new()
		label.text = word
		label.font = font
		label.font_size = 64
		label.pixel_size = 0.004
		label.outline_size = 0
		label.modulate = Color(_tint(world), NAME_ALPHA)
		label.transform = Transform3D(Basis(right, Vector3.UP.cross(right), Vector3.UP), _place(world, angle))
		add_child(label)
		var half_width := font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * label.pixel_size * 0.5
		var arrow := MeshInstance3D.new()
		arrow.mesh = _arrow_mesh()
		arrow.material_override = material
		label.add_child(arrow)
		names.append({"world": world, "angle": angle, "reads": reads, "way": 0.0, "half_width": half_width, "label": label, "arrow": arrow})
		var reach := roundi((half_width + ARROW_GAP * 1.5) / UNIT / DASH_SPACING)
		for k in range(middle - reach, middle + reach + 1):
			in_gap[posmod(k, dash_count)] = true
	return in_gap


func _add_dashes(places: Array[Transform3D], colours: Array[Color], material: Material) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(0.16, 0.035)
	quad.orientation = PlaneMesh.FACE_Y
	quad.material = material
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = places.size()
	for k in places.size():
		multimesh.set_instance_transform(k, places[k])
		multimesh.set_instance_color(k, colours[k])
	var dashes := MultiMeshInstance3D.new()
	dashes.multimesh = multimesh
	add_child(dashes)


func _flat_material(alpha: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(1, 1, 1, alpha)
	return material


func _arrow_mesh() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0.06, 0, 0), Vector3(-0.04, 0.065, 0), Vector3(-0.04, -0.065, 0)])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _tint(world: int) -> Color:
	return (SpacePost.WORLDS[world]["col"] as Color).lerp(Color.WHITE, 0.25)


func _along(world: int, angle: float) -> Vector2:
	return Vector2(-sin(angle), cos(angle)) * SpacePost.orbit_radii(SpacePost.WORLDS[world])


func _place(world: int, angle: float) -> Vector3:
	var at := SpacePost.point_on_orbit(world, angle)
	return Vector3(at.x * UNIT, HEIGHT, at.y * UNIT)
