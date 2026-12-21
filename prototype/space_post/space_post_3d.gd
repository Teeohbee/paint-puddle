extends Node3D

const SpacePost := preload("space_post.gd")
const PlanetBody := preload("bop/planet.gd")
const BopBody := preload("bop/bop.gd")
const ToyMaterials := preload("bop/toy_materials.gd")
const Palette := preload("bop/palette.gd")

const UNIT := 0.01
const CAMERA_PITCH := deg_to_rad(52.0)
const CAMERA_DISTANCE := 15.5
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


static func to_3d(point: Vector2, height := 0.0) -> Vector3:
	return Vector3(point.x * UNIT, height, point.y * UNIT)


func _ready() -> void:
	sim = SpacePost.new()
	sim.name = "Sim"
	sim.view_3d = true
	add_child(sim)
	_build_stage()
	_build_sun()
	_build_stars()
	_build_worlds()
	_build_bop()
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
	globe.radius = 3.0
	globe.height = 6.0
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
	sun.add_child(_puff(Color(1, 0.7, 0.3, 0.35), 11.0))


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
	bop.scale = Vector3.ONE * 0.36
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


func _puff(tint: Color, size: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	var puff := MeshInstance3D.new()
	puff.mesh = quad
	puff.material_override = ToyMaterials.additive_glow_sprite(tint, false)
	return puff


func _process(delta: float) -> void:
	_sync(minf(1.0, delta * 6.0))


func _sync(follow: float) -> void:
	var positions: PackedVector2Array = sim.positions
	var ship := to_3d(sim.ship_pos, 0.4)
	var view_from := Vector3(0, sin(CAMERA_PITCH), cos(CAMERA_PITCH)) * CAMERA_DISTANCE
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
	bop.scale = Vector3(pose.y, 1.0 / pose.y, pose.y) * 0.36

	var behind := -Vector3(cos(sim.heading), 0, sin(sim.heading))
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
