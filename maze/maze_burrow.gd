class_name MazeBurrow
extends Node2D
## A burrow: a dark hole with a ring of pebbles the same colour as its twin's.

const COLOURS: Array[Color] = [PaintColours.MAGENTA, PaintColours.CYAN, PaintColours.YELLOW]
const EARTH: Color = Color(0.55, 0.38, 0.26)
const HOLE: Color = Color(0.2, 0.13, 0.12)

var colour: Color
var radius: float
var time: float = 0.0


func _init(cell: int, pair: int, layout: MazeLayout) -> void:
	colour = COLOURS[pair % COLOURS.size()]
	radius = layout.cell_size * 0.31
	position = layout.centre_of(cell)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.86))
	draw_circle(Vector2.ZERO, radius, EARTH, true, -1.0, true)
	draw_circle(Vector2(0, radius * 0.06), radius * 0.74, HOLE, true, -1.0, true)
	draw_circle(Vector2(0, radius * 0.18), radius * 0.56, HOLE.darkened(0.45), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	var pebbles: int = 9
	for pebble in pebbles:
		var at: Vector2 = Vector2.from_angle(TAU * pebble / pebbles) * radius * 0.93 * Vector2(1.0, 0.86)
		var size: float = radius * (0.19 + 0.025 * sin(time * 3.0 - pebble * TAU / pebbles))
		draw_circle(at, size + 2.0, PaintColours.INK, true, -1.0, true)
		draw_circle(at, size, colour, true, -1.0, true)
		draw_circle(at - Vector2(size, size) * 0.3, size * 0.35, Color(1, 1, 1, 0.6), true, -1.0, true)
