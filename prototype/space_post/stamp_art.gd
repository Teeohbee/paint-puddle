extends RefCounted

const SpacePost := preload("space_post.gd")
const PlanetAtlas := preload("planet_atlas.gd")

const SHAPE := Vector2(0.83, 1.0)
const HOLES := Vector2i(10, 12)


static func parcel_named(contents: String) -> int:
	for i in SpacePost.PARCELS.size():
		if SpacePost.PARCELS[i]["contents"] == contents:
			return i
	return -1


## `size` is the stamp's height. Its planet only shows while a PlanetAtlas is in the tree.
static func draw(canvas: CanvasItem, parcel: int, centre: Vector2, size: float) -> void:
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
	if is_instance_valid(PlanetAtlas.current):
		var world := _world_for(parcel)
		PlanetAtlas.current.draw_planet(canvas, world, frame.get_center(), size * (0.19 if SpacePost.WORLDS[world].has("ring") else 0.25))
	var mark := frame.end - Vector2.ONE * size * 0.15
	var postmark := Color(1, 1, 1, 0.6)
	canvas.draw_arc(mark, size * 0.09, 0.0, TAU, 32, postmark, size * 0.012, true)
	for line in 3:
		var from := mark + Vector2(-0.06, line * 0.035 - 0.035) * size
		canvas.draw_line(from, from + Vector2(size * 0.12, 0), postmark, size * 0.01, true)


static func _world_for(parcel: int) -> int:
	for i in SpacePost.WORLDS.size():
		if SpacePost.WORLDS[i]["name"] == SpacePost.PARCELS[parcel]["to"]:
			return i
	return 0
