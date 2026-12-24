class_name MazeSteering
extends RefCounted
# Which way to go next along the shortest route, for tests that drive a maze.

# A place in MazeGrid.DIRECTIONS, or -1 when there's no way on.
static func next_direction(walker: MazeWalker, solver: MazeSolver) -> int:
	var grid := walker.grid
	var route := solver.route_from(walker.cell, walker.pressed)
	for direction in 4:
		var beside := grid.neighbour(walker.cell, direction)
		if route.size() > 1 and grid.can_leave(walker.cell, direction, walker.pressed) \
				and grid.burrows.get(beside, beside) == route[1]:
			return direction
	return -1
