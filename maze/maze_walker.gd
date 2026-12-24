class_name MazeWalker
extends RefCounted
## Moves the blob round a maze. He steers freely, but is drawn to the middle of the path, and pressing towards
## an opening a little early or late still takes it, so corners are easy on a D-pad or a stick.

signal entered_cell(cell: int)

const SMALLEST_PUSH: float = 0.2
## A stick pushed at least this evenly between two directions counts as both, like a D-pad diagonal.
const DIAGONAL_EVENNESS: float = 0.5
## How far before a turning, in cells, he can already be holding the way he wants to go.
const EARLY_TURN: float = 0.95
const SECONDS_TO_TOP_SPEED: float = 0.09
const LINING_UP_RATE: float = 14.0

var grid: MazeGrid
var layout: MazeLayout
var position: Vector2
var velocity: Vector2 = Vector2.ZERO
var cell: int
## Which gates are open, one bit each.
var pressed: int = 0
var heading: int = -1
## The way last chosen while pressing a diagonal, kept until the next cell so he doesn't dither.
var diagonal_choice: int = -1


func _init(maze_layout: MazeLayout) -> void:
	layout = maze_layout
	grid = layout.grid
	put_in(grid.start)


func put_in(new_cell: int) -> void:
	cell = new_cell
	position = layout.centre_of(cell)
	velocity = Vector2.ZERO
	heading = -1
	diagonal_choice = -1


func step(push: Vector2, delta: float) -> void:
	var top_speed: float = layout.blob_speed()
	var way: int = way_to_go(push)
	var wanted: Vector2 = Vector2.ZERO
	if way >= 0:
		heading = way
		var forward: Vector2 = Vector2(MazeGrid.DIRECTIONS[way])
		var sideways: Vector2 = forward.orthogonal()
		var off_line: float = (position - layout.centre_of(cell)).dot(sideways)
		wanted = forward * minf(push.length(), 1.0) * top_speed
		wanted -= sideways * clampf(off_line * LINING_UP_RATE, -top_speed, top_speed)
	velocity = velocity.move_toward(wanted, top_speed / SECONDS_TO_TOP_SPEED * delta)
	move(velocity * delta, top_speed * delta)


## The direction to travel for a push, or -1 for staying put.
func way_to_go(push: Vector2) -> int:
	if push.length() < SMALLEST_PUSH:
		diagonal_choice = -1
		return -1
	var across: int = 1 if push.x > 0.0 else 3
	var along: int = 2 if push.y > 0.0 else 0
	var is_across_stronger: bool = absf(push.x) >= absf(push.y)
	var stronger: int = across if is_across_stronger else along
	var weaker: int = along if is_across_stronger else across
	var evenness: float = minf(absf(push.x), absf(push.y)) / maxf(absf(push.x), absf(push.y))
	if evenness < DIAGONAL_EVENNESS:
		diagonal_choice = -1
		return heading if not is_open(stronger) and is_turning_soon(stronger) else stronger
	if diagonal_choice >= 0 and is_open(diagonal_choice) and diagonal_choice in [stronger, weaker]:
		return diagonal_choice
	# Pressing two ways at once along a path means "that way at the next turning"
	var is_heading_across: bool = heading == 1 or heading == 3
	var turn: int = along if is_heading_across else across
	var straight_on: int = across if is_heading_across else along
	diagonal_choice = turn if is_open(turn) else straight_on
	return diagonal_choice if is_open(diagonal_choice) else stronger


func is_open(direction: int) -> bool:
	return grid.can_leave(cell, direction, pressed)


## Whether carrying on the way he's going brings him to an opening on that side any moment now.
func is_turning_soon(direction: int) -> bool:
	if heading < 0 or heading % 2 == direction % 2 or not is_open(heading):
		return false
	var next_cell: int = grid.neighbour(cell, heading)
	var distance: float = (layout.centre_of(next_cell) - position).dot(Vector2(MazeGrid.DIRECTIONS[heading]))
	return distance < layout.cell_size * EARLY_TURN and grid.can_leave(next_cell, direction, pressed)


## Sideways first, so he's lined up with an opening before he goes through it.
func move(by: Vector2, squeeze: float) -> void:
	var axes: Array[int] = [Vector2.AXIS_X, Vector2.AXIS_Y]
	if heading == 1 or heading == 3:
		axes.reverse()
	for axis in axes:
		move_along(axis, by[axis], squeeze)
	var now_in: int = layout.cell_near(position)
	if now_in != cell:
		cell = now_in
		diagonal_choice = -1
		entered_cell.emit(cell)


func move_along(axis: int, by: float, squeeze: float) -> void:
	var centre: Vector2 = layout.centre_of(cell)
	var room: float = layout.room_to_wander()
	var is_lined_up: bool = absf(position[1 - axis] - centre[1 - axis]) <= room + 0.5
	var back: int = 3 if axis == Vector2.AXIS_X else 0
	var onwards: int = 1 if axis == Vector2.AXIS_X else 2
	var furthest_back: float = -INF if is_lined_up and is_open(back) else -room
	var furthest_on: float = INF if is_lined_up and is_open(onwards) else room
	var old: float = position[axis] - centre[axis]
	var new: float = old + by
	# Just through a one-way gap he's still in the hedge: it squeezes him out rather than jumping him clear
	if old < furthest_back:
		new = maxf(new, minf(old + squeeze, furthest_back))
	elif old > furthest_on:
		new = minf(new, maxf(old - squeeze, furthest_on))
	elif new < furthest_back or new > furthest_on:
		new = clampf(new, furthest_back, furthest_on)
		velocity[axis] = 0.0
	position[axis] = centre[axis] + new
