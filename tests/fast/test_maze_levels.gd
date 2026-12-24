extends GdUnitTestSuite
# The mazes he plays, in order. Their seeds are chosen, so these are the mazes and not just any.

const FRAME: float = 1.0 / 60.0

# If a Godot upgrade changes what a seed makes, this says so. The mazes would still work, but they'd be new ones
# nobody has looked at: rerun tools/pick_mazes.gd, or accept them and update these.
const FINGERPRINTS: Array[int] = [
	159582064, 3586048347, 772522235, 2054882183, 1772738279, 769443304,
	2598706266, 367213229, 3416215730, 1738833725, 1612367219, 2406486689,
	3346735171, 3018878121, 224447905, 3391082627, 3630459177, 3878183164,
	1325152894, 3636988426, 130632907, 2139680438, 3458720301, 3101576671,
	3892871414, 1020007671, 3403118085, 2716544391, 228683568, 412498413,
	230680151, 469685203, 3291300900, 2545878212, 1691286297, 853805939,
	99612509, 2475436913, 2346296388, 451646195, 372308762, 4194432974,
	4168448690, 629272994, 1797091191, 2986587520, 2892006987, 2611766338,
	2432051363, 2212532080, 1116741407, 2373815920, 1822311315, 3211872382,
	150114927, 3580895960, 1797654843, 4185766424, 369241775, 2112743547,
]

var grids: Array[MazeGrid] = []

func before() -> void:
	for level in MazeLevels.count():
		grids.append(MazeLevels.make(level))

func check(condition: bool, message: String) -> void:
	assert_bool(condition).override_failure_message(message).is_true()

func test_there_are_ten_rows_of_six() -> void:
	assert_int(MazeLevels.count()).is_equal(60)
	assert_int(MazeLevels.ROW_TIPS.size() * MazeLevels.PER_ROW).is_equal(60)

func test_the_mazes_are_the_ones_we_picked() -> void:
	var made: Array[int] = []
	for level in MazeLevels.count():
		made.append(grids[level].fingerprint())
	assert_array(made).is_equal(FINGERPRINTS)

func test_no_two_mazes_are_the_same_one_with_different_twists() -> void:
	var seen := {}
	for level in MazeLevels.LEVELS:
		check(not seen.has([level.size, level.seed]), "%s seed %d is used twice" % [level.size, level.seed])
		seen[[level.size, level.seed]] = true

func test_even_the_first_maze_has_wrong_turns_to_take() -> void:
	for level in MazeLevels.count():
		var solver := MazeSolver.new(grids[level])
		var choices := solver.choices_on(solver.route_from(solver.grid.start))
		check(choices >= 8, "maze %d has only %d choices on the way" % [level + 1, choices])

func test_every_maze_has_its_twists_and_never_traps_him() -> void:
	for level in MazeLevels.count():
		var grid := grids[level]
		var twists: Dictionary = MazeLevels.LEVELS[level].twists
		check(grid.gates.size() == twists.get("gates", 0), "maze %d gates" % (level + 1))
		check(grid.burrows.size() == twists.get("burrows", 0) * 2, "maze %d burrows" % (level + 1))
		check(MazeSolver.new(grid).never_traps(), "maze %d traps him" % (level + 1))

func test_the_controls_reminder_never_hides_the_blob_at_the_start() -> void:
	for level in MazeLevels.count():
		var layout := MazeLayout.new(MazeLevels.make(level))
		check(not Rect2(0, 0, 220, 150).has_point(layout.centre_of(layout.grid.start)), "maze %d" % (level + 1))

func test_every_maze_can_be_driven_on_the_d_pad() -> void:
	for level in MazeLevels.count():
		var walker := MazeWalker.new(MazeLayout.new(grids[level]))
		var seconds := drive(walker)
		check(walker.cell == walker.grid.finish, "maze %d: stopped in cell %d" % [level + 1, walker.cell])
		check(seconds < 60.0, "maze %d takes %d seconds even knowing the way" % [level + 1, seconds])

# Drives the shortest way, one direction at a time, turning only on reaching each cell. Returns the seconds taken.
func drive(walker: MazeWalker) -> float:
	var solver := MazeSolver.new(walker.grid)
	var push := next_push(walker, solver)
	var seconds := 0.0
	while walker.cell != walker.grid.finish and seconds < 120.0:
		var before := walker.cell
		walker.step(push, FRAME)
		seconds += FRAME
		if walker.cell != before:
			var button := walker.grid.button_at(walker.cell)
			if button >= 0:
				walker.pressed |= 1 << button
			if walker.grid.burrows.has(walker.cell):
				walker.put_in(walker.grid.burrows[walker.cell])
			push = next_push(walker, solver)
	return seconds

func next_push(walker: MazeWalker, solver: MazeSolver) -> Vector2:
	var direction := MazeSteering.next_direction(walker, solver)
	return Vector2(MazeGrid.DIRECTIONS[direction]) if direction >= 0 else Vector2.ZERO
