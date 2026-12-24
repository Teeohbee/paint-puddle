extends SceneTree
## Looks for good mazes for MazeLevels: tries many seeds for each level's size and twists, and prints the best few.
## godot --headless --path . -s tools/pick_mazes.gd -- [first level] [last level]
## All of them take a few minutes one after another: run a few ranges side by side instead.

const SEEDS_TO_TRY: int = 400
## A few each, as two mazes the same size must not share a seed: they would be the same maze.
const SHOWN: int = 4
## How much of the maze the way through should cover: enough to be a journey, not a tour of every cell.
const ROUTE_SHARE: float = 0.36
## The controls reminder sits over this corner, so nothing that matters should start there.
const UNDER_THE_REMINDER: Rect2 = Rect2(0, 0, 220, 150)


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var levels: Array = load("res://maze/maze_levels.gd").LEVELS
	var first: int = int(args[0]) if args.size() > 0 else 1
	var last: int = int(args[1]) if args.size() > 1 else levels.size()
	for number in range(first, last + 1):
		var level: Dictionary = levels[number - 1]
		var tried: Array[Dictionary] = []
		for maze_seed in SEEDS_TO_TRY:
			tried.append(judge(level, maze_seed))
		tried.sort_custom(func(one, other): return one.score > other.score)
		for best in tried.slice(0, SHOWN):
			print("%d %s %s: %s" % [number, level.size, level.twists, best])
	quit()


func judge(level: Dictionary, maze_seed: int) -> Dictionary:
	var grid: RefCounted = load("res://maze/maze_generator.gd").make(level.size, maze_seed, level.twists)
	var solver: RefCounted = load("res://maze/maze_solver.gd").new(grid)
	var layout: RefCounted = load("res://maze/maze_layout.gd").new(grid)
	var route: Array[int] = solver.route_from(grid.start)
	var twists: Dictionary = level.twists
	var has_all_twists: bool = grid.gates.size() == twists.get("gates", 0) \
		and grid.burrows.size() == twists.get("burrows", 0) * 2 and grid.one_way_sides().size() == twists.get("one_ways", 0)
	var score: float = solver.choices_on(route) * 3.0 + solver.turns_on(route) + solver.dead_ends().size() * 0.5
	score -= absf(route.size() - grid.cell_count() * ROUTE_SHARE) * 1.5
	# Across the screen reads as a journey, and the finish wants to be somewhere he heads for
	score += absf(layout.centre_of(grid.finish).x - layout.centre_of(grid.start).x) / 100.0
	if UNDER_THE_REMINDER.has_point(layout.centre_of(grid.start)) or not has_all_twists or not solver.never_traps():
		score -= 1000.0
	return {"seed": maze_seed, "score": snappedf(score, 0.1), "route": route.size(),
		"choices": solver.choices_on(route), "dead_ends": solver.dead_ends().size()}
