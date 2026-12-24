class_name MazeShapes
extends RefCounted
## The colour and shape that say which button opens which gate, so it never rests on colour alone.

const COLOURS: Array[Color] = [PaintColours.BLUE, PaintColours.ORANGE, PaintColours.MAGENTA]


static func colour_of(index: int) -> Color:
	return COLOURS[index % COLOURS.size()]


## A white circle, triangle or square, for the first, second and third.
static func draw(canvas: CanvasItem, index: int, centre: Vector2, size: float) -> void:
	match index % 3:
		0:
			canvas.draw_circle(centre, size * 0.8, Color.WHITE, true, -1.0, true)
		1:
			var points: PackedVector2Array = PackedVector2Array()
			for corner in 3:
				points.append(centre + Vector2(0, size * 0.12) + Vector2.from_angle(-PI / 2.0 + corner * TAU / 3.0) * size)
			canvas.draw_colored_polygon(points, Color.WHITE)
		2:
			canvas.draw_rect(Rect2(centre - Vector2.ONE * size * 0.72, Vector2.ONE * size * 1.44), Color.WHITE)
