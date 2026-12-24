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

# Three cells in a row, he starts in the middle, and the way right is a gate whose button is on the left
func test_a_button_opens_its_gate_for_good() -> void:
	var grid := MazeGrid.new(Vector2i(4, 1))
	grid.start = 1
	grid.finish = 3
	grid.open(0, 1)
	grid.open(2, 1)
	grid.gates.append({"cell": 1, "direction": 1, "button": 0})
	MazeMode.one_off = grid
	var mode: MazeMode = await start_maze(0)
	check(not mode.walker.is_open(1), "shut to begin with")
	mode.walker.put_in(0)
	mode.on_entered_cell(0)
	check(mode.buttons[0].is_pressed, "pressed")
	mode.walker.put_in(1)
	check(mode.walker.is_open(1), "open now")
	await await_millis(1200)
	check(mode.gates[0].openness > 0.9, "and it looks open")

func test_a_burrow_comes_out_of_its_twin_and_back() -> void:
	var grid := MazeGrid.new(Vector2i(6, 1))
	grid.finish = 5
	grid.open(0, 1)
	grid.open(1, 1)
	grid.open(3, 1)
	grid.open(4, 1)
	grid.burrows = {2: 3, 3: 2}
	MazeMode.one_off = grid
	var mode: MazeMode = await start_maze(0)
	for journey in [[2, 3], [3, 2]]:
		mode.walker.put_in(journey[0])
		mode.on_entered_cell(journey[0])
		check(not mode.blob.can_drive, "underground")
		await await_millis(1500)
		check(mode.walker.cell == journey[1] and mode.blob.can_drive, "out at %d" % journey[1])
		check(mode.blob.scale.is_equal_approx(Vector2.ONE), "full size again")

func test_a_butterfly_shows_the_way_once_he_has_been_stuck_a_while() -> void:
	var mode: MazeMode = await start_maze(3)
	mode.helper.seconds_stuck = MazeHelper.SECONDS_OF_PATIENCE - 1.0
	await frames(10)
	check(mode.find_children("*", "MazeGuide", true, false).is_empty(), "not yet")
	mode.helper.seconds_stuck = MazeHelper.SECONDS_OF_PATIENCE
	await frames(3)
	check(mode.effects_layer.get_children().any(func(child): return child is MazeGuide), "here it comes")
	check(mode.helper.seconds_stuck < 1.0, "then waits again")

func test_getting_nearer_the_finish_resets_the_wait() -> void:
	var grid := MazeGenerator.make(Vector2i(8, 5), 1)
	var solver := MazeSolver.new(grid)
	var route := solver.route_from(grid.start)
	var helper := MazeHelper.new(solver)
	helper.wait(10.0)
	helper.arrived(route[2], 0)
	check(helper.seconds_stuck == 0.0, "nearer")
	helper.wait(10.0)
	helper.arrived(route[1], 0)
	check(helper.seconds_stuck == 10.0, "going back doesn't count")
