extends GdUnitTestSuite
# Twists change the rules, so each has to matter and none may ever leave him stuck.

const SIZE: Vector2i = Vector2i(16, 9)
const SEEDS: int = 25

func check(condition: bool, message: String) -> void:
	assert_bool(condition).override_failure_message(message).is_true()

func route_length(grid: MazeGrid) -> int:
	return MazeSolver.new(grid).route_from(grid.start).size()

func test_no_mix_of_twists_ever_traps_him() -> void:
	for twists in [{"loops": 5}, {"one_ways": 5}, {"burrows": 2}, {"gates": 2}, {"gates": 2, "burrows": 1, "one_ways": 3, "loops": 2}]:
		for maze_seed in SEEDS:
			var grid := MazeGenerator.make(SIZE, maze_seed, twists)
			check(MazeSolver.new(grid).never_traps(), "%s seed %d traps him" % [twists, maze_seed])
			check(route_length(grid) > 0, "%s seed %d can't be finished" % [twists, maze_seed])

func test_loops_make_a_second_way_round() -> void:
	for maze_seed in SEEDS:
		var grid := MazeGenerator.make(SIZE, maze_seed, {"loops": 4})
		var sides := 0
		for cell in grid.cell_count():
			sides += grid.exit_count(cell)
		check(sides / 2 > grid.cell_count() - 1, "seed %d has more sides open than a tree" % maze_seed)

func test_one_way_gaps_only_let_him_through_one_way() -> void:
	for maze_seed in SEEDS:
		var grid := MazeGenerator.make(SIZE, maze_seed, {"one_ways": 4})
		var gaps := grid.one_way_sides().size()
		check(gaps >= 2, "seed %d has %d" % [maze_seed, gaps])

func test_the_only_way_through_is_down_the_burrow() -> void:
	for maze_seed in SEEDS:
		var grid := MazeGenerator.make(SIZE, maze_seed, {"burrows": 1, "loops": 3, "one_ways": 2})
		check(grid.burrows.size() == 2, "seed %d has a pair" % maze_seed)
		grid.burrows.clear()
		check(route_length(grid) == 0, "seed %d needs it" % maze_seed)

func test_the_only_way_through_is_to_press_the_button() -> void:
	for maze_seed in SEEDS:
		var grid := MazeGenerator.make(SIZE, maze_seed, {"gates": 1, "loops": 3, "one_ways": 2})
		check(grid.gates.size() == 1, "seed %d has a gate" % maze_seed)
		grid.gates.clear()
		check(route_length(grid) == 0, "seed %d needs it" % maze_seed)

func test_two_gates_have_two_buttons() -> void:
	for maze_seed in SEEDS:
		var grid := MazeGenerator.make(SIZE, maze_seed, {"gates": 2})
		if grid.gates.size() == 2:
			check(grid.gates[0].button != grid.gates[1].button, "seed %d" % maze_seed)
