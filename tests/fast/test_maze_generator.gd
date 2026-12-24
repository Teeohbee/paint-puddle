extends GdUnitTestSuite
# The mazes themselves, with nothing drawn: what a seed makes, and finding the way through.

const SIZES: Array[Vector2i] = [Vector2i(6, 4), Vector2i(12, 7), Vector2i(24, 12)]

func check(condition: bool, message: String) -> void:
	assert_bool(condition).override_failure_message(message).is_true()

func test_the_same_seed_makes_the_same_maze() -> void:
	for size in SIZES:
		check(MazeGenerator.make(size, 7).fingerprint() == MazeGenerator.make(size, 7).fingerprint(), "%s twice" % size)
		check(MazeGenerator.make(size, 7).fingerprint() != MazeGenerator.make(size, 8).fingerprint(), "%s, another seed" % size)

func test_every_cell_can_be_reached() -> void:
	for size in SIZES:
		for maze_seed in 20:
			var grid := MazeGenerator.make(size, maze_seed)
			var reached := MazeSolver.new(grid).distances_from(grid.start)
			check(reached.size() == grid.cell_count(), "%s seed %d: %d reached" % [size, maze_seed, reached.size()])

func test_the_finish_is_a_proper_journey_from_the_start() -> void:
	for size in SIZES:
		for maze_seed in 20:
			var grid := MazeGenerator.make(size, maze_seed)
			var route := MazeSolver.new(grid).route_from(grid.start)
			check(route.size() >= size.x + size.y - 1, "%s seed %d: only %d cells" % [size, maze_seed, route.size()])
			check(grid.exit_count(grid.start) == 1 and grid.exit_count(grid.finish) == 1, "both ends are dead ends")

func test_the_route_only_goes_through_open_sides() -> void:
	var grid := MazeGenerator.make(Vector2i(24, 12), 3)
	var route := MazeSolver.new(grid).route_from(grid.start)
	check(route.front() == grid.start and route.back() == grid.finish, "start to finish")
	for index in route.size() - 1:
		var step := grid.place_of(route[index + 1]) - grid.place_of(route[index])
		check(grid.can_leave(route[index], MazeGrid.DIRECTIONS.find(step)), "step %d" % index)

func test_a_one_way_gap_lets_you_through_but_not_back() -> void:
	var grid := MazeGrid.new(Vector2i(2, 1))
	grid.open_one_way(0, 1)
	check(grid.can_leave(0, 1) and not grid.can_leave(1, 3), "right only")
	check(grid.is_one_way(0, 1) and not grid.is_one_way(1, 3), "and it knows it's one-way")

func test_the_solver_spots_a_trap() -> void:
	# start 0, finish 1, and a gap down into 3 with no way back
	var grid := MazeGrid.new(Vector2i(3, 2))
	grid.finish = 1
	grid.open(0, 1)
	check(MazeSolver.new(grid).never_traps(), "a plain path is safe")
	grid.open_one_way(0, 2)
	check(not MazeSolver.new(grid).never_traps(), "falling into 3 is stuck")
	grid.open(3, 1)
	grid.open_one_way(4, 0)
	check(MazeSolver.new(grid).never_traps(), "unless 4 leads back up to the finish")

func test_the_route_presses_the_button_first() -> void:
	# 1 is the start: the button is left at 0, the finish right at 2 behind a gate
	var grid := MazeGrid.new(Vector2i(3, 1))
	grid.start = 1
	grid.finish = 2
	grid.open(0, 1)
	grid.gates.append({"cell": 1, "direction": 1, "button": 0})
	var solver := MazeSolver.new(grid)
	assert_array(solver.route_from(1)).is_equal([1, 0, 1, 2])
	assert_array(solver.route_from(1, 1)).is_equal([1, 2])

func test_the_route_goes_down_a_burrow_and_out_of_its_twin() -> void:
	var grid := MazeGrid.new(Vector2i(4, 1))
	grid.finish = 3
	grid.open(0, 1)
	grid.open(2, 1)
	grid.burrows = {1: 2, 2: 1}
	assert_array(MazeSolver.new(grid).route_from(0)).is_equal([0, 2, 3])
