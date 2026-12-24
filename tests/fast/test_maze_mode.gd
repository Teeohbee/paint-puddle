extends GameSuite
# One maze from start to flag: what finishing saves, and where it goes next.

func start_maze(level: int) -> MazeMode:
	MazeMode.level_to_play = level
	get_tree().change_scene_to_file(MazeMode.SCENE)
	await frames(3)
	return get_tree().current_scene

func finish(mode: MazeMode) -> void:
	mode.on_entered_cell(mode.grid.finish)
	await frames(3)

func test_he_starts_at_the_start_with_the_controls_showing() -> void:
	var mode: MazeMode = await start_maze(0)
	check(mode.walker.cell == mode.grid.start, "at the start")
	check(mode.controls_hint.is_visible_in_tree() and not mode.controls_hint.shows_jump, "D-pad reminder, no jump")
	check(mode.has_node("PauseMenu"), "can be paused")

func test_finishing_opens_the_next_maze_and_goes_to_it() -> void:
	var mode: MazeMode = await start_maze(0)
	await finish(mode)
	check(mode.is_cheering, "a cheer at the flag")
	check(GameSettings.get_progress("mazes_finished") == 1, "saved")
	check(MazeLevels.is_open(1) and not MazeLevels.is_open(2), "the next one opens")
	mode.move_on()
	mode.move_on()
	await await_signal_on(SceneManager, "scene_changed", [any()], 5000)
	check(get_tree().current_scene.level == 1, "on to the next maze, once")

func test_replaying_a_maze_leaves_progress_alone() -> void:
	GameSettings.record_progress("mazes_finished", 4)
	await finish(await start_maze(1))
	check(GameSettings.get_progress("mazes_finished") == 4, "still four")

func test_a_press_skips_the_cheer_but_not_straight_away() -> void:
	var mode: MazeMode = await start_maze(0)
	await finish(mode)
	var press := InputEventAction.new()
	press.action = "act"
	press.pressed = true
	mode._unhandled_input(press)
	check(not mode.has_moved_on, "too soon")
	mode.seconds_cheering = 1.0
	mode._unhandled_input(press)
	check(mode.has_moved_on, "now it does")

func test_the_paint_stays_where_he_has_been() -> void:
	var mode: MazeMode = await start_maze(0)
	var dabs_before := mode.trail.dabbed.size()
	mode.walker.position.x += 60.0
	await frames(2)
	var dabs_after := mode.trail.dabbed.size()
	check(dabs_after > dabs_before, "paints as he goes")
	await frames(120)
	check(mode.trail.dabbed.size() >= dabs_after, "and it's still there")
