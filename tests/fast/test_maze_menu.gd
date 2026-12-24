extends GameSuite
# The maze menu: sixty mazes on two pages, the hats and the surprise mazes, all reachable on the D-pad.

func open() -> MazeMenu:
	get_tree().change_scene_to_file("res://ui/maze_menu.tscn")
	await frames(4)
	return get_tree().current_scene

func focused() -> Control:
	return get_tree().root.gui_get_focus_owner()

func finish_mazes(count: int) -> void:
	GameSettings.record_progress("mazes_finished", count)

func test_only_the_first_maze_is_open_to_begin_with() -> void:
	var menu: MazeMenu = await open()
	check(not menu.maze_tiles[0].is_locked and menu.maze_tiles[1].is_locked, "maze 1 only")
	check(menu.surprise.is_locked, "no surprises yet")
	check(not menu.hats.is_locked, "but the dressing-up box can be looked in")
	check(focused() == menu.maze_tiles[0], "starts on maze 1")

func test_open_everything_opens_every_maze() -> void:
	GameSettings.set_setting("open_all_clock_rungs", 1)
	var menu: MazeMenu = await open()
	check(menu.maze_tiles.all(func(tile): return not tile.is_locked), "all open")

func test_finished_mazes_show_a_star_or_the_hat_won_there() -> void:
	finish_mazes(3)
	GameSettings.record_found("hats_won", "Bobble hat")
	var menu: MazeMenu = await open()
	check(menu.maze_tiles[0].has_gold_star and menu.maze_tiles[2].has_gold_star, "stars")
	check(menu.maze_tiles[1].badge == "hat:Bobble hat" and not menu.maze_tiles[1].has_gold_star, "a hat")
	check(not menu.maze_tiles[3].has_gold_star and focused() == menu.maze_tiles[3], "on to the next")

func test_everything_fits_and_nothing_overlaps() -> void:
	var menu: MazeMenu = await open()
	for page in 2:
		menu.maze_tiles[page * 30].grab_focus()
		await await_millis(600)
		check_tiles_fit(menu, page)

func check_tiles_fit(menu: MazeMenu, page: int) -> void:
	var tiles: Array[MenuTile] = [menu.back, menu.hats, menu.surprise]
	tiles.append_array(menu.maze_tiles.slice(page * 30, page * 30 + 30))
	for one in tiles.size():
		check(Rect2(0, 0, 1920, 1080).encloses(tiles[one].get_global_rect()), "tile %d on screen" % one)
		for other in one:
			check(not tiles[one].get_global_rect().intersects(tiles[other].get_global_rect()), "%d and %d overlap" % [one, other])

func test_the_d_pad_reaches_every_tile() -> void:
	var menu: MazeMenu = await open()
	var reached := reachable_from(focused())
	check(reached.size() == 63, "60 mazes, hats, surprise and Back: %d" % reached.size())

func test_down_from_the_last_row_turns_the_page_and_up_turns_it_back() -> void:
	var menu: MazeMenu = await open()
	menu.maze_tiles[26].grab_focus()
	check(menu.pages.page == 0 and menu.pages.arrows[1].visible and not menu.pages.arrows[0].visible, "more below")
	menu.maze_tiles[26].find_valid_focus_neighbor(SIDE_BOTTOM).grab_focus()
	check(focused() == menu.maze_tiles[32] and menu.pages.page == 1, "the tile below, on the next page")
	check(menu.pages.arrows[0].visible and not menu.pages.arrows[1].visible, "more above")
	check(menu.back.find_valid_focus_neighbor(SIDE_RIGHT) == menu.maze_tiles[42], "right from Back stays on this page")
	menu.maze_tiles[32].find_valid_focus_neighbor(SIDE_TOP).grab_focus()
	check(focused() == menu.maze_tiles[26] and menu.pages.page == 0, "and back up")

func test_it_opens_on_the_page_he_is_up_to() -> void:
	finish_mazes(40)
	var menu: MazeMenu = await open()
	check(focused() == menu.maze_tiles[40] and menu.pages.page == 1, "maze 41, on the second page")
	menu.open_hats()
	await await_signal_on(SceneManager, "scene_changed", [any()], 5000)
	while SceneManager.is_changing_scene:
		await get_tree().process_frame
	menu = await open()
	check(focused() == menu.hats and menu.pages.page == 1, "still the second page after the hats")

func test_coming_back_lands_where_he_was() -> void:
	finish_mazes(8)
	MazeMode.level_just_finished = 2
	var menu: MazeMenu = await open()
	check(focused() == menu.maze_tiles[3], "the maze after the one he replayed")
	menu.open_hats()
	await await_signal_on(SceneManager, "scene_changed", [any()], 5000)
	check(get_tree().current_scene is HatMenu, "the dressing-up box")
	while SceneManager.is_changing_scene:
		await get_tree().process_frame
	menu = await open()
	check(focused() == menu.hats, "back on the hats")

func test_a_surprise_maze_is_new_each_time_and_never_harder_than_he_has_done() -> void:
	finish_mazes(6)
	var menu: MazeMenu = await open()
	check(not menu.surprise.is_locked, "open after the first row")
	menu.play_surprise()
	await await_signal_on(SceneManager, "scene_changed", [any()], 5000)
	var mode: MazeMode = get_tree().current_scene
	check(mode.title() == "Surprise maze!" and mode.hat_to_win == "", "a surprise, with no hat")
	check(mode.level < 6 and mode.grid.gates.is_empty() and mode.grid.burrows.is_empty(), "like the ones he's done")
	check(mode.grid.fingerprint() != MazeLevels.make(mode.level).fingerprint(), "but a new one")
	while SceneManager.is_changing_scene:
		await get_tree().process_frame
	var first_surprise := mode.grid.fingerprint()
	mode.on_entered_cell(mode.grid.finish)
	check(GameSettings.get_progress("mazes_finished") == 6, "doesn't count as progress")
	mode.move_on()
	await await_signal_on(SceneManager, "scene_changed", [any()], 5000)
	check(get_tree().current_scene.grid.fingerprint() != first_surprise, "then another")
	check(MazeMode.is_surprise, "still surprises")

func test_a_numbered_maze_after_a_surprise_is_the_numbered_one() -> void:
	finish_mazes(6)
	MazeMode.is_surprise = true
	MazeMode.one_off = MazeLevels.make_another(4)
	MazeMode.play_level(1)
	await await_signal_on(SceneManager, "scene_changed", [any()], 5000)
	check(get_tree().current_scene.title() == "Maze 2", "maze 2")
	check(get_tree().current_scene.grid.fingerprint() == MazeLevels.make(1).fingerprint(), "the real one")

func test_resetting_the_maze_keeps_the_hats_and_the_other_way_round() -> void:
	finish_mazes(4)
	GameSettings.record_found("hats_won", "Bobble hat")
	Hats.wear("Bobble hat")
	GameSettings.reset_part("maze")
	check(GameSettings.get_progress("mazes_finished") == 0 and Hats.worn() == "Bobble hat", "mazes gone, hat stays")
	finish_mazes(4)
	GameSettings.reset_part("hats")
	check(GameSettings.get_progress("mazes_finished") == 4 and Hats.worn() == "" and not Hats.is_won("Bobble hat"), "hats gone, mazes stay")
