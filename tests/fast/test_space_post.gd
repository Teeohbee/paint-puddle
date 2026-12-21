extends GameSuite
# Space Post inside the game shell: cards that fit on the screen, stamps and the Book, and names on the orbit lines.

const SpacePost := preload("res://prototype/space_post/space_post.gd")
const Book := preload("res://ui/book.gd")
const SCREEN := Rect2(0, 0, 1920, 1080)

var view: Node

func open_space_post() -> void:
	get_tree().change_scene_to_file("res://prototype/space_post/space_post.tscn")
	await frames(3)
	view = get_tree().current_scene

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

func test_every_world_card_fits_on_the_screen() -> void:
	await open_space_post()
	for world in SpacePost.WORLDS.size():
		var card: Rect2 = view.hud.card_rect(world)
		check(SCREEN.encloses(card), "%s's card fits: %s" % [SpacePost.WORLDS[world]["name"], card])
		for panel: Rect2 in view.hud.fixed_panels():
			check(not card.intersects(panel), "%s's card is clear of %s" % [SpacePost.WORLDS[world]["name"], panel])

func test_every_riddle_fits_the_banner_on_one_line() -> void:
	await open_space_post()
	for parcel: Dictionary in SpacePost.PARCELS:
		check(view.hud.riddle_font_size(parcel["text"]) >= 34, "'%s' fits at a readable size" % parcel["text"])

func test_only_the_right_world_takes_the_parcel() -> void:
	await open_space_post()
	var riddle: int = view.sim.riddle
	var right := -1
	for world in SpacePost.WORLDS.size():
		if SpacePost.WORLDS[world]["name"] == SpacePost.PARCELS[riddle]["to"]:
			right = world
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
	view.sim._deliver(SpacePost.WORLDS.size() - 1)
	check(Book.is_finished("stamps"), "that finishes the Stamps part of the Book")
	check(view.sim.riddle >= 0, "and there are still parcels to deliver")

func test_every_parcel_has_its_own_stamp_name() -> void:
	var names := {}
	for parcel: Dictionary in SpacePost.PARCELS:
		names[parcel["contents"]] = true
	check(names.size() == SpacePost.PARCELS.size(), "stamps are saved by name, so names never repeat")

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

func test_orbit_names_keep_clear_and_point_the_shorter_way() -> void:
	await open_space_post()
	view.sim.capture_cooldown = 999.0
	for spot: Vector2 in [Vector2(700, 0), Vector2(-1100, 300), Vector2(0, -1500), Vector2(300, 1900), Vector2(2600, -400)]:
		view.sim.orbit = -1
		view.sim.ship_pos = SpacePost.SUN + spot
		view.sim.ship_vel = Vector2.ZERO
		await frames(90)
		var shown := 0
		var bop: Vector2 = view.to_screen(view.shown_ship)
		var boxes: Array[Rect2] = []
		for world in SpacePost.WORLDS.size():
			var box: Rect2 = view.orbit_names.box(world)
			if not box.has_area():
				continue
			shown += 1
			var who: String = SpacePost.WORLDS[world]["name"]
			check(SCREEN.encloses(box), "%s's name is on the screen: %s" % [who, box])
			check(not box.has_point(bop), "%s's name doesn't cover Bop" % who)
			for panel: Rect2 in view.hud.panels():
				check(not box.intersects(panel), "%s's name %s is clear of %s" % [who, box, panel])
			for other in boxes:
				check(not box.intersects(other), "%s's name doesn't cover another" % who)
			boxes.append(box)
			var way: float = view.orbit_names.way(world)
			var to_planet := wrapf(SpacePost.orbit_angle_of(world, view.shown_worlds[world]) - view.orbit_names.angle(world), -PI, PI)
			check(way == signf(to_planet), "%s's arrow points the shorter way round" % who)
		check(shown > 0, "some orbit is named from %s" % spot)
