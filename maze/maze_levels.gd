class_name MazeLevels
extends RefCounted
## The mazes in order, six to a row. Each of the first five rows has its own twist, and the next five mix them.
## Each opens once the one before it is finished. tools/pick_mazes.gd finds the seeds. New mazes go on the end:
## progress is a count, so one put in the middle would count as done for anyone already past it.

const PER_ROW: int = 6

## Shown on the sign in the first maze of each row.
const ROW_TIPS: Array[String] = [
	"Find the way to the flag!",
	"Now there's more than one way round!",
	"One-way gaps! You can't go back through.",
	"Pop down a burrow and out of its twin!",
	"Press a button to open its gate!",
	"Lots of ways round, but some only go one way!",
	"More burrows! Which one goes where?",
	"Gates and one-way gaps together!",
	"Find the buttons down the burrows!",
	"Everything at once!",
]

const LEVELS: Array[Dictionary] = [
	{"size": Vector2i(10, 6), "seed": 162, "twists": {}},
	{"size": Vector2i(11, 6), "seed": 72, "twists": {}},
	{"size": Vector2i(12, 7), "seed": 58, "twists": {}},
	{"size": Vector2i(13, 7), "seed": 88, "twists": {}},
	{"size": Vector2i(14, 8), "seed": 38, "twists": {}},
	{"size": Vector2i(16, 8), "seed": 27, "twists": {}},
	{"size": Vector2i(12, 7), "seed": 281, "twists": {"loops": 2}},
	{"size": Vector2i(13, 7), "seed": 233, "twists": {"loops": 3}},
	{"size": Vector2i(14, 8), "seed": 232, "twists": {"loops": 3}},
	{"size": Vector2i(16, 8), "seed": 221, "twists": {"loops": 4}},
	{"size": Vector2i(17, 9), "seed": 273, "twists": {"loops": 5}},
	{"size": Vector2i(18, 9), "seed": 160, "twists": {"loops": 6}},
	{"size": Vector2i(13, 7), "seed": 65, "twists": {"one_ways": 2}},
	{"size": Vector2i(14, 8), "seed": 364, "twists": {"one_ways": 2}},
	{"size": Vector2i(16, 8), "seed": 1, "twists": {"one_ways": 3}},
	{"size": Vector2i(17, 9), "seed": 28, "twists": {"one_ways": 3, "loops": 1}},
	{"size": Vector2i(18, 10), "seed": 138, "twists": {"one_ways": 4, "loops": 2}},
	{"size": Vector2i(20, 10), "seed": 170, "twists": {"one_ways": 5, "loops": 2}},
	{"size": Vector2i(13, 7), "seed": 30, "twists": {"burrows": 1}},
	{"size": Vector2i(15, 8), "seed": 129, "twists": {"burrows": 1}},
	{"size": Vector2i(16, 9), "seed": 162, "twists": {"burrows": 1, "loops": 2}},
	{"size": Vector2i(18, 9), "seed": 162, "twists": {"burrows": 2}},
	{"size": Vector2i(20, 10), "seed": 202, "twists": {"burrows": 2, "one_ways": 2}},
	{"size": Vector2i(21, 11), "seed": 385, "twists": {"burrows": 2, "one_ways": 3, "loops": 2}},
	{"size": Vector2i(14, 8), "seed": 318, "twists": {"gates": 1}},
	{"size": Vector2i(16, 9), "seed": 260, "twists": {"gates": 1}},
	{"size": Vector2i(18, 10), "seed": 47, "twists": {"gates": 2}},
	{"size": Vector2i(20, 10), "seed": 56, "twists": {"gates": 2, "loops": 3}},
	{"size": Vector2i(22, 11), "seed": 191, "twists": {"gates": 2, "burrows": 1, "one_ways": 2}},
	{"size": Vector2i(24, 12), "seed": 206, "twists": {"gates": 3, "burrows": 1, "one_ways": 3, "loops": 3}},
	{"size": Vector2i(16, 9), "seed": 57, "twists": {"one_ways": 3, "loops": 3}},
	{"size": Vector2i(18, 9), "seed": 258, "twists": {"one_ways": 3, "loops": 4}},
	{"size": Vector2i(18, 10), "seed": 372, "twists": {"one_ways": 4, "loops": 4}},
	{"size": Vector2i(20, 10), "seed": 384, "twists": {"one_ways": 5, "loops": 4}},
	{"size": Vector2i(21, 11), "seed": 257, "twists": {"one_ways": 6, "loops": 5}},
	{"size": Vector2i(22, 11), "seed": 378, "twists": {"one_ways": 6, "loops": 6}},
	{"size": Vector2i(16, 9), "seed": 9, "twists": {"burrows": 2, "loops": 2}},
	{"size": Vector2i(18, 9), "seed": 28, "twists": {"burrows": 2, "loops": 3}},
	{"size": Vector2i(18, 10), "seed": 349, "twists": {"burrows": 2, "loops": 3}},
	{"size": Vector2i(20, 10), "seed": 76, "twists": {"burrows": 3, "loops": 3}},
	{"size": Vector2i(22, 11), "seed": 140, "twists": {"burrows": 3, "loops": 4}},
	{"size": Vector2i(24, 12), "seed": 302, "twists": {"burrows": 3, "loops": 5}},
	{"size": Vector2i(16, 9), "seed": 351, "twists": {"gates": 1, "one_ways": 2}},
	{"size": Vector2i(18, 9), "seed": 259, "twists": {"gates": 2, "one_ways": 2}},
	{"size": Vector2i(18, 10), "seed": 356, "twists": {"gates": 2, "one_ways": 3}},
	{"size": Vector2i(20, 10), "seed": 38, "twists": {"gates": 2, "one_ways": 4}},
	{"size": Vector2i(22, 11), "seed": 399, "twists": {"gates": 3, "one_ways": 4}},
	{"size": Vector2i(24, 12), "seed": 179, "twists": {"gates": 3, "one_ways": 5}},
	{"size": Vector2i(18, 9), "seed": 50, "twists": {"gates": 1, "burrows": 1}},
	{"size": Vector2i(18, 10), "seed": 4, "twists": {"gates": 2, "burrows": 1}},
	{"size": Vector2i(20, 10), "seed": 98, "twists": {"gates": 2, "burrows": 1}},
	{"size": Vector2i(21, 11), "seed": 146, "twists": {"gates": 2, "burrows": 2}},
	{"size": Vector2i(22, 11), "seed": 212, "twists": {"gates": 3, "burrows": 2}},
	{"size": Vector2i(24, 12), "seed": 245, "twists": {"gates": 3, "burrows": 2}},
	{"size": Vector2i(20, 10), "seed": 87, "twists": {"gates": 1, "burrows": 1, "one_ways": 2, "loops": 2}},
	{"size": Vector2i(21, 11), "seed": 188, "twists": {"gates": 2, "burrows": 1, "one_ways": 2, "loops": 2}},
	{"size": Vector2i(22, 11), "seed": 390, "twists": {"gates": 2, "burrows": 1, "one_ways": 3, "loops": 3}},
	{"size": Vector2i(22, 11), "seed": 94, "twists": {"gates": 2, "burrows": 2, "one_ways": 3, "loops": 3}},
	{"size": Vector2i(24, 12), "seed": 374, "twists": {"gates": 2, "burrows": 2, "one_ways": 4, "loops": 3}},
	{"size": Vector2i(24, 12), "seed": 146, "twists": {"gates": 3, "burrows": 2, "one_ways": 4, "loops": 4}},
]


static func count() -> int:
	return LEVELS.size()


static func make(index: int) -> MazeGrid:
	return MazeGenerator.make(LEVELS[index].size, LEVELS[index].seed, LEVELS[index].twists)


## A new maze every time, the same size and with the same twists as one of these.
static func make_another(index: int) -> MazeGrid:
	var grid: MazeGrid = null
	while grid == null or not is_fair(grid):
		grid = MazeGenerator.make(LEVELS[index].size, randi(), LEVELS[index].twists)
	return grid


static func is_fair(grid: MazeGrid) -> bool:
	return MazeSolver.new(grid).never_traps() and not is_under_the_reminder(grid)


## The controls reminder covers the top left corner, so he mustn't start there.
static func is_under_the_reminder(grid: MazeGrid) -> bool:
	return Rect2(0, 0, 220, 150).has_point(MazeLayout.new(grid).centre_of(grid.start))


static func row_of(index: int) -> int:
	return index / PER_ROW


static func tip_for(index: int) -> String:
	return ROW_TIPS[row_of(index)] if index % PER_ROW == 0 else ""


## The hat waiting at the end of every other maze, or "".
static func hat_for(index: int) -> String:
	return Hats.ORDER[index / 2] if index % 2 == 1 and index / 2 < Hats.ORDER.size() else ""


## The maze a hat is in, or -1.
static func level_with(hat: String) -> int:
	return range(count()).find_custom(func(index): return hat_for(index) == hat)


static func is_open(index: int) -> bool:
	return index <= GameSettings.get_progress("mazes_finished") or GameSettings.get_setting("open_all_clock_rungs") == 1
