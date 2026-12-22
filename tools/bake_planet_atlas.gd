extends SceneTree
## Draws every Space Post planet into planet_atlas.png. Run it, in a window, whenever a planet's look changes:
## godot --path . -s tools/bake_planet_atlas.gd

const OUT := "res://prototype/space_post/planet_atlas.png"


func _initialize() -> void:
	await process_frame
	var space_post: GDScript = load("res://prototype/space_post/space_post.gd")
	var atlas: GDScript = load("res://prototype/space_post/planet_atlas.gd")
	var planet_body: GDScript = load("res://prototype/space_post/bop/planet.gd")
	var worlds: Array = space_post.WORLDS
	var columns: int = atlas.COLUMNS
	var spacing: float = atlas.SPACING
	var rows := ceili(worlds.size() / float(columns))
	var stage := SubViewport.new()
	stage.size = Vector2i(columns, rows) * int(atlas.TILE)
	stage.own_world_3d = true
	stage.transparent_bg = true
	stage.msaa_3d = Viewport.MSAA_2X
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = rows * spacing
	lens.position.z = 12.0
	stage.add_child(lens)
	lens.make_current()
	_add_light(stage, Vector3(-35, -30, 0), 1.3)
	_add_light(stage, Vector3(22, 40, 0), 0.55)
	for i in worlds.size():
		var body: Node3D = planet_body.new()
		@warning_ignore("integer_division")
		body.position = Vector3(i % columns - (columns - 1) * 0.5, (rows - 1) * 0.5 - i / columns, 0) * spacing
		stage.add_child(body)
		body.build_body(worlds[i])
	for frame in 5:
		await process_frame
	stage.get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT))
	quit()


func _add_light(stage: SubViewport, degrees: Vector3, energy: float) -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = degrees
	light.light_energy = energy
	stage.add_child(light)
