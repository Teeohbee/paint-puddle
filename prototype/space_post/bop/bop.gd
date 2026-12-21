extends Node3D

const FaceBuilder := preload("face_builder.gd")
const ToyMaterials := preload("toy_materials.gd")
const TubeBuilder := preload("tube_builder.gd")
const FaceRig := preload("face_rig.gd")

const COLOUR := Color("#ffd24a")
const TAIL_COLOUR := Color("#2e9dff")
const HALO_COLOUR := Color(1.0, 0.8, 0.4, 0.28)
const TAIL_POINTS := 28
const TAIL_RING_SEGMENTS := 10
const TAIL_REST := 3.6
const TAIL_BOOST := 5.6
const TAIL_JUMP := 2.0
const TAIL_SETTLE_SECONDS := 1.5
## sin(fan angle), length, width
const TAIL_STREAKS: Array[Vector3] = [Vector3(0.0, 1.0, 1.0), Vector3(0.3146, 0.7, 0.24), Vector3(-0.2955, 0.62, 0.2)]
const FOLLOW := 6.0
const SQUASH_SECONDS := 0.7
const BOB_SPEED := 5.0

var body_pivot: Node3D
var face: FaceRig
var ribbons: Array[MeshInstance3D] = []
var sparkles: GPUParticles3D
var path: Array[Vector3] = []
var still_for := 0.0
var lean := Vector2.ZERO
var stretch := 0.0
var tail_stretch := 0.0
var bob := 0.0
var squash_at := -INF


func _init(radius: float) -> void:
	scale = Vector3.ONE * radius


func _ready() -> void:
	body_pivot = Node3D.new()
	add_child(body_pivot)
	var material := ToyMaterials.flat_toon(COLOUR)
	var body := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 96
	sphere.rings = 48
	body.mesh = sphere
	body.material_override = material
	body_pivot.add_child(body)
	face = FaceRig.new(FaceBuilder.build_face(body_pivot, 1.0, "classic", true, false), "bop")

	var halo := MeshInstance3D.new()
	var halo_mesh := QuadMesh.new()
	halo_mesh.size = Vector2.ONE * 4.5
	halo.mesh = halo_mesh
	halo.position.z = -0.3
	halo.material_override = ToyMaterials.additive_glow_sprite(HALO_COLOUR, false)
	add_child(halo)

	for k in TAIL_STREAKS.size():
		var ribbon := MeshInstance3D.new()
		ribbon.top_level = true
		ribbon.mesh = ArrayMesh.new()
		ribbon.material_override = ToyMaterials.flat_toon_gradient(TAIL_COLOUR, TAIL_COLOUR.lightened(0.5)) if k == 0 \
			else ToyMaterials.flat_toon(TAIL_COLOUR.lightened(0.35))
		add_child(ribbon)
		ribbons.append(ribbon)
	_build_sparkles()


func _build_sparkles() -> void:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ramp.colors = PackedColorArray([Color(TAIL_COLOUR.lightened(0.75), 0.9), Color(TAIL_COLOUR.lerp(Color.WHITE, 0.5), 0.8), Color(TAIL_COLOUR, 0.0)])
	var ramp_texture := GradientTexture1D.new()
	ramp_texture.gradient = ramp
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 0.6))
	shrink.add_point(Vector2(0.2, 1.0))
	shrink.add_point(Vector2(1.0, 0.0))
	var shrink_texture := CurveTexture.new()
	shrink_texture.curve = shrink
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 0.4 * scale.x
	process.direction = Vector3.RIGHT
	process.spread = 35.0
	process.initial_velocity_min = 0.15
	process.initial_velocity_max = 0.4
	process.gravity = Vector3.ZERO
	process.scale_curve = shrink_texture
	process.color_ramp = ramp_texture
	process.turbulence_enabled = true
	process.turbulence_noise_strength = 0.3
	process.turbulence_influence_min = 0.03
	process.turbulence_influence_max = 0.08
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 0.16 * scale.x
	quad.material = ToyMaterials.additive_glow_sprite(Color.WHITE, true)
	sparkles = GPUParticles3D.new()
	sparkles.top_level = true
	sparkles.amount = 60
	sparkles.lifetime = 1.4
	sparkles.local_coords = false
	sparkles.fixed_fps = 30
	sparkles.process_material = process
	sparkles.draw_pass_1 = quad
	sparkles.visibility_aabb = AABB(Vector3(-30, -10, -30), Vector3(60, 20, 60))
	add_child(sparkles)


func squash() -> void:
	squash_at = face.now


func grin(seconds: float) -> void:
	face.show_grin(seconds)


## heading: travel direction on the plane; stick: the player's push; push: 0..1 thrust.
func pose(delta: float, heading: Vector3, stick: Vector2, push: float, boosting: bool, orbiting: bool,
		camera: Camera3D) -> void:
	face.update(delta)
	var now := face.now
	var follow := 1.0 - exp(-FOLLOW * delta)
	look_at(camera.global_position, Vector3.UP, true)
	lean = lean.lerp(stick.limit_length(1.0), follow)
	stretch = lerpf(stretch, push * (0.22 if boosting else 0.08), follow)
	bob = lerpf(bob, 1.0 if orbiting else 0.0, follow * 0.5)

	var travel := global_basis.inverse() * heading
	var spin := Vector2(travel.x, travel.y).angle() - PI * 0.5
	var along := Basis(Vector3.BACK, spin)
	var swing := sin(now * BOB_SPEED) * bob
	var squashed := 0.05 * swing - 0.3 * settle((now - squash_at) / SQUASH_SECONDS, 3)
	body_pivot.position = Vector3(0.0, 0.1 * swing, 0.0)
	body_pivot.basis = Basis.from_euler(Vector3(lean.y * 0.3, lean.x * 0.5, -lean.x * 0.35)) \
		* along * Basis.from_scale(squash_scale(stretch)) * along.inverse() \
		* Basis.from_scale(squash_scale(squashed))
	tail_stretch = lerpf(tail_stretch, push * (1.0 if boosting else 0.35), follow * 0.5)
	_update_tail(delta, heading, camera)


func _update_tail(delta: float, heading: Vector3, camera: Camera3D) -> void:
	var r := scale.x
	var head := global_position
	var length := r * lerpf(TAIL_REST, TAIL_BOOST, tail_stretch)
	if not path.is_empty() and head.distance_to(path[0]) > TAIL_JUMP:
		path.clear()
	var moved := 0.0 if path.is_empty() else head.distance_to(path[0])
	if path.is_empty() or moved > 0.0005:
		path.push_front(head)
	still_for = still_for + delta if moved < r * 0.01 else 0.0
	var behind := -heading
	var relax := 0.05 * smoothstep(0.0, TAIL_SETTLE_SECONDS, still_for)
	var walked := 0.0
	for k in range(1, path.size()):
		walked += path[k].distance_to(path[k - 1])
		if relax > 0.0:
			path[k] = path[k].lerp(head + behind * walked, relax)
		if walked > length * 1.2:
			path.resize(k + 1)
			break

	var away := (head - camera.global_position).normalized()
	var forward := -camera.global_basis.z
	for streak_index in TAIL_STREAKS.size():
		var streak := TAIL_STREAKS[streak_index]
		var centreline := _sample_path(length * streak.y, behind)
		for k in TAIL_POINTS:
			var t := float(k) / (TAIL_POINTS - 1)
			var point := centreline[k]
			var nearer := (point - head).dot(forward)
			if nearer < 0.0:
				point -= forward * nearer
			centreline[k] = point + away * r * (0.3 + 0.35 * t)
		_smooth(centreline)
		var points := PackedVector3Array()
		var radii := PackedFloat32Array()
		points.resize(TAIL_POINTS)
		radii.resize(TAIL_POINTS)
		for k in TAIL_POINTS:
			var t := float(k) / (TAIL_POINTS - 1)
			var direction := centreline[mini(k + 1, TAIL_POINTS - 1)] - centreline[maxi(k - 1, 0)]
			direction = Vector3(direction.x, 0.0, direction.z).normalized()
			var reach := Vector2(centreline[k].x - head.x, centreline[k].z - head.z).length()
			points[k] = centreline[k] + Vector3(-direction.z, 0.0, direction.x) * streak.x * reach
			radii[k] = r * 0.92 * streak.z * pow(1.0 - t, 0.85) * (1.0 + 0.1 * sin(t * TAU))
		_limit_radii_to_bend(centreline, radii)
		TubeBuilder.tapered_tube(ribbons[streak_index].mesh, points, radii, TAIL_RING_SEGMENTS, Vector3.UP)

	var tip := _along_path(length * 0.9, behind) + away * r * 0.55
	var out := (tip - _along_path(length * 0.8, behind))
	out = Vector3(out.x, 0.0, out.z).normalized() if out.length() > 0.0001 else behind
	sparkles.global_transform = Transform3D(Basis(out, Vector3.UP, out.cross(Vector3.UP)), tip)


## TAIL_POINTS points evenly along the first `length` of the path, in one walk down it.
func _sample_path(length: float, behind: Vector3) -> PackedVector3Array:
	var points := PackedVector3Array()
	points.resize(TAIL_POINTS)
	var k := 1
	var walked := 0.0
	for n in TAIL_POINTS:
		var distance := length * n / (TAIL_POINTS - 1)
		while k < path.size() and walked + path[k].distance_to(path[k - 1]) < distance:
			walked += path[k].distance_to(path[k - 1])
			k += 1
		if k < path.size():
			var step := path[k].distance_to(path[k - 1])
			points[n] = path[k - 1].lerp(path[k], (distance - walked) / step) if step > 0.0 else path[k - 1]
		else:
			points[n] = path[path.size() - 1] + behind * (distance - walked)
	return points


func _along_path(distance: float, behind: Vector3) -> Vector3:
	var walked := 0.0
	for k in range(1, path.size()):
		var step := path[k].distance_to(path[k - 1])
		if walked + step >= distance and step > 0.0:
			return path[k - 1].lerp(path[k], (distance - walked) / step)
		walked += step
	return path[path.size() - 1] + behind * (distance - walked)


static func _smooth(centreline: PackedVector3Array) -> void:
	for pass_index in 40:
		for k in range(1, centreline.size() - 1):
			var t := float(k) / (centreline.size() - 1)
			var mean := (centreline[k - 1] + centreline[k + 1]) * 0.5
			centreline[k] = centreline[k].lerp(mean, 0.5 * (1.0 - 0.6 * t))


static func _limit_radii_to_bend(centreline: PackedVector3Array, radii: PackedFloat32Array) -> void:
	for k in range(1, centreline.size() - 1):
		var before := centreline[k - 1]
		var here := centreline[k]
		var after := centreline[k + 1]
		var doubled_area := absf((here.x - before.x) * (after.z - here.z) - (here.z - before.z) * (after.x - here.x))
		if doubled_area < 0.000001:
			continue
		var bend := before.distance_to(here) * here.distance_to(after) * before.distance_to(after) / (2.0 * doubled_area)
		radii[k] = minf(radii[k], maxf(bend * 0.9, radii[k] * 0.3))


static func squash_scale(amount: float) -> Vector3:
	var width := 1.0 / sqrt(1.0 + amount)
	return Vector3(width, 1.0 + amount, width)


static func settle(t: float, wobbles: int) -> float:
	if t < 0.0 or t >= 1.0:
		return 0.0
	return cos(PI * wobbles * t) * exp(-3.0 * t) * (1.0 - smoothstep(0.0, 1.0, t))
