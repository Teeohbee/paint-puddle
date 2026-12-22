class_name ThingDrawings
extends RefCounted
## Pictures of the things a word can turn into: spell DOG in the Meadow and a
## dog appears. Each picture is drawn round (0, 0), standing on the ground at
## y = GROUND_Y, about 120 wide. Shapes are polygons rather than transformed
## circles, so whatever draws them can squash and move them freely.

const GROUND_Y: float = 40.0
const OUTLINE_WIDTH: float = 4.0

const FUR_ORANGE: Color = Color(1.0, 0.6, 0.25)
const FUR_BROWN: Color = Color(0.72, 0.5, 0.32)
const FUR_WHITE: Color = Color(0.98, 0.97, 0.94)
const PIG_PINK: Color = Color(1.0, 0.72, 0.78)
const BEAK_ORANGE: Color = Color(1.0, 0.62, 0.18)
const WOOD_BROWN: Color = Color(0.66, 0.44, 0.26)
const LEAF_GREEN: Color = Color(0.36, 0.72, 0.34)
const FROG_GREEN: Color = Color(0.45, 0.82, 0.35)
const NEAR_BLACK: Color = Color(0.2, 0.18, 0.24)
const CARDBOARD: Color = Color(0.85, 0.66, 0.42)
const GOLD: Color = Color(1.0, 0.8, 0.3)
const SNAKE_TONGUE: Color = Color(0.9, 0.25, 0.3)
const SILVER: Color = Color(0.78, 0.8, 0.86)
const BLOB_BLUE: Color = Color(0.4, 0.62, 0.95)
const GLASS: Color = Color(0.8, 0.93, 1.0, 0.55)

## Every thing that can be drawn, by name. The word is the name in capitals.
const NAMES: Array[String] = [
	"cat", "dog", "hen", "pig", "cow", "fox", "owl", "bee", "ant", "fish",
	"frog", "duck", "bus", "car", "sun", "hat", "box", "tree", "ball", "cake",
	"log", "bat", "pen", "bun", "bug", "jar", "dish", "bell",
	"rabbit", "rocket", "castle", "penguin", "octopus", "giraffe", "snowman",
	"tractor", "dinosaur", "elephant", "umbrella", "crocodile", "helicopter", "caterpillar",
	"kangaroo", "panda", "pyramid", "tower",
	"sheep", "shark", "snail", "bird", "crab", "snake", "spider", "whale", "chick", "goat",
	"tiger", "zebra", "monkey",
	"train", "star", "moon", "cloud", "spoon", "plant", "chair", "house", "tooth", "sandwich", "ship", "shell", "cheese",
	"king", "queen", "pirate", "drum", "truck", "boat", "kite", "robot", "dragon", "pizza", "banana", "volcano",
]


static func can_draw(thing_name: String) -> bool:
	return NAMES.has(thing_name)


static func draw(canvas: CanvasItem, thing_name: String) -> void:
	match thing_name:
		"cat": draw_cat(canvas)
		"dog": draw_dog(canvas)
		"hen": draw_hen(canvas)
		"pig": draw_pig(canvas)
		"cow": draw_cow(canvas)
		"fox": draw_fox(canvas)
		"owl": draw_owl(canvas)
		"bee": draw_bee(canvas)
		"ant": draw_ant(canvas)
		"fish": draw_fish(canvas)
		"frog": draw_frog(canvas)
		"duck": draw_duck(canvas)
		"bus": draw_bus(canvas)
		"car": draw_car(canvas)
		"sun": draw_sun(canvas)
		"hat": draw_hat(canvas)
		"box": draw_box(canvas)
		"tree": draw_tree(canvas)
		"ball": draw_ball(canvas)
		"cake": draw_cake(canvas)
		"log": draw_log(canvas)
		"bat": draw_bat(canvas)
		"pen": draw_pen(canvas)
		"bun": draw_bun(canvas)
		"bug": draw_bug(canvas)
		"jar": draw_jar(canvas)
		"dish": draw_dish(canvas)
		"bell": draw_bell(canvas)
		"rabbit": draw_rabbit(canvas)
		"rocket": draw_rocket(canvas)
		"castle": draw_castle(canvas)
		"penguin": draw_penguin(canvas)
		"octopus": draw_octopus(canvas)
		"giraffe": draw_giraffe(canvas)
		"snowman": draw_snowman(canvas)
		"tractor": draw_tractor(canvas)
		"dinosaur": draw_dinosaur(canvas)
		"elephant": draw_elephant(canvas)
		"umbrella": draw_umbrella(canvas)
		"crocodile": draw_crocodile(canvas)
		"helicopter": draw_helicopter(canvas)
		"caterpillar": draw_caterpillar(canvas)
		"kangaroo": draw_kangaroo(canvas)
		"panda": draw_panda(canvas)
		"pyramid": draw_pyramid(canvas)
		"tower": draw_tower(canvas)
		"sheep": draw_sheep(canvas)
		"shark": draw_shark(canvas)
		"snail": draw_snail(canvas)
		"bird": draw_bird(canvas)
		"crab": draw_crab(canvas)
		"snake": draw_snake(canvas)
		"spider": draw_spider(canvas)
		"whale": draw_whale(canvas)
		"chick": draw_chick(canvas)
		"goat": draw_goat(canvas)
		"tiger": draw_tiger(canvas)
		"zebra": draw_zebra(canvas)
		"monkey": draw_monkey(canvas)
		"train": draw_train(canvas)
		"star": draw_star(canvas)
		"moon": draw_moon(canvas)
		"cloud": draw_cloud(canvas)
		"spoon": draw_spoon(canvas)
		"plant": draw_plant(canvas)
		"chair": draw_chair(canvas)
		"house": draw_house(canvas)
		"tooth": draw_tooth(canvas)
		"sandwich": draw_sandwich(canvas)
		"ship": draw_ship(canvas)
		"shell": draw_shell(canvas)
		"cheese": draw_cheese(canvas)
		"king": draw_king(canvas)
		"queen": draw_queen(canvas)
		"pirate": draw_pirate(canvas)
		"drum": draw_drum(canvas)
		"truck": draw_truck(canvas)
		"boat": draw_boat(canvas)
		"kite": draw_kite(canvas)
		"robot": draw_robot(canvas)
		"dragon": draw_dragon(canvas)
		"pizza": draw_pizza(canvas)
		"banana": draw_banana(canvas)
		"volcano": draw_volcano(canvas)


# --- Building blocks -------------------------------------------------------

static func ellipse_points(centre: Vector2, radii: Vector2, rotation: float = 0.0, point_count: int = 64) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for point_index in point_count:
		var angle: float = TAU * point_index / point_count
		points.append(centre + Vector2(cos(angle) * radii.x, sin(angle) * radii.y).rotated(rotation))
	return points


## The rim round a colour: darker, or lighter if it's nearly black, so dark things show on the evening grass.
static func rim_of(colour: Color) -> Color:
	return colour.lightened(0.36) if colour.get_luminance() < 0.25 else colour.darkened(0.35)


## A filled ellipse with a darker rim, like the blob and the paint pots.
static func shape(canvas: CanvasItem, centre: Vector2, radii: Vector2, colour: Color, rotation: float = 0.0) -> void:
	canvas.draw_colored_polygon(ellipse_points(centre, radii + Vector2.ONE * OUTLINE_WIDTH, rotation), rim_of(colour))
	canvas.draw_colored_polygon(ellipse_points(centre, radii, rotation), colour)


## A filled ellipse with no rim, for patches and markings on top of a shape.
static func patch(canvas: CanvasItem, centre: Vector2, radii: Vector2, colour: Color, rotation: float = 0.0) -> void:
	canvas.draw_colored_polygon(ellipse_points(centre, radii, rotation), colour)


static func outlined_polygon(canvas: CanvasItem, points: PackedVector2Array, colour: Color) -> void:
	canvas.draw_colored_polygon(points, colour)
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	canvas.draw_polyline(closed, rim_of(colour), rim_width_for(points), true)


## A thinner rim for small shapes, so beaks and ears aren't all outline.
static func rim_width_for(points: PackedVector2Array) -> float:
	var doubled_area: float = 0.0
	var around: float = 0.0
	for index in points.size():
		var next: Vector2 = points[(index + 1) % points.size()]
		doubled_area += points[index].cross(next)
		around += points[index].distance_to(next)
	return clampf(absf(doubled_area) / around * 0.45, 2.0, OUTLINE_WIDTH)


static func rounded_box(canvas: CanvasItem, rect: Rect2, corner_radius: float, colour: Color) -> void:
	var outline: Rect2 = rect.grow(OUTLINE_WIDTH)
	draw_rounded_rect(canvas, outline, corner_radius + OUTLINE_WIDTH, rim_of(colour))
	draw_rounded_rect(canvas, rect, corner_radius, colour)


static func draw_rounded_rect(canvas: CanvasItem, rect: Rect2, corner_radius: float, colour: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	var corners: Array[Vector2] = [
		rect.position + Vector2(rect.size.x - corner_radius, corner_radius),
		rect.position + rect.size - Vector2(corner_radius, corner_radius),
		rect.position + Vector2(corner_radius, rect.size.y - corner_radius),
		rect.position + Vector2(corner_radius, corner_radius),
	]
	for corner_index in 4:
		var start_angle: float = -PI / 2.0 + corner_index * PI / 2.0
		for step in 13:
			var angle: float = start_angle + step * (PI / 2.0) / 12.0
			points.append(corners[corner_index] + Vector2.from_angle(angle) * corner_radius)
	canvas.draw_colored_polygon(points, colour)


static func eye(canvas: CanvasItem, centre: Vector2, radius: float = 7.0) -> void:
	canvas.draw_circle(centre, radius, Color.WHITE)
	canvas.draw_circle(centre + Vector2(0, radius * 0.15), radius * 0.6, PaintColours.INK)
	canvas.draw_circle(centre + Vector2(-radius * 0.2, -radius * 0.15), radius * 0.22, Color.WHITE)


static func smile(canvas: CanvasItem, centre: Vector2, width: float, colour: Color = PaintColours.INK) -> void:
	canvas.draw_arc(centre, width, 0.4, PI - 0.4, 24, colour, 3.0, true)


static func shine(canvas: CanvasItem, centre: Vector2, radius: float) -> void:
	patch(canvas, centre, Vector2(radius, radius * 0.6), Color(1, 1, 1, 0.45), -0.6)


static func leg(canvas: CanvasItem, top: Vector2, colour: Color, width: float = 10.0) -> void:
	canvas.draw_line(top, Vector2(top.x, GROUND_Y), rim_of(colour), width + OUTLINE_WIDTH, true)
	canvas.draw_line(top, Vector2(top.x, GROUND_Y - OUTLINE_WIDTH * 0.5), colour, width, true)


static func wheel(canvas: CanvasItem, centre: Vector2, radius: float) -> void:
	canvas.draw_circle(centre, radius, NEAR_BLACK)
	canvas.draw_circle(centre, radius * 0.45, Color(0.75, 0.75, 0.8))


## Overlapping puffs with one rim round the lot, for wool and clouds.
static func puffs(canvas: CanvasItem, centres: Array[Vector2], radius: float, colour: Color) -> void:
	for centre in centres:
		patch(canvas, centre, Vector2.ONE * (radius + OUTLINE_WIDTH), rim_of(colour))
	for centre in centres:
		patch(canvas, centre, Vector2.ONE * radius, colour)


## A thick line with a rim and round ends, for tails, necks and snakes.
static func outlined_line(canvas: CanvasItem, points: PackedVector2Array, colour: Color, width: float) -> void:
	canvas.draw_polyline(points, rim_of(colour), width + OUTLINE_WIDTH * 2, true)
	for end in [points[0], points[points.size() - 1]]:
		canvas.draw_circle(end, width * 0.5 + OUTLINE_WIDTH, rim_of(colour))
	canvas.draw_polyline(points, colour, width, true)
	for end in [points[0], points[points.size() - 1]]:
		canvas.draw_circle(end, width * 0.5, colour)


## A paint blob like the player, for the people words: the king, the queen and the pirate.
static func blob(canvas: CanvasItem, centre: Vector2, radius: float, colour: Color) -> void:
	shape(canvas, centre, Vector2(radius, radius * 0.92), colour)
	shine(canvas, centre + Vector2(-radius * 0.42, -radius * 0.45), radius * 0.26)
	for eye_side in [-1.0, 1.0]:
		eye(canvas, centre + Vector2(eye_side * radius * 0.34, -radius * 0.12), radius * 0.24)
	smile(canvas, centre + Vector2(0, radius * 0.2), radius * 0.18)


## The part of one circle left when another circle is cut out of it: a moon, a banana.
static func crescent_points(outer_centre: Vector2, outer_radius: float, cut_centre: Vector2, cut_radius: float,
		point_count: int = 64) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var away_from_cut: float = (outer_centre - cut_centre).angle()
	for step in point_count + 1:
		var outer_point: Vector2 = outer_centre + Vector2.from_angle(away_from_cut - PI + TAU * step / point_count) * outer_radius
		if outer_point.distance_to(cut_centre) > cut_radius:
			points.append(outer_point)
	for step in point_count + 1:
		var cut_point: Vector2 = cut_centre + Vector2.from_angle(away_from_cut + PI - TAU * step / point_count) * cut_radius
		if cut_point.distance_to(outer_centre) < outer_radius:
			points.append(cut_point)
	return points


static func star_points(centre: Vector2, outer_radius: float, inner_radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for point_index in 10:
		var radius: float = outer_radius if point_index % 2 == 0 else inner_radius
		points.append(centre + Vector2.from_angle(-PI / 2.0 + point_index * PI / 5.0) * radius)
	return points


## A smooth curve from one point to another, pulled towards two more on the way.
static func curve(from: Vector2, pull_1: Vector2, pull_2: Vector2, to: Vector2) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for step in 33:
		points.append(from.bezier_interpolate(pull_1, pull_2, to, step / 32.0))
	return points


## A tail, neck or arm that thins along its length. Drawn again without its rim after the body, it flows into it.
static func tapered(canvas: CanvasItem, points: PackedVector2Array, start_radius: float, end_radius: float, colour: Color,
		has_rim: bool = true) -> void:
	for is_rim in ([true, false] if has_rim else [false]):
		for index in points.size():
			var radius: float = lerpf(start_radius, end_radius, index / float(points.size() - 1))
			canvas.draw_circle(points[index], radius + (OUTLINE_WIDTH if is_rim else 0.0), rim_of(colour) if is_rim else colour)


## A bat's or dragon's wing: skin hanging in scallops between the tips of its fingers.
static func wing(canvas: CanvasItem, shoulder: Vector2, wrist: Vector2, finger_tips: Array[Vector2], colour: Color) -> void:
	var edge: PackedVector2Array = PackedVector2Array([shoulder, wrist])
	for index in finger_tips.size() - 1:
		var pull: Vector2 = finger_tips[index].lerp(finger_tips[index + 1], 0.5).lerp(wrist, 0.35)
		edge.append_array(curve(finger_tips[index], pull, pull, finger_tips[index + 1]).slice(0, -1))
	edge.append(finger_tips.back())
	outlined_polygon(canvas, edge, colour)
	for finger_tip in finger_tips.slice(1, -1):
		canvas.draw_line(wrist, finger_tip, rim_of(colour), 2.5, true)


# --- Animals ---------------------------------------------------------------

static func draw_cat(canvas: CanvasItem) -> void:
	tapered(canvas, curve(Vector2(34, 10), Vector2(64, 14), Vector2(42, -26), Vector2(60, -38)), 6, 3.5, FUR_ORANGE)
	for leg_x in [-24.0, -8.0, 12.0, 28.0]:
		leg(canvas, Vector2(leg_x, 20), FUR_ORANGE, 9)
	shape(canvas, Vector2(4, 12), Vector2(40, 22), FUR_ORANGE)
	for ear_side in [-1.0, 1.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(-28 + ear_side * 16, -36), Vector2(-28 + ear_side * 22, -62),
			Vector2(-28 + ear_side * 4, -46)]), FUR_ORANGE)
	shape(canvas, Vector2(-28, -24), Vector2(26, 23), FUR_ORANGE)
	for stripe_x in [0.0, 14.0, 28.0]:
		canvas.draw_line(Vector2(stripe_x, -6), Vector2(stripe_x - 4, 6), FUR_ORANGE.darkened(0.25), 5, true)
	eye(canvas, Vector2(-38, -28), 6)
	eye(canvas, Vector2(-18, -28), 6)
	canvas.draw_circle(Vector2(-28, -18), 3.5, PIG_PINK.darkened(0.2))
	for whisker_side in [-1.0, 1.0]:
		for whisker_tilt in [-4.0, 3.0]:
			canvas.draw_line(Vector2(-28 + whisker_side * 8, -16), Vector2(-28 + whisker_side * 30, -16 + whisker_tilt), PaintColours.INK, 1.5, true)


static func draw_dog(canvas: CanvasItem) -> void:
	tapered(canvas, curve(Vector2(36, 4), Vector2(50, 0), Vector2(58, -12), Vector2(54, -28)), 7, 3, FUR_BROWN)
	for leg_x in [-24.0, -8.0, 12.0, 28.0]:
		leg(canvas, Vector2(leg_x, 20), FUR_BROWN, 10)
	shape(canvas, Vector2(4, 10), Vector2(42, 24), FUR_BROWN)
	patch(canvas, Vector2(14, 4), Vector2(14, 10), FUR_WHITE)
	shape(canvas, Vector2(-30, -24), Vector2(26, 24), FUR_BROWN)
	shape(canvas, Vector2(-54, -22), Vector2(9, 19), FUR_BROWN.darkened(0.3), 0.3)
	shape(canvas, Vector2(-6, -22), Vector2(9, 19), FUR_BROWN.darkened(0.3), -0.3)
	patch(canvas, Vector2(-30, -12), Vector2(14, 10), FUR_WHITE)
	canvas.draw_circle(Vector2(-30, -17), 5, PaintColours.INK)
	eye(canvas, Vector2(-40, -30), 6)
	eye(canvas, Vector2(-20, -30), 6)
	smile(canvas, Vector2(-30, -14), 6)


static func draw_hen(canvas: CanvasItem) -> void:
	for leg_x in [-8.0, 10.0]:
		canvas.draw_line(Vector2(leg_x, 18), Vector2(leg_x, GROUND_Y), BEAK_ORANGE, 5, true)
	for feather_tilt in [-0.2, -0.6, -1.0]:
		shape(canvas, Vector2(32, -4) + Vector2.from_angle(feather_tilt) * 14, Vector2(17, 6), FUR_WHITE, feather_tilt)
	shape(canvas, Vector2(4, 0), Vector2(36, 28), FUR_WHITE)
	shape(canvas, Vector2(8, 4), Vector2(18, 12), Color(0.92, 0.9, 0.86), 0.3)
	puffs(canvas, [Vector2(-34, -49), Vector2(-24, -53), Vector2(-14, -49)], 6, PaintColours.RED)
	shape(canvas, Vector2(-24, -30), Vector2(18, 18), FUR_WHITE)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-40, -32), Vector2(-54, -26), Vector2(-40, -22)]), BEAK_ORANGE)
	patch(canvas, Vector2(-38, -16), Vector2(4, 7), PaintColours.RED)
	eye(canvas, Vector2(-28, -34), 5)


static func draw_pig(canvas: CanvasItem) -> void:
	canvas.draw_arc(Vector2(48, -4), 8, PI * 0.5, PI * 2.3, 24, PIG_PINK.darkened(0.35), 4, true)
	for leg_x in [-24.0, -8.0, 14.0, 28.0]:
		leg(canvas, Vector2(leg_x, 22), PIG_PINK, 11)
	shape(canvas, Vector2(6, 8), Vector2(44, 28), PIG_PINK)
	for ear_side in [-1.0, 1.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(-26 + ear_side * 6, -38), Vector2(-26 + ear_side * 24, -52),
			Vector2(-26 + ear_side * 20, -30)]), PIG_PINK)
	shape(canvas, Vector2(-26, -20), Vector2(28, 26), PIG_PINK)
	shape(canvas, Vector2(-26, -10), Vector2(13, 9), PIG_PINK.darkened(0.08))
	canvas.draw_circle(Vector2(-31, -10), 3, PIG_PINK.darkened(0.45))
	canvas.draw_circle(Vector2(-21, -10), 3, PIG_PINK.darkened(0.45))
	eye(canvas, Vector2(-38, -28), 5)
	eye(canvas, Vector2(-14, -28), 5)


static func draw_cow(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(44, 0), Vector2(52, 24), FUR_WHITE.darkened(0.35), 5, true)
	canvas.draw_circle(Vector2(52, 26), 5, NEAR_BLACK)
	for leg_x in [-26.0, -10.0, 16.0, 32.0]:
		leg(canvas, Vector2(leg_x, 18), FUR_WHITE, 10)
		canvas.draw_line(Vector2(leg_x, GROUND_Y - 6), Vector2(leg_x, GROUND_Y - 2), NEAR_BLACK, 10)
	shape(canvas, Vector2(6, 2), Vector2(46, 26), FUR_WHITE)
	patch(canvas, Vector2(18, -6), Vector2(14, 10), NEAR_BLACK, 0.4)
	patch(canvas, Vector2(-6, 12), Vector2(10, 8), NEAR_BLACK, -0.3)
	patch(canvas, Vector2(36, 12), Vector2(7, 6), NEAR_BLACK)
	for horn_side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(-30 + horn_side * 12, -40), Vector2(-30 + horn_side * 22, -54), Color(0.95, 0.88, 0.7), 6, true)
		shape(canvas, Vector2(-30 + horn_side * 26, -34), Vector2(11, 6), FUR_WHITE, horn_side * 0.4)
	shape(canvas, Vector2(-30, -26), Vector2(22, 22), FUR_WHITE)
	shape(canvas, Vector2(-30, -10), Vector2(18, 11), PIG_PINK)
	canvas.draw_circle(Vector2(-36, -10), 2.5, PIG_PINK.darkened(0.45))
	canvas.draw_circle(Vector2(-24, -10), 2.5, PIG_PINK.darkened(0.45))
	eye(canvas, Vector2(-39, -32), 5)
	eye(canvas, Vector2(-21, -32), 5)


static func draw_fox(canvas: CanvasItem) -> void:
	shape(canvas, Vector2(44, -8), Vector2(28, 14), FUR_ORANGE, -0.7)
	patch(canvas, Vector2(60, -24), Vector2(10, 8), FUR_WHITE, -0.7)
	for leg_x in [-22.0, -8.0, 12.0, 26.0]:
		leg(canvas, Vector2(leg_x, 20), NEAR_BLACK, 8)
	shape(canvas, Vector2(4, 10), Vector2(38, 20), FUR_ORANGE)
	patch(canvas, Vector2(-20, 5), Vector2(11, 14), FUR_WHITE)
	for ear_side in [-1.0, 1.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(-28 + ear_side * 6, -38), Vector2(-28 + ear_side * 20, -64),
			Vector2(-28 + ear_side * 22, -34)]), FUR_ORANGE)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-54, -32), Vector2(-2, -32), Vector2(-28, 2)]), FUR_ORANGE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-48, -20), Vector2(-28, -18), Vector2(-28, 0)]), FUR_WHITE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-8, -20), Vector2(-28, -18), Vector2(-28, 0)]), FUR_WHITE)
	canvas.draw_circle(Vector2(-28, -2), 4, PaintColours.INK)
	eye(canvas, Vector2(-37, -24), 5)
	eye(canvas, Vector2(-19, -24), 5)


static func draw_owl(canvas: CanvasItem) -> void:
	for foot_x in [-12.0, 12.0]:
		canvas.draw_line(Vector2(foot_x, 30), Vector2(foot_x, GROUND_Y), BEAK_ORANGE, 6, true)
	for tuft_side in [-1.0, 1.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(tuft_side * 14, -40), Vector2(tuft_side * 34, -62),
			Vector2(tuft_side * 32, -30)]), FUR_BROWN)
	shape(canvas, Vector2(0, -4), Vector2(36, 40), FUR_BROWN)
	for wing_side in [-1.0, 1.0]:
		shape(canvas, Vector2(wing_side * 33, 4), Vector2(9, 23), FUR_BROWN.darkened(0.12), wing_side * 0.15)
	patch(canvas, Vector2(0, 14), Vector2(22, 20), Color(0.95, 0.86, 0.7))
	for feather_y in [8.0, 18.0, 28.0]:
		canvas.draw_arc(Vector2(0, feather_y), 6, 0.3, PI - 0.3, 24, FUR_BROWN, 2.0, true)
	for eye_side in [-1.0, 1.0]:
		canvas.draw_circle(Vector2(eye_side * 15, -16), 15, Color(0.95, 0.86, 0.7))
		eye(canvas, Vector2(eye_side * 15, -16), 10)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-5, -8), Vector2(5, -8), Vector2(0, 2)]), BEAK_ORANGE)


static func draw_bee(canvas: CanvasItem) -> void:
	var wing_colour: Color = Color(0.85, 0.95, 1.0, 0.85)
	shape(canvas, Vector2(-6, -36), Vector2(16, 22), wing_colour, -0.4)
	shape(canvas, Vector2(14, -34), Vector2(14, 20), wing_colour, 0.4)
	shape(canvas, Vector2(4, 0), Vector2(40, 28), PaintColours.YELLOW)
	for stripe_x in [-2.0, 18.0]:
		canvas.draw_line(Vector2(stripe_x, -24), Vector2(stripe_x, 24), NEAR_BLACK, 10)
	outlined_polygon(canvas, PackedVector2Array([Vector2(42, -4), Vector2(56, 0), Vector2(42, 4)]), NEAR_BLACK)
	shape(canvas, Vector2(-30, -2), Vector2(18, 18), NEAR_BLACK)
	for antenna_side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(-34 + antenna_side * 4, -16), Vector2(-42 + antenna_side * 8, -34), NEAR_BLACK, 3, true)
		canvas.draw_circle(Vector2(-42 + antenna_side * 8, -34), 4, NEAR_BLACK)
	eye(canvas, Vector2(-36, -4), 6)
	shine(canvas, Vector2(10, -14), 8)


static func draw_ant(canvas: CanvasItem) -> void:
	var ant_red: Color = Color(0.62, 0.22, 0.2)
	for foot_x in [-32.0, -19.0, -6.0, 6.0, 19.0, 32.0]:
		canvas.draw_polyline(PackedVector2Array([Vector2(foot_x * 0.25, 14), Vector2(foot_x * 0.75, 25), Vector2(foot_x, GROUND_Y)]),
			ant_red.darkened(0.15), 4, true)
	shape(canvas, Vector2(30, 8), Vector2(24, 20), ant_red)
	shape(canvas, Vector2(0, 10), Vector2(14, 12), ant_red)
	shape(canvas, Vector2(-30, -2), Vector2(20, 19), ant_red)
	for antenna_side in [-1.0, 1.0]:
		canvas.draw_polyline(PackedVector2Array([Vector2(-34 + antenna_side * 5, -18), Vector2(-40 + antenna_side * 6, -38),
			Vector2(-52 + antenna_side * 6, -44)]), ant_red.darkened(0.15), 3, true)
	eye(canvas, Vector2(-38, -6), 6)
	eye(canvas, Vector2(-22, -6), 6)
	shine(canvas, Vector2(24, 0), 7)


static func draw_fish(canvas: CanvasItem) -> void:
	var fish_orange: Color = Color(1.0, 0.55, 0.2)
	outlined_polygon(canvas, PackedVector2Array([Vector2(28, -4), Vector2(58, -28), Vector2(58, 20)]), fish_orange)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-6, -24), Vector2(14, -40), Vector2(20, -20)]), fish_orange)
	var body: Vector2 = Vector2(-4, -4)
	var body_radii: Vector2 = Vector2(40, 26)
	shape(canvas, body, body_radii, fish_orange)
	for stripe_x in [2.0, 21.0]:
		var stripe: PackedVector2Array = PackedVector2Array()
		for edge in [[stripe_x, 1.0], [stripe_x + 7.0, -1.0]]:
			var half_height: float = body_radii.y * sqrt(1.0 - pow(edge[0] / body_radii.x, 2.0))
			for step in 13:
				var up_the_edge: float = lerpf(-1.0, 1.0, step / 12.0) * edge[1]
				stripe.append(body + Vector2(edge[0] + 4.0 * (1.0 - up_the_edge * up_the_edge), up_the_edge * half_height))
		canvas.draw_colored_polygon(stripe, FUR_WHITE)
	eye(canvas, Vector2(-24, -10), 8)
	smile(canvas, Vector2(-34, 2), 5)
	shine(canvas, Vector2(-8, -18), 7)


static func draw_frog(canvas: CanvasItem) -> void:
	for foot_side in [-1.0, 1.0]:
		shape(canvas, Vector2(foot_side * 30, 32), Vector2(16, 8), FROG_GREEN)
	shape(canvas, Vector2(0, 8), Vector2(42, 30), FROG_GREEN)
	patch(canvas, Vector2(0, 18), Vector2(26, 16), Color(0.8, 0.95, 0.6))
	for eye_side in [-1.0, 1.0]:
		shape(canvas, Vector2(eye_side * 20, -22), Vector2(15, 15), FROG_GREEN)
		eye(canvas, Vector2(eye_side * 20, -24), 10)
	canvas.draw_arc(Vector2(0, -6), 22, 0.3, PI - 0.3, 24, PaintColours.INK, 3.0, true)
	canvas.draw_circle(Vector2(-30, 0), 4, PIG_PINK)
	canvas.draw_circle(Vector2(30, 0), 4, PIG_PINK)


static func draw_duck(canvas: CanvasItem) -> void:
	var duck_yellow: Color = Color(1.0, 0.86, 0.3)
	for foot_x in [-6.0, 12.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(foot_x - 2, 24), Vector2(foot_x + 2, 24),
			Vector2(foot_x + 10, GROUND_Y), Vector2(foot_x - 10, GROUND_Y)]), BEAK_ORANGE)
	outlined_polygon(canvas, PackedVector2Array([Vector2(30, -2), Vector2(52, -18), Vector2(44, 10)]), duck_yellow)
	shape(canvas, Vector2(6, 6), Vector2(40, 24), duck_yellow)
	shape(canvas, Vector2(14, 4), Vector2(18, 10), duck_yellow.darkened(0.1), 0.3)
	shape(canvas, Vector2(-24, -28), Vector2(20, 20), duck_yellow)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-40, -28), Vector2(-60, -22), Vector2(-40, -16)]), BEAK_ORANGE)
	eye(canvas, Vector2(-28, -34), 6)


static func draw_bat(canvas: CanvasItem) -> void:
	var bat_purple: Color = Color(0.45, 0.35, 0.6)
	for wing_side in [-1.0, 1.0]:
		var mirror: Vector2 = Vector2(wing_side, 1)
		wing(canvas, Vector2(12, -14) * mirror, Vector2(40, -40) * mirror, [Vector2(62, -20) * mirror, Vector2(50, 2) * mirror,
			Vector2(32, 8) * mirror, Vector2(14, 10) * mirror], bat_purple)
	for ear_side in [-1.0, 1.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(ear_side * 6, -28), Vector2(ear_side * 16, -48),
			Vector2(ear_side * 20, -22)]), bat_purple)
	shape(canvas, Vector2(0, -6), Vector2(22, 26), bat_purple)
	patch(canvas, Vector2(0, 4), Vector2(12, 14), bat_purple.lightened(0.25))
	eye(canvas, Vector2(-8, -14), 6)
	eye(canvas, Vector2(8, -14), 6)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-4, -2), Vector2(-1, -2), Vector2(-2.5, 3)]), Color.WHITE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(1, -2), Vector2(4, -2), Vector2(2.5, 3)]), Color.WHITE)
	for foot_x in [-6.0, 6.0]:
		canvas.draw_line(Vector2(foot_x, 18), Vector2(foot_x, GROUND_Y - 8), bat_purple.darkened(0.35), 4, true)


static func draw_bug(canvas: CanvasItem) -> void:
	for leg_index in 3:
		var leg_x: float = -16.0 + leg_index * 16.0
		canvas.draw_line(Vector2(leg_x, 14), Vector2(leg_x - 6, GROUND_Y), NEAR_BLACK, 4, true)
	shape(canvas, Vector2(-36, 2), Vector2(18, 16), NEAR_BLACK)
	shape(canvas, Vector2(6, 0), Vector2(40, 30), PaintColours.RED)
	canvas.draw_line(Vector2(-30, 0), Vector2(46, 0), NEAR_BLACK, 4, true)
	for spot in [Vector2(-8, -14), Vector2(22, -12), Vector2(-4, 14), Vector2(26, 14), Vector2(8, -2)]:
		canvas.draw_circle(spot, 6, NEAR_BLACK)
	for antenna_side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(-44, -6 + antenna_side * 4), Vector2(-56, -20 + antenna_side * 6), NEAR_BLACK, 3, true)
	eye(canvas, Vector2(-42, -2), 5)
	shine(canvas, Vector2(14, -18), 8)


# --- Things ----------------------------------------------------------------

static func draw_bus(canvas: CanvasItem) -> void:
	var glass_blue: Color = Color(0.75, 0.9, 1.0)
	rounded_box(canvas, Rect2(-60, -46, 120, 72), 14, PaintColours.RED)
	canvas.draw_line(Vector2(-60, 2), Vector2(60, 2), FUR_WHITE, 5)
	rounded_box(canvas, Rect2(-56, -36, 24, 28), 5, glass_blue)
	for window_index in 3:
		rounded_box(canvas, Rect2(-20 + window_index * 26, -36, 17, 20), 5, glass_blue)
	canvas.draw_circle(Vector2(-53, 13), 5, PaintColours.YELLOW)
	wheel(canvas, Vector2(-32, 28), 13)
	wheel(canvas, Vector2(34, 28), 13)


static func draw_car(canvas: CanvasItem) -> void:
	outlined_polygon(canvas, PackedVector2Array([Vector2(-30, -10), Vector2(-20, -40), Vector2(22, -40), Vector2(36, -10)]), PaintColours.BLUE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-22, -12), Vector2(-14, -34), Vector2(0, -34), Vector2(0, -12)]), Color(0.75, 0.9, 1.0))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(6, -12), Vector2(6, -34), Vector2(18, -34), Vector2(28, -12)]), Color(0.75, 0.9, 1.0))
	rounded_box(canvas, Rect2(-56, -14, 112, 36), 14, PaintColours.BLUE)
	canvas.draw_circle(Vector2(-50, -2), 5, PaintColours.YELLOW)
	shine(canvas, Vector2(-24, -6), 8)
	wheel(canvas, Vector2(-32, 26), 14)
	wheel(canvas, Vector2(32, 26), 14)


static func draw_sun(canvas: CanvasItem) -> void:
	var centre: Vector2 = Vector2(0, -10)
	for ray_index in 10:
		var angle: float = TAU * ray_index / 10.0
		outlined_polygon(canvas, PackedVector2Array([
			centre + Vector2.from_angle(angle - 0.18) * 34, centre + Vector2.from_angle(angle) * 54,
			centre + Vector2.from_angle(angle + 0.18) * 34,
		]), BEAK_ORANGE)
	shape(canvas, centre, Vector2(36, 36), PaintColours.YELLOW)
	eye(canvas, centre + Vector2(-12, -6), 6)
	eye(canvas, centre + Vector2(12, -6), 6)
	smile(canvas, centre + Vector2(0, 4), 12)
	canvas.draw_circle(centre + Vector2(-22, 6), 5, Color(1.0, 0.55, 0.45, 0.6))
	canvas.draw_circle(centre + Vector2(22, 6), 5, Color(1.0, 0.55, 0.45, 0.6))


static func draw_hat(canvas: CanvasItem) -> void:
	shape(canvas, Vector2(0, 28), Vector2(60, 12), NEAR_BLACK)
	rounded_box(canvas, Rect2(-34, -50, 68, 78), 6, NEAR_BLACK)
	canvas.draw_rect(Rect2(-34, 6, 68, 14), PaintColours.RED)
	shape(canvas, Vector2(26, 6), Vector2(8, 8), PaintColours.YELLOW)
	shine(canvas, Vector2(-20, -34), 8)


static func draw_box(canvas: CanvasItem) -> void:
	outlined_polygon(canvas, PackedVector2Array([Vector2(-46, -30), Vector2(-62, -48), Vector2(-20, -48), Vector2(-4, -30)]), CARDBOARD.lightened(0.1))
	outlined_polygon(canvas, PackedVector2Array([Vector2(46, -30), Vector2(62, -48), Vector2(20, -48), Vector2(4, -30)]), CARDBOARD.lightened(0.1))
	rounded_box(canvas, Rect2(-46, -30, 92, 70), 3, CARDBOARD)
	canvas.draw_rect(Rect2(-8, -30, 16, 70), Color(0.95, 0.86, 0.62))
	canvas.draw_line(Vector2(-30, 20), Vector2(-14, 20), CARDBOARD.darkened(0.3), 3, true)


static func draw_tree(canvas: CanvasItem) -> void:
	rounded_box(canvas, Rect2(-10, -6, 20, 46), 4, WOOD_BROWN)
	shape(canvas, Vector2(-22, -24), Vector2(26, 24), LEAF_GREEN)
	shape(canvas, Vector2(22, -24), Vector2(26, 24), LEAF_GREEN)
	shape(canvas, Vector2(0, -46), Vector2(30, 28), LEAF_GREEN)
	patch(canvas, Vector2(-22, -24), Vector2(22, 20), LEAF_GREEN)
	patch(canvas, Vector2(22, -24), Vector2(22, 20), LEAF_GREEN)
	patch(canvas, Vector2(-10, -54), Vector2(12, 8), LEAF_GREEN.lightened(0.25), -0.4)
	for apple in [Vector2(-26, -20), Vector2(18, -36), Vector2(4, -14), Vector2(28, -12), Vector2(-12, -48)]:
		canvas.draw_circle(apple, 6, PaintColours.RED)
		canvas.draw_circle(apple + Vector2(-2, -2), 2, Color(1, 1, 1, 0.7))


static func draw_ball(canvas: CanvasItem) -> void:
	var centre: Vector2 = Vector2(0, -4)
	var radius: float = 42.0
	canvas.draw_circle(centre, radius + OUTLINE_WIDTH, PaintColours.INK.lightened(0.2))
	var segment_colours: Array[Color] = [PaintColours.RED, FUR_WHITE, PaintColours.BLUE, FUR_WHITE, PaintColours.YELLOW, FUR_WHITE]
	for segment_index in segment_colours.size():
		var points: PackedVector2Array = PackedVector2Array([centre])
		var start_angle: float = TAU * segment_index / segment_colours.size() - PI / 2.0
		for step in 9:
			points.append(centre + Vector2.from_angle(start_angle + step * TAU / segment_colours.size() / 8.0) * radius)
		canvas.draw_colored_polygon(points, segment_colours[segment_index])
	canvas.draw_circle(centre, 8, FUR_WHITE)
	shine(canvas, centre + Vector2(-18, -18), 10)


static func draw_cake(canvas: CanvasItem) -> void:
	rounded_box(canvas, Rect2(-50, -6, 100, 44), 6, Color(0.95, 0.75, 0.55))
	canvas.draw_rect(Rect2(-50, 10, 100, 8), PaintColours.RED.lightened(0.2))
	rounded_box(canvas, Rect2(-50, -16, 100, 14), 7, Color(1.0, 0.82, 0.88))
	for drip_x in [-36.0, -14.0, 10.0, 32.0]:
		patch(canvas, Vector2(drip_x, -2), Vector2(6, 9), Color(1.0, 0.82, 0.88))
	rounded_box(canvas, Rect2(-4, -48, 8, 32), 3, PaintColours.BLUE.lightened(0.3))
	patch(canvas, Vector2(0, -56), Vector2(6, 10), BEAK_ORANGE)
	patch(canvas, Vector2(0, -54), Vector2(3, 5), PaintColours.YELLOW)
	for cherry_x in [-30.0, 30.0]:
		canvas.draw_circle(Vector2(cherry_x, -20), 6, PaintColours.RED)


static func draw_log(canvas: CanvasItem) -> void:
	rounded_box(canvas, Rect2(-56, -10, 100, 44), 20, WOOD_BROWN)
	for bark_y in [2.0, 14.0, 24.0]:
		canvas.draw_line(Vector2(-40, bark_y), Vector2(20, bark_y), WOOD_BROWN.darkened(0.2), 3, true)
	shape(canvas, Vector2(44, 12), Vector2(14, 22), Color(0.9, 0.75, 0.5))
	for ring_size in [14.0, 8.0]:
		canvas.draw_arc(Vector2(44, 12), ring_size * 0.6, 0, TAU, 24, WOOD_BROWN.darkened(0.1), 2, true)
	patch(canvas, Vector2(-12, -12), Vector2(10, 6), LEAF_GREEN)


static func draw_pen(canvas: CanvasItem) -> void:
	var tip: Vector2 = Vector2(-46, 36)
	var along: Vector2 = Vector2(84, -70).normalized()
	var across: Vector2 = along.orthogonal()
	var nib: PackedVector2Array = PackedVector2Array([tip, tip + along * 24 + across * 10, tip + along * 40, tip + along * 24 - across * 10])
	canvas.draw_colored_polygon(nib, GOLD)
	nib.append(tip)
	canvas.draw_polyline(nib, GOLD.darkened(0.35), 2.5, true)
	canvas.draw_line(tip + along * 3, tip + along * 18, PaintColours.INK, 1.5, true)
	canvas.draw_circle(tip + along * 19, 2.5, PaintColours.INK)
	outlined_line(canvas, PackedVector2Array([tip + along * 41, tip + along * 100]), PaintColours.BLUE, 18)
	outlined_line(canvas, PackedVector2Array([tip + along * 72, tip + along * 102]), PaintColours.BLUE.darkened(0.2), 22)
	canvas.draw_line(tip + along * 62 + across * 11, tip + along * 62 - across * 11, GOLD, 5, true)
	outlined_line(canvas, PackedVector2Array([tip + along * 70 - across * 5, tip + along * 100 - across * 5]), GOLD, 3)


static func draw_bun(canvas: CanvasItem) -> void:
	shape(canvas, Vector2(0, 14), Vector2(50, 24), Color(0.92, 0.66, 0.36))
	shape(canvas, Vector2(0, 0), Vector2(46, 24), FUR_WHITE)
	for drip_x in [-30.0, -6.0, 20.0]:
		patch(canvas, Vector2(drip_x, 18), Vector2(7, 10), FUR_WHITE)
	canvas.draw_circle(Vector2(0, -26), 11, PaintColours.RED)
	canvas.draw_circle(Vector2(-3, -29), 3, Color(1, 1, 1, 0.7))
	canvas.draw_line(Vector2(0, -36), Vector2(8, -50), LEAF_GREEN.darkened(0.2), 3, true)
	for sprinkle in [Vector2(-24, -6), Vector2(20, -10), Vector2(-8, 6), Vector2(30, 4)]:
		canvas.draw_line(sprinkle, sprinkle + Vector2(6, -3), PaintColours.BLUE, 3, true)


static func draw_jar(canvas: CanvasItem) -> void:
	rounded_box(canvas, Rect2(-36, -30, 72, 70), 16, GLASS)
	rounded_box(canvas, Rect2(-32, -6, 64, 42), 12, PaintColours.RED.darkened(0.1))
	rounded_box(canvas, Rect2(-40, -46, 80, 18), 4, Color(0.95, 0.88, 0.7))
	canvas.draw_rect(Rect2(-40, -38, 80, 4), PaintColours.RED.lightened(0.3))
	rounded_box(canvas, Rect2(-20, 2, 40, 22), 4, FUR_WHITE)
	canvas.draw_circle(Vector2(0, 13), 6, PaintColours.RED)
	shine(canvas, Vector2(-22, -16), 7)


static func draw_dish(canvas: CanvasItem) -> void:
	var bowl_blue: Color = PaintColours.BLUE.lightened(0.35)
	var bowl: PackedVector2Array = PackedVector2Array()
	for step in 33:
		var angle: float = PI * step / 32.0
		bowl.append(Vector2(cos(angle) * 56, -4 + sin(angle) * 40))
	outlined_polygon(canvas, bowl, bowl_blue)
	rounded_box(canvas, Rect2(-20, 32, 40, 8), 3, bowl_blue)
	shape(canvas, Vector2(0, -4), Vector2(56, 12), bowl_blue.lightened(0.3))
	patch(canvas, Vector2(0, -2), Vector2(46, 8), Color(1.0, 0.55, 0.3))
	for dot_x in [-24.0, 0.0, 22.0]:
		canvas.draw_circle(Vector2(dot_x, -4), 4, Color(1.0, 0.85, 0.4))
	var stripe: PackedVector2Array = PackedVector2Array()
	for step in 33:
		stripe.append(Vector2(cos(PI * step / 32.0) * 50, 7 + sin(PI * step / 32.0) * 13))
	canvas.draw_polyline(stripe, FUR_WHITE, 4, true)
	shine(canvas, Vector2(-32, 23), 5)


static func draw_bell(canvas: CanvasItem) -> void:
	canvas.draw_arc(Vector2(0, -43), 9, PI, TAU, 24, GOLD.darkened(0.35), 4, true)
	outlined_polygon(canvas, PackedVector2Array([
		Vector2(-20, -40), Vector2(20, -40), Vector2(30, -10), Vector2(36, 18), Vector2(48, 28),
		Vector2(-48, 28), Vector2(-36, 18), Vector2(-30, -10),
	]), GOLD)
	canvas.draw_circle(Vector2(0, 34), 9, GOLD.darkened(0.2))
	canvas.draw_line(Vector2(-40, 20), Vector2(40, 20), GOLD.darkened(0.2), 4)
	shine(canvas, Vector2(-14, -24), 7)


# --- Long words ------------------------------------------------------------

const GREY_ELEPHANT: Color = Color(0.68, 0.7, 0.78)
const GIRAFFE_YELLOW: Color = Color(1.0, 0.8, 0.35)
const CROC_GREEN: Color = Color(0.38, 0.66, 0.36)
const DINO_TEAL: Color = Color(0.36, 0.72, 0.68)


static func draw_rabbit(canvas: CanvasItem) -> void:
	var fur: Color = Color(0.92, 0.9, 0.88)
	shape(canvas, Vector2(34, 14), Vector2(12, 11), Color.WHITE)
	shape(canvas, Vector2(6, 16), Vector2(32, 24), fur)
	shape(canvas, Vector2(-14, 34), Vector2(14, 7), fur)
	for ear_x in [-30.0, -14.0]:
		shape(canvas, Vector2(ear_x, -50), Vector2(8, 24), fur, (ear_x + 22) * 0.02)
		patch(canvas, Vector2(ear_x, -48), Vector2(4, 17), PIG_PINK, (ear_x + 22) * 0.02)
	shape(canvas, Vector2(-22, -16), Vector2(22, 20), fur)
	eye(canvas, Vector2(-31, -20), 5)
	eye(canvas, Vector2(-13, -20), 5)
	canvas.draw_circle(Vector2(-22, -9), 3.5, PIG_PINK.darkened(0.2))
	for whisker_side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(-22 + whisker_side * 6, -7), Vector2(-22 + whisker_side * 24, -10), PaintColours.INK, 1.5, true)


static func draw_rocket(canvas: CanvasItem) -> void:
	outlined_polygon(canvas, PackedVector2Array([Vector2(-20, 10), Vector2(-40, 36), Vector2(-20, 30)]), PaintColours.RED)
	outlined_polygon(canvas, PackedVector2Array([Vector2(20, 10), Vector2(40, 36), Vector2(20, 30)]), PaintColours.RED)
	patch(canvas, Vector2(0, 40), Vector2(12, 14), BEAK_ORANGE)
	patch(canvas, Vector2(0, 38), Vector2(6, 8), PaintColours.YELLOW)
	var left_side: PackedVector2Array = curve(Vector2(0, -78), Vector2(-14, -62), Vector2(-24, -34), Vector2(-20, 32))
	var right_side: PackedVector2Array = curve(Vector2(20, 32), Vector2(24, -34), Vector2(14, -62), Vector2(0, -78))
	outlined_polygon(canvas, left_side + right_side.slice(0, -1), FUR_WHITE)
	outlined_polygon(canvas, left_side.slice(0, 14) + right_side.slice(19, -1), PaintColours.RED)
	canvas.draw_circle(Vector2(0, -12), 12, PaintColours.BLUE.darkened(0.35))
	canvas.draw_circle(Vector2(0, -12), 9, Color(0.75, 0.9, 1.0))
	canvas.draw_line(Vector2(-19, 16), Vector2(19, 16), PaintColours.RED, 6)
	shine(canvas, Vector2(-10, -34), 4)


static func draw_castle(canvas: CanvasItem) -> void:
	var stone: Color = Color(0.78, 0.76, 0.82)
	for tower_x in [-44.0, 44.0]:
		rounded_box(canvas, Rect2(tower_x - 14, -40, 28, 80), 2, stone)
		outlined_polygon(canvas, PackedVector2Array([Vector2(tower_x - 18, -40), Vector2(tower_x, -68), Vector2(tower_x + 18, -40)]), PaintColours.RED)
	rounded_box(canvas, Rect2(-30, -20, 60, 60), 2, stone)
	for battlement_x in [-30.0, -12.0, 6.0, 24.0]:
		canvas.draw_rect(Rect2(battlement_x, -30, 10, 10), stone.darkened(0.1))
	rounded_box(canvas, Rect2(-12, 10, 24, 30), 10, WOOD_BROWN)
	canvas.draw_line(Vector2(44, -68), Vector2(44, -86), PaintColours.INK, 2)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(44, -86), Vector2(60, -81), Vector2(44, -76)]), PaintColours.YELLOW)
	for window_x in [-44.0, 44.0]:
		rounded_box(canvas, Rect2(window_x - 5, -24, 10, 14), 4, PaintColours.INK.lightened(0.2))


static func draw_penguin(canvas: CanvasItem) -> void:
	for foot_side in [-1.0, 1.0]:
		shape(canvas, Vector2(foot_side * 12, 36), Vector2(11, 5), BEAK_ORANGE)
	shape(canvas, Vector2(0, -2), Vector2(32, 40), NEAR_BLACK)
	shape(canvas, Vector2(-30, 2), Vector2(8, 22), NEAR_BLACK, 0.3)
	shape(canvas, Vector2(30, 2), Vector2(8, 22), NEAR_BLACK, -0.3)
	patch(canvas, Vector2(0, 6), Vector2(22, 30), FUR_WHITE)
	patch(canvas, Vector2(0, -22), Vector2(20, 14), FUR_WHITE)
	eye(canvas, Vector2(-9, -24), 6)
	eye(canvas, Vector2(9, -24), 6)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-6, -16), Vector2(6, -16), Vector2(0, -6)]), BEAK_ORANGE)
	canvas.draw_circle(Vector2(-16, -12), 4, Color(1.0, 0.5, 0.55, 0.5))
	canvas.draw_circle(Vector2(16, -12), 4, Color(1.0, 0.5, 0.55, 0.5))


static func draw_octopus(canvas: CanvasItem) -> void:
	var octopus_pink: Color = Color(0.95, 0.45, 0.65)
	for arm in [[Vector2(28, 0), Vector2(62, 6)], [Vector2(22, 6), Vector2(48, 24)], [Vector2(14, 8), Vector2(30, 32)], [Vector2(5, 8), Vector2(11, 34)]]:
		for side in [-1.0, 1.0]:
			var mirror: Vector2 = Vector2(side, 1)
			var top: Vector2 = arm[0] * mirror
			var tip: Vector2 = arm[1] * mirror
			tapered(canvas, curve(top, top + Vector2(side * 4, 24), tip + Vector2(side * -2, 16), tip), 7, 3, octopus_pink)
	shape(canvas, Vector2(0, -16), Vector2(38, 34), octopus_pink)
	for spot in [Vector2(-18, -34), Vector2(14, -38), Vector2(24, -18)]:
		canvas.draw_circle(spot, 4, octopus_pink.lightened(0.3))
	eye(canvas, Vector2(-12, -12), 8)
	eye(canvas, Vector2(12, -12), 8)
	smile(canvas, Vector2(0, -2), 8)
	shine(canvas, Vector2(-20, -30), 7)


static func draw_giraffe(canvas: CanvasItem) -> void:
	var spots_colour: Color = Color(0.78, 0.5, 0.24)
	for leg_x in [-4.0, 8.0, 26.0, 38.0]:
		leg(canvas, Vector2(leg_x, 10), GIRAFFE_YELLOW, 7)
	canvas.draw_line(Vector2(44, -2), Vector2(56, 18), GIRAFFE_YELLOW.darkened(0.35), 4, true)
	patch(canvas, Vector2(56, 20), Vector2(4, 6), spots_colour)
	var neck: PackedVector2Array = curve(Vector2(2, 0), Vector2(-10, -14), Vector2(-14, -40), Vector2(-23, -64))
	tapered(canvas, neck, 11, 6, GIRAFFE_YELLOW)
	shape(canvas, Vector2(18, 0), Vector2(30, 16), GIRAFFE_YELLOW)
	tapered(canvas, neck, 11, 6, GIRAFFE_YELLOW, false)
	for spot in [Vector2(10, -4), Vector2(28, 2), Vector2(-15, -36), Vector2(-18, -52), Vector2(-8, -19)]:
		patch(canvas, spot, Vector2(5, 4), spots_colour)
	for horn_x in [-30.0, -20.0]:
		canvas.draw_line(Vector2(horn_x, -74), Vector2(horn_x, -86), spots_colour, 4, true)
		canvas.draw_circle(Vector2(horn_x, -87), 3.5, spots_colour)
	shape(canvas, Vector2(-30, -70), Vector2(18, 11), GIRAFFE_YELLOW, -0.2)
	patch(canvas, Vector2(-42, -66), Vector2(8, 6), GIRAFFE_YELLOW.lightened(0.3))
	eye(canvas, Vector2(-30, -74), 5)


static func draw_snowman(canvas: CanvasItem) -> void:
	var snow: Color = Color(0.97, 0.98, 1.0)
	var snow_rim: Color = Color(0.72, 0.78, 0.88)
	for ball in [[Vector2(0, 16), 28.0], [Vector2(0, -26), 20.0]]:
		canvas.draw_circle(ball[0], ball[1] + OUTLINE_WIDTH, snow_rim)
		canvas.draw_circle(ball[0], ball[1], snow)
	for button_y in [6.0, 18.0, 30.0]:
		canvas.draw_circle(Vector2(0, button_y), 3.5, NEAR_BLACK)
	canvas.draw_rect(Rect2(-18, -48, 36, 6), NEAR_BLACK)
	canvas.draw_rect(Rect2(-12, -70, 24, 24), NEAR_BLACK)
	canvas.draw_rect(Rect2(-12, -52, 24, 4), PaintColours.RED)
	eye(canvas, Vector2(-7, -30), 4)
	eye(canvas, Vector2(7, -30), 4)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(0, -26), Vector2(0, -20), Vector2(-18, -22)]), BEAK_ORANGE)
	canvas.draw_line(Vector2(-14, -8), Vector2(18, -6), PaintColours.RED, 7, true)
	canvas.draw_line(Vector2(12, -6), Vector2(16, 10), PaintColours.RED, 7, true)
	canvas.draw_line(Vector2(-26, 8), Vector2(-48, -8), WOOD_BROWN, 3, true)
	canvas.draw_line(Vector2(26, 8), Vector2(48, -8), WOOD_BROWN, 3, true)


static func draw_tractor(canvas: CanvasItem) -> void:
	var tractor_green: Color = Color(0.3, 0.68, 0.32)
	rounded_box(canvas, Rect2(-50, -6, 70, 26), 6, tractor_green)
	rounded_box(canvas, Rect2(-4, -46, 40, 50), 4, tractor_green)
	rounded_box(canvas, Rect2(2, -40, 28, 20), 3, Color(0.75, 0.9, 1.0))
	canvas.draw_rect(Rect2(-40, -24, 8, 18), NEAR_BLACK)
	wheel(canvas, Vector2(-34, 26), 14)
	canvas.draw_circle(Vector2(24, 18), 24, NEAR_BLACK)
	canvas.draw_circle(Vector2(24, 18), 12, PaintColours.YELLOW)
	shine(canvas, Vector2(-34, 2), 5)


static func draw_dinosaur(canvas: CanvasItem) -> void:
	for leg_x in [-10.0, 6.0, 24.0, 36.0]:
		leg(canvas, Vector2(leg_x, 16), DINO_TEAL, 11)
	var tail: PackedVector2Array = curve(Vector2(32, 6), Vector2(48, 10), Vector2(54, 24), Vector2(72, 20))
	tapered(canvas, tail, 12, 2, DINO_TEAL)
	var neck: PackedVector2Array = curve(Vector2(-6, 2), Vector2(-24, -8), Vector2(-20, -30), Vector2(-36, -44))
	tapered(canvas, neck, 12, 7, DINO_TEAL)
	for plate_index in 4:
		var plate_x: float = 0.0 + plate_index * 12.0
		outlined_polygon(canvas, PackedVector2Array([Vector2(plate_x - 6, -16), Vector2(plate_x, -30), Vector2(plate_x + 6, -16)]), PaintColours.ORANGE)
	shape(canvas, Vector2(12, 4), Vector2(34, 22), DINO_TEAL)
	tapered(canvas, tail, 12, 2, DINO_TEAL, false)
	tapered(canvas, neck, 12, 7, DINO_TEAL, false)
	shape(canvas, Vector2(-42, -46), Vector2(16, 11), DINO_TEAL)
	eye(canvas, Vector2(-44, -50), 5)
	smile(canvas, Vector2(-48, -44), 5)
	patch(canvas, Vector2(14, 12), Vector2(20, 9), DINO_TEAL.lightened(0.25))


static func draw_elephant(canvas: CanvasItem) -> void:
	for leg_x in [-14.0, 2.0, 24.0, 38.0]:
		leg(canvas, Vector2(leg_x, 16), GREY_ELEPHANT, 13)
	canvas.draw_line(Vector2(50, 0), Vector2(58, 18), GREY_ELEPHANT.darkened(0.35), 4, true)
	shape(canvas, Vector2(14, 2), Vector2(38, 26), GREY_ELEPHANT)
	shape(canvas, Vector2(-14, -18), Vector2(20, 24), GREY_ELEPHANT.lightened(0.1))
	patch(canvas, Vector2(-14, -18), Vector2(13, 17), PIG_PINK.darkened(0.05))
	var trunk: PackedVector2Array = curve(Vector2(-44, -14), Vector2(-60, 0), Vector2(-46, 40), Vector2(-66, 24))
	tapered(canvas, trunk, 10, 5, GREY_ELEPHANT)
	shape(canvas, Vector2(-34, -20), Vector2(20, 19), GREY_ELEPHANT)
	tapered(canvas, trunk, 10, 5, GREY_ELEPHANT, false)
	eye(canvas, Vector2(-40, -26), 5)
	canvas.draw_circle(Vector2(-28, -12), 4, Color(1.0, 0.5, 0.55, 0.5))


static func draw_umbrella(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(0, -40), Vector2(0, 30), WOOD_BROWN.darkened(0.2), 5, true)
	canvas.draw_arc(Vector2(-10, 30), 10, 0.0, PI, 24, WOOD_BROWN.darkened(0.2), 5, true)
	var canopy_colours: Array[Color] = [PaintColours.RED, PaintColours.YELLOW, PaintColours.BLUE, PaintColours.GREEN]
	for panel_index in 4:
		var start_angle: float = PI + panel_index * PI / 4.0
		var points: PackedVector2Array = PackedVector2Array([Vector2(0, -6)])
		for step in 7:
			points.append(Vector2(0, -6) + Vector2.from_angle(start_angle + step * PI / 24.0) * Vector2(58, 52))
		canvas.draw_colored_polygon(points, canopy_colours[panel_index])
	canvas.draw_line(Vector2(-58, -6), Vector2(58, -6), PaintColours.INK.lightened(0.3), 3, true)
	canvas.draw_circle(Vector2(0, -60), 4, NEAR_BLACK)
	shine(canvas, Vector2(-26, -34), 7)


static func draw_crocodile(canvas: CanvasItem) -> void:
	for leg_x in [-20.0, 24.0]:
		shape(canvas, Vector2(leg_x, 30), Vector2(9, 10), CROC_GREEN)
	outlined_polygon(canvas, PackedVector2Array([Vector2(30, 6), Vector2(66, 22), Vector2(30, 28)]), CROC_GREEN)
	shape(canvas, Vector2(4, 16), Vector2(36, 14), CROC_GREEN)
	rounded_box(canvas, Rect2(-64, 4, 40, 16), 7, CROC_GREEN)
	for tooth_x in [-58.0, -48.0, -38.0]:
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(tooth_x, 20), Vector2(tooth_x + 6, 20), Vector2(tooth_x + 3, 26)]), Color.WHITE)
	for bump_x in [-6.0, 8.0, 22.0]:
		canvas.draw_circle(Vector2(bump_x, 4), 4, CROC_GREEN.darkened(0.2))
	shape(canvas, Vector2(-28, 0), Vector2(9, 9), CROC_GREEN)
	eye(canvas, Vector2(-28, -2), 6)
	patch(canvas, Vector2(0, 22), Vector2(28, 5), Color(0.8, 0.9, 0.5))


static func draw_helicopter(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(-60, -52), Vector2(40, -52), NEAR_BLACK, 5, true)
	canvas.draw_line(Vector2(-8, -52), Vector2(-8, -36), NEAR_BLACK, 4)
	rounded_box(canvas, Rect2(10, -18, 50, 10), 4, PaintColours.ORANGE)
	canvas.draw_line(Vector2(60, -28), Vector2(60, 2), NEAR_BLACK, 4, true)
	shape(canvas, Vector2(-14, -12), Vector2(36, 26), PaintColours.ORANGE)
	patch(canvas, Vector2(-30, -16), Vector2(16, 14), Color(0.75, 0.9, 1.0))
	canvas.draw_line(Vector2(-36, 28), Vector2(14, 28), NEAR_BLACK, 4, true)
	canvas.draw_line(Vector2(-26, 14), Vector2(-28, 28), NEAR_BLACK, 4, true)
	canvas.draw_line(Vector2(4, 14), Vector2(6, 28), NEAR_BLACK, 4, true)
	shine(canvas, Vector2(-2, -26), 7)


static func draw_caterpillar(canvas: CanvasItem) -> void:
	var segment_colours: Array[Color] = [LEAF_GREEN, FROG_GREEN, LEAF_GREEN, FROG_GREEN, LEAF_GREEN]
	for segment_index in range(4, -1, -1):
		var segment_centre: Vector2 = Vector2(48 - segment_index * 22, 18 - absf(sin(segment_index * 1.1)) * 10)
		canvas.draw_line(segment_centre + Vector2(-4, 12), segment_centre + Vector2(-6, 20), NEAR_BLACK, 3, true)
		shape(canvas, segment_centre, Vector2(15, 15), segment_colours[segment_index])
	shape(canvas, Vector2(-50, -2), Vector2(18, 18), PaintColours.RED)
	for antenna_side in [-1.0, 1.0]:
		canvas.draw_line(Vector2(-50 + antenna_side * 6, -18), Vector2(-50 + antenna_side * 12, -32), NEAR_BLACK, 3, true)
		canvas.draw_circle(Vector2(-50 + antenna_side * 12, -32), 4, PaintColours.YELLOW)
	eye(canvas, Vector2(-56, -4), 5)
	eye(canvas, Vector2(-44, -4), 5)
	smile(canvas, Vector2(-50, 4), 5)


static func draw_kangaroo(canvas: CanvasItem) -> void:
	var fur: Color = Color(0.85, 0.55, 0.32)
	var belly: Color = Color(0.97, 0.85, 0.68)
	outlined_polygon(canvas, PackedVector2Array([Vector2(14, 10), Vector2(60, 38), Vector2(20, 38)]), fur)
	shape(canvas, Vector2(8, 12), Vector2(28, 34), fur, 0.15)
	patch(canvas, Vector2(2, 14), Vector2(15, 22), belly)
	shape(canvas, Vector2(-6, 38), Vector2(26, 7), fur)
	shape(canvas, Vector2(-14, -22), Vector2(15, 17), fur)
	shape(canvas, Vector2(-26, -14), Vector2(13, 9), fur)
	for ear_tilt in [0.3, -0.3]:
		shape(canvas, Vector2(-8 + ear_tilt * 30, -48), Vector2(5, 15), fur, ear_tilt)
	shape(canvas, Vector2(-14, 6), Vector2(6, 14), fur, -0.5)
	eye(canvas, Vector2(-18, -26), 5)
	canvas.draw_circle(Vector2(-36, -16), 4, PaintColours.INK)


static func draw_panda(canvas: CanvasItem) -> void:
	for ear_side in [-1.0, 1.0]:
		shape(canvas, Vector2(ear_side * 28, -36), Vector2(12, 12), NEAR_BLACK)
	shape(canvas, Vector2(0, 22), Vector2(34, 28), FUR_WHITE)
	for leg_side in [-1.0, 1.0]:
		shape(canvas, Vector2(leg_side * 28, 34), Vector2(12, 14), NEAR_BLACK)
		shape(canvas, Vector2(leg_side * 36, 8), Vector2(10, 18), NEAR_BLACK, leg_side * 0.4)
	shape(canvas, Vector2(0, -12), Vector2(34, 30), FUR_WHITE)
	for eye_side in [-1.0, 1.0]:
		patch(canvas, Vector2(eye_side * 13, -14), Vector2(9, 12), NEAR_BLACK, eye_side * 0.4)
		canvas.draw_circle(Vector2(eye_side * 13, -15), 3.5, Color.WHITE)
	patch(canvas, Vector2(0, -1), Vector2(8, 6), NEAR_BLACK)
	smile(canvas, Vector2(0, 6), 12)


static func draw_pyramid(canvas: CanvasItem) -> void:
	var sand: Color = Color(0.95, 0.8, 0.45)
	shape(canvas, Vector2(-30, -34), Vector2(16, 16), PaintColours.YELLOW)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-70, 40), Vector2(70, 40), Vector2(0, -50)]), sand)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(0, -45), Vector2(63, 37), Vector2(14, 37)]), sand.darkened(0.15))
	for block_row in 3:
		var row_y: float = -14.0 + block_row * 18.0
		var half_width: float = (row_y + 50.0) / 90.0 * 70.0
		canvas.draw_line(Vector2(-half_width, row_y), Vector2(half_width, row_y), sand.darkened(0.3), 2)


static func draw_tower(canvas: CanvasItem) -> void:
	var iron: Color = Color(0.5, 0.42, 0.4)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-36, 44), Vector2(-24, 44), Vector2(-4, -6), Vector2(4, -6), Vector2(24, 44), Vector2(36, 44), Vector2(8, -50), Vector2(-8, -50)]), iron)
	rounded_box(canvas, Rect2(-24, 6, 48, 8), 2, iron)
	rounded_box(canvas, Rect2(-14, -22, 28, 7), 2, iron)
	canvas.draw_line(Vector2(0, -50), Vector2(0, -72), iron.darkened(0.35), 4)
	canvas.draw_arc(Vector2(0, 44), 18, PI, TAU, 24, iron.darkened(0.35), 4)



static func draw_sheep(canvas: CanvasItem) -> void:
	for leg_x in [-24.0, -8.0, 14.0, 30.0]:
		leg(canvas, Vector2(leg_x, 10), NEAR_BLACK, 8)
	puffs(canvas, [Vector2(-22, -10), Vector2(-4, -20), Vector2(16, -20), Vector2(32, -8), Vector2(30, 8), Vector2(10, 10),
		Vector2(-10, 10), Vector2(-26, 4), Vector2(4, -4)], 17, FUR_WHITE)
	for ear_side in [-1.0, 1.0]:
		shape(canvas, Vector2(-42 + ear_side * 16, -18), Vector2(9, 5), NEAR_BLACK, ear_side * 0.4)
	shape(canvas, Vector2(-42, -10), Vector2(14, 18), NEAR_BLACK)
	puffs(canvas, [Vector2(-48, -28), Vector2(-36, -30)], 8, FUR_WHITE)
	eye(canvas, Vector2(-48, -12), 5)
	eye(canvas, Vector2(-36, -12), 5)
	smile(canvas, Vector2(-42, -4), 5, Color.WHITE)


static func draw_shark(canvas: CanvasItem) -> void:
	var shark_grey: Color = Color(0.55, 0.66, 0.78)
	outlined_polygon(canvas, PackedVector2Array([Vector2(40, 0), Vector2(66, -28), Vector2(58, 2), Vector2(66, 26)]), shark_grey)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-12, -14), Vector2(4, -46), Vector2(18, -14)]), shark_grey)
	shape(canvas, Vector2(-4, 0), Vector2(52, 20), shark_grey)
	patch(canvas, Vector2(-8, 9), Vector2(40, 9), FUR_WHITE)
	shape(canvas, Vector2(0, 16), Vector2(14, 5), shark_grey, 0.5)
	for gill_x in [-22.0, -16.0, -10.0]:
		canvas.draw_line(Vector2(gill_x, -8), Vector2(gill_x - 3, 4), shark_grey.darkened(0.35), 2.5, true)
	eye(canvas, Vector2(-36, -5), 5)
	smile(canvas, Vector2(-42, 2), 8)


static func draw_snail(canvas: CanvasItem) -> void:
	var skin: Color = Color(0.85, 0.8, 0.6)
	var shell: Color = Color(0.88, 0.56, 0.36)
	shape(canvas, Vector2(-6, 32), Vector2(54, 8), skin)
	for stalk_end in [Vector2(-56, -28), Vector2(-40, -30)]:
		canvas.draw_line(Vector2(-46, 4), stalk_end, skin.darkened(0.35), 6, true)
		canvas.draw_line(Vector2(-46, 4), stalk_end, skin, 3, true)
		canvas.draw_circle(stalk_end, 5, PaintColours.INK)
	shape(canvas, Vector2(-46, 18), Vector2(13, 18), skin)
	canvas.draw_circle(Vector2(-50, 12), 2.5, PaintColours.INK)
	smile(canvas, Vector2(-48, 20), 5)
	shape(canvas, Vector2(8, 0), Vector2(32, 32), shell)
	var spiral: PackedVector2Array = PackedVector2Array()
	for step in 42:
		spiral.append(Vector2(8, 0) + Vector2.from_angle(step * 0.42) * (26.0 - step * 0.58))
	canvas.draw_polyline(spiral, shell.darkened(0.35), 4, true)
	shine(canvas, Vector2(-4, -16), 7)


static func draw_bird(canvas: CanvasItem) -> void:
	var robin_red: Color = Color(0.95, 0.42, 0.24)
	for foot_x in [-8.0, 8.0]:
		canvas.draw_line(Vector2(foot_x, 26), Vector2(foot_x, GROUND_Y), BEAK_ORANGE.darkened(0.2), 4, true)
	outlined_polygon(canvas, PackedVector2Array([Vector2(22, 4), Vector2(56, -12), Vector2(52, 6)]), FUR_BROWN)
	shape(canvas, Vector2(0, 2), Vector2(32, 28), FUR_BROWN)
	patch(canvas, Vector2(-12, 8), Vector2(17, 17), robin_red)
	shape(canvas, Vector2(12, 6), Vector2(17, 11), FUR_BROWN.darkened(0.15), -0.3)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-28, -10), Vector2(-46, -4), Vector2(-28, 0)]), BEAK_ORANGE)
	eye(canvas, Vector2(-14, -10), 6)


static func draw_crab(canvas: CanvasItem) -> void:
	var crab_red: Color = Color(0.92, 0.36, 0.28)
	for side in [-1.0, 1.0]:
		for leg_index in 3:
			var hip: Vector2 = Vector2(side * 26, 12 + leg_index * 6)
			var knee: Vector2 = Vector2(side * (46 + leg_index * 2), 16 + leg_index * 6)
			outlined_line(canvas, PackedVector2Array([hip, knee, Vector2(side * (52 + leg_index * 4), GROUND_Y - 2)]), crab_red, 5)
		outlined_line(canvas, PackedVector2Array([Vector2(side * 22, 0), Vector2(side * 40, -10), Vector2(side * 44, -24)]), crab_red, 6)
		var claw: PackedVector2Array = PackedVector2Array([Vector2(side * 45, -31)])
		var opening: float = Vector2(side * 0.4, -1).angle()
		for step in 25:
			claw.append(Vector2(side * 46, -36) + Vector2.from_angle(opening + lerpf(0.5, TAU - 0.5, step / 24.0)) * 15)
		outlined_polygon(canvas, claw, crab_red)
		outlined_line(canvas, PackedVector2Array([Vector2(side * 10, -6), Vector2(side * 14, -28)]), crab_red, 4)
		eye(canvas, Vector2(side * 14, -30), 6)
	shape(canvas, Vector2(0, 12), Vector2(36, 22), crab_red)
	smile(canvas, Vector2(0, 6), 10)
	shine(canvas, Vector2(-16, 2), 6)


static func draw_snake(canvas: CanvasItem) -> void:
	var snake_green: Color = Color(0.5, 0.78, 0.3)
	var body: PackedVector2Array = PackedVector2Array()
	for step in 48:
		body.append(Vector2(lerpf(66, -16, step / 48.0), 30 + sin(step / 48.0 * TAU * 1.5) * 6))
	body.append_array(curve(Vector2(-16, 30), Vector2(-36, 28), Vector2(-36, 6), Vector2(-42, -8)))
	tapered(canvas, body, 2, 9, snake_green)
	for spot_index in range(14, 72, 11):
		patch(canvas, body[spot_index], Vector2(4, 3), GOLD)
	canvas.draw_line(Vector2(-62, -12), Vector2(-74, -10), SNAKE_TONGUE, 3, true)
	for fork in [-4.0, 4.0]:
		canvas.draw_line(Vector2(-74, -10), Vector2(-80, -10 + fork), SNAKE_TONGUE, 2, true)
	shape(canvas, Vector2(-48, -16), Vector2(17, 13), snake_green, -0.2)
	eye(canvas, Vector2(-50, -22), 5)
	smile(canvas, Vector2(-54, -14), 6)


static func draw_spider(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(0, -24), Vector2(0, -78), Color(0.85, 0.85, 0.9), 2, true)
	for side in [-1.0, 1.0]:
		for joints in [[Vector2(18, -10), Vector2(36, -32), Vector2(58, -22)], [Vector2(22, 0), Vector2(44, -12), Vector2(64, 4)],
				[Vector2(22, 12), Vector2(44, 10), Vector2(58, 28)], [Vector2(16, 22), Vector2(32, 28), Vector2(38, 44)]]:
			var spider_leg: PackedVector2Array = PackedVector2Array()
			for joint in joints:
				spider_leg.append(joint * Vector2(side, 1))
			canvas.draw_polyline(spider_leg, rim_of(NEAR_BLACK), 7, true)
			canvas.draw_polyline(spider_leg, NEAR_BLACK, 4, true)
	shape(canvas, Vector2(0, 6), Vector2(28, 25), NEAR_BLACK)
	eye(canvas, Vector2(-10, -2), 8)
	eye(canvas, Vector2(10, -2), 8)
	smile(canvas, Vector2(0, 10), 10, Color.WHITE)


static func draw_whale(canvas: CanvasItem) -> void:
	var whale_blue: Color = Color(0.35, 0.55, 0.85)
	var spout: Color = Color(0.7, 0.88, 1.0)
	canvas.draw_line(Vector2(-22, -20), Vector2(-22, -48), spout, 5, true)
	for spout_side in [-1.0, 1.0]:
		canvas.draw_arc(Vector2(-22 + spout_side * 10, -48), 10, -PI, 0, 24, spout, 4, true)
	outlined_polygon(canvas, PackedVector2Array([Vector2(40, 12), Vector2(58, -10), Vector2(76, -20), Vector2(68, -2),
		Vector2(74, 10), Vector2(52, 8)]), whale_blue)
	shape(canvas, Vector2(-6, 12), Vector2(54, 28), whale_blue)
	patch(canvas, Vector2(-16, 26), Vector2(36, 11), Color(0.85, 0.92, 1.0))
	for groove_y in [22.0, 28.0]:
		canvas.draw_line(Vector2(-40, groove_y), Vector2(4, groove_y), Color(0.7, 0.8, 0.95), 2, true)
	shape(canvas, Vector2(4, 22), Vector2(14, 6), whale_blue, 0.5)
	eye(canvas, Vector2(-36, 6), 5)
	smile(canvas, Vector2(-46, 10), 9)


static func draw_chick(canvas: CanvasItem) -> void:
	var chick_yellow: Color = Color(1.0, 0.88, 0.3)
	for tuft_x in [-4.0, 0.0, 4.0]:
		canvas.draw_line(Vector2(0, -32), Vector2(tuft_x * 2, -44), chick_yellow.darkened(0.2), 3, true)
	shape(canvas, Vector2(0, -6), Vector2(30, 30), chick_yellow)
	for wing_side in [-1.0, 1.0]:
		shape(canvas, Vector2(wing_side * 30, 0), Vector2(8, 12), chick_yellow, wing_side * -0.5)
	eye(canvas, Vector2(-10, -14), 6)
	eye(canvas, Vector2(10, -14), 6)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(0, 2)]), BEAK_ORANGE)
	var shell: PackedVector2Array = PackedVector2Array()
	for tooth_index in 7:
		shell.append(Vector2(-36 + tooth_index * 12, 6 if tooth_index % 2 == 0 else -4))
	for step in 13:
		var angle: float = step * PI / 12.0
		shell.append(Vector2(cos(angle) * 36, 6 + sin(angle) * 34))
	outlined_polygon(canvas, shell, FUR_WHITE)


static func draw_goat(canvas: CanvasItem) -> void:
	var goat_fur: Color = Color(0.9, 0.86, 0.8)
	var horn: Color = Color(0.75, 0.66, 0.55)
	tapered(canvas, curve(Vector2(40, 0), Vector2(48, 0), Vector2(52, -6), Vector2(54, -14)), 5, 2.5, goat_fur)
	for leg_x in [-20.0, -6.0, 14.0, 28.0]:
		leg(canvas, Vector2(leg_x, 18), goat_fur, 8)
	shape(canvas, Vector2(6, 8), Vector2(40, 20), goat_fur)
	for horn_x in [-30.0, -38.0]:
		tapered(canvas, curve(Vector2(horn_x, -40), Vector2(horn_x, -60), Vector2(horn_x + 14, -66), Vector2(horn_x + 26, -56)), 4, 1.5, horn)
	tapered(canvas, curve(Vector2(-42, -8), Vector2(-42, 0), Vector2(-44, 6), Vector2(-48, 14)), 6, 1, goat_fur.darkened(0.15))
	shape(canvas, Vector2(-16, -28), Vector2(11, 5), goat_fur, 0.5)
	shape(canvas, Vector2(-36, -24), Vector2(15, 20), goat_fur, 0.4)
	eye(canvas, Vector2(-36, -30), 5)
	canvas.draw_circle(Vector2(-46, -14), 2.5, PaintColours.INK)


static func draw_tiger(canvas: CanvasItem) -> void:
	var tiger_orange: Color = Color(1.0, 0.55, 0.15)
	var tail: PackedVector2Array = curve(Vector2(28, 26), Vector2(58, 32), Vector2(44, 0), Vector2(58, -12))
	tapered(canvas, tail, 5, 4, tiger_orange)
	tapered(canvas, tail.slice(25), 4.5, 4, NEAR_BLACK, false)
	for paw_side in [-1.0, 1.0]:
		shape(canvas, Vector2(paw_side * 20, 34), Vector2(12, 7), tiger_orange)
	shape(canvas, Vector2(0, 18), Vector2(36, 20), tiger_orange)
	for side in [-1.0, 1.0]:
		for stripe_y in [14.0, 23.0]:
			canvas.draw_line(Vector2(side * 35, stripe_y), Vector2(side * 26, stripe_y + 1), NEAR_BLACK, 4, true)
		shape(canvas, Vector2(side * 11, 26), Vector2(8, 13), tiger_orange)
	for ear_side in [-1.0, 1.0]:
		shape(canvas, Vector2(ear_side * 24, -42), Vector2(10, 10), tiger_orange)
		patch(canvas, Vector2(ear_side * 24, -42), Vector2(5, 5), NEAR_BLACK)
	shape(canvas, Vector2(0, -18), Vector2(32, 26), tiger_orange)
	for forehead_x in [-7.0, 0.0, 7.0]:
		canvas.draw_line(Vector2(forehead_x, -42), Vector2(forehead_x, -32 + absf(forehead_x)), NEAR_BLACK, 3.5, true)
	for side in [-1.0, 1.0]:
		for cheek_y in [-20.0, -11.0]:
			canvas.draw_line(Vector2(side * 32, cheek_y), Vector2(side * 22, cheek_y + 2), NEAR_BLACK, 3.5, true)
		patch(canvas, Vector2(side * 9, -6), Vector2(11, 9), FUR_WHITE)
		eye(canvas, Vector2(side * 12, -22), 6)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-5, -12), Vector2(5, -12), Vector2(0, -6)]), PIG_PINK.darkened(0.2))
	smile(canvas, Vector2(0, -6), 6)


static func draw_zebra(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(44, 0), Vector2(52, 20), NEAR_BLACK, 3, true)
	patch(canvas, Vector2(52, 22), Vector2(4, 6), NEAR_BLACK)
	for leg_x in [-20.0, -6.0, 16.0, 30.0]:
		leg(canvas, Vector2(leg_x, 18), FUR_WHITE, 8)
		canvas.draw_line(Vector2(leg_x - 4, 30), Vector2(leg_x + 4, 30), NEAR_BLACK, 3)
	var neck: PackedVector2Array = curve(Vector2(-14, 2), Vector2(-28, -8), Vector2(-28, -26), Vector2(-40, -38))
	canvas.draw_polyline(offset_points(neck, Vector2(12, -7)), NEAR_BLACK, 9, true)
	tapered(canvas, neck, 13, 8, FUR_WHITE)
	shape(canvas, Vector2(6, 6), Vector2(42, 20), FUR_WHITE)
	tapered(canvas, neck, 13, 8, FUR_WHITE, false)
	for stripe_x in [-4.0, 9.0, 22.0, 34.0]:
		var half_height: float = 20.0 * sqrt(1.0 - pow((stripe_x - 6.0) / 42.0, 2))
		canvas.draw_line(Vector2(stripe_x + 3, 6 - half_height), Vector2(stripe_x - 3, 6 + half_height * 0.7), NEAR_BLACK, 5)
	for stripe_index in [10, 17, 24]:
		var across: Vector2 = (neck[stripe_index + 1] - neck[stripe_index - 1]).normalized().orthogonal() * lerpf(12, 7, stripe_index / 32.0)
		canvas.draw_line(neck[stripe_index] - across, neck[stripe_index] + across, NEAR_BLACK, 5)
	shape(canvas, Vector2(-46, -40), Vector2(11, 19), FUR_WHITE, 0.8)
	patch(canvas, Vector2(-58, -28), Vector2(8, 7), NEAR_BLACK)
	for ear_x in [-44.0, -36.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(ear_x - 4, -52), Vector2(ear_x, -64), Vector2(ear_x + 4, -52)]), FUR_WHITE)
	eye(canvas, Vector2(-44, -44), 4.5)


static func draw_monkey(canvas: CanvasItem) -> void:
	var monkey_brown: Color = Color(0.6, 0.4, 0.25)
	var face_tan: Color = Color(0.95, 0.8, 0.62)
	canvas.draw_arc(Vector2(40, 0), 14, -PI * 0.1, PI * 1.3, 24, monkey_brown.darkened(0.35), 9, true)
	canvas.draw_arc(Vector2(40, 0), 14, -PI * 0.1, PI * 1.3, 24, monkey_brown, 5, true)
	canvas.draw_line(Vector2(20, 26), Vector2(40, 14), monkey_brown, 5, true)
	for side in [-1.0, 1.0]:
		shape(canvas, Vector2(side * 14, 36), Vector2(11, 6), monkey_brown)
		shape(canvas, Vector2(side * 26, 18), Vector2(7, 16), monkey_brown, side * 0.4)
	shape(canvas, Vector2(0, 18), Vector2(24, 22), monkey_brown)
	patch(canvas, Vector2(0, 22), Vector2(14, 14), face_tan)
	for ear_side in [-1.0, 1.0]:
		shape(canvas, Vector2(ear_side * 30, -22), Vector2(10, 10), monkey_brown)
		patch(canvas, Vector2(ear_side * 30, -22), Vector2(5, 5), face_tan)
	shape(canvas, Vector2(0, -20), Vector2(26, 23), monkey_brown)
	patch(canvas, Vector2(0, -12), Vector2(18, 13), face_tan)
	for eye_side in [-1.0, 1.0]:
		patch(canvas, Vector2(eye_side * 8, -24), Vector2(10, 9), face_tan)
		eye(canvas, Vector2(eye_side * 8, -24), 5)
	for nostril_side in [-1.0, 1.0]:
		canvas.draw_circle(Vector2(nostril_side * 3, -14), 1.8, PaintColours.INK)
	smile(canvas, Vector2(0, -12), 9)



# --- Medium things ---------------------------------------------------------

static func draw_train(canvas: CanvasItem) -> void:
	var engine_red: Color = Color(0.88, 0.3, 0.28)
	rounded_box(canvas, Rect2(-46, -26, 8, 16), 2, NEAR_BLACK)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-60, 32), Vector2(-48, 14), Vector2(-48, 32)]), SILVER)
	rounded_box(canvas, Rect2(-50, -10, 62, 34), 14, engine_red)
	rounded_box(canvas, Rect2(10, -38, 42, 62), 4, Color(0.3, 0.5, 0.85))
	rounded_box(canvas, Rect2(4, -46, 54, 10), 3, NEAR_BLACK)
	rounded_box(canvas, Rect2(20, -28, 22, 18), 3, GLASS.lightened(0.3))
	rounded_box(canvas, Rect2(-54, 20, 114, 8), 2, NEAR_BLACK)
	for wheel_x in [-34.0, -12.0]:
		wheel(canvas, Vector2(wheel_x, 30), 10)
	wheel(canvas, Vector2(34, 26), 14)
	puffs(canvas, [Vector2(-42, -40), Vector2(-30, -52), Vector2(-14, -58)], 8, FUR_WHITE)


static func draw_star(canvas: CanvasItem) -> void:
	outlined_polygon(canvas, star_points(Vector2(0, -4), 52, 24), GOLD)
	eye(canvas, Vector2(-9, -6), 5)
	eye(canvas, Vector2(9, -6), 5)
	smile(canvas, Vector2(0, 2), 7)
	shine(canvas, Vector2(-12, -22), 5)


static func draw_moon(canvas: CanvasItem) -> void:
	var moon_yellow: Color = Color(1.0, 0.92, 0.5)
	# A sleepy face in profile on the inside edge, with its nose poking out
	var nose: Vector2 = Vector2(-12, -1)
	canvas.draw_colored_polygon(ellipse_points(nose, Vector2(8, 7) + Vector2.ONE * OUTLINE_WIDTH), moon_yellow.darkened(0.35))
	outlined_polygon(canvas, crescent_points(Vector2(0, -4), 48, Vector2(24, -8), 38), moon_yellow)
	canvas.draw_colored_polygon(ellipse_points(nose, Vector2(8, 7)), moon_yellow)
	canvas.draw_arc(Vector2(-26, -16), 6, 0.3, PI - 0.3, 24, PaintColours.INK, 3, true)
	patch(canvas, Vector2(-30, 4), Vector2(6, 4), Color(1.0, 0.65, 0.6))
	canvas.draw_arc(Vector2(-20, 10), 7, 0.6, PI - 0.2, 24, PaintColours.INK, 3, true)
	shine(canvas, Vector2(-36, -28), 5)
	for twinkle in [[Vector2(32, 12), 10.0], [Vector2(42, -14), 7.0]]:
		canvas.draw_colored_polygon(star_points(twinkle[0], twinkle[1], twinkle[1] * 0.45), GOLD)

static func draw_cloud(canvas: CanvasItem) -> void:
	puffs(canvas, [Vector2(-34, 6), Vector2(-14, -12), Vector2(12, -16), Vector2(34, 0), Vector2(-12, 10), Vector2(14, 10)],
		22, FUR_WHITE)
	eye(canvas, Vector2(-10, -2), 5)
	eye(canvas, Vector2(10, -2), 5)
	smile(canvas, Vector2(0, 6), 7)


static func draw_spoon(canvas: CanvasItem) -> void:
	outlined_line(canvas, PackedVector2Array([Vector2(-6, 0), Vector2(48, 34)]), SILVER, 10)
	shape(canvas, Vector2(-26, -14), Vector2(28, 19), SILVER, 0.56)
	patch(canvas, Vector2(-28, -15), Vector2(20, 12), SILVER.darkened(0.12), 0.56)
	shine(canvas, Vector2(-36, -22), 7)


static func draw_plant(canvas: CanvasItem) -> void:
	var terracotta: Color = Color(0.85, 0.47, 0.3)
	for leaf in [[Vector2(0, -6), Vector2(-26, -30), -0.7], [Vector2(0, -6), Vector2(26, -26), 0.7], [Vector2(0, -6), Vector2(-4, -50), 0.0],
			[Vector2(0, -2), Vector2(-30, -6), -1.2], [Vector2(0, -2), Vector2(30, -8), 1.2]]:
		canvas.draw_line(leaf[0], leaf[0].lerp(leaf[1], 0.6), LEAF_GREEN.darkened(0.35), 4, true)
		shape(canvas, leaf[1], Vector2(9, 16), LEAF_GREEN, leaf[2])
	outlined_polygon(canvas, PackedVector2Array([Vector2(-26, 6), Vector2(26, 6), Vector2(20, 40), Vector2(-20, 40)]), terracotta)
	rounded_box(canvas, Rect2(-32, -2, 64, 12), 3, terracotta)


static func draw_chair(canvas: CanvasItem) -> void:
	for post_x in [-28.0, 22.0]:
		rounded_box(canvas, Rect2(post_x, -54, 6, 50), 2, WOOD_BROWN)
	for slat_y in [-52.0, -32.0]:
		rounded_box(canvas, Rect2(-26, slat_y, 52, 7), 2, WOOD_BROWN)
	for leg_x in [-30.0, 24.0]:
		rounded_box(canvas, Rect2(leg_x, 6, 6, 34), 2, WOOD_BROWN.darkened(0.1))
	rounded_box(canvas, Rect2(-36, -4, 72, 12), 3, WOOD_BROWN)
	rounded_box(canvas, Rect2(-30, -10, 60, 6), 3, Color(0.9, 0.35, 0.35))


static func draw_house(canvas: CanvasItem) -> void:
	var roof_red: Color = Color(0.85, 0.32, 0.28)
	rounded_box(canvas, Rect2(22, -50, 12, 22), 2, Color(0.6, 0.5, 0.45))
	rounded_box(canvas, Rect2(-42, -10, 84, 50), 3, Color(1.0, 0.92, 0.75))
	outlined_polygon(canvas, PackedVector2Array([Vector2(-56, -6), Vector2(0, -52), Vector2(56, -6)]), roof_red)
	rounded_box(canvas, Rect2(-10, 12, 20, 28), 8, Color(0.3, 0.5, 0.85))
	canvas.draw_circle(Vector2(5, 27), 2, GOLD)
	for window_x in [-34.0, 18.0]:
		rounded_box(canvas, Rect2(window_x, 2, 16, 16), 2, GLASS.lightened(0.3))
		canvas.draw_line(Vector2(window_x + 8, 2), Vector2(window_x + 8, 18), Color(0.6, 0.5, 0.45), 2)


static func draw_tooth(canvas: CanvasItem) -> void:
	for root_side in [-1.0, 1.0]:
		shape(canvas, Vector2(root_side * 16, 18), Vector2(12, 22), FUR_WHITE, root_side * -0.15)
	shape(canvas, Vector2(0, -12), Vector2(38, 30), FUR_WHITE)
	patch(canvas, Vector2(0, 10), Vector2(24, 12), FUR_WHITE)
	eye(canvas, Vector2(-12, -14), 6)
	eye(canvas, Vector2(12, -14), 6)
	smile(canvas, Vector2(0, -6), 8)
	shine(canvas, Vector2(-22, -28), 6)
	canvas.draw_colored_polygon(star_points(Vector2(40, -40), 10, 4), GOLD)


static func draw_sandwich(canvas: CanvasItem) -> void:
	var crust: Color = Color(0.85, 0.6, 0.32)
	var bread: Color = Color(1.0, 0.94, 0.8)
	rounded_box(canvas, Rect2(-52, 27, 104, 10), 4, bread)
	rounded_box(canvas, Rect2(-50, 19, 100, 5), 2, Color(1.0, 0.66, 0.68))
	rounded_box(canvas, Rect2(-52, 11, 104, 5), 2, GOLD)
	for tomato_x in [-32.0, 0.0, 32.0]:
		rounded_box(canvas, Rect2(tomato_x - 13, 4, 26, 5), 2, Color(0.92, 0.3, 0.3))
	var lettuce: PackedVector2Array = PackedVector2Array()
	for step in 65:
		lettuce.append(Vector2(-52 + step * 104 / 64.0, 1 + sin(step * TAU / 10.0) * 2.5))
	outlined_line(canvas, lettuce, LEAF_GREEN.lightened(0.15), 4)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-48, -14), Vector2(48, -14), Vector2(3, -54)]), crust)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-34, -14), Vector2(35, -14), Vector2(3, -43)]), bread)
	rounded_box(canvas, Rect2(-52, -14, 104, 9), 4, bread)


static func offset_points(points: PackedVector2Array, offset: Vector2) -> PackedVector2Array:
	var moved: PackedVector2Array = PackedVector2Array()
	for point in points:
		moved.append(point + offset)
	return moved


static func draw_ship(canvas: CanvasItem) -> void:
	var funnel_red: Color = Color(0.88, 0.3, 0.28)
	for funnel_x in [-18.0, 10.0]:
		rounded_box(canvas, Rect2(funnel_x, -46, 14, 26), 2, funnel_red)
		rounded_box(canvas, Rect2(funnel_x, -50, 14, 6), 2, NEAR_BLACK)
	rounded_box(canvas, Rect2(-40, -22, 72, 22), 3, FUR_WHITE)
	for porthole_x in [-28.0, -10.0, 8.0, 22.0]:
		canvas.draw_circle(Vector2(porthole_x, -11), 4, GLASS.darkened(0.2))
	outlined_polygon(canvas, PackedVector2Array([Vector2(-62, 0), Vector2(62, 0), Vector2(46, 30), Vector2(-48, 30)]), Color(0.2, 0.3, 0.55))
	canvas.draw_line(Vector2(-58, 8), Vector2(59, 8), funnel_red, 4)
	for wave_x in [-48.0, -16.0, 16.0, 48.0]:
		canvas.draw_arc(Vector2(wave_x, 40), 16, PI, TAU, 24, Color(0.45, 0.7, 0.95), 5, true)


static func draw_shell(canvas: CanvasItem) -> void:
	var shell_pink: Color = Color(1.0, 0.72, 0.68)
	var fan: PackedVector2Array = PackedVector2Array([Vector2(0, 34)])
	for bump_index in 7:
		var start_angle: float = PI * 1.12 + bump_index * PI * 0.76 / 7.0
		var bump_centre: Vector2 = Vector2(0, 34) + Vector2.from_angle(start_angle + PI * 0.054) * 56
		for step in range(1, 16):
			fan.append(bump_centre + Vector2.from_angle(start_angle + PI * 0.054 - PI * 0.5 + step * PI / 16.0) * 10)
	outlined_polygon(canvas, fan, shell_pink)
	for ridge_index in range(1, 7):
		var angle: float = PI * 1.12 + ridge_index * PI * 0.76 / 7.0
		canvas.draw_line(Vector2(0, 30), Vector2(0, 34) + Vector2.from_angle(angle) * 54, shell_pink.darkened(0.25), 2.5, true)
	rounded_box(canvas, Rect2(-14, 28, 28, 12), 4, shell_pink.darkened(0.1))


static func draw_cheese(canvas: CanvasItem) -> void:
	var cheese_yellow: Color = Color(1.0, 0.84, 0.35)
	var tip: Vector2 = Vector2(-56, 4)
	var front_corner: Vector2 = Vector2(54, -8)
	outlined_polygon(canvas, PackedVector2Array([tip, front_corner, Vector2(54, 30), Vector2(-56, 40)]), cheese_yellow)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-51, 3), Vector2(51, -8), Vector2(24, -36)]), cheese_yellow.lightened(0.35))
	for hole in [[Vector2(-30, 22), 7.0], [Vector2(-4, 12), 5.0], [Vector2(12, 26), 6.0], [Vector2(36, 9), 8.0], [Vector2(42, 25), 3.5]]:
		canvas.draw_circle(hole[0], hole[1], cheese_yellow.darkened(0.22))
	for hole in [[Vector2(2, -14), 7.0], [Vector2(26, -20), 6.0]]:
		patch(canvas, hole[0], Vector2(hole[1], hole[1] * 0.55), cheese_yellow.darkened(0.08))


static func draw_king(canvas: CanvasItem) -> void:
	var cape_red: Color = Color(0.8, 0.2, 0.3)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-34, -4), Vector2(34, -4), Vector2(48, 40), Vector2(-48, 40)]), cape_red)
	blob(canvas, Vector2(0, 4), 36, BLOB_BLUE)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-24, -26), Vector2(24, -26), Vector2(28, -58), Vector2(14, -42), Vector2(0, -62),
		Vector2(-14, -42), Vector2(-28, -58)]), GOLD)
	for jewel in [Vector2(-12, -32), Vector2(0, -34), Vector2(12, -32)]:
		canvas.draw_circle(jewel, 3.5, cape_red)
	canvas.draw_arc(Vector2(-7, 14), 7, PI * 1.1, PI * 1.9, 24, WOOD_BROWN.darkened(0.3), 5, true)
	canvas.draw_arc(Vector2(7, 14), 7, PI * 1.1, PI * 1.9, 24, WOOD_BROWN.darkened(0.3), 5, true)


static func draw_queen(canvas: CanvasItem) -> void:
	outlined_polygon(canvas, PackedVector2Array([Vector2(-34, -4), Vector2(34, -4), Vector2(48, 40), Vector2(-48, 40)]), Color(0.92, 0.42, 0.62))
	blob(canvas, Vector2(0, 4), 36, Color(0.72, 0.52, 0.92))
	for cheek_side in [-1.0, 1.0]:
		patch(canvas, Vector2(cheek_side * 20, 10), Vector2(6, 4), Color(1.0, 0.6, 0.7))
	for pearl_index in 11:
		var angle: float = lerpf(0.35, PI - 0.35, pearl_index / 10.0)
		canvas.draw_circle(Vector2(0, 4) + Vector2(cos(angle) * 38, sin(angle) * 34), 4, FUR_WHITE)
	canvas.draw_circle(Vector2(0, 38), 5.5, Color(0.3, 0.6, 0.95))
	outlined_polygon(canvas, PackedVector2Array([Vector2(-20, -26), Vector2(20, -26), Vector2(16, -42), Vector2(8, -34), Vector2(0, -50),
		Vector2(-8, -34), Vector2(-16, -42)]), GOLD)
	canvas.draw_circle(Vector2(0, -36), 4, Color(0.3, 0.6, 0.95))


static func draw_pirate(canvas: CanvasItem) -> void:
	blob(canvas, Vector2(0, 4), 36, Color(0.95, 0.6, 0.3))
	canvas.draw_line(Vector2(-30, -20), Vector2(24, 8), NEAR_BLACK, 3, true)
	patch(canvas, Vector2(12, 0), Vector2(14, 13), NEAR_BLACK)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-46, -22), Vector2(46, -22), Vector2(28, -36), Vector2(0, -58),
		Vector2(-28, -36)]), NEAR_BLACK)
	canvas.draw_circle(Vector2(0, -38), 7, FUR_WHITE)
	for bone_tilt in [-0.6, 0.6]:
		canvas.draw_line(Vector2(0, -32) + Vector2.from_angle(bone_tilt) * -10, Vector2(0, -32) + Vector2.from_angle(bone_tilt) * 10, FUR_WHITE, 3, true)


static func draw_drum(canvas: CanvasItem) -> void:
	var drum_red: Color = Color(0.88, 0.28, 0.3)
	rounded_box(canvas, Rect2(-42, -6, 84, 44), 6, drum_red)
	for cord_index in 5:
		var left_x: float = -40.0 + cord_index * 16.0
		canvas.draw_line(Vector2(left_x, 0), Vector2(left_x + 8, 32), GOLD, 3, true)
		canvas.draw_line(Vector2(left_x + 8, 32), Vector2(left_x + 16, 0), GOLD, 3, true)
	rounded_box(canvas, Rect2(-46, 32, 92, 8), 3, FUR_WHITE)
	shape(canvas, Vector2(0, -8), Vector2(44, 10), FUR_WHITE)
	for stick_side in [-1.0, 1.0]:
		outlined_line(canvas, PackedVector2Array([Vector2(stick_side * 8, -24), Vector2(stick_side * -40, -60)]), WOOD_BROWN, 5)
		canvas.draw_circle(Vector2(stick_side * 8, -24), 6, WOOD_BROWN.darkened(0.2))


static func draw_truck(canvas: CanvasItem) -> void:
	var cab_blue: Color = Color(0.3, 0.5, 0.85)
	var box_orange: Color = Color(1.0, 0.6, 0.2)
	rounded_box(canvas, Rect2(-18, -40, 80, 58), 3, box_orange)
	for stripe_y in [-26.0, -10.0]:
		canvas.draw_line(Vector2(-14, stripe_y), Vector2(58, stripe_y), box_orange.darkened(0.2), 3)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-22, 18), Vector2(-22, -26), Vector2(-46, -26), Vector2(-62, -4), Vector2(-62, 18)]), cab_blue)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-30, -20), Vector2(-44, -20), Vector2(-54, -6), Vector2(-30, -6)]), GLASS.lightened(0.3))
	canvas.draw_circle(Vector2(-55, 6), 4, PaintColours.YELLOW)
	rounded_box(canvas, Rect2(-64, 16, 128, 8), 2, NEAR_BLACK)
	for wheel_x in [42.0, 16.0, -44.0]:
		wheel(canvas, Vector2(wheel_x, 28), 12)


static func draw_boat(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(0, 10), Vector2(0, -56), WOOD_BROWN.darkened(0.3), 5)
	outlined_polygon(canvas, PackedVector2Array([Vector2(4, -52), Vector2(44, 2), Vector2(4, 2)]), FUR_WHITE)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-4, -40), Vector2(-4, 2), Vector2(-30, 2)]), Color(0.92, 0.36, 0.3))
	outlined_polygon(canvas, PackedVector2Array([Vector2(-50, 8), Vector2(52, 8), Vector2(38, 30), Vector2(-38, 30)]), WOOD_BROWN)
	canvas.draw_line(Vector2(-46, 16), Vector2(47, 16), WOOD_BROWN.darkened(0.25), 2)
	for wave_x in [-40.0, -8.0, 24.0]:
		canvas.draw_arc(Vector2(wave_x, 40), 16, PI, TAU, 24, Color(0.45, 0.7, 0.95), 5, true)


static func draw_kite(canvas: CanvasItem) -> void:
	var kite_top: PackedVector2Array = PackedVector2Array([Vector2(-8, -60), Vector2(26, -24), Vector2(-4, 12), Vector2(-38, -24)])
	canvas.draw_polyline(curve(Vector2(-4, 12), Vector2(14, 34), Vector2(40, 38), Vector2(62, 30)), Color(0.6, 0.6, 0.62), 2, true)
	var tail_blue: Color = Color(0.3, 0.5, 0.85)
	var tail: PackedVector2Array = curve(Vector2(-4, 12), Vector2(6, 40), Vector2(-28, 14), Vector2(-46, 38))
	canvas.draw_polyline(tail, tail_blue.lightened(0.3), 3.5, true)
	for bow_index in [10, 20, 30]:
		var bow: Vector2 = tail[bow_index]
		var along: Vector2 = (tail[bow_index + 1] - tail[bow_index - 1]).normalized()
		for side in [-1.0, 1.0]:
			var loop_end: Vector2 = bow + along.orthogonal() * side * 9
			canvas.draw_colored_polygon(PackedVector2Array([bow, loop_end + along * 5, loop_end - along * 5]), tail_blue)
	outlined_polygon(canvas, kite_top, Color(0.92, 0.32, 0.3))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-8, -60), Vector2(26, -24), Vector2(-6, -24)]), GOLD)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-6, -24), Vector2(-4, 12), Vector2(-38, -24)]), GOLD)
	canvas.draw_line(Vector2(-8, -60), Vector2(-4, 12), WOOD_BROWN, 2.5, true)
	canvas.draw_line(Vector2(-38, -24), Vector2(26, -24), WOOD_BROWN, 2.5, true)


static func draw_robot(canvas: CanvasItem) -> void:
	for leg_x in [-14.0, 6.0]:
		rounded_box(canvas, Rect2(leg_x, 22, 8, 16), 2, SILVER.darkened(0.15))
	for arm_side in [-1.0, 1.0]:
		outlined_line(canvas, PackedVector2Array([Vector2(arm_side * 24, -2), Vector2(arm_side * 38, 14)]), SILVER.darkened(0.15), 7)
		canvas.draw_circle(Vector2(arm_side * 38, 16), 6, Color(0.92, 0.36, 0.3))
	rounded_box(canvas, Rect2(-24, -8, 48, 32), 5, SILVER)
	for button in [[Vector2(-12, 8), Color(0.92, 0.36, 0.3)], [Vector2(0, 8), GOLD], [Vector2(12, 8), LEAF_GREEN]]:
		canvas.draw_circle(button[0], 4, button[1])
	canvas.draw_line(Vector2(0, -44), Vector2(0, -58), NEAR_BLACK, 3)
	canvas.draw_circle(Vector2(0, -60), 5, Color(0.92, 0.36, 0.3))
	rounded_box(canvas, Rect2(-22, -44, 44, 32), 6, SILVER)
	for eye_x in [-15.0, 5.0]:
		rounded_box(canvas, Rect2(eye_x, -38, 10, 10), 2, Color(0.3, 0.7, 0.95))
	draw_rounded_rect(canvas, Rect2(-9, -20, 18, 5), 2, NEAR_BLACK)


static func draw_dragon(canvas: CanvasItem) -> void:
	var dragon_green: Color = Color(0.42, 0.75, 0.38)
	var wing_orange: Color = Color(1.0, 0.62, 0.3)
	var belly_cream: Color = Color(1.0, 0.92, 0.62)
	wing(canvas, Vector2(4, -2), Vector2(20, -58), [Vector2(64, -44), Vector2(56, -22), Vector2(42, -8), Vector2(26, 2)], Color(0.72, 0.56, 0.9))
	var tail: PackedVector2Array = curve(Vector2(26, 14), Vector2(38, 36), Vector2(66, 36), Vector2(62, 12))
	outlined_polygon(canvas, PackedVector2Array([Vector2(62, -8), Vector2(72, 10), Vector2(62, 14), Vector2(52, 10)]), wing_orange)
	tapered(canvas, tail, 10, 3, dragon_green)
	for foot_x in [-12.0, 18.0]:
		shape(canvas, Vector2(foot_x, 34), Vector2(11, 7), dragon_green)
	shape(canvas, Vector2(4, 14), Vector2(30, 22), dragon_green)
	tapered(canvas, tail, 10, 3, dragon_green, false)
	patch(canvas, Vector2(-8, 18), Vector2(15, 15), belly_cream)
	for plate_y in [10.0, 18.0, 26.0]:
		canvas.draw_line(Vector2(-18, plate_y), Vector2(2, plate_y), belly_cream.darkened(0.2), 2, true)
	for horn_x in [-34.0, -20.0]:
		outlined_polygon(canvas, PackedVector2Array([Vector2(horn_x - 4, -34), Vector2(horn_x + 2, -50), Vector2(horn_x + 5, -32)]), belly_cream)
	shape(canvas, Vector2(-26, -18), Vector2(21, 18), dragon_green)
	shape(canvas, Vector2(-44, -8), Vector2(13, 10), dragon_green)
	for nostril_y in [-12.0, -6.0]:
		canvas.draw_circle(Vector2(-52, nostril_y), 2, PaintColours.INK)
	eye(canvas, Vector2(-24, -24), 7)
	smile(canvas, Vector2(-40, -6), 7)
	outlined_polygon(canvas, PackedVector2Array([Vector2(-56, -12), Vector2(-68, -24), Vector2(-66, -14), Vector2(-84, -18),
		Vector2(-72, -8), Vector2(-86, 0), Vector2(-66, -2), Vector2(-70, 8), Vector2(-56, -4)]), Color(1.0, 0.5, 0.2))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-58, -10), Vector2(-66, -14), Vector2(-74, -8), Vector2(-66, -3),
		Vector2(-58, -6)]), GOLD)

static func draw_pizza(canvas: CanvasItem) -> void:
	shape(canvas, Vector2(0, 0), Vector2(52, 42), Color(0.92, 0.7, 0.42))
	patch(canvas, Vector2(0, 0), Vector2(44, 35), Color(0.9, 0.3, 0.22))
	patch(canvas, Vector2(0, 0), Vector2(40, 31), Color(1.0, 0.86, 0.45))
	for slice_index in 6:
		var middle: Vector2 = Vector2.from_angle((slice_index + 0.5) * PI / 3.0) * Vector2(40, 31)
		canvas.draw_circle(middle * [0.66, 0.6, 0.68][slice_index % 3], 6.5, Color(0.82, 0.25, 0.22))
		patch(canvas, middle.rotated(0.32) * 0.84, Vector2(3.5, 2), LEAF_GREEN, slice_index)
	for slice_angle in [0.0, PI / 3.0, PI * 2.0 / 3.0]:
		var direction: Vector2 = Vector2(cos(slice_angle) * 42, sin(slice_angle) * 33)
		canvas.draw_line(-direction, direction, Color(0.92, 0.7, 0.42).darkened(0.25), 2, true)


static func draw_banana(canvas: CanvasItem) -> void:
	var banana_yellow: Color = Color(1.0, 0.82, 0.25)
	var lit_yellow: Color = Color(1.0, 0.93, 0.5)
	var stalk_green: Color = Color(0.5, 0.55, 0.28)
	var tilt: float = -0.55
	# A curved spine, fattest in the middle and blunt at the ends; the inside of the curve catches the light
	var bend_radius: float = 58.0
	var bend_centre: Vector2 = Vector2(0, 30 - bend_radius)
	var outside: PackedVector2Array = PackedVector2Array()
	var inside: PackedVector2Array = PackedVector2Array()
	var lit_edge: PackedVector2Array = PackedVector2Array()
	var step_count: int = 24
	for step in step_count + 1:
		var along: float = float(step) / step_count
		var spine_angle: float = PI / 2.0 + (along - 0.5) * (120.0 / bend_radius)
		var outward: Vector2 = Vector2.from_angle(spine_angle)
		var spine_point: Vector2 = bend_centre + outward * bend_radius
		var half_width: float = maxf(3.5, 16.0 * pow(sin(PI * along), 0.55))
		outside.append((spine_point + outward * half_width).rotated(tilt))
		inside.append((spine_point - outward * half_width).rotated(tilt))
		lit_edge.append((spine_point + outward * half_width * 0.15).rotated(tilt))
	var stalk_end: Vector2 = (bend_centre + Vector2.from_angle(PI / 2.0 - 60.0 / bend_radius) * bend_radius).rotated(tilt)
	var stalk_direction: Vector2 = (stalk_end - (bend_centre + Vector2.from_angle(PI / 2.0 - 55.0 / bend_radius) * bend_radius).rotated(tilt)).normalized()
	outlined_line(canvas, PackedVector2Array([stalk_end - stalk_direction * 2, stalk_end + stalk_direction * 12]), stalk_green, 8)
	var body: PackedVector2Array = outside.duplicate()
	var lit: PackedVector2Array = lit_edge.duplicate()
	for step in range(step_count, -1, -1):
		body.append(inside[step])
		lit.append(inside[step])
	outlined_polygon(canvas, body, banana_yellow)
	canvas.draw_colored_polygon(lit, lit_yellow)
	canvas.draw_circle(stalk_end + stalk_direction * 13, 4.5, stalk_green.darkened(0.4))
	canvas.draw_circle((bend_centre + Vector2.from_angle(PI / 2.0 + 60.0 / bend_radius) * bend_radius).rotated(tilt), 4, WOOD_BROWN.darkened(0.35))

static func draw_volcano(canvas: CanvasItem) -> void:
	var rock: Color = Color(0.55, 0.42, 0.36)
	var lava: Color = Color(1.0, 0.45, 0.2)
	puffs(canvas, [Vector2(-8, -50), Vector2(8, -58), Vector2(-2, -70)], 9, Color(0.78, 0.78, 0.8))
	var left_slope: PackedVector2Array = curve(Vector2(-66, 40), Vector2(-40, 30), Vector2(-26, -4), Vector2(-19, -32))
	var right_slope: PackedVector2Array = curve(Vector2(19, -32), Vector2(26, -4), Vector2(40, 30), Vector2(66, 40))
	outlined_polygon(canvas, left_slope + right_slope, rock)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(18, 37), Vector2(6, -30)]) + offset_points(right_slope, Vector2(-4, -3)), rock.darkened(0.15))
	for drip in [[Vector2(-12, -30), Vector2(-22, 10)], [Vector2(0, -30), Vector2(0, -8)], [Vector2(12, -30), Vector2(20, 20)]]:
		tapered(canvas, curve(drip[0], drip[0] + Vector2(0, 14), drip[1] - Vector2(0, 14), drip[1]), 7, 4.5, lava, false)
	patch(canvas, Vector2(0, -32), Vector2(20, 7), lava)
	patch(canvas, Vector2(0, -33), Vector2(14, 4), GOLD)
