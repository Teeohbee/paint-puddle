class_name MazeHelper
extends RefCounted
## Notices when he's stuck: a good while without getting any nearer the finish than he's already been.

const SECONDS_OF_PATIENCE: float = 25.0

var solver: MazeSolver
## State -> moves left, worked out once so arriving in a cell costs nothing.
var steps_left: Dictionary[int, int]
var nearest: int
var seconds_stuck: float = 0.0


func _init(maze_solver: MazeSolver) -> void:
	solver = maze_solver
	steps_left = solver.steps_to_finish(solver.arrivals())
	nearest = steps_left[solver.state_of(solver.grid.start, 0)]


func arrived(cell: int, pressed: int) -> void:
	var left: int = steps_left.get(solver.state_of(cell, pressed), nearest)
	if left < nearest:
		nearest = left
		seconds_stuck = 0.0


## True once each time the patience runs out.
func wait(delta: float) -> bool:
	seconds_stuck += delta
	if seconds_stuck < SECONDS_OF_PATIENCE:
		return false
	seconds_stuck = 0.0
	return true
