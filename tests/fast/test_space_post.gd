extends GameSuite
# Space Post inside the game shell: cards that fit on the screen, the album, and what a delivery does.

const SpacePost := preload("res://prototype/space_post/space_post.gd")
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

func press_key(key: Key) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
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

func test_album_opens_turns_and_closes() -> void:
	await open_space_post()
	await press("space_post_album")
	check(view.album.visible, "the album opens")
	var elapsed: float = view.sim.elapsed
	await frames(5)
	check(view.sim.elapsed == elapsed, "the worlds wait while the album is open")
	await press("ui_left")
	check(view.album.page == SpacePost.WORLDS.size() - 1, "left from the first page goes round to the last")
	await press("ui_right")
	check(view.album.page == 0, "right comes back")
	await press("space_post_album")
	check(not view.album.visible, "the album closes")
	await frames(5)
	check(view.sim.elapsed > elapsed, "the worlds move again")

func test_escape_closes_the_album_without_pausing() -> void:
	await open_space_post()
	await press("space_post_album")
	await press_key(KEY_ESCAPE)
	check(not view.album.visible, "Escape closes the album")
	check(not get_tree().paused, "and doesn't open the pause menu")
	await press_key(KEY_ESCAPE)
	check(get_tree().paused, "the next Escape pauses")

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
	check(view.sim.stamps.is_empty() and view.sim.riddle == riddle, "the wrong world sends the parcel back")
	view.sim.orbit = -1
	await orbit_world(right)
	await press("act")
	check(view.sim.stamps.has(riddle), "the right world gives a stamp")
	check(view.sim.riddle != riddle, "and the next parcel is ready")
