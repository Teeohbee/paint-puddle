extends SubViewport

const SpacePost := preload("space_post.gd")
const PlanetBody := preload("bop/planet.gd")
const TILE := 384
const COLUMNS := 5
const SPACING := 4.6

static var current: Node


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	var rows := ceili(SpacePost.WORLDS.size() / float(COLUMNS))
	size = Vector2i(COLUMNS, rows) * TILE
	own_world_3d = true
	transparent_bg = true
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = rows * SPACING
	lens.position.z = 12.0
	add_child(lens)
	lens.make_current()
	_add_light(Vector3(-35, -30, 0), 1.3)
	_add_light(Vector3(22, 40, 0), 0.55)
	for i in SpacePost.WORLDS.size():
		var body := PlanetBody.new()
		@warning_ignore("integer_division")
		body.position = Vector3(i % COLUMNS - (COLUMNS - 1) * 0.5, (rows - 1) * 0.5 - i / COLUMNS, 0) * SPACING
		add_child(body)
		body.build_body(SpacePost.WORLDS[i])


func _add_light(degrees: Vector3, energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = degrees
	light.light_energy = energy
	add_child(light)


func draw_planet(canvas: CanvasItem, index: int, centre: Vector2, radius: float) -> void:
	@warning_ignore("integer_division")
	var tile := Vector2(index % COLUMNS, index / COLUMNS) * TILE
	var drawn := Vector2.ONE * radius * SPACING
	canvas.draw_texture_rect_region(get_texture(), Rect2(centre - drawn * 0.5, drawn), Rect2(tile, Vector2.ONE * TILE))
