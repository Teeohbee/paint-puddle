class_name MazeHedge
extends Node2D
## The hedges of a maze: bumpy clumps like the Meadow's, drawn as three layers of one shape so even the
## biggest maze is cheap. They grow in from the start, and shiver as the blob brushes past.

const SECONDS_TO_GROW: float = 0.9
const STIR_RATE: float = 6.0
const CIRCLE_PIXELS: int = 64

static var circle_texture: ImageTexture

var layout: MazeLayout
var theme: MeadowTheme
var clump_material: ShaderMaterial
var clumps: Array[Dictionary] = []
var stir: float = 0.0


func _init(maze_layout: MazeLayout, meadow_theme: MeadowTheme) -> void:
	layout = maze_layout
	theme = meadow_theme


func _ready() -> void:
	lay_out_clumps()
	clump_material = ShaderMaterial.new()
	clump_material.shader = preload("res://maze/maze_hedge.gdshader")
	clump_material.set_shader_parameter("blob_reach", layout.blob_radius() + layout.hedge_thickness() * 1.3)
	var thickness: float = layout.hedge_thickness()
	add_layer(theme.hedge_shadow, Vector2(0, thickness * 0.2), 1.06)
	add_layer(theme.hedge, Vector2.ZERO, 1.0)
	add_layer(theme.hedge_highlight, Vector2(-0.14, -0.18) * thickness, 0.5, 0.3)
	add_layer(Color(theme.hedge_highlight.lightened(0.15), 0.5), Vector2(-0.2, -0.27) * thickness, 0.2, 0.4)


func grow() -> void:
	clump_material.set_shader_parameter("grown", 0.0)
	create_tween().tween_method(func(grown): clump_material.set_shader_parameter("grown", grown), 0.0, 1.0, SECONDS_TO_GROW)


func brush_past(blob_position: Vector2, how_fast: float, delta: float) -> void:
	stir = move_toward(stir, how_fast, STIR_RATE * delta)
	clump_material.set_shader_parameter("blob_position", blob_position)
	clump_material.set_shader_parameter("blob_stir", stir)


func lay_out_clumps() -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 7
	var grid: MazeGrid = layout.grid
	var corners: Dictionary[Vector2i, bool] = {}
	for cell in grid.cell_count():
		for direction in 4:
			var beside: int = grid.neighbour(cell, direction)
			# Each side once: the right and bottom of every cell, and the outside edge
			if beside >= 0 and (direction == 0 or direction == 3):
				continue
			if is_gap(cell, direction):
				continue
			var ends: Array[Vector2i] = side_ends(cell, direction)
			for end in ends:
				if not corners.has(end):
					corners[end] = true
					add_clump(corner_point(end), random)
			add_side(corner_point(ends[0]), corner_point(ends[1]), random)


func is_gap(cell: int, direction: int) -> bool:
	var beside: int = layout.grid.neighbour(cell, direction)
	return beside >= 0 and (layout.grid.can_leave(cell, direction) or layout.grid.can_leave(beside, MazeGrid.opposite(direction)) \
		or layout.grid.gate_on(cell, direction) >= 0)


func side_ends(cell: int, direction: int) -> Array[Vector2i]:
	var place: Vector2i = layout.grid.place_of(cell)
	match direction:
		0: return [place, place + Vector2i.RIGHT]
		1: return [place + Vector2i.RIGHT, place + Vector2i.ONE]
		2: return [place + Vector2i.DOWN, place + Vector2i.ONE]
	return [place, place + Vector2i.DOWN]


func corner_point(corner: Vector2i) -> Vector2:
	return layout.origin + Vector2(corner) * layout.cell_size


func add_side(from: Vector2, to: Vector2, random: RandomNumberGenerator) -> void:
	var count: int = roundi(layout.cell_size / (layout.hedge_thickness() * 0.6))
	for index in range(1, count):
		add_clump(from.lerp(to, float(index) / count), random)


func add_clump(at: Vector2, random: RandomNumberGenerator) -> void:
	var thickness: float = layout.hedge_thickness()
	var wander: float = thickness * 0.08
	clumps.append({
		"at": at + Vector2(random.randf_range(-wander, wander), random.randf_range(-wander, wander)),
		"radius": thickness * random.randf_range(0.52, 0.64),
		"grows_at": layout.centre_of(layout.grid.start).distance_to(at) / MazeLayout.SCREEN.x,
	})


## Untidiness scatters a layer's clumps in place and size, as a share of the hedge, so they don't look stamped.
func add_layer(colour: Color, offset: Vector2, size: float, untidiness: float = 0.0) -> void:
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 11
	var layer: MultiMeshInstance2D = circle_layer(clumps.size(), colour, true)
	layer.material = clump_material
	for index in clumps.size():
		var clump: Dictionary = clumps[index]
		var scatter: Vector2 = Vector2(random.randf_range(-1, 1), random.randf_range(-1, 1)) * untidiness * layout.hedge_thickness() * 0.6
		var at: Vector2 = clump.at + offset + scatter
		var radius: float = clump.radius * size * (1.0 + random.randf_range(-1, 1) * untidiness)
		layer.multimesh.set_instance_transform_2d(index, Transform2D(0.0, Vector2.ONE * radius, 0.0, at))
		layer.multimesh.set_instance_custom_data(index, Color(minf(clump.grows_at, 1.0), at.x / 1920.0, at.y / 1080.0, clump.radius))
	add_child(layer)


## Soft-edged circles of one colour, for anything drawn by the hundred.
static func circle_layer(count: int, colour: Color, has_custom_data: bool = false) -> MultiMeshInstance2D:
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2(2, 2)
	var layer: MultiMeshInstance2D = MultiMeshInstance2D.new()
	layer.multimesh = MultiMesh.new()
	layer.multimesh.use_custom_data = has_custom_data
	layer.multimesh.mesh = quad
	layer.multimesh.instance_count = count
	layer.texture = circle()
	layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	layer.self_modulate = colour
	return layer


static func circle() -> ImageTexture:
	if circle_texture == null:
		var image: Image = Image.create_empty(CIRCLE_PIXELS, CIRCLE_PIXELS, false, Image.FORMAT_RGBA8)
		var middle: float = CIRCLE_PIXELS / 2.0
		for y in CIRCLE_PIXELS:
			for x in CIRCLE_PIXELS:
				var distance: float = Vector2(x + 0.5 - middle, y + 0.5 - middle).length()
				image.set_pixel(x, y, Color(1, 1, 1, clampf(middle - distance, 0.0, 1.0)))
		image.generate_mipmaps()
		circle_texture = ImageTexture.create_from_image(image)
	return circle_texture
