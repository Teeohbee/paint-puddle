extends GameSuite
# Space Post inside the game shell: cards that fit on the screen, stamps and the Book, names on the orbit lines, and a solid Sun.

const SpacePost := preload("res://prototype/space_post/space_post.gd")
const Book := preload("res://ui/book.gd")
const ParcelDrawings := preload("res://prototype/space_post/parcel_drawings.gd")
const PlanetAtlas := preload("res://prototype/space_post/planet_atlas.gd")
const PlanetBody := preload("res://prototype/space_post/bop/planet.gd")
const SCREEN := Rect2(0, 0, 1920, 1080)

var view: Node

func open_space_post(already_flying := true) -> void:
	get_tree().change_scene_to_file("res://prototype/space_post/space_post.tscn")
	await frames(3)
	view = get_tree().current_scene
	view.sim.has_set_off = already_flying

func press(action: String) -> void:
	for pressed in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await frames(2)

func orbit_world(world: int) -> void:
	view.sim.ship_pos = view.sim.positions[world] + Vector2(view.sim.capture_r(SpacePost.WORLDS[world]["r"]) - 5.0, 0)
	view.sim.ship_vel = view.sim.velocities[world]
	view.sim.capture_cooldown = 0.0
	view.sim.leaving = -1
	await frames(3)

func test_the_instructions_wait_for_the_first_push() -> void:
	await open_space_post(false)
	var start: Vector2 = view.sim.ship_pos
	await frames(400)
	check(view.sim.message == SpacePost.INSTRUCTIONS and view.sim.message_t > 0.0, "the instructions stay up while nobody plays")
	check(not view.hud.message_rect(SpacePost.INSTRUCTIONS).intersects(view.hud.MAP), "clear of the map")
	check(view.sim.ship_pos == start and view.sim.orbit == -1, "and Bop waits where he started")
	Input.action_press("move_right", 1.0)
	await frames(30)
	check(view.sim.ship_pos != start and view.sim.message_t > 0.0, "he flies at the first push, with time left to finish reading")
	Input.action_release("move_right")
	await frames(240)
	check(view.sim.message_t == 0.0, "then the instructions go")

func test_no_world_sweeps_over_bop_before_he_sets_off() -> void:
	await open_space_post(false)
	for world in SpacePost.WORLDS.size():
		var closest := INF
		for step in 720:
			closest = minf(closest, view.sim.ship_pos.distance_to(SpacePost.point_on_orbit(world, TAU * step / 720.0)))
		check(closest > view.sim.capture_r(SpacePost.WORLDS[world]["r"]), "%s passes Bop by: %.0f" % [SpacePost.WORLDS[world]["name"], closest])

func test_the_full_card_only_opens_in_orbit() -> void:
	await open_space_post()
	view.sim.capture_cooldown = 999.0
	view.sim.ship_pos = view.sim.positions[5] + Vector2(260, 0)
	view.sim.ship_vel = view.sim.velocities[5]
	await frames(3)
	check(view.hud.name_plate_world() == 5 and view.hud.card_world() == -1, "flying past Jupiter shows its name alone")
	check(not view.hud.shows_deliver_prompt(), "with nothing to deliver to yet")
	view.sim.message_t = 0.0
	await orbit_world(5)
	check(view.hud.card_world() == 5 and view.hud.name_plate_world() == -1, "in orbit the card opens in its place")
	check(view.hud.shows_deliver_prompt(), "and A to deliver shows, with no message in the way")

func test_every_banner_says_to_deliver() -> void:
	await open_space_post()
	check(view.hud.errand(SpacePost.parcel_named("Slow clock")) == "Deliver the slow clock", "the banner starts with what to do")

func test_every_world_card_fits_on_the_screen() -> void:
	await open_space_post()
	for world in SpacePost.WORLDS.size():
		var card: Rect2 = view.hud.card_rect(world)
		check(SCREEN.encloses(card), "%s's card fits: %s" % [SpacePost.WORLDS[world]["name"], card])
		for panel: Rect2 in [view.hud.BANNER, view.hud.HINT, view.hud.MAP]:
			check(not card.intersects(panel), "%s's card is clear of %s" % [SpacePost.WORLDS[world]["name"], panel])

func test_every_riddle_fits_the_banner_on_one_line() -> void:
	await open_space_post()
	for parcel: Dictionary in SpacePost.PARCELS:
		check(view.hud.riddle_font_size(parcel["text"]) >= 34, "'%s' fits at a readable size" % parcel["text"])

func test_only_the_right_world_takes_the_parcel() -> void:
	await open_space_post()
	var riddle: int = view.sim.riddle
	var right := SpacePost.world_named(SpacePost.PARCELS[riddle]["to"])
	view.sim.orbit = -1
	await orbit_world((right + 1) % SpacePost.WORLDS.size())
	await press("act")
	check(GameSettings.found_in("stamps_collected").is_empty() and view.sim.riddle == riddle, "the wrong world sends the parcel back")
	view.sim.orbit = -1
	await orbit_world(right)
	await press("act")
	check(GameSettings.has_found("stamps_collected", SpacePost.PARCELS[riddle]["contents"]), "the right world gives a stamp")
	check(view.hud.stamp_shown() == riddle, "and says so")
	check(view.sim.riddle != riddle, "and the next parcel is ready")

func test_collected_stamps_are_not_dealt_again_until_all_are_found() -> void:
	for i in SpacePost.PARCELS.size() - 1:
		GameSettings.record_found("stamps_collected", SpacePost.PARCELS[i]["contents"])
	await open_space_post()
	var last := SpacePost.PARCELS.size() - 1
	check(view.sim.riddle == last, "only the missing stamp's parcel is left")
	await orbit_world(SpacePost.world_named(SpacePost.PARCELS[last]["to"]))
	await press("act")
	check(Book.is_finished("stamps"), "that finishes the Stamps part of the Book")
	check(view.sim.riddle >= 0, "and there are still parcels to deliver")

func test_every_parcel_has_its_own_stamp_name() -> void:
	var names := {}
	for parcel: Dictionary in SpacePost.PARCELS:
		names[parcel["contents"]] = true
	check(names.size() == SpacePost.PARCELS.size(), "stamps are saved by name, so names never repeat")

func test_every_parcel_has_a_picture_for_its_stamp() -> void:
	for parcel: Dictionary in SpacePost.PARCELS:
		check(ParcelDrawings.can_draw(parcel["contents"]), "%s has a picture" % parcel["contents"])

func test_the_3d_is_capped_at_1080p_and_only_in_space_post() -> void:
	await open_space_post()
	check(view.scale_3d_for(Vector2(3840, 2160)) == 0.5, "half size on a 4K screen")
	check(view.scale_3d_for(Vector2(3840, 2400)) == 0.5, "black bars don't count")
	check(view.scale_3d_for(Vector2(1920, 1080)) == 1.0 and view.scale_3d_for(Vector2(1280, 720)) == 1.0, "full size at 1080p and below")
	var window := get_tree().root
	var size_before := window.size
	window.size = Vector2i(3840, 2160)
	await frames(2)
	check(is_equal_approx(window.scaling_3d_scale, view.scale_3d_for(window.size)), "it follows the screen: %s at %s" % [window.scaling_3d_scale, window.size])
	get_tree().change_scene_to_file("res://ui/play_menu.tscn")
	await frames(3)
	check(window.scaling_3d_scale == 1.0, "everywhere else is back to normal")
	window.size = size_before

func test_the_baked_planets_cover_every_world() -> void:
	var rows := ceili(SpacePost.WORLDS.size() / float(PlanetAtlas.COLUMNS))
	check(PlanetAtlas.TEXTURE.get_size() == Vector2(PlanetAtlas.COLUMNS, rows) * PlanetAtlas.TILE, "a tile for each world: %s" % PlanetAtlas.TEXTURE.get_size())

func test_resetting_the_stamps_leaves_the_rest_of_the_book() -> void:
	GameSettings.record_found("stamps_collected", "Bath toy")
	GameSettings.record_found("words_spelled", "cat")
	GameSettings.record_found("book_parts_celebrated", "stamps")
	GameSettings.reset_part("stamps")
	check(GameSettings.found_in("stamps_collected").is_empty(), "the stamps are gone")
	check(not GameSettings.has_found("book_parts_celebrated", "stamps"), "and finishing them again gets confetti")
	check(GameSettings.has_found("words_spelled", "cat"), "but not the words")

func test_book_shows_the_stamps() -> void:
	GameSettings.record_found("stamps_collected", "Bath toy")
	get_tree().change_scene_to_file("res://ui/book.tscn")
	await frames(3)
	var book: Node = get_tree().current_scene
	for tile: MenuTile in book.find_children("*", "MenuTile", true, false):
		check(SCREEN.encloses(tile.get_global_rect()), "%s fits on the Book's first page" % tile.word)
	book.open_section("stamps")
	await frames(2)
	check(book.entry_tiles.size() == SpacePost.PARCELS.size(), "a place for every stamp")
	var found: Array = book.entry_tiles.filter(func(tile: MenuTile) -> bool: return not tile.is_locked)
	check(found.size() == 1 and found[0].picture == "stamp:Bath toy", "only the collected one shows")
	book.show_close_up(found[0])
	await frames(2)
	check(book.first_focus.word == "Bath toy" and book.first_focus.subtitle == "Saturn", "close up it says what it was and where it went")
	var big: MenuTile = book.first_focus
	var stamp_bottom: float = big.size.y * big.icon_height + minf(big.size.x, big.size.y) * big.icon_scale * 1.4 * 0.53
	var name_top: float = big.size.y * 0.76 - big.word_size_to_fit(big.size) * 0.8
	check(stamp_bottom < name_top, "and the name sits clear below the stamp")

func test_orbit_names_do_not_crowd_the_screen() -> void:
	await open_space_post()
	view.sim.capture_cooldown = 999.0
	for world in SpacePost.WORLDS.size():
		var own: Array = view.orbit_lines.names.filter(func(entry: Dictionary) -> bool: return entry["world"] == world)
		check(own.size() >= 2, "%s's line is named" % SpacePost.WORLDS[world]["name"])
		for step in 8:
			view.sim.orbit = -1
			view.sim.ship_pos = SpacePost.point_on_orbit(world, TAU * step / 8.0)
			view.sim.ship_vel = Vector2.ZERO
			await frames(2)
			view._sync(1.0, 0.0)
			var seen: Array = own.filter(func(entry: Dictionary) -> bool:
				return SCREEN.has_point(view.camera.unproject_position(entry["label"].global_position)))
			check(seen.size() <= 2, "%s is named %d times at step %d" % [SpacePost.WORLDS[world]["name"], seen.size(), step])

func test_orbit_name_arrows_point_the_shorter_way() -> void:
	await open_space_post()
	for entry: Dictionary in view.orbit_lines.names:
		var planet := SpacePost.orbit_angle_of(entry["world"], view.shown_worlds[entry["world"]])
		var from: Vector3 = entry["label"].global_position
		var arrow: Vector3 = entry["arrow"].global_position
		var arrow_angle := SpacePost.orbit_angle_of(entry["world"], Vector2(arrow.x, arrow.z) / SpacePost.UNIT)
		var way := signf(wrapf(planet - float(entry["angle"]), -PI, PI))
		check(signf(wrapf(arrow_angle - float(entry["angle"]), -PI, PI)) == way,
			"%s's arrow at %s points the shorter way" % [SpacePost.WORLDS[entry["world"]]["name"], from])

func test_orbit_names_hide_while_bop_orbits() -> void:
	await open_space_post()
	var label: Label3D = view.orbit_lines.names[0]["label"]
	check(label.visible, "names show in open space")
	await orbit_world(2)
	await frames(60)
	check(view.sim.orbit == 2 and not label.visible, "they go once Bop is in orbit")
	view.sim.orbit = -1
	view.sim.capture_cooldown = 999.0
	await frames(60)
	check(label.visible, "and come back when he leaves")

func test_the_controls_hint_is_a_stick_that_follows_the_push() -> void:
	await open_space_post()
	var hint: ControlsHint = view.hud.hint
	check(hint.shows_stick and hint.glow.keys() == ["jump"], "a stick and A, with no arrows to light")
	Input.action_press("move_right", 0.6)
	await frames(30)
	var part_way: Vector2 = hint.stick_push
	Input.action_press("move_right", 1.0)
	await frames(30)
	check(part_way.x > 0.2 and part_way.x < 0.8, "a gentle push moves it part of the way: %s" % part_way)
	check(hint.stick_push.x > 0.95, "a full push moves it all the way: %s" % hint.stick_push)
	Input.action_release("move_right")
	await frames(30)
	check(hint.stick_push.length() < 0.05, "letting go springs it back: %s" % hint.stick_push)

func test_bop_cannot_fly_through_the_sun() -> void:
	await open_space_post()
	var ray: MeshInstance3D = view.sun.rays.get_child(0)
	var ray_tip: float = SpacePost.SUN_RADIUS * (ray.position.length() + ray.mesh.height * 0.5)
	check(SpacePost.SUN_ROOM > ray_tip + view.BOP_SCALE / SpacePost.UNIT, "the space kept round the Sun covers its rays and Bop")
	for step in 16:
		var from := Vector2.from_angle(TAU * step / 16.0)
		view.sim.orbit = -1
		view.sim.capture_cooldown = 999.0
		view.sim.ship_pos = SpacePost.SUN + from * 500.0
		view.sim.ship_vel = -from * SpacePost.MAX_SPEED * SpacePost.BOOST
		var closest := INF
		for tick in 40:
			await frames(1)
			closest = minf(closest, SpacePost.sun_distance(view.sim.ship_pos))
		check(closest >= SpacePost.SUN_ROOM - 0.1, "Bop stays out of the Sun from %s: %.1f" % [from, closest])

func test_mercury_s_orbit_clears_the_sun() -> void:
	await open_space_post()
	var reach: float = view.sim._orbit_r(SpacePost.WORLDS[0]["r"])
	for step in 72:
		for turn in 72:
			var at := SpacePost.point_on_orbit(0, TAU * step / 72.0) + Vector2.from_angle(TAU * turn / 72.0) * reach
			if SpacePost.sun_distance(at) < SpacePost.SUN_ROOM:
				check(false, "orbiting Mercury takes Bop into the Sun at %s" % at)
				return
	check(true, "Bop can orbit Mercury without touching the Sun")

func test_only_saturn_and_uranus_wear_rings() -> void:
	for world: Dictionary in SpacePost.WORLDS:
		var body: Node3D = PlanetBody.new()
		get_tree().root.add_child(body)
		body.build_body(world)
		var ring := body.find_child("RingPivot", true, false) as Node3D
		check((ring != null) == (world["name"] in ["Saturn", "Uranus"]), "%s looks the way Bop's does" % world["name"])
		if world["name"] == "Uranus" and ring != null:
			check(absf(ring.basis.y.normalized().y) < 0.5, "Uranus's ring stands on its side")
		body.free()
