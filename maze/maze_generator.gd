class_name MazeGenerator
extends RefCounted
## Makes a MazeGrid from a size and a seed: the same ones always make the same maze.

## How often the maze carries on from its newest cell rather than branching off an older one.
## Higher makes longer, windier paths; lower makes more short dead ends.
const WINDINESS: float = 0.8

var random: RandomNumberGenerator = RandomNumberGenerator.new()
var grid: MazeGrid
var solver: MazeSolver


static func make(size: Vector2i, maze_seed: int) -> MazeGrid:
	var generator: MazeGenerator = MazeGenerator.new()
	generator.random.seed = maze_seed
	generator.grow(size)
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
