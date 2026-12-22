extends RefCounted

const SpacePost := preload("space_post.gd")
const PlanetAtlas := preload("planet_atlas.gd")
const ParcelDrawings := preload("parcel_drawings.gd")

const SHAPE := Vector2(0.83, 1.0)
const HOLES := Vector2i(10, 12)


## `size` is the stamp's height. Its planet only shows while a PlanetAtlas is in the tree.
## Pass the canvas's own draw transform as `base`, as the item needs one on top of it.
static func draw(canvas: CanvasItem, parcel: int, centre: Vector2, size: float, base := Transform2D.IDENTITY) -> void:
	if parcel < 0:
		return
	var rect := Rect2(centre - SHAPE * size * 0.5, SHAPE * size)
	var tooth := size * 0.028
	canvas.draw_rect(rect, Color.WHITE)
	for x in HOLES.x:
		for y: float in [rect.position.y, rect.end.y]:
			canvas.draw_circle(Vector2(rect.position.x + rect.size.x * (x + 0.5) / HOLES.x, y), tooth, Color.WHITE, true, -1.0, true)
	for y in HOLES.y:
		for x: float in [rect.position.x, rect.end.x]:
			canvas.draw_circle(Vector2(x, rect.position.y + rect.size.y * (y + 0.5) / HOLES.y), tooth, Color.WHITE, true, -1.0, true)
	var frame := rect.grow(-size * 0.055)
	canvas.draw_rect(frame, PaintColours.RAINBOW[parcel % PaintColours.RAINBOW.size()].lerp(PaintColours.INK, 0.45))
	var mark := Vector2(frame.end.x, frame.position.y) + Vector2(-0.13, 0.13) * size
	var postmark := Color(1, 1, 1, 0.6)
	canvas.draw_arc(mark, size * 0.09, 0.0, TAU, 32, postmark, size * 0.012, true)
	for line in 3:
		var from := mark + Vector2(-0.06, line * 0.035 - 0.035) * size
		canvas.draw_line(from, from + Vector2(size * 0.12, 0), postmark, size * 0.01, true)
	var contents: String = SpacePost.PARCELS[parcel]["contents"]
	var is_worn := ParcelDrawings.WORN.has(contents)
	var world := SpacePost.world_named(SpacePost.PARCELS[parcel]["to"])
	var has_ring: bool = SpacePost.WORLDS[world].has("ring")
	var radius := size * (0.155 if has_ring else 0.23)
	var planet := frame.get_center() + (Vector2(0, 0.05) if is_worn else Vector2(-0.03 if has_ring else -0.07, -0.13)) * size
	if is_instance_valid(PlanetAtlas.current):
		PlanetAtlas.current.draw_planet(canvas, world, planet, radius)
	var item := Transform2D(0.0, Vector2.ONE * radius / 50.0, 0.0, planet) if is_worn \
		else Transform2D(0.0, Vector2.ONE * size / 265.0, 0.0, frame.get_center() + Vector2(0.11, 0.2) * size)
	canvas.draw_set_transform_matrix(base * item)
	ParcelDrawings.draw(canvas, contents)
	canvas.draw_set_transform_matrix(base)
