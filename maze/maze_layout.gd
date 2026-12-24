class_name MazeLayout
extends RefCounted
## Where a maze's cells are on the screen. The whole maze always fits, so more cells means smaller ones, and
## everything else (hedges, blob, speed) is sized from the cell.

const SCREEN: Vector2 = Vector2(1920, 1080)
const MARGIN: Vector2 = Vector2(48, 44)
const HEDGE_SHARE: float = 0.24
const BLOB_SHARE: float = 0.27
## The blob's size in the Meadow. He's never bigger than that.
const BIGGEST_BLOB: float = 57.0

var grid: MazeGrid
var cell_size: float
var origin: Vector2


func _init(maze_grid: MazeGrid) -> void:
	grid = maze_grid
	var room: Vector2 = (SCREEN - MARGIN * 2.0) / Vector2(grid.size)
	cell_size = floorf(minf(room.x, room.y))
	origin = ((SCREEN - Vector2(grid.size) * cell_size) / 2.0).floor()


func hedge_thickness() -> float:
	return cell_size * HEDGE_SHARE


func blob_radius() -> float:
	return minf(cell_size * BLOB_SHARE, BIGGEST_BLOB)


## How far the blob can be from the middle of a path before it touches a hedge.
func room_to_wander() -> float:
	return (cell_size - hedge_thickness()) / 2.0 - blob_radius()


## Quicker in a small maze, where the cells are bigger, but not as much quicker as they are bigger.
func blob_speed() -> float:
	return clampf(cell_size * 3.6, 280.0, 430.0)


func centre_of(cell: int) -> Vector2:
	return origin + (Vector2(grid.place_of(cell)) + Vector2(0.5, 0.5)) * cell_size


func cell_near(point: Vector2) -> int:
	var place: Vector2i = Vector2i(((point - origin) / cell_size).floor())
	return grid.cell_at(place.clamp(Vector2i.ZERO, grid.size - Vector2i.ONE))


## The middle of the side between a cell and the one next to it.
func side_centre(cell: int, direction: int) -> Vector2:
	return centre_of(cell) + Vector2(MazeGrid.DIRECTIONS[direction]) * cell_size / 2.0
