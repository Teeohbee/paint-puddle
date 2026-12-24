class_name MazeLevels
extends RefCounted
## The mazes in order. Each opens once the one before it is finished.
## New ones go on the end: progress is a count, so one put in the middle would count as done.

const LEVELS: Array[Dictionary] = [
	{"size": Vector2i(10, 6), "seed": 162},
	{"size": Vector2i(11, 6), "seed": 72},
	{"size": Vector2i(12, 7), "seed": 58},
	{"size": Vector2i(13, 7), "seed": 88},
	{"size": Vector2i(14, 8), "seed": 38},
	{"size": Vector2i(16, 8), "seed": 27},
]


static func count() -> int:
	return LEVELS.size()


static func make(index: int) -> MazeGrid:
	return MazeGenerator.make(LEVELS[index].size, LEVELS[index].seed)


static func is_open(index: int) -> bool:
	return index <= GameSettings.get_progress("mazes_finished") or GameSettings.get_setting("open_all_clock_rungs") == 1
