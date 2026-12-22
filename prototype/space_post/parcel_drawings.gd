extends RefCounted

const Things := preload("res://meadow/things/thing_drawings.gd")

## These are drawn round a planet of radius 50 at (0, 0). Everything else is about 110 wide round (0, 0).
const WORN: Array[String] = ["Sun hat", "Woolly hat", "Giant scarf"]

const RED := Color(0.92, 0.32, 0.3)
const BLUE := Color(0.35, 0.6, 0.95)
const GREEN := Color(0.42, 0.78, 0.4)
const PINK := Color(1.0, 0.6, 0.72)
const STRAW := Color(0.97, 0.84, 0.5)
const PAPER := Color(0.99, 0.97, 0.9)
const TAN := Color(0.85, 0.64, 0.42)
const LILAC := Color(0.74, 0.6, 0.95)
const INK := PaintColours.INK


static func can_draw(contents: String) -> bool:
	return _drawings().has(contents)


static func draw(canvas: CanvasItem, contents: String) -> void:
	(_drawings()[contents] as Callable).call(canvas)


static func _drawings() -> Dictionary:
	return {
		"Sun hat": _sun_hat, "Tiny teacup": _tiny_teacup, "Air pump": _air_pump,
		"Ice lolly": _ice_lolly, "Fog lamp": _fog_lamp, "Oven timer": _oven_timer,
		"Postcard home": _postcard_home, "Seed packet": _seed_packet, "Night-light": _night_light,
		"Red crayons": _red_crayons, "Rover wheels": _rover_wheels, "Climbing boots": _climbing_boots,
		"Salt shaker": _salt_shaker, "Rock polish": _rock_polish, "Small telescope": _small_telescope,
		"Giant scarf": _giant_scarf, "Storm kite": _storm_kite, "Twelve candles": _twelve_candles,
		"Ring polish": _ring_polish, "Bath toy": _bath_toy, "Moon stickers": _moon_stickers,
		"Toy top": _toy_top, "Woolly hat": _woolly_hat, "Slow clock": _slow_clock,
		"Torch": _torch, "Wind socks": _wind_socks, "Maths puzzle": _maths_puzzle,
		"Heart stickers": _heart_stickers, "Winter gloves": _winter_gloves, "Old map": _old_map,
	}


static func _text(canvas: CanvasItem, text: String, middle: Vector2, font_size: int, colour: Color) -> void:
	var font := ThemeDB.get_project_theme().default_font if ThemeDB.get_project_theme() != null else ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string(font, middle + Vector2(-width * 0.5, font_size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, colour)


static func _heart(middle: Vector2, size: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for step in 32:
		var t := TAU * step / 32.0
		points.append(middle + Vector2(pow(sin(t), 3) * 16.0, -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))) * size / 32.0)
	return points


static func _sun_hat(canvas: CanvasItem) -> void:
	Things.shape(canvas, Vector2(0, -34), Vector2(58, 13), STRAW)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-31, -36), Vector2(-27, -62), Vector2(-14, -72), Vector2(14, -72),
		Vector2(27, -62), Vector2(31, -36)]), STRAW)
	canvas.draw_line(Vector2(-30, -43), Vector2(30, -43), RED, 12.0)


static func _woolly_hat(canvas: CanvasItem) -> void:
	var dome := PackedVector2Array()
	for step in 17:
		dome.append(Vector2(0, -34) + Vector2.from_angle(PI + PI * step / 16.0) * Vector2(38, 40))
	Things.outlined_polygon(canvas, dome, RED)
	for stripe: float in [-20.0, 0.0, 20.0]:
		canvas.draw_line(Vector2(stripe, -40), Vector2(stripe * 0.6, -66), PAPER, 6.0, true)
	Things.rounded_box(canvas, Rect2(-44, -42, 88, 17), 8, PAPER)
	Things.shape(canvas, Vector2(0, -80), Vector2(13, 13), PAPER)


static func _giant_scarf(canvas: CanvasItem) -> void:
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(10, 36), Vector2(32, 32), Vector2(40, 78), Vector2(17, 82)]), RED)
	canvas.draw_line(Vector2(14, 60), Vector2(36, 57), PaintColours.YELLOW, 8.0)
	canvas.draw_line(Vector2(16, 73), Vector2(38, 70), PaintColours.YELLOW, 8.0)
	var wrap := PackedVector2Array()
	for step in 17:
		wrap.append(Vector2.from_angle(lerpf(PI * 0.86, PI * 0.14, step / 16.0)) * Vector2(41, 38))
	Things.outlined_line(canvas, wrap, RED, 17.0)
	for step in [3, 6, 10, 13]:
		var out := (wrap[step] as Vector2).normalized() * 8.5
		canvas.draw_line(wrap[step] - out, wrap[step] + out, PaintColours.YELLOW, 7.0)


static func _tiny_teacup(canvas: CanvasItem) -> void:
	Things.shape(canvas, Vector2(-4, 40), Vector2(48, 8), PAPER)
	canvas.draw_arc(Vector2(34, 6), 16, -PI / 2, PI / 2, 16, BLUE.darkened(0.35), 14.0, true)
	canvas.draw_arc(Vector2(34, 6), 16, -PI / 2, PI / 2, 16, BLUE, 7.0, true)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-42, -18), Vector2(36, -18), Vector2(30, 18), Vector2(14, 36),
		Vector2(-20, 36), Vector2(-36, 18)]), BLUE)
	Things.patch(canvas, Vector2(-3, -18), Vector2(37, 8), Color(0.72, 0.42, 0.24))
	Things.outlined_polygon(canvas, _heart(Vector2(-3, 10), 24), PAPER)


static func _air_pump(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(0, -44), Vector2(0, -6), Things.SILVER.darkened(0.2), 9.0)
	Things.rounded_box(canvas, Rect2(-34, -54, 68, 14), 7, INK.lightened(0.15))
	Things.outlined_line(canvas, PackedVector2Array([Vector2(16, 24), Vector2(38, 24), Vector2(48, 8), Vector2(48, -14)]), INK.lightened(0.3), 6.0)
	Things.rounded_box(canvas, Rect2(-16, -14, 32, 56), 6, RED)
	canvas.draw_line(Vector2(-8, -8), Vector2(-8, 34), Color(1, 1, 1, 0.5), 5.0)
	Things.rounded_box(canvas, Rect2(-36, 40, 72, 10), 5, Things.SILVER)


static func _ice_lolly(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-7, 20, 14, 34), 6, STRAW)
	Things.rounded_box(canvas, Rect2(-27, -54, 54, 78), 25, PINK)
	Things.draw_rounded_rect(canvas, Rect2(-27, -8, 54, 14), 1, PaintColours.YELLOW)
	Things.draw_rounded_rect(canvas, Rect2(-27, 6, 54, 18), 8, PaintColours.CYAN)
	canvas.draw_line(Vector2(-13, -34), Vector2(-13, -14), Color(1, 1, 1, 0.7), 7.0, true)


static func _fog_lamp(canvas: CanvasItem) -> void:
	for beam: Array in [[Vector2(6, -14), Vector2(56, -34)], [Vector2(10, 0), Vector2(60, 0)], [Vector2(6, 14), Vector2(56, 34)]]:
		canvas.draw_line(beam[0], beam[1], PaintColours.YELLOW, 9.0, true)
	Things.rounded_box(canvas, Rect2(-34, 26, 14, 26), 4, Things.SILVER)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-4, -34), Vector2(-4, 34), Vector2(-36, 24), Vector2(-52, 0), Vector2(-36, -24)]), BLUE)
	Things.shape(canvas, Vector2(-4, 0), Vector2(13, 34), Color(1.0, 0.95, 0.65))


static func _oven_timer(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-9, -54, 18, 16), 5, Things.SILVER)
	Things.shape(canvas, Vector2(0, 6), Vector2(44, 44), RED)
	Things.patch(canvas, Vector2(0, 6), Vector2(31, 31), PAPER)
	for tick in 8:
		var way := Vector2.from_angle(TAU * tick / 8.0)
		canvas.draw_line(Vector2(0, 6) + way * 22, Vector2(0, 6) + way * 29, INK, 4.0)
	canvas.draw_line(Vector2(0, 6), Vector2(14, -10), RED, 7.0, true)
	Things.patch(canvas, Vector2(0, 6), Vector2(6, 6), INK)


static func _postcard_home(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-54, -36, 108, 72), 4, PAPER)
	canvas.draw_rect(Rect2(-47, -29, 52, 58), Color(0.62, 0.86, 1.0))
	canvas.draw_rect(Rect2(-47, 10, 52, 19), GREEN)
	canvas.draw_rect(Rect2(-34, -6, 26, 22), PAPER)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-39, -6), Vector2(-21, -23), Vector2(-3, -6)]), RED)
	canvas.draw_rect(Rect2(-25, 4, 8, 12), Things.WOOD_BROWN)
	canvas.draw_rect(Rect2(32, -29, 16, 19), RED)
	for line: float in [4.0, 15.0, 26.0]:
		canvas.draw_line(Vector2(13, line), Vector2(47, line), Color(INK, 0.55), 4.0)


static func _seed_packet(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-35, -52, 70, 104), 5, GREEN)
	canvas.draw_rect(Rect2(-35, -52, 70, 15), PAPER)
	canvas.draw_line(Vector2(0, 0), Vector2(0, 42), GREEN.darkened(0.5), 6.0)
	for side: float in [-1.0, 1.0]:
		Things.patch(canvas, Vector2(side * 13, 26), Vector2(13, 6), GREEN.darkened(0.5), side * -0.5)
	for petal in 8:
		Things.patch(canvas, Vector2(0, -8) + Vector2.from_angle(TAU * petal / 8.0) * 16, Vector2(9, 9), PaintColours.YELLOW)
	Things.patch(canvas, Vector2(0, -8), Vector2(12, 12), Things.WOOD_BROWN)


static func _night_light(canvas: CanvasItem) -> void:
	canvas.draw_circle(Vector2(0, -8), 54, Color(1.0, 0.9, 0.5, 0.35), true, -1.0, true)
	Things.outlined_polygon(canvas, Things.crescent_points(Vector2(-4, -8), 40, Vector2(18, -18), 32), PaintColours.YELLOW)
	Things.outlined_polygon(canvas, Things.star_points(Vector2(24, -16), 15, 7), PAPER)
	Things.rounded_box(canvas, Rect2(-32, 36, 64, 15), 6, LILAC)


static func _red_crayons(canvas: CanvasItem) -> void:
	for crayon in 3:
		var x := (crayon - 1) * 24.0
		var red: Color = [Color(1.0, 0.5, 0.45), RED, Color(0.75, 0.16, 0.2)][crayon]
		var top := [-34.0, -46.0, -34.0][crayon] as float
		Things.outlined_polygon(canvas, PackedVector2Array([Vector2(x - 4, top - 10), Vector2(x + 4, top - 10), Vector2(x + 10, top + 8),
			Vector2(x + 10, 30), Vector2(x - 10, 30), Vector2(x - 10, top + 8)]), red)
	Things.rounded_box(canvas, Rect2(-42, 0, 84, 50), 5, PaintColours.YELLOW)
	canvas.draw_rect(Rect2(-42, 15, 84, 18), RED)


static func _rover_wheels(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(-26, 8), Vector2(26, 8), Things.SILVER, 12.0)
	for x: float in [-28.0, 28.0]:
		for tread in 10:
			var way := Vector2.from_angle(TAU * tread / 10.0)
			canvas.draw_line(Vector2(x, 8) + way * 20, Vector2(x, 8) + way * 31, Things.NEAR_BLACK, 9.0)
		Things.patch(canvas, Vector2(x, 8), Vector2(26, 26), Things.NEAR_BLACK)
		Things.patch(canvas, Vector2(x, 8), Vector2(17, 17), Things.SILVER)
		Things.patch(canvas, Vector2(x, 8), Vector2(7, 7), PaintColours.ORANGE)


static func _climbing_boots(canvas: CanvasItem) -> void:
	for boot: Array in [[Vector2(12, -10), Things.WOOD_BROWN.darkened(0.15)], [Vector2(-12, 4), Things.WOOD_BROWN]]:
		var at: Vector2 = boot[0]
		Things.outlined_polygon(canvas, PackedVector2Array([at + Vector2(-26, -44), at + Vector2(6, -44), at + Vector2(8, -8),
			at + Vector2(32, 4), at + Vector2(40, 18), at + Vector2(40, 30), at + Vector2(-28, 30)]), boot[1])
		Things.rounded_box(canvas, Rect2(at + Vector2(-32, 30), Vector2(76, 11)), 4, Things.NEAR_BLACK)
		for lace in 3:
			canvas.draw_line(at + Vector2(-8, -30 + lace * 13), at + Vector2(9, -33 + lace * 13), RED, 6.0, true)


static func _salt_shaker(canvas: CanvasItem) -> void:
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-22, -18), Vector2(22, -18), Vector2(32, 50), Vector2(-32, 50)]), Color(0.78, 0.92, 1.0))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-23, 8), Vector2(23, 8), Vector2(29, 47), Vector2(-29, 47)]), Color.WHITE)
	var cap := PackedVector2Array([Vector2(-26, -16)])
	for step in 13:
		cap.append(Vector2(0, -24) + Vector2.from_angle(PI + PI * step / 12.0) * Vector2(26, 28))
	cap.append(Vector2(26, -16))
	Things.outlined_polygon(canvas, cap, Things.SILVER)
	for hole: Vector2 in [Vector2(-10, -34), Vector2(0, -40), Vector2(10, -34)]:
		Things.patch(canvas, hole, Vector2(3.5, 3.5), INK)
	_text(canvas, "S", Vector2(0, 28), 36, BLUE)


static func _rock_polish(canvas: CanvasItem) -> void:
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-52, 44), Vector2(-46, 6), Vector2(-22, -16), Vector2(16, -12), Vector2(44, 12),
		Vector2(52, 44)]), Color(0.66, 0.65, 0.72))
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-40, 8), Vector2(-20, -10), Vector2(2, -8), Vector2(-14, 12)]), Color(0.86, 0.86, 0.92))
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(4, -20), Vector2(46, -44), Vector2(56, -24), Vector2(22, 8), Vector2(6, 4)]), PINK)
	Things.outlined_polygon(canvas, Things.star_points(Vector2(-30, -34), 19, 7), PaintColours.YELLOW)


static func _small_telescope(canvas: CanvasItem) -> void:
	for foot: float in [-26.0, 0.0, 26.0]:
		canvas.draw_line(Vector2(0, 6), Vector2(foot, 52), Things.WOOD_BROWN.darkened(0.2), 7.0, true)
	var along := Vector2(0.86, -0.5)
	var across := along.orthogonal()
	for tube: Array in [[-50.0, -14.0, 10.0, Things.GOLD], [-18.0, 24.0, 15.0, BLUE], [20.0, 54.0, 20.0, LILAC]]:
		Things.outlined_polygon(canvas, PackedVector2Array([along * tube[0] + across * tube[2], along * tube[1] + across * tube[2],
			along * tube[1] - across * tube[2], along * tube[0] - across * tube[2]]), tube[3])


static func _storm_kite(canvas: CanvasItem) -> void:
	canvas.draw_polyline(PackedVector2Array([Vector2(0, 26), Vector2(12, 36), Vector2(0, 44), Vector2(12, 56)]), PAPER, 5.0, true)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(0, -56), Vector2(40, -16), Vector2(0, 30), Vector2(-40, -16)]), LILAC)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(8, -40), Vector2(-16, -10), Vector2(-2, -10), Vector2(-8, 16), Vector2(18, -18),
		Vector2(4, -18)]), PaintColours.YELLOW)


static func _twelve_candles(canvas: CanvasItem) -> void:
	for candle in 12:
		var back := candle % 2 == 1
		var x := -44.0 + candle * 8.0
		var top := -22.0 if back else -8.0
		canvas.draw_line(Vector2(x, top), Vector2(x, 22), [PaintColours.CYAN, PAPER, PaintColours.YELLOW][candle % 3], 6.0)
		Things.patch(canvas, Vector2(x, top - 9), Vector2(4, 8), PaintColours.ORANGE)
	Things.rounded_box(canvas, Rect2(-52, 16, 104, 34), 8, PINK)
	canvas.draw_rect(Rect2(-52, 24, 104, 8), PAPER)


static func _ring_polish(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-20, -54, 22, 14), 4, INK.lightened(0.25))
	Things.rounded_box(canvas, Rect2(-34, -36, 50, 86), 12, PaintColours.CYAN)
	Things.draw_rounded_rect(canvas, Rect2(-34, -14, 50, 40), 2, PAPER)
	canvas.draw_arc(Vector2(-9, 6), 12, 0, TAU, 24, PaintColours.ORANGE, 6.0, true)
	Things.outlined_polygon(canvas, Things.star_points(Vector2(36, -28), 20, 7), PaintColours.YELLOW)
	Things.outlined_polygon(canvas, Things.star_points(Vector2(38, 18), 13, 5), PaintColours.YELLOW)


static func _bath_toy(canvas: CanvasItem) -> void:
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-52, -2), Vector2(-26, 8), Vector2(40, 4), Vector2(36, 34), Vector2(12, 46),
		Vector2(-28, 44), Vector2(-46, 26)]), PaintColours.YELLOW)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(44, -28), Vector2(66, -17), Vector2(44, -6)]), PaintColours.ORANGE)
	Things.shape(canvas, Vector2(20, -22), Vector2(26, 26), PaintColours.YELLOW)
	Things.patch(canvas, Vector2(17, 0), Vector2(17, 13), PaintColours.YELLOW)
	Things.eye(canvas, Vector2(27, -28), 8)
	canvas.draw_arc(Vector2(-10, 16), 16, 0.2, PI - 0.2, 16, PaintColours.YELLOW.darkened(0.3), 5.0, true)


static func _moon_stickers(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-46, -50, 92, 100), 8, PAPER)
	for spot in 4:
		var at := Vector2(-22 + 44 * (spot % 2), -24 + 48 * floorf(spot / 2.0))
		var colour: Color = [PaintColours.YELLOW, LILAC, PaintColours.CYAN, PINK][spot]
		Things.outlined_polygon(canvas, Things.crescent_points(at, 18, at + Vector2(10, -5), 14, 32), colour)


static func _toy_top(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-6, -56, 12, 30), 5, Things.WOOD_BROWN)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-50, -8), Vector2(50, -8), Vector2(8, 50), Vector2(-8, 50)]), BLUE)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-35, 12), Vector2(35, 12), Vector2(24, 27), Vector2(-24, 27)]), PaintColours.YELLOW)
	Things.shape(canvas, Vector2(0, -12), Vector2(50, 15), RED)
	Things.patch(canvas, Vector2(0, -14), Vector2(26, 7), PaintColours.YELLOW)


static func _slow_clock(canvas: CanvasItem) -> void:
	Things.outlined_line(canvas, PackedVector2Array([Vector2(-46, 44), Vector2(30, 44), Vector2(44, 30), Vector2(46, 4)]), GREEN, 13.0)
	for stalk: float in [40.0, 52.0]:
		canvas.draw_line(Vector2(46, 2), Vector2(stalk, -20), GREEN.darkened(0.35), 4.0, true)
		Things.patch(canvas, Vector2(stalk, -20), Vector2(5, 5), INK)
	Things.shape(canvas, Vector2(-8, -4), Vector2(40, 40), PaintColours.ORANGE)
	Things.patch(canvas, Vector2(-8, -4), Vector2(30, 30), PAPER)
	canvas.draw_line(Vector2(-8, -4), Vector2(-8, -26), INK, 6.0, true)
	canvas.draw_line(Vector2(-8, -4), Vector2(6, 4), INK, 6.0, true)


static func _torch(canvas: CanvasItem) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(12, -20), Vector2(12, 20), Vector2(60, 46), Vector2(60, -46)]), Color(1.0, 0.92, 0.5, 0.75))
	Things.rounded_box(canvas, Rect2(-56, -11, 50, 22), 6, RED)
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-10, -12), Vector2(12, -24), Vector2(12, 24), Vector2(-10, 12)]), Things.SILVER)
	Things.rounded_box(canvas, Rect2(-36, -14, 14, 8), 3, PaintColours.YELLOW)


static func _wind_socks(canvas: CanvasItem) -> void:
	canvas.draw_line(Vector2(-44, -50), Vector2(-44, 54), Things.SILVER, 8.0, true)
	for sock: Array in [[-32.0, RED], [16.0, BLUE]]:
		var y: float = sock[0]
		Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-42, y - 17), Vector2(52, y - 6), Vector2(52, y + 12), Vector2(-42, y + 17)]), sock[1])
		for band: float in [-18.0, 18.0]:
			var narrower := (band + 42.0) / 94.0
			canvas.draw_line(Vector2(band, y - lerpf(15, 5, narrower)), Vector2(band, y + lerpf(16, 11, narrower)), PAPER, 13.0)


static func _maths_puzzle(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-44, -36, 88, 84), 6, PaintColours.CYAN)
	Things.shape(canvas, Vector2(0, -42), Vector2(13, 12), PaintColours.CYAN)
	canvas.draw_rect(Rect2(-16, -36, 32, 14), PaintColours.CYAN)
	Things.patch(canvas, Vector2(-40, 8), Vector2(12, 13), PaintColours.CYAN.darkened(0.35))
	_text(canvas, "2+2", Vector2(8, 8), 38, INK)


static func _heart_stickers(canvas: CanvasItem) -> void:
	Things.rounded_box(canvas, Rect2(-46, -50, 92, 100), 8, PAPER)
	for spot in 4:
		var at := Vector2(-22 + 44 * (spot % 2), -24 + 48 * floorf(spot / 2.0))
		Things.outlined_polygon(canvas, _heart(at, 34), [RED, PINK, LILAC, PaintColours.ORANGE][spot])


static func _winter_gloves(canvas: CanvasItem) -> void:
	for side: float in [-1.0, 1.0]:
		Things.shape(canvas, Vector2(side * 13, 6), Vector2(8, 15), BLUE, side * -0.6)
		Things.rounded_box(canvas, Rect2(side * 36 - 17, -44, 34, 68), 16, BLUE)
		Things.rounded_box(canvas, Rect2(side * 36 - 21, 24, 42, 20), 7, PAPER)
		Things.outlined_polygon(canvas, Things.star_points(Vector2(side * 36, -14), 13, 6), PAPER)


static func _old_map(canvas: CanvasItem) -> void:
	Things.outlined_polygon(canvas, PackedVector2Array([Vector2(-52, -34), Vector2(-18, -44), Vector2(18, -34), Vector2(52, -44), Vector2(52, 36),
		Vector2(18, 46), Vector2(-18, 36), Vector2(-52, 46)]), STRAW)
	for fold: float in [-18.0, 18.0]:
		canvas.draw_line(Vector2(fold, -40), Vector2(fold, 42), STRAW.darkened(0.2), 4.0)
	var path := [Vector2(-40, 26), Vector2(-28, 10), Vector2(-10, 12), Vector2(4, 0), Vector2(14, -12)]
	for step in path.size() - 1:
		canvas.draw_line(path[step], (path[step] as Vector2).lerp(path[step + 1], 0.6), INK, 6.0, true)
	for way: Vector2 in [Vector2(10, 10), Vector2(10, -10)]:
		canvas.draw_line(Vector2(32, -20) - way, Vector2(32, -20) + way, RED, 9.0, true)
