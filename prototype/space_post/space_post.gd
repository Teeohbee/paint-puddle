extends Node

signal captured(world: int)
signal delivered(world: int)
signal refused(world: int)
signal stamp_collected(parcel: int)
signal left_orbit(world: int)

const THRUST := 900.0
const BOOST := 2.0
const MAX_SPEED := 900.0
const DRAG := 0.985
const GRAV := 900.0
const CAPTURE_SPEED := 640.0
const ORBIT_SPEED := 240.0
const LEAVE_PUSH := 0.6
const LEAVE_INWARD_LIMIT := -0.5
const LEAVE_KICK := 160.0
const TURN_RATE := 10.0
const WORLD_SIZE := Vector2(7100, 5900)
const UNIT := 0.01
const SUN := WORLD_SIZE * 0.5
const SUN_RADIUS := 170.0
## Clears the ends of the Sun's rays, and stays just inside the closest Bop gets while orbiting Mercury.
const SUN_ROOM := 330.0
const EARTH_YEAR := 60.0
const ORBIT_FLATTENING := 0.8

const STAMPS := "stamps_collected"
const INSTRUCTIONS := "Read the address, then fly the parcel there!"
## Between Mercury's and Venus's orbits, where neither can catch Bop before he sets off.
const START := SUN + Vector2(528, 0)
const READING_SECONDS := 3.0

const WORLDS := [
	{"name": "Mercury", "distance": 420, "period": 0.241, "r": 28.0, "col": Color(0.62, 0.6, 0.58),
		"facts": ["Type: planet", "Size: 4,879 km across", "Moons: none", "From the Sun: 58 million km", "One year: 88 Earth days"],
		"prose": "Mercury is the smallest planet, and the closest planet to the Sun. It has almost no air, so nothing holds the heat in. Its days are hotter than an oven and its nights are colder than any freezer.",
		"tags": ["planet", "no_moons", "no_air", "closest_sun", "smallest_planet"]},
	{"name": "Venus", "distance": 640, "period": 0.615, "r": 36.0, "col": Color(0.93, 0.82, 0.55),
		"facts": ["Type: planet", "Size: 12,104 km across", "Moons: none", "From the Sun: 108 million km", "One year: 225 Earth days"],
		"prose": "Venus is wrapped in thick, poisonous clouds that trap the heat, which makes it the hottest planet. It is covered in volcanoes. It spins so slowly that one day there lasts longer than its whole year. Spacecraft have landed there, but none lasted much more than two hours in the heat.",
		"tags": ["planet", "no_moons", "landed", "thick_air", "hottest"]},
	{"name": "Earth", "distance": 900, "period": 1, "r": 38.0, "col": Color(0.3, 0.55, 0.95),
		"facts": ["Type: planet", "Size: 12,742 km across", "Moons: 1", "From the Sun: 150 million km", "One year: 365 days"],
		"prose": "The only world we know of with living things. Most of it is covered in liquid water, and it has active volcanoes too.",
		"tags": ["planet", "home", "life", "one_moon"]},
	{"name": "Mars", "distance": 1160, "period": 1.88, "r": 32.0, "col": Color(0.88, 0.35, 0.22),
		"facts": ["Type: planet", "Size: 6,779 km across", "Moons: 2", "From the Sun: 228 million km", "One year: 687 Earth days"],
		"prose": "Mars is red because its dust is full of rust. It has the tallest volcano in the solar system, Olympus Mons, more than twice as tall as Mount Everest. Robot rovers drive about on it, taking photos and testing rocks.",
		"tags": ["planet", "red", "rovers", "tallest_volcano"]},
	{"name": "Ceres", "distance": 1400, "period": 4.6, "r": 22.0, "col": Color(0.55, 0.53, 0.5),
		"facts": ["Type: dwarf planet", "Size: 940 km across", "Moons: none", "From the Sun: 414 million km", "One year: 4.6 Earth years"],
		"prose": "Ceres is the biggest thing in the asteroid belt, between Mars and Jupiter. It has bright white spots, which are salt left behind by salty water from inside it.",
		"tags": ["dwarf", "no_moons", "belt", "white_spots"]},
	{"name": "Jupiter", "distance": 1720, "period": 11.86, "r": 90.0, "col": Color(0.85, 0.65, 0.45),
		"facts": ["Type: planet", "Size: 139,820 km across", "Moons: over 90", "From the Sun: 778 million km", "One year: 12 Earth years"],
		"prose": "The biggest planet: more than a thousand Earths could fit inside. It is made mostly of gas, so there is nowhere to land. Its Great Red Spot is a storm bigger than Earth that has been spinning for well over a hundred years. It has faint rings too.",
		"tags": ["planet", "biggest", "big_storm", "year_12"]},
	{"name": "Saturn", "distance": 2100, "period": 29.46, "r": 76.0, "col": Color(0.92, 0.8, 0.5), "ring": true,
		"facts": ["Type: planet", "Size: 116,460 km across", "Moons: over 200", "From the Sun: 1.4 billion km", "One year: 29 Earth years"],
		"prose": "Saturn's rings are mostly ice, with billions of pieces of ice and rock, some as small as a grain of sand and some as big as a house. Saturn is so light for its size that it would float in a bath, if you could find one big enough. It has more moons than any other planet.",
		"tags": ["planet", "big_rings", "would_float", "most_moons"]},
	{"name": "Uranus", "distance": 2440, "period": 84, "r": 54.0, "col": Color(0.6, 0.85, 0.88), "ring": true,
		"facts": ["Type: planet", "Size: 50,724 km across", "Moons: nearly 30", "From the Sun: 2.9 billion km", "One year: 84 Earth years"],
		"prose": "Uranus rolls round the Sun on its side, like a ball. It was the first planet found with a telescope. Its air is the coldest of any planet, even colder than Neptune's.",
		"tags": ["planet", "on_its_side", "coldest", "year_84"]},
	{"name": "Neptune", "distance": 2750, "period": 165, "r": 52.0, "col": Color(0.25, 0.4, 0.9),
		"facts": ["Type: planet", "Size: 49,244 km across", "Moons: 16", "From the Sun: 4.5 billion km", "One year: 165 Earth years"],
		"prose": "Neptune has the fastest winds in the solar system, much faster than a jet plane. It was found by maths: astronomers worked out where it had to be before anyone saw it through a telescope. It is the planet furthest from the Sun.",
		"tags": ["planet", "furthest_planet", "fastest_winds", "found_by_maths"]},
	{"name": "Pluto", "distance": 3020, "period": 248, "r": 24.0, "col": Color(0.85, 0.75, 0.65),
		"facts": ["Type: dwarf planet", "Size: 2,377 km across", "Moons: 5", "From the Sun: about 5.9 billion km", "One year: 248 Earth years"],
		"prose": "Pluto was called a planet until 2006, when it became a dwarf planet. It is far out in the cold, and has a big heart-shaped plain of ice. A spacecraft called New Horizons flew past it in 2015.",
		"tags": ["dwarf", "far", "heart", "was_planet"]},
]

const PARCELS := [
	{"contents": "Sun hat", "to": "Mercury", "text": "To the planet closest to the Sun.", "tags": ["closest_sun"]},
	{"contents": "Tiny teacup", "to": "Mercury", "text": "To the smallest planet.", "tags": ["smallest_planet"]},
	{"contents": "Air pump", "to": "Mercury", "text": "To a planet with no moons and almost no air.", "tags": ["planet", "no_moons", "no_air"]},
	{"contents": "Ice lolly", "to": "Venus", "text": "To the hottest planet.", "tags": ["hottest"]},
	{"contents": "Fog lamp", "to": "Venus", "text": "To the planet wrapped in thick clouds.", "tags": ["thick_air"]},
	{"contents": "Oven timer", "to": "Venus", "text": "To a planet with no moons where a spacecraft has landed.", "tags": ["planet", "no_moons", "landed"]},
	{"contents": "Postcard home", "to": "Earth", "text": "To the planet you live on!", "tags": ["home"]},
	{"contents": "Seed packet", "to": "Earth", "text": "To the only world we know with living things.", "tags": ["life"]},
	{"contents": "Night-light", "to": "Earth", "text": "To the planet with one moon.", "tags": ["one_moon"]},
	{"contents": "Red crayons", "to": "Mars", "text": "To the red planet.", "tags": ["red"]},
	{"contents": "Rover wheels", "to": "Mars", "text": "To the planet where robot rovers drive about.", "tags": ["rovers"]},
	{"contents": "Climbing boots", "to": "Mars", "text": "To the planet with the tallest volcano.", "tags": ["tallest_volcano"]},
	{"contents": "Salt shaker", "to": "Ceres", "text": "To the dwarf planet with bright white spots.", "tags": ["white_spots"]},
	{"contents": "Rock polish", "to": "Ceres", "text": "To the biggest world in the asteroid belt.", "tags": ["belt"]},
	{"contents": "Small telescope", "to": "Ceres", "text": "To a dwarf planet with no moons.", "tags": ["dwarf", "no_moons"]},
	{"contents": "Giant scarf", "to": "Jupiter", "text": "To the biggest planet.", "tags": ["biggest"]},
	{"contents": "Storm kite", "to": "Jupiter", "text": "To the planet with the Great Red Spot.", "tags": ["big_storm"]},
	{"contents": "Twelve candles", "to": "Jupiter", "text": "To the planet where one year is 12 Earth years.", "tags": ["year_12"]},
	{"contents": "Ring polish", "to": "Saturn", "text": "To the planet with the biggest, brightest rings.", "tags": ["big_rings"]},
	{"contents": "Bath toy", "to": "Saturn", "text": "To the planet that would float in a bath.", "tags": ["would_float"]},
	{"contents": "Moon stickers", "to": "Saturn", "text": "To the planet with the most moons.", "tags": ["most_moons"]},
	{"contents": "Toy top", "to": "Uranus", "text": "To the planet that rolls round the Sun on its side.", "tags": ["on_its_side"]},
	{"contents": "Woolly hat", "to": "Uranus", "text": "To the coldest planet.", "tags": ["coldest"]},
	{"contents": "Slow clock", "to": "Uranus", "text": "To the planet where one year is 84 Earth years.", "tags": ["year_84"]},
	{"contents": "Torch", "to": "Neptune", "text": "To the planet furthest from the Sun.", "tags": ["furthest_planet"]},
	{"contents": "Wind socks", "to": "Neptune", "text": "To the planet with the fastest winds.", "tags": ["fastest_winds"]},
	{"contents": "Maths puzzle", "to": "Neptune", "text": "To the planet found by doing maths.", "tags": ["found_by_maths"]},
	{"contents": "Heart stickers", "to": "Pluto", "text": "To the dwarf planet with a heart on it.", "tags": ["heart"]},
	{"contents": "Winter gloves", "to": "Pluto", "text": "To a dwarf planet far out in the cold.", "tags": ["dwarf", "far"]},
	{"contents": "Old map", "to": "Pluto", "text": "To the world that used to be called a planet.", "tags": ["was_planet"]},
]

var elapsed := 0.0
var positions := PackedVector2Array()
var velocities := PackedVector2Array()
var ship_pos := Vector2.ZERO
var ship_vel := Vector2.ZERO
var heading := 0.0
var stick_input := Vector2.ZERO
var thrusting := 0.0
var boosting := false
var orbit := -1
var orbit_dir := 1.0
var orbit_angle := 0.0
var leave_t := 0.0
var capture_cooldown := 0.0
var leaving := -1
var trail := PackedVector2Array()
var deck: Array = []
var riddle := 0
var message := ""
var message_t := 0.0
var has_set_off := false


func _ready() -> void:
	_check_riddles()
	positions.resize(WORLDS.size())
	velocities.resize(WORLDS.size())
	_update_worlds(0.0)
	ship_pos = START
	_next_parcel()
	_say(INSTRUCTIONS, READING_SECONDS)


func _check_riddles() -> void:
	for rd in PARCELS:
		var hits := []
		for w in WORLDS:
			if _has_all(w["tags"], rd["tags"]):
				hits.append(w["name"])
		if hits.size() != 1 or hits[0] != rd["to"]:
			push_error("Riddle '%s' fits %s, meant for %s" % [rd["text"], hits, rd["to"]])


func _has_all(tags: Array, need: Array) -> bool:
	for t in need:
		if not tags.has(t):
			return false
	return true


func _next_parcel() -> void:
	if deck.is_empty():
		deck = range(PARCELS.size()).filter(func(i: int) -> bool: return not GameSettings.has_found(STAMPS, PARCELS[i]["contents"]))
		if deck.is_empty():
			deck = range(PARCELS.size())
		deck.shuffle()
	riddle = deck.pop_back()


func _orbit_r(r: float) -> float:
	return r + maxf(40.0, r * 0.45)


func capture_r(r: float) -> float:
	return _orbit_r(r) + 30.0


static func to_3d(point: Vector2, height := 0.0) -> Vector3:
	return Vector3(point.x * UNIT, height, point.y * UNIT)


static func world_named(world_name: String) -> int:
	return WORLDS.find_custom(func(world: Dictionary) -> bool: return world["name"] == world_name)


static func parcel_named(contents: String) -> int:
	return PARCELS.find_custom(func(parcel: Dictionary) -> bool: return parcel["contents"] == contents)


static func orbit_radii(world: Dictionary) -> Vector2:
	return Vector2(1.0, ORBIT_FLATTENING) * float(world["distance"])


static func orbit_angle_of(world: int, at: Vector2) -> float:
	return ((at - SUN) / orbit_radii(WORLDS[world])).angle()


static func point_on_orbit(world: int, angle: float) -> Vector2:
	return SUN + Vector2.from_angle(angle) * orbit_radii(WORLDS[world])


func _update_worlds(delta: float) -> void:
	elapsed += delta
	for i in WORLDS.size():
		var world: Dictionary = WORLDS[i]
		var angular_speed := TAU / (float(world["period"]) * EARTH_YEAR)
		var direction := Vector2.from_angle(elapsed * angular_speed + i * 2.4)
		var shape := orbit_radii(world)
		positions[i] = SUN + direction * shape
		velocities[i] = Vector2(-direction.y, direction.x) * angular_speed * shape


func _physics_process(delta: float) -> void:
	_update_worlds(delta)
	stick_input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	has_set_off = has_set_off or not stick_input.is_zero_approx()
	if not has_set_off:
		return
	capture_cooldown = maxf(capture_cooldown - delta, 0.0)
	if orbit >= 0:
		_fly_orbit(delta)
	else:
		_fly_free(delta)
	if trail.is_empty() or trail[trail.size() - 1].distance_to(ship_pos) > 12.0:
		trail.append(ship_pos)
		if trail.size() > 80:
			trail.remove_at(0)


func _fly_free(delta: float) -> void:
	boosting = Input.is_action_pressed("act")
	var power := BOOST if boosting else 1.0
	thrusting = stick_input.length()
	ship_vel += stick_input * THRUST * power * delta
	if leaving >= 0 and ship_pos.distance_to(positions[leaving]) > _orbit_r(WORLDS[leaving]["r"]) + 70.0:
		leaving = -1
	for i in WORLDS.size():
		if i == leaving:
			continue
		var w: Dictionary = WORLDS[i]
		var to := positions[i] - ship_pos
		var r: float = w["r"]
		var d2 := to.length_squared()
		if d2 < pow(maxf(r * 6.0, 250.0), 2):
			ship_vel += to.normalized() * GRAV * r * r / maxf(d2, pow(r * 1.5, 2)) * delta
	ship_vel *= pow(DRAG, delta * 60.0)
	var cap := MAX_SPEED * power
	if ship_vel.length() > cap:
		ship_vel = ship_vel.lerp(ship_vel.limit_length(cap), minf(1.0, delta * 3.0))
	ship_pos += ship_vel * delta
	if ship_vel.length() > 20.0:
		_turn_towards(ship_vel.angle(), delta)
	_keep_out_of_worlds()
	_keep_out_of_sun()
	_keep_in_bounds()
	if capture_cooldown <= 0.0:
		_try_capture()


func _try_capture() -> void:
	var best := -1
	var best_d := INF
	for i in WORLDS.size():
		var w: Dictionary = WORLDS[i]
		var d := ship_pos.distance_to(positions[i])
		if i != leaving and d < capture_r(w["r"]) and d < best_d:
			best = i
			best_d = d
	if best < 0 or (ship_vel - velocities[best]).length() > CAPTURE_SPEED:
		return
	var w: Dictionary = WORLDS[best]
	var rel := ship_pos - positions[best]
	orbit = best
	orbit_dir = 1.0 if rel.cross(ship_vel - velocities[best]) >= 0.0 else -1.0
	orbit_angle = rel.angle()
	leave_t = 0.0
	captured.emit(best)


func _fly_orbit(delta: float) -> void:
	var w: Dictionary = WORLDS[orbit]
	var r := _orbit_r(w["r"])
	orbit_angle += orbit_dir * ORBIT_SPEED / r * delta
	var before := ship_pos
	ship_pos += velocities[orbit] * delta
	var target := positions[orbit] + Vector2.from_angle(orbit_angle) * r
	ship_pos = ship_pos.lerp(target, minf(1.0, delta * 5.0))
	ship_vel = (ship_pos - before) / maxf(delta, 0.0001)
	_turn_towards(orbit_angle + orbit_dir * PI * 0.5, delta)
	thrusting = 0.0
	boosting = false
	if Input.is_action_just_pressed("act"):
		_deliver(orbit)
	var outward := (ship_pos - positions[orbit]).normalized()
	if stick_input.length() > LEAVE_PUSH and stick_input.normalized().dot(outward) > LEAVE_INWARD_LIMIT:
		leave_t += delta
		if leave_t > 0.15:
			ship_vel += outward * LEAVE_KICK
			leaving = orbit
			orbit = -1
			capture_cooldown = 0.65
			left_orbit.emit(leaving)
	else:
		leave_t = 0.0


func _turn_towards(target: float, delta: float) -> void:
	heading = lerp_angle(heading, target, 1.0 - exp(-TURN_RATE * delta))


func _keep_out_of_worlds() -> void:
	for i in WORLDS.size():
		var w: Dictionary = WORLDS[i]
		var wp := positions[i]
		var r: float = w["r"]
		var away := ship_pos - wp
		if away.length() < r + 14.0:
			var n: Vector2 = away.normalized() if away.length() > 0.01 else Vector2.UP
			ship_pos = wp + n * (r + 14.0)
			var into := (ship_vel - velocities[i]).dot(n)
			if into < 0.0:
				ship_vel -= n * into


## Measured on the same flattened shape as the orbits.
static func sun_distance(at: Vector2) -> float:
	return ((at - SUN) / Vector2(1.0, ORBIT_FLATTENING)).length()


func _keep_out_of_sun() -> void:
	if sun_distance(ship_pos) >= SUN_ROOM:
		return
	var room := Vector2(1.0, ORBIT_FLATTENING) * SUN_ROOM
	var inside := (ship_pos - SUN) / room
	var outward := inside.normalized() if inside.length() > 0.01 else Vector2.UP
	ship_pos = SUN + outward * room
	var n := (outward / room).normalized()
	ship_vel -= n * minf(ship_vel.dot(n), 0.0)


func _keep_in_bounds() -> void:
	if ship_pos.x < 0.0 or ship_pos.x > WORLD_SIZE.x:
		ship_pos.x = clampf(ship_pos.x, 0.0, WORLD_SIZE.x)
		ship_vel.x = 0.0
	if ship_pos.y < 0.0 or ship_pos.y > WORLD_SIZE.y:
		ship_pos.y = clampf(ship_pos.y, 0.0, WORLD_SIZE.y)
		ship_vel.y = 0.0


func _deliver(i: int) -> void:
	var delivering := riddle
	if WORLDS[i]["name"] != PARCELS[delivering]["to"]:
		refused.emit(i)
		_say("%s doesn't fit the address. Check its card!" % WORLDS[i]["name"], 3.5)
		return
	var is_new := GameSettings.record_found(STAMPS, PARCELS[delivering]["contents"])
	_next_parcel()
	delivered.emit(i)
	if is_new:
		message_t = 0.0
		stamp_collected.emit(delivering)
	else:
		_say("Delivered to %s!" % WORLDS[i]["name"], 3.0)


func passing_world() -> int:
	if orbit >= 0:
		return -1
	var best := -1
	var best_d := INF
	for i in WORLDS.size():
		var w: Dictionary = WORLDS[i]
		var r: float = w["r"]
		var d := ship_pos.distance_to(positions[i])
		if d < maxf(r * 4.0, r + 220.0) and d < best_d:
			best = i
			best_d = d
	return best


func _say(text: String, secs: float) -> void:
	message = text
	message_t = secs


func _process(delta: float) -> void:
	if has_set_off:
		message_t = maxf(message_t - delta, 0.0)
