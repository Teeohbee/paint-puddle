extends Node3D

const SpacePost := preload("space_post.gd")
const PlanetBody := preload("bop/planet.gd")
const BopBody := preload("bop/bop.gd")
const ToyMaterials := preload("bop/toy_materials.gd")
const Palette := preload("bop/palette.gd")

const UNIT := 0.01
const CAMERA_PITCH := deg_to_rad(52.0)
const CAMERA_NEAR := 10.0
const CAMERA_FAR := 13.5
const EDGE_INSET := 70.0
const ICON_GAP := 96.0
const BOP_SCALE := 0.27
const ORBIT_DASH_SPACING := 30.0
const TAIL_PUFFS := 14

var sim: SpacePost
var camera: Camera3D
var bodies: Array[Node3D] = []
var rings: Array[MeshInstance3D] = []
var labels: Array[Label3D] = []
var bop_pivot: Node3D
var bop: Node3D
var tail: Array[MeshInstance3D] = []
var trail_puffs: Array[MeshInstance3D] = []
var camera_distance := CAMERA_NEAR
var stepped_ship: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var stepped_worlds: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array()]
var stepped_heading: Array[float] = [0.0, 0.0]
var shown_ship := Vector2.ZERO
var shown_worlds := PackedVector2Array()
var shown_heading := 0.0
var edge_icons: Control


static func to_3d(point: Vector2, height := 0.0) -> Vector3:
	return Vector3(point.x * UNIT, height, point.y * UNIT)


func _ready() -> void:
	sim = SpacePost.new()
	sim.name = "Sim"
	sim.view_3d = true
	add_child(sim)
	process_physics_priority = 1
	_record_step()
	_record_step()
	_blend_steps(1.0)
	_build_stage()
	_build_sun()
	_build_stars()
	_build_orbit_lines()
	_build_worlds()
	_build_bop()
	_build_edge_icons()
	_sync(1.0)


func _build_stage() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.03, 0.04, 0.1)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.6, 0.8)
	environment.ambient_light_energy = 0.5
	environment.glow_enabled = true
	environment.glow_intensity = 0.6
	environment.glow_bloom = 0.05
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-60, -30, 0)
	light.light_energy = 1.3
	add_child(light)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, 140, 0)
	fill.light_energy = 0.45
	add_child(fill)
	camera = Camera3D.new()
	camera.fov = 40.0
	camera.far = 200.0
	add_child(camera)
	camera.make_current()


func _build_sun() -> void:
	var sun := MeshInstance3D.new()
	var globe := SphereMesh.new()
	globe.radius = 2.2
	globe.height = 4.4
	sun.mesh = globe
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1, 0.82, 0.35)
	glow.emission_enabled = true
	glow.emission = Color(1, 0.7, 0.25)
	glow.emission_energy_multiplier = 1.5
	sun.material_override = glow
	sun.position = to_3d(SpacePost.SUN)
	add_child(sun)
	sun.add_child(_puff(Color(1, 0.7, 0.3, 0.35), 8.0))


func _build_stars() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.06
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = Color(1, 1, 1, 0.7)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	quad.material = material
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad
	multimesh.instance_count = 3000
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var extent := SpacePost.WORLD_SIZE * UNIT
	for i in multimesh.instance_count:
		var at := Vector3(rng.randf_range(-12, extent.x + 12), rng.randf_range(-9.0, -2.0), rng.randf_range(-12, extent.y + 12))
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * rng.randf_range(0.6, 1.6)), at))
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = multimesh
	add_child(stars)


func _build_orbit_lines() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(0.16, 0.035)
	quad.orientation = PlaneMesh.FACE_Y
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	quad.material = material
	var dots: Array[Transform3D] = []
	var colours: Array[Color] = []
	for world: Dictionary in SpacePost.WORLDS:
		var radii := float(world["distance"]) * Vector2(1.0, SpacePost.ORBIT_FLATTENING)
		var count := int(TAU * (radii.x + radii.y) * 0.5 / ORBIT_DASH_SPACING)
		var tint := (world["col"] as Color).lerp(Color.WHITE, 0.25)
		tint.a = 0.6
		for k in count:
			var angle := TAU * k / count
			var point := SpacePost.SUN + Vector2.from_angle(angle) * radii
			var along := Vector2(-sin(angle) * radii.x, cos(angle) * radii.y)
			dots.append(Transform3D(Basis(Vector3.UP, -along.angle()), to_3d(point, -0.06)))
			colours.append(tint)
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = quad
	multimesh.instance_count = dots.size()
	for k in dots.size():
		multimesh.set_instance_transform(k, dots[k])
		multimesh.set_instance_color(k, colours[k])
	var orbits := MultiMeshInstance3D.new()
	orbits.multimesh = multimesh
	add_child(orbits)


func _build_worlds() -> void:
	var font := GameTheme.build().default_font
	for world: Dictionary in SpacePost.WORLDS:
		var r: float = world["r"]
		var body := PlanetBody.new()
		body.scale = Vector3.ONE * r * UNIT
		add_child(body)
		body.build_body(world)
		bodies.append(body)
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		var ring_r: float = (sim._orbit_r(r) + 30.0) * UNIT
		torus.inner_radius = ring_r - 0.015
		torus.outer_radius = ring_r + 0.015
		torus.rings = 64
		ring.mesh = torus
		var ring_material := StandardMaterial3D.new()
		ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring.material_override = ring_material
		add_child(ring)
		rings.append(ring)
		var label := Label3D.new()
		label.text = world["name"]
		label.font = font
		label.font_size = 64
		label.pixel_size = 0.004
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.outline_size = 12
		label.outline_modulate = Color(0.03, 0.04, 0.1, 0.8)
		label.modulate = Color(1, 1, 1, 0.9)
		add_child(label)
		labels.append(label)


func _build_bop() -> void:
	bop_pivot = Node3D.new()
	add_child(bop_pivot)
	bop = BopBody.new()
	bop.scale = Vector3.ONE * BOP_SCALE
	bop_pivot.add_child(bop)
	var colours := Palette.comet_tail_colors(0)
	for i in TAIL_PUFFS:
		var puff := _puff(colours[i % colours.size()] * 1.6, 0.9)
		add_child(puff)
		tail.append(puff)
	for i in 24:
		var puff := _puff(Color(0.6, 0.85, 1, 0.25), 0.12)
		add_child(puff)
		trail_puffs.append(puff)


func _build_edge_icons() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	edge_icons = Control.new()
	edge_icons.set_anchors_preset(Control.PRESET_FULL_RECT)
	edge_icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	edge_icons.draw.connect(_draw_edge_icons)
	layer.add_child(edge_icons)


func _draw_edge_icons() -> void:
	var screen := edge_icons.get_viewport_rect()
	var inset := screen.grow(-EDGE_INSET)
	var font := GameTheme.build().default_font
	var ship := to_3d(shown_ship)
	var origin := camera.unproject_position(ship)
	var icons := []
	for i in SpacePost.WORLDS.size():
		var at := to_3d(shown_worlds[i])
		if not camera.is_position_behind(at) and screen.has_point(camera.unproject_position(at)):
			continue
		var ahead := ship + (at - ship).normalized() * 2.0
		var direction := (camera.unproject_position(ahead) - origin).normalized()
		icons.append([shown_ship.distance_to(shown_worlds[i]), i, direction])
	icons.sort_custom(func(a, b): return a[0] > b[0])
	var pins := PackedVector2Array()
	for icon: Array in icons:
		var direction: Vector2 = icon[2]
		var reach := INF
		if direction.x != 0.0:
			reach = minf(reach, ((inset.end.x if direction.x > 0.0 else inset.position.x) - origin.x) / direction.x)
		if direction.y != 0.0:
			reach = minf(reach, ((inset.end.y if direction.y > 0.0 else inset.position.y) - origin.y) / direction.y)
		pins.append(origin + direction * reach)
	_spread_pins(pins, inset, sim.hud_panels(screen.size))
	for k in icons.size():
		var icon: Array = icons[k]
		var direction: Vector2 = icon[2]
		var pin := pins[k]
		var size := lerpf(36.0, 22.0, clampf(icon[0] / 4000.0, 0.0, 1.0))
		edge_icons.draw_circle(pin, size + 6.0, Color(0.03, 0.04, 0.1, 0.75))
		sim._draw_planet(edge_icons, icon[1], pin, size)
		var tip := pin + direction * (size + 22.0)
		var side := direction.orthogonal() * 9.0
		edge_icons.draw_colored_polygon(PackedVector2Array([tip, tip - direction * 14.0 + side, tip - direction * 14.0 - side]),
			Color(1, 1, 1, 0.8))
		edge_icons.draw_string_outline(font, pin + Vector2(-80, size + 26.0), SpacePost.WORLDS[icon[1]]["name"],
			HORIZONTAL_ALIGNMENT_CENTER, 160, 20, 8, Color(0.03, 0.04, 0.1, 0.8))
		edge_icons.draw_string(font, pin + Vector2(-80, size + 26.0), SpacePost.WORLDS[icon[1]]["name"],
			HORIZONTAL_ALIGNMENT_CENTER, 160, 20, Color(1, 1, 1, 0.9))


func _spread_pins(pins: PackedVector2Array, inset: Rect2, panels: Array[Rect2]) -> void:
	for round in 6:
		for a in pins.size():
			for b in range(a + 1, pins.size()):
				var apart := pins[b] - pins[a]
				if apart.length() < ICON_GAP:
					var push := (apart.normalized() if apart.length() > 1.0 else Vector2.RIGHT) * (ICON_GAP - apart.length()) * 0.5
					pins[a] -= push
					pins[b] += push
		for k in pins.size():
			var pin := pins[k].clamp(inset.position, inset.end)
			for panel in panels:
				var keep_out := panel.grow(56.0)
				if not keep_out.has_point(pin):
					continue
				var exits := [Vector2(keep_out.position.x, pin.y), Vector2(keep_out.end.x, pin.y),
					Vector2(pin.x, keep_out.position.y), Vector2(pin.x, keep_out.end.y)]
				var best := pin
				var best_move := INF
				for exit: Vector2 in exits:
					if inset.has_point(exit) and exit.distance_to(pin) < best_move:
						best = exit
						best_move = exit.distance_to(pin)
				pin = best
			pins[k] = pin


func _puff(tint: Color, size: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	var puff := MeshInstance3D.new()
	puff.mesh = quad
	puff.material_override = ToyMaterials.additive_glow_sprite(tint, false)
	return puff


func _physics_process(_delta: float) -> void:
	_record_step()


func _record_step() -> void:
	stepped_ship = [stepped_ship[1], sim.ship_pos]
	stepped_worlds = [stepped_worlds[1], sim.positions.duplicate()]
	stepped_heading = [stepped_heading[1], sim.heading]


func _blend_steps(weight: float) -> void:
	shown_ship = stepped_ship[0].lerp(stepped_ship[1], weight)
	shown_heading = lerp_angle(stepped_heading[0], stepped_heading[1], weight)
	shown_worlds.resize(stepped_worlds[1].size())
	for i in shown_worlds.size():
		shown_worlds[i] = stepped_worlds[0][i].lerp(stepped_worlds[1][i], weight)


func _process(delta: float) -> void:
	_blend_steps(Engine.get_physics_interpolation_fraction())
	var speed: float = (sim.ship_vel - (sim.velocities[sim.orbit] if sim.orbit >= 0 else Vector2.ZERO)).length()
	var zoom_out := clampf((speed - 450.0) / 450.0, 0.0, 1.0)
	camera_distance = lerpf(camera_distance, lerpf(CAMERA_NEAR, CAMERA_FAR, zoom_out), minf(1.0, delta * 1.5))
	_sync(minf(1.0, delta * 6.0))
	edge_icons.queue_redraw()


func _sync(follow: float) -> void:
	var positions := shown_worlds
	var ship := to_3d(shown_ship, 0.4)
	var view_from := Vector3(0, sin(CAMERA_PITCH), cos(CAMERA_PITCH)) * camera_distance
	var target := camera.position - view_from if follow < 1.0 else ship
	target = target.lerp(ship, follow)
	camera.position = target + view_from
	camera.look_at(target)

	for i in bodies.size():
		bodies[i].position = to_3d(positions[i])
		bodies[i].look_at(camera.global_position, Vector3.UP, true)
		rings[i].position = to_3d(positions[i], -0.05)
		(rings[i].material_override as StandardMaterial3D).albedo_color = Color(1, 1, 1, 0.4 if i == sim.orbit else 0.12)
		var r: float = SpacePost.WORLDS[i]["r"]
		labels[i].position = to_3d(positions[i] + Vector2(0, r + 34.0), 0.1)

	var pose: Vector2 = sim.bop_pose()
	bop_pivot.position = ship
	bop_pivot.look_at(camera.global_position, Vector3.UP, true)
	bop.rotation.z = -pose.x
	bop.rotation.y = clampf(sim.ship_vel.x / SpacePost.MAX_SPEED, -1.0, 1.0) * 0.5
	bop.scale = Vector3(pose.y, 1.0 / pose.y, pose.y) * BOP_SCALE

	var behind := -Vector3(cos(shown_heading), 0, sin(shown_heading))
	var length: float = (0.65 + 0.7 * sim.thrusting * (1.6 if sim.boosting else 1.0))
	for i in tail.size():
		var along := float(i + 1) / tail.size()
		tail[i].position = ship + behind * along * length - Vector3(0, 0.05, 0)
		tail[i].scale = Vector3.ONE * lerpf(1.0, 0.25, along)

	var trail: PackedVector2Array = sim.trail
	for i in trail_puffs.size():
		var k := trail.size() - 1 - i * 3
		trail_puffs[i].visible = k >= 0
		if k >= 0:
			trail_puffs[i].position = to_3d(trail[k], 0.3)
