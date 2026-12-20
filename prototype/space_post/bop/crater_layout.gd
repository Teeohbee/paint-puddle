class_name CraterLayout
extends RefCounted

const LATTICE_POINTS: int = 32
const MIN_RADIUS: float = 0.08
const MAX_RADIUS: float = 0.17
const MAX_NUDGE: float = 0.06
const FACE_CLEARANCE: float = deg_to_rad(30.0)
const SEED: int = 7


static func layout() -> PackedVector4Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var golden_angle := PI * (3.0 - sqrt(5.0))
	var craters := PackedVector4Array()
	for i in LATTICE_POINTS:
		var y := 1.0 - 2.0 * (i + 0.5) / LATTICE_POINTS
		var ring := sqrt(1.0 - y * y)
		var centre := Vector3(ring * cos(golden_angle * i), y, ring * sin(golden_angle * i))
		var tangent := centre.cross(Vector3.UP if absf(y) < 0.9 else Vector3.RIGHT).normalized()
		tangent = tangent.rotated(centre, rng.randf() * TAU)
		centre = centre.rotated(tangent.cross(centre).normalized(), rng.randf() * MAX_NUDGE)
		var radius := rng.randf_range(MIN_RADIUS, MAX_RADIUS)
		if centre.angle_to(Vector3.BACK) - radius < FACE_CLEARANCE:
			continue
		craters.append(Vector4(centre.x, centre.y, centre.z, radius))
	return craters


static func with_craters(parameters: Dictionary) -> Dictionary:
	var craters := layout()
	parameters["craters"] = craters
	parameters["crater_count"] = craters.size()
	return parameters
