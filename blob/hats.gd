class_name Hats
extends RefCounted
## The hats he wins in the mazes and can wear all over the game. Each is drawn in the blob's own space: the
## body is a circle of 44 round zero, so the top of the head is at -44.
## New hats go on the end: the one he's wearing is saved as its place in this list.

const ORDER: Array[String] = [
	"Bobble hat", "Cowboy hat", "Chef's hat", "Flower crown", "Propeller cap",
	"Pirate hat", "Top hat", "Frog hat", "Viking helmet", "Wizard hat",
	"Unicorn horn", "Pineapple", "Space helmet", "Rainbow wig", "Golden crown",
	"Bunny ears", "Fire helmet", "Mushroom", "Bee antennae", "Sombrero",
	"Traffic cone", "Jester hat", "Shark hat", "Diver's mask", "Bird's nest",
	"Headphones", "Crash helmet", "Birthday cake", "Dinosaur hood", "Rainbow crown",
]

## Roughly the middle of most hats, for drawing one on its own.
const MIDDLE: Vector2 = Vector2(0, -56)
## The ones that come down round the blob instead of sitting on top.
const OTHER_MIDDLES: Dictionary[String, Vector2] = {
	"Space helmet": Vector2(0, -10), "Rainbow wig": Vector2(0, -36), "Flower crown": Vector2(0, -36),
	"Diver's mask": Vector2(6, -22), "Headphones": Vector2(0, -22), "Dinosaur hood": Vector2(0, -18),
	"Crash helmet": Vector2(0, -38), "Bunny ears": Vector2(0, -64), "Shark hat": Vector2(0, -50),
	"Traffic cone": Vector2(0, -61), "Birthday cake": Vector2(0, -64), "Rainbow crown": Vector2(0, -60),
}
const LINE: float = 3.0
const GOLD: Color = Color(1.0, 0.8, 0.25)
const LEATHER: Color = Color(0.72, 0.46, 0.27)


## The hat he's wearing, or "" for none.
static func worn() -> String:
	var place: int = GameSettings.get_progress("hat_worn") - 1
	return ORDER[place] if place >= 0 and place < ORDER.size() and is_won(ORDER[place]) else ""


static func wear(hat: String) -> void:
	GameSettings.record_progress("hat_worn", ORDER.find(hat) + 1)


static func is_won(hat: String) -> bool:
	return GameSettings.has_found("hats_won", hat)


## A hat on its own, centred on a point and about as wide as size.
static func draw_alone(canvas: CanvasItem, hat: String, centre: Vector2, size: float) -> void:
	var how_big: float = size / 96.0
	draw(canvas, hat, centre - OTHER_MIDDLES.get(hat, MIDDLE) * how_big, how_big)


## A hat for a blob whose middle is at a point.
static func draw(canvas: CanvasItem, hat: String, at: Vector2 = Vector2.ZERO, how_big: float = 1.0, tilt: float = 0.0) -> void:
	canvas.draw_set_transform(at, tilt, Vector2.ONE * how_big)
	match hat:
		"Bobble hat": draw_bobble_hat(canvas)
		"Cowboy hat": draw_cowboy_hat(canvas)
		"Chef's hat": draw_chefs_hat(canvas)
		"Flower crown": draw_flower_crown(canvas)
		"Propeller cap": draw_propeller_cap(canvas)
		"Pirate hat": draw_pirate_hat(canvas)
		"Top hat": draw_top_hat(canvas)
		"Frog hat": draw_frog_hat(canvas)
		"Viking helmet": draw_viking_helmet(canvas)
		"Wizard hat": draw_wizard_hat(canvas)
		"Unicorn horn": draw_unicorn_horn(canvas)
		"Pineapple": draw_pineapple(canvas)
		"Space helmet": draw_space_helmet(canvas)
		"Rainbow wig": draw_rainbow_wig(canvas)
		"Golden crown": draw_golden_crown(canvas)
		"Bunny ears": draw_bunny_ears(canvas)
		"Fire helmet": draw_fire_helmet(canvas)
		"Mushroom": draw_mushroom(canvas)
		"Bee antennae": draw_bee_antennae(canvas)
		"Sombrero": draw_sombrero(canvas)
		"Traffic cone": draw_traffic_cone(canvas)
		"Jester hat": draw_jester_hat(canvas)
		"Shark hat": draw_shark_hat(canvas)
		"Diver's mask": draw_divers_mask(canvas)
		"Bird's nest": draw_birds_nest(canvas)
		"Headphones": draw_headphones(canvas)
		"Crash helmet": draw_crash_helmet(canvas)
		"Birthday cake": draw_birthday_cake(canvas)
		"Dinosaur hood": draw_dinosaur_hood(canvas)
		"Rainbow crown": draw_rainbow_crown(canvas)
	canvas.draw_set_transform(Vector2.ZERO)


static func shape(canvas: CanvasItem, points: PackedVector2Array, colour: Color) -> void:
	canvas.draw_colored_polygon(points, colour)
	var outline: PackedVector2Array = points.duplicate()
	outline.append(points[0])
	canvas.draw_polyline(outline, PaintColours.INK, LINE, true)


static func ball(canvas: CanvasItem, centre: Vector2, radius: float, colour: Color) -> void:
	canvas.draw_circle(centre, radius + LINE * 0.8, PaintColours.INK, true, -1.0, true)
	canvas.draw_circle(centre, radius, colour, true, -1.0, true)


## A coloured line with an ink edge.
static func band(canvas: CanvasItem, points: PackedVector2Array, colour: Color, width: float, ink_width: float) -> void:
	canvas.draw_polyline(points, PaintColours.INK, ink_width, true)
	canvas.draw_polyline(points, colour, width, true)


static func oval(centre: Vector2, across: float, down: float) -> PackedVector2Array:
	return ThingDrawings.ellipse_points(centre, Vector2(across, down), 0.0, 32)


## Points along part of an oval, clockwise from one angle to another (0 is right, -PI / 2 is up).
static func arc(centre: Vector2, across: float, down: float, from: float, to: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for step in 32:
		var angle: float = lerpf(from, to, step / 31.0)
		points.append(centre + Vector2(cos(angle) * across, sin(angle) * down))
	return points


## A dome sitting on the head, flat along the bottom.
static func dome(bottom: float, across: float, height: float) -> PackedVector2Array:
	return arc(Vector2(0, bottom), across, height, PI, TAU)


static func star(centre: Vector2, radius: float) -> PackedVector2Array:
	return ThingDrawings.star_points(centre, radius, radius * 0.45)


static func draw_bobble_hat(canvas: CanvasItem) -> void:
	shape(canvas, dome(-28, 35, 42), PaintColours.BLUE)
	for stripe in [-34.0, 0.0, 34.0]:
		canvas.draw_line(Vector2(stripe * 0.62, -36), Vector2(stripe * 0.3, -64), PaintColours.CYAN, 6.0, true)
	shape(canvas, PackedVector2Array([Vector2(-38, -36), Vector2(38, -36), Vector2(38, -23), Vector2(-38, -23)]), Color.WHITE)
	for rib in range(-30, 31, 10):
		canvas.draw_line(Vector2(rib, -33), Vector2(rib, -26), Color(0.75, 0.82, 0.92), 3.0, true)
	ball(canvas, Vector2(0, -76), 12, Color.WHITE)
	canvas.draw_circle(Vector2(-3, -79), 5, Color(0.85, 0.92, 1.0), true, -1.0, true)


static func draw_cowboy_hat(canvas: CanvasItem) -> void:
	var brim: PackedVector2Array = PackedVector2Array([
		Vector2(-62, -44), Vector2(-52, -34), Vector2(-28, -27), Vector2(0, -25), Vector2(28, -27), Vector2(52, -34), Vector2(62, -44),
		Vector2(46, -40), Vector2(26, -38), Vector2(-26, -38), Vector2(-46, -40),
	])
	shape(canvas, PackedVector2Array([Vector2(-28, -34), Vector2(-24, -68), Vector2(-12, -76), Vector2(0, -68),
		Vector2(12, -76), Vector2(24, -68), Vector2(28, -34)]), LEATHER)
	canvas.draw_line(Vector2(-26, -43), Vector2(26, -43), PaintColours.RED, 8.0, true)
	shape(canvas, brim, LEATHER.lightened(0.08))
	canvas.draw_colored_polygon(star(Vector2(0, -44), 9), GOLD)


static func draw_chefs_hat(canvas: CanvasItem) -> void:
	for puff in [Vector2(-22, -64), Vector2(22, -64), Vector2(0, -74)]:
		ball(canvas, puff, 19, Color.WHITE)
	for puff in [Vector2(-22, -64), Vector2(22, -64), Vector2(0, -72), Vector2(0, -60)]:
		canvas.draw_circle(puff, 18, Color.WHITE, true, -1.0, true)
	shape(canvas, PackedVector2Array([Vector2(-28, -54), Vector2(28, -54), Vector2(30, -27), Vector2(-30, -27)]), Color(0.96, 0.97, 1.0))
	for pleat in [-15.0, 0.0, 15.0]:
		canvas.draw_line(Vector2(pleat, -50), Vector2(pleat, -32), Color(0.8, 0.83, 0.9), 3.0, true)


static func draw_flower_crown(canvas: CanvasItem) -> void:
	band(canvas, arc(Vector2(0, -20), 38, 20, PI, TAU), PaintColours.GREEN, 5.0, 10.0)
	var petals: Array[Color] = [PaintColours.YELLOW, PaintColours.MAGENTA, Color.WHITE, PaintColours.PURPLE, PaintColours.ORANGE]
	for flower in 5:
		var along: float = PI + PI * (flower + 0.5) / 5.0
		var centre: Vector2 = Vector2(0, -21) + Vector2(cos(along) * 38, sin(along) * 22)
		var radius: float = 11.0 if flower == 2 else 9.0
		for petal in 5:
			ball(canvas, centre + Vector2.from_angle(petal * TAU / 5.0 - PI / 2.0) * radius * 0.75, radius * 0.55, petals[flower])
		for petal in 5:
			canvas.draw_circle(centre + Vector2.from_angle(petal * TAU / 5.0 - PI / 2.0) * radius * 0.75, radius * 0.55, petals[flower], true, -1.0, true)
		canvas.draw_circle(centre, radius * 0.45, GOLD.darkened(0.1), true, -1.0, true)


static func draw_propeller_cap(canvas: CanvasItem) -> void:
	shape(canvas, dome(-28, 35, 32), PaintColours.RED)
	canvas.draw_colored_polygon(arc(Vector2(0, -29), 12, 29, PI, TAU), PaintColours.YELLOW)
	canvas.draw_polyline(arc(Vector2(0, -29), 12, 29, PI, TAU), PaintColours.INK, 2.0, true)
	shape(canvas, oval(Vector2(0, -27), 40, 6), PaintColours.BLUE)
	canvas.draw_line(Vector2(0, -60), Vector2(0, -74), PaintColours.INK, 5.0, true)
	var spin: float = cos(Time.get_ticks_msec() / 90.0)
	var reach: float = 8.0 + 26.0 * absf(spin)
	for side in [-1.0, 1.0]:
		shape(canvas, oval(Vector2(side * reach * 0.55, -75), reach * 0.5, 5.5), PaintColours.GREEN if side * spin > 0.0 else PaintColours.YELLOW)
	ball(canvas, Vector2(0, -75), 4, Color.WHITE)


static func draw_pirate_hat(canvas: CanvasItem) -> void:
	shape(canvas, PackedVector2Array([Vector2(-56, -32), Vector2(-40, -52), Vector2(-20, -66), Vector2(0, -74), Vector2(20, -66),
		Vector2(40, -52), Vector2(56, -32), Vector2(28, -27), Vector2(0, -25), Vector2(-28, -27)]), Color(0.27, 0.24, 0.38))
	canvas.draw_polyline(PackedVector2Array([Vector2(-51, -35), Vector2(-27, -31), Vector2(0, -29), Vector2(27, -31), Vector2(51, -35)]), GOLD, 4.0, true)
	for bone in [-1.0, 1.0]:
		canvas.draw_line(Vector2(-13 * bone, -40), Vector2(13 * bone, -54), Color.WHITE, 5.0, true)
	canvas.draw_circle(Vector2(0, -50), 10, Color.WHITE, true, -1.0, true)
	canvas.draw_rect(Rect2(-5, -44, 10, 6), Color.WHITE)
	for eye in [-4.0, 4.0]:
		canvas.draw_circle(Vector2(eye, -50), 2.7, Color(0.27, 0.24, 0.38), true, -1.0, true)


static func draw_top_hat(canvas: CanvasItem) -> void:
	var silk: Color = Color(0.36, 0.3, 0.52)
	shape(canvas, PackedVector2Array([Vector2(-25, -32), Vector2(-28, -82), Vector2(28, -82), Vector2(25, -32)]), silk)
	shape(canvas, oval(Vector2(0, -82), 28, 6), silk.lightened(0.18))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-25, -37), Vector2(-26, -49), Vector2(26, -49), Vector2(25, -37)]), PaintColours.MAGENTA)
	shape(canvas, oval(Vector2(0, -31), 45, 7), silk)
	canvas.draw_line(Vector2(-17, -74), Vector2(-16, -54), Color(1, 1, 1, 0.3), 5.0, true)


static func draw_frog_hat(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		ball(canvas, Vector2(side * 21, -58), 13, PaintColours.GREEN)
	shape(canvas, dome(-26, 38, 32), PaintColours.GREEN)
	for side in [-1.0, 1.0]:
		canvas.draw_circle(Vector2(side * 21, -58), 11.5, PaintColours.GREEN, true, -1.0, true)
		canvas.draw_circle(Vector2(side * 21, -60), 8, Color.WHITE, true, -1.0, true)
		canvas.draw_circle(Vector2(side * 21, -59), 4, PaintColours.INK, true, -1.0, true)
		canvas.draw_circle(Vector2(side * 27, -37), 4.5, Color(1.0, 0.6, 0.6, 0.8), true, -1.0, true)
	canvas.draw_polyline(arc(Vector2(0, -42), 14, 6, PI * 0.1, PI * 0.9), PaintColours.INK, 3.0, true)


static func draw_viking_helmet(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		shape(canvas, PackedVector2Array([Vector2(side * 30, -34), Vector2(side * 48, -42), Vector2(side * 54, -58), Vector2(side * 50, -78),
			Vector2(side * 41, -62), Vector2(side * 28, -52)]), PaintColours.CREAM)
	shape(canvas, dome(-28, 36, 38), Color(0.72, 0.77, 0.85))
	canvas.draw_line(Vector2(0, -32), Vector2(0, -64), Color(0.55, 0.6, 0.7), 8.0, true)
	shape(canvas, PackedVector2Array([Vector2(-39, -36), Vector2(39, -36), Vector2(39, -25), Vector2(-39, -25)]), GOLD)
	for stud in [-28.0, -10.0, 10.0, 28.0]:
		canvas.draw_circle(Vector2(stud, -30.5), 3, GOLD.darkened(0.35), true, -1.0, true)


static func draw_wizard_hat(canvas: CanvasItem) -> void:
	var cloth: Color = Color(0.42, 0.33, 0.85)
	shape(canvas, PackedVector2Array([Vector2(-31, -32), Vector2(-14, -66), Vector2(2, -92), Vector2(24, -98), Vector2(15, -82),
		Vector2(20, -62), Vector2(31, -32)]), cloth)
	canvas.draw_line(Vector2(-28, -40), Vector2(28, -40), GOLD, 7.0, true)
	shape(canvas, oval(Vector2(0, -31), 50, 8), cloth.lightened(0.1))
	canvas.draw_colored_polygon(star(Vector2(-6, -55), 7), PaintColours.YELLOW)
	canvas.draw_colored_polygon(star(Vector2(11, -72), 6), PaintColours.YELLOW)
	canvas.draw_colored_polygon(star(Vector2(15, -52), 4.5), PaintColours.YELLOW)


static func draw_unicorn_horn(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		shape(canvas, PackedVector2Array([Vector2(side * 36, -26), Vector2(side * 38, -58), Vector2(side * 16, -40)]), Color.WHITE)
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(side * 32, -34), Vector2(side * 34, -50), Vector2(side * 22, -40)]), Color(1.0, 0.7, 0.82))
	shape(canvas, PackedVector2Array([Vector2(-12, -38), Vector2(0, -96), Vector2(12, -38)]), Color(1.0, 0.93, 0.7))
	for band in 4:
		var low: float = -46.0 - band * 12.0
		var half: float = 12.0 * (low + 96.0) / 58.0
		canvas.draw_line(Vector2(-half, low), Vector2(half * 0.8, low - 6.0), GOLD.darkened(0.1), 3.5, true)
	var mane: Array[Color] = [PaintColours.MAGENTA, PaintColours.PURPLE, PaintColours.CYAN]
	for curl in 3:
		ball(canvas, Vector2(-14 + curl * 14, -40 + absf(curl - 1) * 3), 8, mane[curl])


static func draw_pineapple(canvas: CanvasItem) -> void:
	for leaf in [-0.75, 0.75, -0.38, 0.38, 0.0]:
		var tip: Vector2 = Vector2(0, -70) + Vector2.from_angle(-PI / 2.0 + leaf) * 32.0
		var across: Vector2 = Vector2.from_angle(leaf) * 7.0
		shape(canvas, PackedVector2Array([Vector2(leaf * 10, -66) - across, tip, Vector2(leaf * 10, -66) + across]), PaintColours.GREEN.darkened(0.12))
	shape(canvas, PackedVector2Array([Vector2(-32, -28), Vector2(-31, -48), Vector2(-20, -64), Vector2(0, -70), Vector2(20, -64),
		Vector2(31, -48), Vector2(32, -28), Vector2(0, -24)]), PaintColours.YELLOW)
	var skin: Color = PaintColours.ORANGE.darkened(0.12)
	for line in [[Vector2(-30, -48), Vector2(-4, -26)], [Vector2(-20, -62), Vector2(20, -28)], [Vector2(0, -69), Vector2(31, -42)],
			[Vector2(30, -48), Vector2(4, -26)], [Vector2(20, -62), Vector2(-20, -28)], [Vector2(0, -69), Vector2(-31, -42)]]:
		canvas.draw_line(line[0], line[1], skin, 3.0, true)


static func draw_space_helmet(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(30, -44), Vector2(42, -72), PaintColours.INK, 5.0, true)
	ball(canvas, Vector2(42, -74), 7, PaintColours.RED)
	canvas.draw_circle(Vector2(0, -4), 55, Color(0.7, 0.9, 1.0, 0.12), true, -1.0, true)
	canvas.draw_circle(Vector2(0, -4), 56, PaintColours.INK, false, 9.0, true)
	canvas.draw_circle(Vector2(0, -4), 56, Color.WHITE, false, 5.0, true)
	canvas.draw_polyline(arc(Vector2(0, -4), 45, 45, PI * 1.08, PI * 1.38), Color(1, 1, 1, 0.85), 7.0, true)
	canvas.draw_polyline(arc(Vector2(0, -4), 45, 45, PI * 1.45, PI * 1.5), Color(1, 1, 1, 0.85), 7.0, true)
	shape(canvas, PackedVector2Array([Vector2(-36, 38), Vector2(36, 38), Vector2(31, 51), Vector2(-31, 51)]), Color(0.86, 0.89, 0.95))
	for light in 3:
		canvas.draw_circle(Vector2(-14 + light * 14, 44.5), 3.6, [PaintColours.RED, PaintColours.YELLOW, PaintColours.GREEN][light], true, -1.0, true)


static func draw_rainbow_wig(canvas: CanvasItem) -> void:
	var curls: Array[Vector3] = []
	for curl in 9:
		var along: float = PI * 0.93 + PI * 1.14 * curl / 8.0
		curls.append(Vector3(cos(along) * 46, -18 + sin(along) * 40, curl))
	for curl in 6:
		var along: float = PI * 1.08 + PI * 0.84 * curl / 5.0
		curls.append(Vector3(cos(along) * 26, -26 + sin(along) * 20, curl + 1))
	for curl in curls:
		canvas.draw_circle(Vector2(curl.x, curl.y), 16.5, PaintColours.INK, true, -1.0, true)
	for curl in curls:
		var colour: Color = PaintColours.RAINBOW[int(curl.z) % 6]
		canvas.draw_circle(Vector2(curl.x, curl.y), 14, colour, true, -1.0, true)
		canvas.draw_polyline(arc(Vector2(curl.x, curl.y), 7, 7, PI * 0.9, PI * 2.1), colour.lightened(0.4), 3.0, true)


static func draw_golden_crown(canvas: CanvasItem) -> void:
	shape(canvas, PackedVector2Array([Vector2(-36, -27), Vector2(-42, -68), Vector2(-21, -50), Vector2(0, -78), Vector2(21, -50),
		Vector2(42, -68), Vector2(36, -27), Vector2(0, -23)]), GOLD)
	canvas.draw_polyline(PackedVector2Array([Vector2(-34, -34), Vector2(0, -30), Vector2(34, -34)]), GOLD.lightened(0.45), 4.0, true)
	for tip in [Vector2(-42, -70), Vector2(0, -80), Vector2(42, -70)]:
		ball(canvas, tip, 6, PaintColours.RED if tip.x == 0.0 else PaintColours.CYAN)
	ball(canvas, Vector2(0, -44), 6.5, PaintColours.RED)
	for side in [-1.0, 1.0]:
		ball(canvas, Vector2(side * 20, -42), 4.5, PaintColours.BLUE)


static func draw_bunny_ears(canvas: CanvasItem) -> void:
	var fur: Color = Color(0.98, 0.96, 1.0)
	for side in [-1.0, 1.0]:
		var lean: Transform2D = Transform2D(side * 0.24, Vector2(side * 15, -38))
		shape(canvas, lean * oval(Vector2(0, -30), 12, 32), fur)
		canvas.draw_colored_polygon(lean * oval(Vector2(0, -28), 6, 23), Color(1.0, 0.68, 0.8))
	band(canvas, arc(Vector2(0, -18), 38, 24, PI, TAU), PaintColours.MAGENTA, 8.0, 14.0)


static func draw_fire_helmet(canvas: CanvasItem) -> void:
	shape(canvas, dome(-28, 36, 42), PaintColours.RED)
	for ridge in [-1.0, 1.0]:
		canvas.draw_polyline(arc(Vector2(0, -30), 20, 37, PI if ridge < 0.0 else PI * 1.6, PI * 1.4 if ridge < 0.0 else TAU), PaintColours.RED.darkened(0.25), 3.5, true)
	shape(canvas, oval(Vector2(0, -28), 52, 8), PaintColours.RED.darkened(0.08))
	shape(canvas, PackedVector2Array([Vector2(-14, -62), Vector2(0, -70), Vector2(14, -62), Vector2(12, -40), Vector2(0, -30), Vector2(-12, -40)]), GOLD)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(0, -61), Vector2(7, -49), Vector2(5, -41), Vector2(0, -38), Vector2(-5, -41), Vector2(-7, -49)]), PaintColours.ORANGE.darkened(0.1))


static func draw_mushroom(canvas: CanvasItem) -> void:
	shape(canvas, PackedVector2Array([Vector2(-26, -40), Vector2(26, -40), Vector2(30, -25), Vector2(-30, -25)]), PaintColours.CREAM)
	shape(canvas, dome(-36, 54, 46), PaintColours.RED)
	canvas.draw_polyline(arc(Vector2(0, -38), 50, 5, 0.0, PI), PaintColours.RED.darkened(0.2), 4.0, true)
	for spot in [Vector3(0, -64, 10), Vector3(-29, -52, 7.5), Vector3(29, -52, 7.5), Vector3(-15, -44, 4), Vector3(16, -45, 4.5)]:
		canvas.draw_circle(Vector2(spot.x, spot.y), spot.z, Color.WHITE, true, -1.0, true)


static func draw_bee_antennae(canvas: CanvasItem) -> void:
	var bob: float = sin(Time.get_ticks_msec() / 260.0) * 2.5
	for side in [-1.0, 1.0]:
		var tip: Vector2 = Vector2(side * (31 + bob), -82)
		canvas.draw_polyline(PackedVector2Array([Vector2(side * 13, -40), Vector2(side * 15, -58), Vector2(side * 21, -72), tip]), PaintColours.INK, 5.0, true)
		ball(canvas, tip, 9, PaintColours.YELLOW)
	canvas.draw_polyline(arc(Vector2(0, -18), 38, 24, PI, TAU), PaintColours.INK, 16.0, true)
	for stripe in 5:
		var from: float = PI + PI * (stripe * 2) / 9.0
		canvas.draw_polyline(arc(Vector2(0, -18), 38, 24, from, from + PI / 9.0), PaintColours.YELLOW, 10.0, true)


static func draw_sombrero(canvas: CanvasItem) -> void:
	var straw: Color = Color(0.98, 0.84, 0.5)
	shape(canvas, oval(Vector2(0, -31), 64, 12), straw)
	canvas.draw_polyline(arc(Vector2(0, -32), 55, 8, 0.0, PI), PaintColours.RED, 4.0, true)
	shape(canvas, PackedVector2Array([Vector2(-27, -36), Vector2(-20, -66), Vector2(-9, -80), Vector2(9, -80), Vector2(20, -66),
		Vector2(27, -36), Vector2(0, -31)]), straw)
	canvas.draw_line(Vector2(-23, -45), Vector2(23, -45), PaintColours.GREEN, 9.0, true)
	var zigzag: PackedVector2Array = PackedVector2Array()
	for point in 7:
		zigzag.append(Vector2(-21 + point * 7, -42 if point % 2 == 0 else -48))
	canvas.draw_polyline(zigzag, Color.WHITE, 2.5, true)
	for bobble in 5:
		var along: float = PI * (0.08 + 0.21 * bobble)
		ball(canvas, Vector2(cos(along) * 60, -30 + sin(along) * 11), 4.5, PaintColours.RAINBOW[bobble])


static func draw_traffic_cone(canvas: CanvasItem) -> void:
	shape(canvas, PackedVector2Array([Vector2(-28, -34), Vector2(-7, -94), Vector2(7, -94), Vector2(28, -34)]), PaintColours.ORANGE)
	for band in [[-46.0, -58.0], [-70.0, -80.0]]:
		var low: float = 28.0 - (-34.0 - band[0]) * 0.35 - 2.0
		var high: float = 28.0 - (-34.0 - band[1]) * 0.35 - 2.0
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(-low, band[0]), Vector2(-high, band[1]), Vector2(high, band[1]), Vector2(low, band[0])]), Color.WHITE)
	shape(canvas, PackedVector2Array([Vector2(-40, -36), Vector2(40, -36), Vector2(43, -25), Vector2(-43, -25)]), PaintColours.ORANGE.darkened(0.1))


static func draw_jester_hat(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		var cloth: Color = PaintColours.PURPLE if side < 0.0 else PaintColours.GREEN
		shape(canvas, PackedVector2Array([Vector2(side * 36, -30), Vector2(side * 58, -34), Vector2(side * 56, -52), Vector2(side * 42, -66),
			Vector2(side * 20, -66), Vector2(0, -52), Vector2(0, -30)]), cloth)
		ball(canvas, Vector2(side * 58, -29), 6.5, GOLD)
	shape(canvas, PackedVector2Array([Vector2(-19, -32), Vector2(-14, -62), Vector2(0, -88), Vector2(14, -62), Vector2(19, -32)]), PaintColours.RED)
	ball(canvas, Vector2(0, -90), 6.5, GOLD)
	shape(canvas, PackedVector2Array([Vector2(-37, -37), Vector2(37, -37), Vector2(37, -25), Vector2(-37, -25)]), GOLD)
	for diamond in range(-24, 25, 12):
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(diamond - 4, -31), Vector2(diamond, -35), Vector2(diamond + 4, -31), Vector2(diamond, -27)]), PaintColours.MAGENTA)


static func draw_shark_hat(canvas: CanvasItem) -> void:
	var skin: Color = Color(0.45, 0.6, 0.74)
	shape(canvas, PackedVector2Array([Vector2(-14, -60), Vector2(2, -92), Vector2(12, -96), Vector2(11, -78), Vector2(18, -60)]), skin.darkened(0.1))
	for side in [-1.0, 1.0]:
		shape(canvas, PackedVector2Array([Vector2(side * 36, -40), Vector2(side * 60, -30), Vector2(side * 38, -26)]), skin.darkened(0.1))
	shape(canvas, dome(-28, 42, 40), skin)
	for side in [-1.0, 1.0]:
		canvas.draw_circle(Vector2(side * 24, -45), 6.5, Color.WHITE, true, -1.0, true)
		canvas.draw_circle(Vector2(side * 23, -44), 3.6, PaintColours.INK, true, -1.0, true)
	canvas.draw_line(Vector2(-40, -31), Vector2(40, -31), Color(0.75, 0.25, 0.35), 7.0, true)
	for tooth in 8:
		var left: float = -38.0 + tooth * 9.5
		shape(canvas, PackedVector2Array([Vector2(left, -30), Vector2(left + 9.5, -30), Vector2(left + 4.75, -19)]), Color.WHITE)


static func draw_divers_mask(canvas: CanvasItem) -> void:
	band(canvas, PackedVector2Array([Vector2(34, 20), Vector2(49, 16), Vector2(53, 0), Vector2(53, -62)]), PaintColours.YELLOW, 8.0, 13.0)
	canvas.draw_line(Vector2(53, -64), Vector2(53, -52), PaintColours.RED, 8.0, true)
	for side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(side * 32, -1), Vector2(side * 43, -5), PaintColours.INK, 9.0, true)
	var glass: PackedVector2Array = PackedVector2Array()
	for corner in 32:
		var angle: float = TAU * corner / 32.0
		glass.append(Vector2(0, -2) + Vector2(signf(cos(angle)) * pow(absf(cos(angle)), 0.55) * 34, signf(sin(angle)) * pow(absf(sin(angle)), 0.55) * 20))
	canvas.draw_colored_polygon(glass, Color(0.6, 0.92, 1.0, 0.22))
	glass.append(glass[0])
	band(canvas, glass, PaintColours.CYAN, 5.5, 10.0)
	canvas.draw_line(Vector2(-27, -8), Vector2(-21, -16), Color(1, 1, 1, 0.8), 4.0, true)


static func draw_birds_nest(canvas: CanvasItem) -> void:
	for egg in [Vector2(-24, -52), Vector2(25, -52)]:
		shape(canvas, oval(egg, 10, 13), Color(0.6, 0.86, 0.95))
	var peep: float = maxf(0.0, sin(Time.get_ticks_msec() / 500.0)) * 5.0
	ball(canvas, Vector2(0, -62 - peep), 16, PaintColours.YELLOW)
	for eye in [-5.5, 5.5]:
		canvas.draw_circle(Vector2(eye, -66 - peep), 2.8, PaintColours.INK, true, -1.0, true)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-5, -61 - peep), Vector2(5, -61 - peep), Vector2(0, -54 - peep)]), PaintColours.ORANGE)
	shape(canvas, PackedVector2Array([Vector2(-46, -50), Vector2(46, -50), Vector2(38, -31), Vector2(22, -24), Vector2(-22, -24), Vector2(-38, -31)]), LEATHER)
	for twig in 7:
		var left: float = -40.0 + twig * 11.0
		canvas.draw_line(Vector2(left, -46), Vector2(left + 14, -32), LEATHER.darkened(0.3), 3.0, true)
		canvas.draw_line(Vector2(left + 13, -47), Vector2(left + 2, -34), LEATHER.lightened(0.3), 3.0, true)


static func draw_headphones(canvas: CanvasItem) -> void:
	band(canvas, arc(Vector2(0, -6), 47, 47, PI, TAU), PaintColours.PURPLE, 7.5, 13.0)
	for side in [-1.0, 1.0]:
		shape(canvas, oval(Vector2(side * 45, -2), 12, 20), PaintColours.CYAN)
		canvas.draw_colored_polygon(oval(Vector2(side * 48, -2), 5, 12), PaintColours.PURPLE)


static func draw_crash_helmet(canvas: CanvasItem) -> void:
	for side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(side * 42, -20), Vector2(side * 36, 16), PaintColours.INK, 6.0, true)
	shape(canvas, dome(-18, 48, 50), PaintColours.BLUE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-13, -21), Vector2(-11, -64), Vector2(11, -64), Vector2(13, -21)]), Color.WHITE)
	canvas.draw_line(Vector2(0, -23), Vector2(0, -65), PaintColours.RED, 9.0, true)
	for side in [-1.0, 1.0]:
		canvas.draw_colored_polygon(star(Vector2(side * 28, -38), 9), PaintColours.YELLOW)
	shape(canvas, PackedVector2Array([Vector2(-50, -25), Vector2(50, -25), Vector2(46, -16), Vector2(-46, -16)]), Color(0.3, 0.32, 0.42))


static func draw_birthday_cake(canvas: CanvasItem) -> void:
	for candle in 3:
		var at: float = -14.0 + candle * 14.0
		canvas.draw_line(Vector2(at, -76), Vector2(at, -90), PaintColours.INK, 7.0, true)
		canvas.draw_line(Vector2(at, -76), Vector2(at, -89), [PaintColours.CYAN, PaintColours.YELLOW, PaintColours.GREEN][candle], 4.0, true)
		var flicker: float = sin(Time.get_ticks_msec() / 90.0 + candle * 2.0)
		canvas.draw_colored_polygon(oval(Vector2(at + flicker * 0.7, -97), 3.8, 6.0 + flicker), PaintColours.ORANGE)
		canvas.draw_colored_polygon(oval(Vector2(at + flicker * 0.7, -95.5), 1.8, 3.2), PaintColours.YELLOW)
	for tier in [[24.0, -76.0, -52.0], [38.0, -52.0, -25.0]]:
		var wide: float = tier[0]
		var top: float = tier[1]
		shape(canvas, PackedVector2Array([Vector2(-wide, top), Vector2(wide, top), Vector2(wide, tier[2]), Vector2(-wide, tier[2])]), Color(1.0, 0.88, 0.66))
		canvas.draw_line(Vector2(-wide + 2, top + 5), Vector2(wide - 2, top + 5), Color(1.0, 0.6, 0.78), 8.0, true)
		var drips: int = int(wide / 6.0)
		for drip in drips:
			var x: float = lerpf(-wide + 6, wide - 6, drip / float(drips - 1))
			canvas.draw_circle(Vector2(x, top + (12 if drip % 2 == 0 else 9)), 3.8, Color(1.0, 0.6, 0.78), true, -1.0, true)


static func draw_dinosaur_hood(canvas: CanvasItem) -> void:
	for spike in 5:
		var angle: float = -PI / 2.0 + (spike - 2) * 0.46
		var root: Vector2 = Vector2(0, -4) + Vector2.from_angle(angle) * 48.0
		var across: Vector2 = Vector2.from_angle(angle + PI / 2.0) * 11.0
		shape(canvas, PackedVector2Array([root - across, root + Vector2.from_angle(angle) * 24.0, root + across]), PaintColours.ORANGE)
	var hood: PackedVector2Array = arc(Vector2(0, -4), 53, 53, PI * 0.86, PI * 2.14)
	var opening: PackedVector2Array = arc(Vector2(0, 5), 40, 32, PI * 2.1, PI * 0.9)
	hood.append_array(opening)
	shape(canvas, hood, PaintColours.GREEN)
	for side in [-1.0, 1.0]:
		ball(canvas, Vector2(side * 22, -44), 7.5, Color.WHITE)
		canvas.draw_circle(Vector2(side * 21, -43), 3.8, PaintColours.INK, true, -1.0, true)
		canvas.draw_circle(Vector2(side * 5, -36), 2.2, PaintColours.INK, true, -1.0, true)
	for tooth in 5:
		var angle: float = -PI / 2.0 + (tooth - 2) * 0.32
		var gum: Vector2 = Vector2(0, 5) + Vector2(cos(angle) * 40, sin(angle) * 32)
		canvas.draw_colored_polygon(PackedVector2Array([gum + Vector2(-5, 0), gum + Vector2(5, 0), gum + Vector2(0, 9)]), Color.WHITE)


static func draw_rainbow_crown(canvas: CanvasItem) -> void:
	for point in 5:
		var at: float = -32.0 + point * 16.0
		var tip: float = -92.0 + absf(point - 2) * 9.0
		shape(canvas, PackedVector2Array([Vector2(at - 10, -36), Vector2(at + (point - 2) * 4, tip), Vector2(at + 10, -36)]), PaintColours.RAINBOW[point])
		ball(canvas, Vector2(at + (point - 2) * 4, tip - 1), 5, Color.WHITE)
	shape(canvas, PackedVector2Array([Vector2(-41, -44), Vector2(41, -44), Vector2(38, -25), Vector2(-38, -25)]), GOLD)
	canvas.draw_line(Vector2(-37, -40), Vector2(37, -40), GOLD.lightened(0.5), 3.0, true)
	for jewel in 5:
		ball(canvas, Vector2(-26 + jewel * 13, -33), 3.6, PaintColours.RAINBOW[(jewel + 3) % 6])
	for twinkle in 3:
		var shine: float = maxf(0.0, sin(Time.get_ticks_msec() / 300.0 + twinkle * 2.1)) * 7.0
		if shine > 0.5:
			canvas.draw_colored_polygon(star([Vector2(-46, -66), Vector2(14, -70), Vector2(47, -74)][twinkle], shine), Color.WHITE)
