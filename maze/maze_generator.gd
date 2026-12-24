class_name MazeGenerator
extends RefCounted
## Makes a MazeGrid from a size and a seed: the same ones always make the same maze.

## How often the maze carries on from its newest cell rather than branching off an older one.
## Higher makes longer, windier paths; lower makes more short dead ends.
const WINDINESS: float = 0.8

var random: RandomNumberGenerator = RandomNumberGenerator.new()
var grid: MazeGrid
var solver: MazeSolver


## Twists are how many of each to try to fit: {"burrows": 1, "gates": 1, "one_ways": 3, "loops": 4}. A small
## maze may not have room for them all.
static func make(size: Vector2i, maze_seed: int, twists: Dictionary = {}) -> MazeGrid:
	var generator: MazeGenerator = MazeGenerator.new()
	generator.random.seed = maze_seed
	generator.grow(size)
	generator.add_twists(twists)
	return generator.grid


func grow(size: Vector2i) -> void:
	grid = MazeGrid.new(size)
	solver = MazeSolver.new(grid)
	carve_paths()
	place_start_and_finish()


## Grows one tree of paths through every cell, so there's exactly one way between any two.
func carve_paths() -> void:
	var first: int = random.randi_range(0, grid.cell_count() - 1)
	var visited: Dictionary[int, bool] = {first: true}
	var growing: Array[int] = [first]
	while not growing.is_empty():
		var index: int = growing.size() - 1 if random.randf() < WINDINESS else random.randi_range(0, growing.size() - 1)
		var cell: int = growing[index]
		var ways: Array[int] = []
		for direction in 4:
			var beside: int = grid.neighbour(cell, direction)
			if beside >= 0 and not visited.has(beside):
				ways.append(direction)
		if ways.is_empty():
			growing.remove_at(index)
			continue
		var way: int = pick(ways)
		var reached: int = grid.neighbour(cell, way)
		grid.open(cell, way)
		visited[reached] = true
		growing.append(reached)


## The two ends of the longest path, starting from whichever is further left.
func place_start_and_finish() -> void:
	var one_end: int = furthest_from(0)
	var other_end: int = furthest_from(one_end)
	var starts_first: bool = grid.place_of(one_end).x <= grid.place_of(other_end).x
	grid.start = one_end if starts_first else other_end
	grid.finish = other_end if starts_first else one_end


func furthest_from(cell: int) -> int:
	var distances: Dictionary[int, int] = solver.distances_from(cell)
	var furthest: int = cell
	for reached in distances:
		if distances[reached] > distances[furthest]:
			furthest = reached
	return furthest


func pick(from: Array[int]) -> int:
	return from[random.randi_range(0, from.size() - 1)]


## Gates and burrows first: both cut the only way through, so nothing after may open a way round them.
func add_twists(twists: Dictionary) -> void:
	for index in twists.get("gates", 0):
		add_gate()
	for index in twists.get("burrows", 0):
		add_burrow()
	add_shortcuts(twists.get("one_ways", 0), true)
	add_shortcuts(twists.get("loops", 0), false)


## Shuts a side somewhere along the way, with its button down a dead end before it.
func add_gate() -> void:
	for side in cuttable_sides():
		grid.close(side.cell, side.direction)
		var spots: Array[int] = far_dead_ends(side.cell)
		if spots.is_empty():
			grid.open(side.cell, side.direction)
			continue
		grid.gates.append({"cell": side.cell, "direction": side.direction, "button": spots[0]})
		if solver.never_traps():
			return
		grid.gates.pop_back()
		grid.open(side.cell, side.direction)


## Cuts the way in two, and joins the halves with a burrow from a dead end in each.
func add_burrow() -> void:
	for side in cuttable_sides():
		var beyond: int = grid.neighbour(side.cell, side.direction)
		grid.close(side.cell, side.direction)
		var near_spots: Array[int] = far_dead_ends(side.cell)
		var far_spots: Array[int] = far_dead_ends(beyond)
		if not near_spots.is_empty() and not far_spots.is_empty():
			var near: int = near_spots[0]
			var far: int = far_spots[0]
			grid.burrows[near] = far
			grid.burrows[far] = near
			if solver.never_traps():
				return
			grid.burrows.erase(near)
			grid.burrows.erase(far)
		grid.open(side.cell, side.direction)


## The sides crossed along the way that are safe to shut, those nearest the middle of it first.
func cuttable_sides() -> Array[Dictionary]:
	var route: Array[int] = solver.route_from(grid.start)
	var sides: Array[Dictionary] = []
	for index in route.size() - 1:
		var step: Vector2i = grid.place_of(route[index + 1]) - grid.place_of(route[index])
		var direction: int = MazeGrid.DIRECTIONS.find(step)
		# A burrow's two ends aren't side by side, and a button is passed there and back
		if direction < 0 or grid.gate_on(route[index], direction) >= 0:
			continue
		var share: float = float(index) / route.size()
		if share < 0.2 or share > 0.8:
			continue
		sides.append({"cell": route[index], "direction": direction, "off_middle": absf(share - 0.5) + random.randf() * 0.3})
	sides.sort_custom(func(one, other): return one.off_middle < other.off_middle)
	return sides


## Dead ends he can get to from a cell without gates or burrows, furthest first, that hold nothing yet.
func far_dead_ends(cell: int) -> Array[int]:
	var distances: Dictionary[int, int] = solver.distances_from(cell)
	var ends: Array[int] = []
	for end in solver.dead_ends():
		if distances.get(end, 0) >= 3:
			ends.append(end)
	ends.sort_custom(func(one, other): return distances[one] > distances[other] or (distances[one] == distances[other] and one < other))
	return ends


## Opens hedges between places that are a long way apart by path, both ways for a loop or one way for a gap.
## Only within one side of the gates and burrows, so they still have to be used.
func add_shortcuts(wanted: int, is_one_way: bool) -> void:
	if wanted == 0:
		return
	var sides: Array[Dictionary] = []
	for cell in grid.cell_count():
		if grid.is_special(cell):
			continue
		for direction in 4:
			var beside: int = grid.neighbour(cell, direction)
			if beside >= 0 and not grid.is_special(beside) and not grid.can_leave(cell, direction) \
					and not grid.can_leave(beside, MazeGrid.opposite(direction)) and grid.gate_on(cell, direction) < 0:
				sides.append({"cell": cell, "direction": direction, "order": random.randi()})
	sides.sort_custom(func(one, other): return one.order < other.order)
	var shortest_detour: int = (grid.size.x + grid.size.y) / 2
	var made: int = 0
	for side in sides:
		if made == wanted:
			return
		var beside: int = grid.neighbour(side.cell, side.direction)
		# The cheap check first, as measuring a detour floods the maze
		if has_opening_nearby(side.cell, beside) \
				or solver.distances_from(side.cell).get(beside, -1) < shortest_detour \
				or solver.distances_from(beside).get(side.cell, -1) < shortest_detour:
			continue
		if is_one_way:
			grid.open_one_way(side.cell, side.direction)
		else:
			grid.open(side.cell, side.direction)
		made += 1


## Keeps shortcuts apart, so they don't knock a hole in one corner of the maze.
func has_opening_nearby(cell: int, beside: int) -> bool:
	return grid.exit_count(cell) > 2 or grid.exit_count(beside) > 2
