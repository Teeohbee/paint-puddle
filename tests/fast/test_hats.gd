extends GameSuite
# Hats are won in the mazes, tried on in the dressing-up box, and worn all over the game.

func open(scene_path: String) -> Node:
	get_tree().change_scene_to_file(scene_path)
	await frames(4)
	return get_tree().current_scene

func win(hats: Array[String]) -> void:
	for hat in hats:
		GameSettings.record_found("hats_won", hat)

func test_every_other_maze_has_a_hat_and_every_hat_a_maze() -> void:
	var hats: Array[String] = []
	for level in MazeLevels.count():
		if MazeLevels.hat_for(level) != "":
			hats.append(MazeLevels.hat_for(level))
	assert_array(hats).is_equal(Hats.ORDER)
	check(MazeLevels.hat_for(0) == "" and MazeLevels.level_with("Bobble hat") == 1, "the first is in maze 2")
	check(MazeLevels.level_with("Rainbow crown") == MazeLevels.count() - 1, "the best is in the very last")

func test_only_a_hat_he_has_won_can_be_worn() -> void:
	check(Hats.worn() == "", "bare-headed to begin with")
	Hats.wear("Pirate hat")
	check(Hats.worn() == "", "not his yet")
	win(["Pirate hat"])
	check(Hats.worn() == "Pirate hat", "now it is")

func test_the_hat_comes_back_after_a_restart() -> void:
	win(["Top hat"])
	Hats.wear("Top hat")
	GameSettings.load_from_disk()
	check(Hats.worn() == "Top hat", "still on")

func test_winning_a_hat_puts_it_on() -> void:
	MazeMode.level_to_play = 1
	var mode: MazeMode = await open(MazeMode.SCENE)
	check(mode.goal.hat == "Bobble hat", "waiting at the finish")
	mode.on_entered_cell(mode.grid.finish)
	check(Hats.is_won("Bobble hat") and Hats.worn() == "Bobble hat", "his the moment he arrives")
	await await_millis(1000)
	check(mode.blob.look.hat == "Bobble hat", "and on his head")
	check(mode.hud.get_children().any(func(child): return child is HatReveal), "with a big reveal")

func test_a_hat_already_won_leaves_a_flag() -> void:
	win(["Bobble hat"])
	MazeMode.level_to_play = 1
	var mode: MazeMode = await open(MazeMode.SCENE)
	check(mode.goal.hat == "", "just the flag")
	mode.on_entered_cell(mode.grid.finish)
	check(Hats.worn() == "", "and it doesn't change what he's wearing")

func test_the_hat_is_worn_all_over_the_game() -> void:
	win(["Wizard hat"])
	Hats.wear("Wizard hat")
	for scene in ["res://meadow/meadow.tscn", "res://paint/paint_studio.tscn", "res://tracing/tracing_mode.tscn",
			"res://hills/hills_level.tscn", MazeMode.SCENE]:
		var place := await open(scene)
		check(place.blob.look.hat == "Wizard hat", scene)

func test_player_two_keeps_the_bow_and_no_hat() -> void:
	win(["Wizard hat"])
	Hats.wear("Wizard hat")
	PlayerSession.choose_two_players(0, 1)
	var place := await open("res://paint/paint_studio.tscn")
	check(place.players[0].blob.look.hat == "Wizard hat", "player one's hat")
	check(place.players[1].blob.look.hat == "" and place.players[1].blob.look.wears_bow, "player two's bow")

func test_the_dressing_up_box_tries_on_and_wears() -> void:
	win(["Bobble hat", "Frog hat"])
	var menu: HatMenu = await open("res://ui/hat_menu.tscn")
	check(menu.hat_tiles.size() == 31, "every hat, and none")
	check(not menu.hat_tiles["Frog hat"].is_locked and menu.hat_tiles["Top hat"].is_locked, "only the ones he's won")
	menu.hat_tiles["Frog hat"].grab_focus()
	check(menu.look.hat == "Frog hat" and Hats.worn() == "", "trying on isn't wearing")
	menu.hat_tiles["Frog hat"].pressed.emit()
	check(Hats.worn() == "Frog hat", "picking is")
	menu.hat_tiles["Top hat"].grab_focus()
	check(menu.look.hat == "" and menu.name_label.text == "It's in Maze 14", "says where to find it: " + menu.name_label.text)
	menu.hat_tiles["Top hat"].pressed.emit()
	check(Hats.worn() == "Frog hat", "a locked one does nothing")
	menu.hat_tiles["No hat"].pressed.emit()
	check(Hats.worn() == "", "and off again")

func test_the_dressing_up_box_starts_on_the_hat_he_has_on_and_fits_the_screen() -> void:
	win(["Golden crown"])
	Hats.wear("Golden crown")
	var menu: HatMenu = await open("res://ui/hat_menu.tscn")
	check(get_tree().root.gui_get_focus_owner() == menu.hat_tiles["Golden crown"], "starts on the crown")
	for tile in menu.pages.tiles.slice(0, 16):
		check(Rect2(0, 0, 1920, 1080).encloses(tile.get_global_rect()), "on screen")

func test_the_dressing_up_box_has_a_second_page() -> void:
	win(["Rainbow crown"])
	Hats.wear("Rainbow crown")
	var menu: HatMenu = await open("res://ui/hat_menu.tscn")
	check(menu.pages.page == 1 and get_tree().root.gui_get_focus_owner() == menu.hat_tiles["Rainbow crown"], "opens on the page with the crown")
	for tile in menu.pages.tiles.slice(16):
		check(Rect2(0, 0, 1920, 1080).encloses(tile.get_global_rect()), "on screen")

func test_the_d_pad_reaches_every_hat() -> void:
	var menu: HatMenu = await open("res://ui/hat_menu.tscn")
	var reached := reachable_from(get_tree().root.gui_get_focus_owner())
	check(reached.size() == 32, "30 hats, no hat and Back: %d" % reached.size())

func test_every_hat_is_drawn() -> void:
	var source := FileAccess.get_file_as_string("res://blob/hats.gd")
	for hat in Hats.ORDER:
		check(source.contains('"%s": draw_' % hat), hat + " has a drawing")
