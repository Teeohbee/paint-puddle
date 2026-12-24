extends GameSuite
# Mazes can be driven on the D-pad alone, one direction at a time, turning only on reaching each cell.

const ACTIONS: Array[String] = ["move_up", "move_right", "move_down", "move_left"]

func test_the_first_maze_can_be_finished(timeout := 400000) -> void:
	await play(0)

func test_the_last_burrow_maze_can_be_finished(timeout := 400000) -> void:
	await play(23)

func test_the_last_and_biggest_maze_can_be_finished(timeout := 400000) -> void:
	await play(59)

func test_a_maze_with_every_twist_can_be_finished(timeout := 400000) -> void:
	await play(56)

func play(level: int) -> void:
	MazeMode.level_to_play = level
	get_tree().change_scene_to_file(MazeMode.SCENE)
	await frames(3)
	await drive_to_the_finish(get_tree().current_scene)

func drive_to_the_finish(mode: MazeMode) -> void:
	var solver := MazeSolver.new(mode.grid)
	var frames_left: int = solver.route_from(mode.grid.start).size() * 60 + 300
	while not mode.is_cheering and frames_left > 0:
		press_towards_the_finish(mode, solver)
		await get_tree().physics_frame
		frames_left -= 1
	for action in ACTIONS:
		Input.action_release(action)
	check(mode.is_cheering, "%s finished, last in cell %d" % [mode.grid.size, mode.walker.cell])

func press_towards_the_finish(mode: MazeMode, solver: MazeSolver) -> void:
	for action in ACTIONS:
		Input.action_release(action)
	var direction := MazeSteering.next_direction(mode.walker, solver)
	if direction >= 0:
		Input.action_press(ACTIONS[direction])
