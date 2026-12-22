extends RefCounted
## The planets as a flat picture, baked by tools/bake_planet_atlas.gd.

const TEXTURE := preload("planet_atlas.png")
const TILE := 384
const COLUMNS := 5
const SPACING := 4.6


static func draw_planet(canvas: CanvasItem, index: int, centre: Vector2, radius: float) -> void:
	@warning_ignore("integer_division")
	var tile := Vector2(index % COLUMNS, index / COLUMNS) * TILE
	var drawn := Vector2.ONE * radius * SPACING
	canvas.draw_texture_rect_region(TEXTURE, Rect2(centre - drawn * 0.5, drawn), Rect2(tile, Vector2.ONE * TILE))
