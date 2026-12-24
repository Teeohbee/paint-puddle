class_name PageArrow
extends Control
## A bobbing arrow that says there are more tiles above or below. The D-pad just carries on past the last row; the
## arrow itself is only for a mouse.

signal chosen

const SIZE: Vector2 = Vector2(150, 44)

var direction: int
var time: float = 0.0


func _init(which_way: int) -> void:
	direction = which_way
	custom_minimum_size = SIZE
	size = SIZE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		chosen.emit()


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	var middle: Vector2 = SIZE / 2.0 + Vector2(0, direction * sin(time * 4.0) * 4.0)
	draw_arrow(middle, 1.35, Color.WHITE)
	draw_arrow(middle, 1.0, PaintColours.INK)


func draw_arrow(middle: Vector2, how_big: float, colour: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for corner in [Vector2(-34, -11), Vector2(34, -11), Vector2(0, 14)]:
		points.append(middle + corner * Vector2(1, direction) * how_big)
	draw_colored_polygon(points, colour)
