class_name MazeSolver
extends RefCounted
## Finds the way through a MazeGrid. Which buttons are pressed changes what's open, so it searches cells and
## pressed buttons together: a state is the cell, plus the pressed mask times the number of cells.

var grid: MazeGrid


func _init(maze_grid: MazeGrid) -> void:
	grid = maze_grid


func state_of(cell: int, pressed: int) -> int:
	return pressed * grid.cell_count() + cell


## Every state one move away. Arriving on a button presses it, and arriving at a burrow comes out of its twin.
func next_states(state: int) -> Array[int]:
	var cell: int = state % grid.cell_count()
	var pressed: int = state / grid.cell_count()
	var states: Array[int] = []
	for direction in 4:
		if grid.can_leave(cell, direction, pressed):
			states.append(arrive(grid.neighbour(cell, direction), pressed))
	return states


func arrive(cell: int, pressed: int) -> int:
	var button: int = grid.button_at(cell)
	if button >= 0:
		pressed |= 1 << button
	return state_of(grid.burrows.get(cell, cell), pressed)


## The cells on the shortest way to the finish, both ends included. Empty when there's no way.
## A burrow shows as two cells that aren't neighbours.
func route_from(cell: int, pressed: int = 0) -> Array[int]:
	var first: int = state_of(cell, pressed)
	var came_from: Dictionary[int, int] = {first: -1}
	var queue: Array[int] = [first]
	var next: int = 0
	while next < queue.size():
		var state: int = queue[next]
		next += 1
		if state % grid.cell_count() == grid.finish:
			return walk_back(state, came_from)
		for reached in next_states(state):
			if not came_from.has(reached):
				came_from[reached] = state
				queue.append(reached)
	return []


func walk_back(state: int, came_from: Dictionary[int, int]) -> Array[int]:
	var route: Array[int] = []
	while state != -1:
		route.append(state % grid.cell_count())
		state = came_from[state]
	route.reverse()
	return route


## How many moves each cell is from this one; cells with no way there are missing.
func distances_from(cell: int) -> Dictionary[int, int]:
	var distances: Dictionary[int, int] = {cell: 0}
	var queue: Array[int] = [cell]
	var next: int = 0
	while next < queue.size():
		var from: int = queue[next]
		next += 1
		for direction in 4:
			if grid.can_leave(from, direction):
				var reached: int = grid.neighbour(from, direction)
				if not distances.has(reached):
					distances[reached] = distances[from] + 1
					queue.append(reached)
	return distances


## Every state he can get to from the start, with the states he can come to it from.
func arrivals() -> Dictionary[int, Array]:
	var first: int = state_of(grid.start, 0)
	var found: Dictionary[int, Array] = {first: []}
	var queue: Array[int] = [first]
	var next: int = 0
	while next < queue.size():
		var state: int = queue[next]
		next += 1
		for reached in next_states(state):
			if not found.has(reached):
				found[reached] = []
				queue.append(reached)
			found[reached].append(state)
	return found


## How many moves the finish is from each of these states; states that can't get there are missing.
func steps_to_finish(from: Dictionary[int, Array]) -> Dictionary[int, int]:
	var steps: Dictionary[int, int] = {}
	var queue: Array[int] = []
	for state in from:
		if state % grid.cell_count() == grid.finish:
			steps[state] = 0
			queue.append(state)
	var next: int = 0
	while next < queue.size():
		var state: int = queue[next]
		next += 1
		for before in from[state]:
			if not steps.has(before):
				steps[before] = steps[state] + 1
				queue.append(before)
	return steps


## Whether he can ever get stuck: true when the finish can be reached from everywhere the start can.
func never_traps() -> bool:
	var reachable: Dictionary[int, Array] = arrivals()
	return steps_to_finish(reachable).size() == reachable.size()


func dead_ends() -> Array[int]:
	var ends: Array[int] = []
	for cell in grid.cell_count():
		if grid.exit_count(cell) == 1 and not grid.is_special(cell):
			ends.append(cell)
	return ends


## Places on the way through with more than one way on: how many times he has to choose.
func choices_on(route: Array[int]) -> int:
	var choices: int = 0
	for cell in route:
		if grid.exit_count(cell) > 2:
			choices += 1
	return choices


func turns_on(route: Array[int]) -> int:
	var turns: int = 0
	for index in range(2, route.size()):
		var before: Vector2i = grid.place_of(route[index - 1]) - grid.place_of(route[index - 2])
		var after: Vector2i = grid.place_of(route[index]) - grid.place_of(route[index - 1])
		if before != after:
			turns += 1
	return turns
