extends RefCounted

const FADED := Color(PaintColours.INK, 0.55)


static func draw_card(canvas: CanvasItem, rect: Rect2, colour := Color.WHITE, corner := 44) -> void:
	var card := StyleBoxFlat.new()
	card.bg_color = colour
	card.set_corner_radius_all(corner)
	card.shadow_color = Color(0, 0, 0, 0.2)
	card.shadow_size = 12
	card.shadow_offset = Vector2(0, 6)
	card.anti_aliasing = true
	canvas.draw_style_box(card, rect)


static func draw_centred(canvas: CanvasItem, font: Font, text: String, centre: Vector2, font_size: int, colour := PaintColours.INK) -> void:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string(font, centre + Vector2(-width * 0.5, font_size * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)


static func fitting_size(font: Font, text: String, width: float, largest: int, smallest: int) -> int:
	for font_size in range(largest, smallest, -2):
		if font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x <= width:
			return font_size
	return smallest


static func draw_parcel(canvas: CanvasItem, centre: Vector2, size: float) -> void:
	var box := Rect2(centre - Vector2(0.5, 0.36) * size, Vector2(1.0, 0.76) * size)
	var card := StyleBoxFlat.new()
	card.bg_color = Color(0.85, 0.64, 0.42)
	card.set_corner_radius_all(int(size * 0.12))
	card.anti_aliasing = true
	canvas.draw_style_box(card, box)
	canvas.draw_line(Vector2(centre.x, box.position.y), Vector2(centre.x, box.end.y), PaintColours.RED, size * 0.11)
	canvas.draw_line(Vector2(box.position.x, box.get_center().y), Vector2(box.end.x, box.get_center().y), PaintColours.RED, size * 0.11)
	var knot := Vector2(centre.x, box.position.y)
	for side in [-1.0, 1.0]:
		canvas.draw_arc(knot + Vector2(side * 0.15, -0.09) * size, size * 0.12, 0.0, TAU, 24, PaintColours.RED, size * 0.08, true)
