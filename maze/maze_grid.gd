class_name MazeGrid
extends RefCounted
## A maze as square cells, numbered along each row from the top left. Each cell remembers which of its four
## sides can be left by, so a side open from one cell only is a one-way gap.

const DIRECTIONS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var size: Vector2i
var start: int = 0
var finish: int = 0
## One bit for each of DIRECTIONS that a cell can be left by.
var exits: PackedByteArray = PackedByteArray()
## Hedges a button opens: {"cell", "direction", "button"}. A gate's place here is its bit in a pressed mask.
var gates: Array[Dictionary] = []
## Burrow cell -> its twin, both ways round.
var burrows: Dictionary[int, int] = {}


func _init(grid_size: Vector2i) -> void:
	size = grid_size
	exits.resize(size.x * size.y)


static func opposite(direction: int) -> int:
	return (direction + 2) % 4


func cell_count() -> int:
	return size.x * size.y


func cell_at(place: Vector2i) -> int:
	return place.y * size.x + place.x


func place_of(cell: int) -> Vector2i:
	return Vector2i(cell % size.x, cell / size.x)


## The cell on that side, or -1 off the edge of the maze.
func neighbour(cell: int, direction: int) -> int:
	var place: Vector2i = place_of(cell) + DIRECTIONS[direction]
	if place.x < 0 or place.y < 0 or place.x >= size.x or place.y >= size.y:
		return -1
	return cell_at(place)


func open_one_way(cell: int, direction: int) -> void:
	exits[cell] |= 1 << direction


func open(cell: int, direction: int) -> void:
	open_one_way(cell, direction)
	open_one_way(neighbour(cell, direction), opposite(direction))


func close(cell: int, direction: int) -> void:
	exits[cell] &= ~(1 << direction)
	exits[neighbour(cell, direction)] &= ~(1 << opposite(direction))


## Whether a cell can be left that way, with the gates in the mask open.
func can_leave(cell: int, direction: int, pressed: int = 0) -> bool:
	if exits[cell] & (1 << direction):
		return true
	if pressed == 0:
		return false
	var gate: int = gate_on(cell, direction)
	return gate >= 0 and pressed & (1 << gate) != 0


func is_one_way(cell: int, direction: int) -> bool:
	var other: int = neighbour(cell, direction)
	return other >= 0 and can_leave(cell, direction) and not can_leave(other, opposite(direction))


## Every one-way gap, as (cell, direction).
func one_way_sides() -> Array[Vector2i]:
	var sides: Array[Vector2i] = []
	for cell in cell_count():
		for direction in 4:
			if is_one_way(cell, direction):
				sides.append(Vector2i(cell, direction))
	return sides


func gate_on(cell: int, direction: int) -> int:
	for index in gates.size():
		var gate: Dictionary = gates[index]
		if gate.cell == cell and gate.direction == direction:
			return index
		if gate.cell == neighbour(cell, direction) and gate.direction == opposite(direction):
			return index
	return -1


## The gate a cell's button opens, or -1.
func button_at(cell: int) -> int:
	for index in gates.size():
		if gates[index].button == cell:
			return index
	return -1


func exit_count(cell: int) -> int:
	var count: int = 0
	for direction in 4:
		if exits[cell] & (1 << direction):
			count += 1
	return count


func is_special(cell: int) -> bool:
	return cell == start or cell == finish or burrows.has(cell) or button_at(cell) >= 0


## The same number for the same maze, to notice if a seed ever starts making a different one.
func fingerprint() -> int:
	return hash([size, start, finish, exits, gates, burrows])
