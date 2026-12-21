extends Node2D

const PlanetBody := preload("bop/planet.gd")
const BopBody := preload("bop/bop.gd")
const ATLAS_TILE := 384
const ATLAS_COLUMNS := 5
const ATLAS_SPACING := 4.6

const THRUST := 900.0
const BOOST := 2.0
const MAX_SPEED := 900.0
const DRAG := 0.985
const GRAV := 900.0
const CAPTURE_SPEED := 640.0
const ORBIT_SPEED := 240.0
const LEAVE_PUSH := 0.6
const WORLD_SIZE := Vector2(9600, 7900)
const SUN := WORLD_SIZE * 0.5
const EARTH_YEAR := 60.0
const ORBIT_FLATTENING := 0.8
const MOON_DAY := 2.5

const WORLDS := [
	{"name": "Mercury", "distance": 420, "period": 0.241, "parent": -1, "r": 28.0, "col": Color(0.62, 0.6, 0.58),
		"facts": ["Type: planet", "Size: 4,879 km across", "Moons: none", "From the Sun: 58 million km", "One year: 88 Earth days"],
		"prose": "Mercury has almost no air, so nothing holds the heat in. Its days are hotter than an oven and its nights are colder than any freezer.",
		"tags": ["planet", "no_moons", "no_air", "year_88"]},
	{"name": "Venus", "distance": 640, "period": 0.615, "parent": -1, "r": 36.0, "col": Color(0.93, 0.82, 0.55),
		"facts": ["Type: planet", "Size: 12,104 km across", "Moons: none", "From the Sun: 108 million km", "One year: 225 Earth days"],
		"prose": "Venus is wrapped in thick, poisonous clouds that trap the heat, which makes it the hottest planet. It is covered in volcanoes. It spins so slowly that one day there lasts longer than its whole year. Spacecraft have landed there, but none lasted much more than two hours in the heat.",
		"tags": ["planet", "no_moons", "landed", "thick_air", "volcano", "hottest"]},
	{"name": "Earth", "distance": 1020, "period": 1, "parent": -1, "r": 38.0, "col": Color(0.3, 0.55, 0.95),
		"facts": ["Type: planet", "Size: 12,742 km across", "Moons: 1", "From the Sun: 150 million km", "One year: 365 days"],
		"prose": "The only world we know of with living things. Most of it is covered in liquid water, and it has active volcanoes too.",
		"tags": ["planet", "life", "water", "volcano", "one_moon"]},
	{"name": "Moon", "distance": 210, "period": 27.3, "parent": 2, "r": 22.0, "col": Color(0.82, 0.82, 0.8),
		"facts": ["Type: moon", "Goes round: Earth", "Size: 3,475 km across", "Trip round Earth: 27 days"],
		"prose": "The only other world people have walked on. There is no air or wind, so their footprints are still there. Robot rovers have driven about on it too. The same side always faces Earth.",
		"tags": ["moon", "landed", "rovers", "no_air", "walked"]},
	{"name": "Mars", "distance": 1390, "period": 1.88, "parent": -1, "r": 32.0, "col": Color(0.88, 0.35, 0.22),
		"facts": ["Type: planet", "Size: 6,779 km across", "Moons: 2", "From the Sun: 228 million km", "One year: 687 Earth days"],
		"prose": "Mars is red because its dust is full of rust. It has the tallest volcano in the solar system, Olympus Mons, more than twice as tall as Mount Everest. Robot rovers drive about on it, taking photos and testing rocks.",
		"tags": ["planet", "volcano", "landed", "rovers", "olympus"]},
	{"name": "Ceres", "distance": 1560, "period": 4.6, "parent": -1, "r": 22.0, "col": Color(0.55, 0.53, 0.5),
		"facts": ["Type: dwarf planet", "Size: 940 km across", "Moons: none", "From the Sun: 414 million km", "One year: 4.6 Earth years"],
		"prose": "Ceres is the biggest thing in the asteroid belt, between Mars and Jupiter. It has bright white spots, which are salt left behind by salty water from inside it.",
		"tags": ["dwarf", "no_moons", "water", "no_air", "belt"]},
	{"name": "Jupiter", "distance": 2230, "period": 11.86, "parent": -1, "r": 90.0, "col": Color(0.85, 0.65, 0.45), "ring": 0.15,
		"facts": ["Type: planet", "Size: 139,820 km across", "Moons: over 90", "From the Sun: 778 million km", "One year: 12 Earth years"],
		"prose": "The biggest planet: more than a thousand Earths could fit inside. It is made mostly of gas, so there is nowhere to land. Its Great Red Spot is a storm bigger than Earth that has been spinning for well over a hundred years. It has faint rings too.",
		"tags": ["planet", "gas", "rings", "storms", "big_storm", "biggest"]},
	{"name": "Io", "distance": 265, "period": 1.77, "parent": 6, "r": 22.0, "col": Color(0.95, 0.85, 0.35),
		"facts": ["Type: moon", "Goes round: Jupiter", "Size: 3,643 km across", "Trip round Jupiter: 42 hours"],
		"prose": "Io is the most volcanic place in the solar system, with hundreds of volcanoes. Some throw lava and gas hundreds of kilometres up. Sulphur from the volcanoes paints it yellow and orange.",
		"tags": ["moon", "orbits_jupiter", "volcano", "sulphur"]},
	{"name": "Europa", "distance": 460, "period": 3.55, "parent": 6, "r": 21.0, "col": Color(0.88, 0.85, 0.78),
		"facts": ["Type: moon", "Goes round: Jupiter", "Size: 3,122 km across", "Trip round Jupiter: 3.5 days"],
		"prose": "Long cracks cross Europa’s icy shell. Under the ice is an ocean of salty water, with more water than all of Earth's oceans put together. Scientists wonder if something could live there.",
		"tags": ["moon", "orbits_jupiter", "water", "ice", "icy_cracks"]},
	{"name": "Saturn", "distance": 3220, "period": 29.46, "parent": -1, "r": 76.0, "col": Color(0.92, 0.8, 0.5), "ring": 0.9,
		"facts": ["Type: planet", "Size: 116,460 km across", "Moons: over 140", "From the Sun: 1.4 billion km", "One year: 29 Earth years"],
		"prose": "Saturn's rings are mostly ice, with billions of pieces of ice and rock, some as small as a grain of sand and some as big as a house. Saturn is so light for its size that it would float in a bath, if you could find one big enough.",
		"tags": ["planet", "gas", "rings", "would_float", "icy_rings"]},
	{"name": "Titan", "distance": 255, "period": 15.95, "parent": 9, "r": 26.0, "col": Color(0.9, 0.65, 0.3),
		"facts": ["Type: moon", "Goes round: Saturn", "Size: 5,150 km across", "Trip round Saturn: 16 days"],
		"prose": "Titan is bigger than the planet Mercury. It has thick orange air, and lakes and rivers full of liquid methane instead of water. It even rains methane. A probe called Huygens landed there in 2005.",
		"tags": ["moon", "thick_air", "landed", "methane_rain"]},
	{"name": "Uranus", "distance": 3680, "period": 84, "parent": -1, "r": 54.0, "col": Color(0.6, 0.85, 0.88), "ring": 0.35,
		"facts": ["Type: planet", "Size: 50,724 km across", "Moons: 28", "From the Sun: 2.9 billion km", "One year: 84 Earth years"],
		"prose": "Uranus rolls round the Sun on its side, like a ball. It was the first planet found with a telescope. Its air is the coldest of any planet, even colder than Neptune's.",
		"tags": ["planet", "gas", "rings", "on_its_side", "first_telescope"]},
	{"name": "Neptune", "distance": 4000, "period": 165, "parent": -1, "r": 52.0, "col": Color(0.25, 0.4, 0.9), "ring": 0.25,
		"facts": ["Type: planet", "Size: 49,244 km across", "Moons: 16", "From the Sun: 4.5 billion km", "One year: 165 Earth years"],
		"prose": "Neptune has the fastest winds in the solar system, much faster than a jet plane. It was found by maths: astronomers worked out where it had to be before anyone saw it through a telescope.",
		"tags": ["planet", "gas", "rings", "storms", "found_by_maths", "fastest_winds"]},
	{"name": "Triton", "distance": 225, "period": -5.88, "parent": 12, "r": 21.0, "col": Color(0.85, 0.82, 0.86),
		"facts": ["Type: moon", "Goes round: Neptune", "Size: 2,707 km across", "Trip round Neptune: 6 days"],
		"prose": "Triton goes round Neptune backwards, the only big moon that does. It is far from the Sun and covered in ice, and it has geysers that shoot dark plumes into its thin air.",
		"tags": ["moon", "ice", "far", "retrograde"]},
	{"name": "Pluto", "distance": 4300, "period": 248, "parent": -1, "r": 24.0, "col": Color(0.85, 0.75, 0.65),
		"facts": ["Type: dwarf planet", "Size: 2,377 km across", "Moons: 5", "From the Sun: about 5.9 billion km", "One year: 248 Earth years"],
		"prose": "Pluto was called a planet until 2006, when it became a dwarf planet. It is far out in the cold, and has a big heart-shaped plain of ice. A spacecraft called New Horizons flew past it in 2015.",
		"tags": ["dwarf", "ice", "far", "heart"]},
]

const PARCELS := [
	{"contents": "Lava lamp", "to": "Io", "text": "To a moon of Jupiter that has volcanoes.", "tags": ["orbits_jupiter", "volcano"]},
	{"contents": "Ocean postcards", "to": "Europa", "text": "To a moon of Jupiter that has water.", "tags": ["orbits_jupiter", "water"]},
	{"contents": "Oven timer", "to": "Venus", "text": "To a planet with no moons where a spacecraft has landed.", "tags": ["planet", "no_moons", "landed"]},
	{"contents": "Weather balloon", "to": "Titan", "text": "To a moon with thick air.", "tags": ["moon", "thick_air"]},
	{"contents": "Winter gloves", "to": "Pluto", "text": "To a dwarf planet far out in the cold.", "tags": ["dwarf", "far"]},
	{"contents": "Small telescope", "to": "Ceres", "text": "To a dwarf planet with no moons.", "tags": ["dwarf", "no_moons"]},
	{"contents": "Maths puzzle", "to": "Neptune", "text": "To the planet found by maths before anyone saw it.", "tags": ["found_by_maths"]},
	{"contents": "Ice scraper", "to": "Triton", "text": "To an icy moon far from the Sun.", "tags": ["moon", "ice", "far"]},
	{"contents": "Rover wheels", "to": "Mars", "text": "To a world with volcanoes where robots drive about.", "tags": ["volcano", "rovers"]},
	{"contents": "Dust bags", "to": "Moon", "text": "To a moon where robots have driven about.", "tags": ["moon", "rovers"]},
	{"contents": "Sun hat", "to": "Mercury", "text": "To a planet with no moons and almost no air.", "tags": ["planet", "no_moons", "no_air"]},
	{"contents": "Seed packet", "to": "Earth", "text": "To the only world we know with living things.", "tags": ["life"]},
	{"contents": "Storm kite", "to": "Jupiter", "text": "To the planet with a storm bigger than Earth.", "tags": ["big_storm"]},
	{"contents": "Bath toy", "to": "Saturn", "text": "To the planet that would float in a bath.", "tags": ["would_float"]},
	{"contents": "Toy top", "to": "Uranus", "text": "To the planet that rolls round the Sun on its side.", "tags": ["on_its_side"]},
	{"contents": "Heatproof mittens", "to": "Mercury", "text": "To the planet that takes only 88 days to go round the Sun.", "tags": ["year_88"]},
	{"contents": "Cloud goggles", "to": "Venus", "text": "To the hottest planet.", "tags": ["hottest"]},
	{"contents": "Rain boots", "to": "Earth", "text": "To the planet with exactly one moon.", "tags": ["one_moon"]},
	{"contents": "Footprint brush", "to": "Moon", "text": "To the moon where people have walked.", "tags": ["walked"]},
	{"contents": "Red crayons", "to": "Mars", "text": "To the home of Olympus Mons.", "tags": ["olympus"]},
	{"contents": "Salt shaker", "to": "Ceres", "text": "To the biggest world in the asteroid belt.", "tags": ["belt"]},
	{"contents": "Giant scarf", "to": "Jupiter", "text": "To the biggest planet.", "tags": ["biggest"]},
	{"contents": "Yellow paint", "to": "Io", "text": "To the moon coloured yellow by sulphur from its volcanoes.", "tags": ["sulphur"]},
	{"contents": "Ice skates", "to": "Europa", "text": "To the moon with long cracks across its icy shell.", "tags": ["icy_cracks"]},
	{"contents": "Ring polish", "to": "Saturn", "text": "To the planet whose rings are made mostly of ice.", "tags": ["icy_rings"]},
	{"contents": "Orange umbrella", "to": "Titan", "text": "To the moon where it rains methane.", "tags": ["methane_rain"]},
	{"contents": "Telescope lens", "to": "Uranus", "text": "To the first planet discovered with a telescope.", "tags": ["first_telescope"]},
	{"contents": "Wind socks", "to": "Neptune", "text": "To the planet with the fastest winds.", "tags": ["fastest_winds"]},
	{"contents": "Backwards badge", "to": "Triton", "text": "To the big moon that goes round its planet backwards.", "tags": ["retrograde"]},
	{"contents": "Heart stickers", "to": "Pluto", "text": "To the dwarf planet with a heart-shaped patch of ice.", "tags": ["heart"]},
]

var elapsed := 0.0
var positions := PackedVector2Array()
var velocities := PackedVector2Array()
var ship_pos := Vector2.ZERO
var ship_vel := Vector2.ZERO
var heading := 0.0
var thrusting := 0.0
var boosting := false
var orbit := -1
var orbit_dir := 1.0
var orbit_angle := 0.0
var leave_t := 0.0
var capture_cooldown := 0.0
var trail := PackedVector2Array()
var deck: Array = []
var riddle := 0
var stamps := {}
var album_open := false
var album_page := 0
var message := ""
var message_t := 0.0
var stars := PackedVector2Array()
var camera: Camera2D
var hud: Control
var planet_atlas: SubViewport
var bop_view: SubViewport
var view_3d := false


func _ready() -> void:
	_check_riddles()
	if InputMap.has_action("space_post_album"):
		InputMap.erase_action("space_post_album")
	InputMap.add_action("space_post_album")
	var album_key := InputEventKey.new()
	album_key.physical_keycode = KEY_TAB
	InputMap.action_add_event("space_post_album", album_key)
	var album_button := InputEventJoypadButton.new()
	album_button.button_index = JOY_BUTTON_Y
	InputMap.action_add_event("space_post_album", album_button)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 2200:
		stars.append(Vector2(rng.randf_range(-600, WORLD_SIZE.x + 600), rng.randf_range(-600, WORLD_SIZE.y + 600)))
	camera = Camera2D.new()
	camera.zoom = Vector2(1.05, 1.05)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	add_child(camera)
	camera.make_current()
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.draw.connect(_draw_hud)
	_build_planet_atlas()
	if not view_3d:
		_build_bop()
	add_child(PauseMenu.new())
	layer.add_child(hud)
	_restart()


func _build_planet_atlas() -> void:
	planet_atlas = SubViewport.new()
	planet_atlas.size = Vector2i(ATLAS_COLUMNS, 3) * ATLAS_TILE
	planet_atlas.own_world_3d = true
	planet_atlas.transparent_bg = true
	planet_atlas.msaa_3d = Viewport.MSAA_2X
	planet_atlas.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(planet_atlas)
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 3.0 * ATLAS_SPACING
	lens.position.z = 12.0
	planet_atlas.add_child(lens)
	lens.make_current()
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -30, 0)
	light.light_energy = 1.3
	planet_atlas.add_child(light)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(22, 40, 0)
	fill.light_energy = 0.55
	planet_atlas.add_child(fill)
	for i in WORLDS.size():
		var body := PlanetBody.new()
		@warning_ignore("integer_division")
		body.position = Vector3(i % ATLAS_COLUMNS - 2, 1 - i / ATLAS_COLUMNS, 0) * ATLAS_SPACING
		planet_atlas.add_child(body)
		body.build_body(WORLDS[i])


func _build_bop() -> void:
	bop_view = SubViewport.new()
	bop_view.size = Vector2i(384, 384)
	bop_view.own_world_3d = true
	bop_view.transparent_bg = true
	bop_view.msaa_3d = Viewport.MSAA_2X
	bop_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(bop_view)
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = 3.0
	lens.position.z = 12.0
	bop_view.add_child(lens)
	lens.make_current()
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -30, 0)
	light.light_energy = 1.3
	bop_view.add_child(light)
	bop_view.add_child(BopBody.new())


func _draw_planet(canvas: CanvasItem, index: int, centre: Vector2, radius: float) -> void:
	@warning_ignore("integer_division")
	var tile := Vector2(index % ATLAS_COLUMNS, index / ATLAS_COLUMNS) * ATLAS_TILE
	var size := Vector2.ONE * radius * ATLAS_SPACING
	canvas.draw_texture_rect_region(planet_atlas.get_texture(), Rect2(centre - size * 0.5, size),
		Rect2(tile, Vector2.ONE * ATLAS_TILE))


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


func _restart() -> void:
	elapsed = 0.0
	positions.resize(WORLDS.size())
	velocities.resize(WORLDS.size())
	_update_worlds(0.0)
	ship_pos = positions[0] + Vector2(40, 175)
	ship_vel = Vector2.ZERO
	heading = 0.0
	orbit = -1
	capture_cooldown = 0.0
	trail.clear()
	stamps.clear()
	album_open = false
	album_page = 0
	deck.clear()
	_next_parcel()
	camera.position = ship_pos
	camera.reset_smoothing()
	_say("Space Post! Read the address, find the world, deliver the parcel.", 4.0)


func _next_parcel() -> void:
	if deck.is_empty() and stamps.is_empty():
		deck = range(PARCELS.size())
		deck.shuffle()
	riddle = -1 if deck.is_empty() else deck.pop_back()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_restart()
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_V:
		get_tree().change_scene_to_file("res://prototype/space_post/space_post%s.tscn" % ("" if view_3d else "_3d"))
		return

	if event.is_action_pressed("ui_cancel") and album_open:
		album_open = false
	elif event.is_action_pressed("space_post_album"):
		album_open = not album_open
	elif album_open:
		var step := int(event.is_action_pressed("ui_right")) - int(event.is_action_pressed("ui_left"))
		album_page = wrapi(album_page + step, 0, WORLDS.size())


func _orbit_r(r: float) -> float:
	return r + maxf(40.0, r * 0.45)


func _update_worlds(delta: float) -> void:
	elapsed += delta
	for i in WORLDS.size():
		var world: Dictionary = WORLDS[i]
		var parent: int = world["parent"]
		var centre := SUN if parent < 0 else positions[parent]
		var parent_velocity := Vector2.ZERO if parent < 0 else velocities[parent]
		var period_scale := EARTH_YEAR if parent < 0 else MOON_DAY
		var angular_speed := TAU / (float(world["period"]) * period_scale)
		var direction := Vector2.from_angle(elapsed * angular_speed + i * 2.4)
		var radius: float = world["distance"]
		var shape := Vector2(1.0, ORBIT_FLATTENING) if parent < 0 else Vector2.ONE
		positions[i] = centre + direction * radius * shape
		velocities[i] = parent_velocity + Vector2(-direction.y, direction.x) * angular_speed * radius * shape


func _physics_process(delta: float) -> void:
	if album_open:
		return
	_update_worlds(delta)
	var stick := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	capture_cooldown = maxf(capture_cooldown - delta, 0.0)
	if orbit >= 0:
		_fly_orbit(stick, delta)
	else:
		_fly_free(stick, delta)
	camera.position = ship_pos
	if trail.is_empty() or trail[trail.size() - 1].distance_to(ship_pos) > 12.0:
		trail.append(ship_pos)
		if trail.size() > 80:
			trail.remove_at(0)


func _fly_free(stick: Vector2, delta: float) -> void:
	boosting = Input.is_action_pressed("act")
	var power := BOOST if boosting else 1.0
	thrusting = stick.length()
	ship_vel += stick * THRUST * power * delta
	for i in WORLDS.size():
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
		heading = ship_vel.angle()
	_keep_out_of_worlds()
	_keep_in_bounds()
	if capture_cooldown <= 0.0:
		_try_capture()


func _try_capture() -> void:
	var best := -1
	var best_d := INF
	for i in WORLDS.size():
		var w: Dictionary = WORLDS[i]
		var d := ship_pos.distance_to(positions[i])
		if d < _orbit_r(w["r"]) + 30.0 and d < best_d:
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
	_say("In orbit round %s." % w["name"], 1.5)


func _fly_orbit(stick: Vector2, delta: float) -> void:
	var w: Dictionary = WORLDS[orbit]
	var r := _orbit_r(w["r"])
	orbit_angle += orbit_dir * ORBIT_SPEED / r * delta
	var before := ship_pos
	ship_pos += velocities[orbit] * delta
	var target := positions[orbit] + Vector2.from_angle(orbit_angle) * r
	ship_pos = ship_pos.lerp(target, minf(1.0, delta * 5.0))
	ship_vel = (ship_pos - before) / maxf(delta, 0.0001)
	heading = orbit_angle + orbit_dir * PI * 0.5
	thrusting = 0.0
	boosting = false
	if Input.is_action_just_pressed("act"):
		_deliver(orbit)
	if stick.length() > LEAVE_PUSH:
		leave_t += delta
		if leave_t > 0.15:
			ship_vel = velocities[orbit] + stick.normalized() * 520.0
			orbit = -1
			capture_cooldown = 0.65
	else:
		leave_t = 0.0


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
				ship_vel -= n * into * 1.5


func _keep_in_bounds() -> void:
	if ship_pos.x < 0.0 or ship_pos.x > WORLD_SIZE.x:
		ship_pos.x = clampf(ship_pos.x, 0.0, WORLD_SIZE.x)
		ship_vel.x = 0.0
	if ship_pos.y < 0.0 or ship_pos.y > WORLD_SIZE.y:
		ship_pos.y = clampf(ship_pos.y, 0.0, WORLD_SIZE.y)
		ship_vel.y = 0.0


func _deliver(i: int) -> void:
	if riddle < 0:
		return
	var w: Dictionary = WORLDS[i]
	var rd: Dictionary = PARCELS[riddle]
	if w["name"] == rd["to"]:
		stamps[riddle] = true
		_next_parcel()
		_say("All parcels delivered!" if riddle < 0 else "Delivered to %s! A new stamp for the album." % w["name"], 3.0)
	else:
		_say("%s doesn't fit the address. Read its card - does it fit every clue?" % w["name"], 3.5)


func _nearest_readable() -> int:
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
	message_t = maxf(message_t - delta, 0.0)
	queue_redraw()
	hud.queue_redraw()


func _draw() -> void:
	if view_3d:
		return
	draw_rect(Rect2(Vector2(-2000, -2000), WORLD_SIZE + Vector2(4000, 4000)), Color(0.03, 0.04, 0.1))
	for s in stars:
		draw_circle(s, 2.0, Color(1, 1, 1, 0.6))
	draw_rect(Rect2(Vector2.ZERO, WORLD_SIZE), Color(1, 1, 1, 0.05), false, 4.0)
	for k in 4:
		draw_circle(SUN, 230.0 + k * 32.0, Color(1, 0.75, 0.3, 0.06))
	draw_circle(SUN, 220.0, Color(1, 0.82, 0.35))

	var font := ThemeDB.fallback_font
	for i in WORLDS.size():
		var w: Dictionary = WORLDS[i]
		var wp := positions[i]
		var r: float = w["r"]
		draw_arc(wp, _orbit_r(r) + 30.0, 0.0, TAU, 64, Color(1, 1, 1, 0.35 if i == orbit else 0.1), 2.0)
		if planet_atlas != null:
			_draw_planet(self, i, wp, r)
		draw_string(font, wp + Vector2(-100, r + 34), w["name"], HORIZONTAL_ALIGNMENT_CENTER, 200, 26, Color(1, 1, 1, 0.85))

	if trail.size() > 1:
		draw_polyline(trail, Color(0.6, 0.85, 1, 0.35), 4.0)
	_draw_ship()


func _draw_ship() -> void:
	var direction := Vector2.from_angle(heading)
	var side := direction.orthogonal()
	var length := 65.0 + 70.0 * thrusting * (1.6 if boosting else 1.0)
	for i in 3:
		var spread := float(i - 1) * 0.18
		var colour := Color("#2e9dff") if i == 1 else Color("#98d5ff")
		var start := ship_pos - direction * 15.0 + side * spread * 30.0
		var end := ship_pos - direction * length + side * spread * length
		draw_line(start, end, colour, 12.0 if i == 1 else 4.0, true)
	draw_circle(ship_pos, 40.0, Color(1.0, 0.8, 0.4, 0.12), true, -1.0, true)
	if bop_view != null:
		var pose := bop_pose()
		draw_set_transform(ship_pos, pose.x, Vector2(pose.y, 1.0 / pose.y))
		draw_texture_rect(bop_view.get_texture(), Rect2(-Vector2.ONE * 38.0, Vector2.ONE * 76.0), false)
		draw_set_transform(Vector2.ZERO)


func bop_pose() -> Vector2:
	var lean := clampf(ship_vel.x / MAX_SPEED, -1.0, 1.0) * 0.35
	var stretch := 1.0 + (0.12 if boosting else 0.05) * thrusting
	if orbit >= 0:
		stretch = 1.0 + sin(elapsed * 6.0) * 0.04
	return Vector2(lean, stretch)



func _draw_hud() -> void:
	var size := hud.get_viewport_rect().size
	var font := GameTheme.build().default_font
	var paper := Color(0.98, 0.95, 0.86)
	var ink := Color(0.15, 0.12, 0.1)
	var red := Color(0.75, 0.3, 0.25)

	if album_open:
		_draw_album(size, font, paper, ink)
		return

	var parcel := Rect2(24, 24, minf(780, size.x * 0.45), 176)
	_draw_panel(parcel, paper, red)
	var title: String = "All parcels delivered" if riddle < 0 else PARCELS[riddle]["contents"]
	hud.draw_string(font, parcel.position + Vector2(28, 49), title, HORIZONTAL_ALIGNMENT_LEFT, parcel.size.x - 56, 34, red)
	if riddle >= 0:
		hud.draw_multiline_string(font, parcel.position + Vector2(28, 96), PARCELS[riddle]["text"], HORIZONTAL_ALIGNMENT_LEFT, parcel.size.x - 56, 30, -1, ink)

	var tip := "Slow down near a world to orbit"
	if orbit >= 0:
		tip = "A / Space: deliver   •   Stick / WASD: fly away"
	_draw_panel(Rect2(24, 218, 780, 58), Color(0.06, 0.08, 0.16, 0.92))
	hud.draw_string(font, Vector2(44, 257), tip, HORIZONTAL_ALIGNMENT_LEFT, 740, 26, Color.WHITE)

	var show := orbit if orbit >= 0 else _nearest_readable()
	if show >= 0:
		_draw_card(WORLDS[show], _card_rect(size), font, orbit >= 0)

	_draw_panel(Rect2(12, size.y - 112, 710, 104), Color(0.06, 0.08, 0.16, 0.92))
	hud.draw_string(font, Vector2(24, size.y - 72), "Y / Tab: Album   %d / %d" % [stamps.size(), PARCELS.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)

	var mm := _map_rect(size)
	_draw_panel(mm, Color(0, 0, 0, 0.72))
	var scale := mm.size / WORLD_SIZE
	hud.draw_circle(mm.position + SUN * scale, 5.0, Color(1.0, 0.8, 0.35))
	for i in WORLDS.size():
		var w: Dictionary = WORLDS[i]
		var parent: int = w["parent"]
		var centre := SUN if parent < 0 else positions[parent]
		var radii := scale * float(w["distance"])
		if parent < 0:
			radii.y *= ORBIT_FLATTENING
		var points := PackedVector2Array()
		for segment in 65:
			points.append(mm.position + centre * scale + Vector2.from_angle(TAU * segment / 64.0) * radii)
		hud.draw_polyline(points, Color(1, 1, 1, 0.22), 1.0, true)
		hud.draw_circle(mm.position + positions[i] * scale, maxf(2.0, float(w["r"]) * 0.05), w["col"])
	hud.draw_circle(mm.position + ship_pos * scale, 4.0, Color.WHITE)

	hud.draw_string(font, Vector2(24, size.y - 12), "Stick / WASD: fly    Hold A / Space: boost    R: restart", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 1, 1, 0.7))
	if message_t > 0.0:
		hud.draw_string(font, Vector2(0, size.y * 0.5 + 180), message, HORIZONTAL_ALIGNMENT_CENTER, size.x, 30, Color(1, 1, 1))


func _card_rect(size: Vector2) -> Rect2:
	return Rect2(size.x - 600, 24, 576, 580)


func _map_rect(size: Vector2) -> Rect2:
	var map_size := Vector2(360, 242)
	return Rect2(size - map_size - Vector2(24, 34), map_size)


func hud_panels(size: Vector2) -> Array[Rect2]:
	var panels: Array[Rect2] = [Rect2(24, 24, 780, 252), Rect2(12, size.y - 112, 710, 104), _map_rect(size)]
	if orbit >= 0 or _nearest_readable() >= 0:
		panels.append(_card_rect(size))
	return panels


func _draw_album(size: Vector2, font: Font, paper: Color, ink: Color) -> void:
	hud.draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.06, 0.13, 0.97))
	var world: Dictionary = WORLDS[album_page]
	var page := Rect2((size - Vector2(700, 540)) * 0.5, Vector2(700, 540))
	_draw_panel(page, paper, Color(0.75, 0.3, 0.25))
	hud.draw_string(font, page.position + Vector2(0, 68), world["name"], HORIZONTAL_ALIGNMENT_CENTER, page.size.x, 42, ink)
	var slot := 0
	for i in PARCELS.size():
		if PARCELS[i]["to"] != world["name"]:
			continue
		var rect := Rect2(page.position + Vector2(105 + 265 * slot, 140), Vector2(225, 278))
		if stamps.has(i):
			_draw_stamp(rect, font, world, i)
		else:
			hud.draw_rect(rect, Color(0.6, 0.53, 0.42), false, 2.0)
			hud.draw_string(font, rect.position + Vector2(0, 144), PARCELS[i]["contents"], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 20, ink)
		slot += 1
	var navigation := "Left / Right: turn page     %d / %d     Y / Tab: close" % [album_page + 1, WORLDS.size()]
	hud.draw_string(font, page.position + Vector2(0, 499), navigation, HORIZONTAL_ALIGNMENT_CENTER, page.size.x, 21, ink)


func _draw_stamp(rect: Rect2, font: Font, world: Dictionary, index: int) -> void:
	var paper := Color(1.0, 0.99, 0.92)
	var ink := Color(0.13, 0.16, 0.27)
	var postmark := Color(0.36, 0.24, 0.25, 0.65)
	hud.draw_rect(rect, paper)
	for x in range(7, int(rect.size.x), 12):
		hud.draw_circle(rect.position + Vector2(x, 0), 4, Color(0.98, 0.95, 0.86))
		hud.draw_circle(Vector2(rect.position.x + x, rect.end.y), 4, Color(0.98, 0.95, 0.86))
	for y in range(7, int(rect.size.y), 12):
		hud.draw_circle(rect.position + Vector2(0, y), 4, Color(0.98, 0.95, 0.86))
		hud.draw_circle(Vector2(rect.end.x, rect.position.y + y), 4, Color(0.98, 0.95, 0.86))
	var frame := rect.grow(-17)
	hud.draw_rect(frame, ink)
	hud.draw_string(font, rect.position + Vector2(0, 51), "SPACE POST", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 24, paper)
	var globe := rect.get_center() - Vector2(0, 3)
	_draw_planet(hud, WORLDS.find(world), globe, 48)
	hud.draw_string(font, rect.position + Vector2(0, 225), PARCELS[index]["contents"], HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 17, paper)
	hud.draw_string(font, rect.position + Vector2(25, 252), "%d p" % (index + 1), HORIZONTAL_ALIGNMENT_LEFT, 75, 18, paper)
	var mark := rect.end - Vector2(46, 58)
	hud.draw_arc(mark, 30, 0.0, TAU, 48, postmark, 3.0, true)
	for line in 3:
		var offset := Vector2(25, line * 8 - 8)
		hud.draw_line(mark + offset, mark + offset + Vector2(32, 0), postmark, 2.0, true)


func _draw_card(w: Dictionary, rect: Rect2, font: Font, close: bool) -> void:
	var ink := Color(0.1, 0.1, 0.18)
	_draw_panel(rect, Color(1.0, 0.96, 0.84, 0.98 if close else 0.94), Color(w["col"]))
	var x := rect.position.x + 24.0
	var y := rect.position.y + 50.0
	hud.draw_string(font, Vector2(x, y), w["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, ink)
	_draw_planet(hud, WORLDS.find(w), rect.position + Vector2(rect.size.x - 62, 34), 24)
	y += 16.0
	hud.draw_rect(Rect2(x, y, rect.size.x - 48.0, 3), w["col"])
	y += 38.0
	for line in w["facts"]:
		hud.draw_string(font, Vector2(x, y), "•  " + line, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, ink)
		y += 32.0
	y += 14.0
	hud.draw_multiline_string(font, Vector2(x, y), w["prose"], HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 48.0, 22, -1, ink)
	if not close:
		hud.draw_string(font, Vector2(x, rect.end.y - 18.0), "Get into orbit to deliver here.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.4, 0.4, 0.5))


func _draw_panel(rect: Rect2, colour: Color, border: Color = Color.TRANSPARENT) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = colour
	box.set_corner_radius_all(28)
	box.anti_aliasing = true
	if border.a > 0.0:
		box.border_color = border
		box.set_border_width_all(4)
	hud.draw_style_box(box, rect)
