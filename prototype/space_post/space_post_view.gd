extends Node3D

const SpacePost := preload("space_post.gd")
const PlanetBody := preload("bop/planet.gd")
const BopBody := preload("bop/bop.gd")
const Hud := preload("hud.gd")
const OrbitLines := preload("orbit_lines.gd")
const ToyMaterials := preload("bop/toy_materials.gd")

const UNIT := SpacePost.UNIT
const CAMERA_PITCH := deg_to_rad(52.0)
const CAMERA_NEAR := 10.0
const CAMERA_FAR := 13.5
const BOP_SCALE := 0.27
const GRIN_SECONDS := 2.0
const SUN_TURN := 0.05
const MAX_3D_SIZE := Vector2(1920, 1080)

var sim: SpacePost
var hud: Hud
var orbit_lines: OrbitLines
var font: Font
var camera: Camera3D
var sun: PlanetBody
var bodies: Array[PlanetBody] = []
var rings: Array[MeshInstance3D] = []
var bop: BopBody
var trail_puffs: Array[MeshInstance3D] = []
var camera_distance := CAMERA_NEAR
var lit_ring := -2
var prev_ship := Vector2.ZERO
var prev_worlds := PackedVector2Array()
var prev_heading := 0.0
var next_ship := Vector2.ZERO
var next_worlds := PackedVector2Array()
var next_heading := 0.0
var shown_ship := Vector2.ZERO
var shown_worlds := PackedVector2Array()
var shown_heading := 0.0


func _ready() -> void:
	Music.play_track("space")
	WhatsNew.mark_tried("space_post")
	get_window().size_changed.connect(_cap_3d_resolution)
	_cap_3d_resolution()
	font = GameTheme.build().default_font
	sim = SpacePost.new()
	sim.name = "Sim"
	add_child(sim)
	process_physics_priority = 1
	_record_step()
	_record_step()
	_blend_steps(1.0)
	_build_stage()
	_build_sun()
	_build_stars()
	orbit_lines = OrbitLines.new(font)
	add_child(orbit_lines)
	_build_worlds()
	_build_bop()
	_build_shell()
	_sync(1.0, 0.0)


func _exit_tree() -> void:
	get_window().scaling_3d_scale = 1.0


## Only the 3D is drawn smaller on a 4K screen: words and cards stay sharp.
func _cap_3d_resolution() -> void:
	get_window().scaling_3d_scale = scale_3d_for(get_window().size)


static func scale_3d_for(screen: Vector2) -> float:
	var picture := screen / MAX_3D_SIZE
	return minf(1.0, 1.0 / maxf(minf(picture.x, picture.y), 0.01))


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
	sun = PlanetBody.new()
	sun.scale = Vector3.ONE * SpacePost.SUN_RADIUS * UNIT
	sun.position = SpacePost.to_3d(SpacePost.SUN)
	add_child(sun)
	sun.build_body({"name": "Sun"})
	var halo := _puff(Color(1.0, 0.65, 0.2, 0.3), 5.5)
	halo.position.z = -0.3
	sun.add_child(halo)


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
	for world: Dictionary in SpacePost.WORLDS:
		var r: float = world["r"]
		var body := PlanetBody.new()
		body.scale = Vector3.ONE * r * UNIT
		add_child(body)
		body.build_body(world)
		bodies.append(body)
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		var ring_r: float = sim.capture_r(r) * UNIT
		torus.inner_radius = ring_r - 0.015
		torus.outer_radius = ring_r + 0.015
		torus.rings = 64
		torus.ring_segments = 4
		ring.mesh = torus
		var ring_material := StandardMaterial3D.new()
		ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ring.material_override = ring_material
		add_child(ring)
		rings.append(ring)


func _build_bop() -> void:
	bop = BopBody.new(BOP_SCALE)
	add_child(bop)
	sim.captured.connect(_on_captured)
	sim.delivered.connect(_on_delivered)
	sim.refused.connect(func(_world: int) -> void: Sound.play("wobble"))
	sim.left_orbit.connect(func(_world: int) -> void: Sound.play("jump"))
	for i in 24:
		var puff := _puff(Color(0.6, 0.85, 1, 0.25), 0.12)
		add_child(puff)
		trail_puffs.append(puff)


func _build_shell() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Hud.new(sim, font)
	layer.add_child(hud)
	var pause_menu := PauseMenu.new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	sim.stamp_collected.connect(hud.show_stamp)


func _on_captured(_world: int) -> void:
	bop.squash()
	Sound.play("plop")


func _on_delivered(world: int) -> void:
	hud.celebrate()
	Sound.play("chime", 0.0)
	bodies[world].grin(GRIN_SECONDS)
	sun.grin(GRIN_SECONDS)
	bop.grin(GRIN_SECONDS)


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
	prev_ship = next_ship
	prev_worlds = next_worlds
	prev_heading = next_heading
	next_ship = sim.ship_pos
	next_worlds = sim.positions.duplicate()
	next_heading = sim.heading


func _blend_steps(weight: float) -> void:
	shown_ship = prev_ship.lerp(next_ship, weight)
	shown_heading = lerp_angle(prev_heading, next_heading, weight)
	shown_worlds.resize(next_worlds.size())
	for i in shown_worlds.size():
		shown_worlds[i] = prev_worlds[i].lerp(next_worlds[i], weight)


func _process(delta: float) -> void:
	_blend_steps(Engine.get_physics_interpolation_fraction())
	var speed: float = (sim.ship_vel - (sim.velocities[sim.orbit] if sim.orbit >= 0 else Vector2.ZERO)).length()
	var zoom_out := clampf((speed - 450.0) / 450.0, 0.0, 1.0)
	camera_distance = lerpf(camera_distance, lerpf(CAMERA_NEAR, CAMERA_FAR, zoom_out), minf(1.0, delta * 1.5))
	_sync(minf(1.0, delta * 6.0), delta)
	orbit_lines.update(shown_worlds, sim.orbit < 0, delta)


func _sync(follow: float, delta: float) -> void:
	var ship := SpacePost.to_3d(shown_ship, 0.4)
	var view_from := Vector3(0, sin(CAMERA_PITCH), cos(CAMERA_PITCH)) * camera_distance
	var target := (camera.position - view_from).lerp(ship, follow)
	camera.position = target + view_from
	camera.look_at(target)

	if lit_ring != sim.orbit:
		lit_ring = sim.orbit
		for i in rings.size():
			(rings[i].material_override as StandardMaterial3D).albedo_color = Color(1, 1, 1, 0.4 if i == lit_ring else 0.12)
	for i in bodies.size():
		bodies[i].position = SpacePost.to_3d(shown_worlds[i])
		bodies[i].look_at(camera.global_position, Vector3.UP, true)
		rings[i].position = SpacePost.to_3d(shown_worlds[i], -0.05)
		var r: float = SpacePost.WORLDS[i]["r"]
		var nearness := 1.0 - smoothstep(sim.capture_r(r), maxf(r * 8.0, 500.0), shown_ship.distance_to(shown_worlds[i]))
		bodies[i].react(ship, nearness, delta)

	sun.look_at(camera.global_position, Vector3.UP, true)
	sun.rays.rotation.z += SUN_TURN * delta
	sun.react(ship, 1.0 - smoothstep(400.0, 1000.0, shown_ship.distance_to(SpacePost.SUN)), delta)

	bop.position = ship
	var heading := Vector3(cos(shown_heading), 0.0, sin(shown_heading))
	bop.pose(delta, heading, sim.stick_input, sim.thrusting, sim.boosting, sim.orbit >= 0, camera)

	var trail: PackedVector2Array = sim.trail
	for i in trail_puffs.size():
		var k := trail.size() - 1 - i * 3
		trail_puffs[i].visible = k >= 0
		if k >= 0:
			trail_puffs[i].position = SpacePost.to_3d(trail[k], 0.3)
