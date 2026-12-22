extends Control

const SpacePost := preload("space_post.gd")
const PlanetAtlas := preload("planet_atlas.gd")
const Paper := preload("paper.gd")
const StampArt := preload("stamp_art.gd")

const BANNER := Rect2(330, 14, 1260, 124)
const BANNER_TEXT_LEFT := 128.0
const HINT := Rect2(24, 14, 520, 176)
const MAP := Rect2(24, 814, 360, 242)
const CARD_WIDTH := 600.0
const CARD_TOP := 160.0
const CARD_PADDING := 34.0
const CARD_HEADER := 124.0
const FACT_SIZE := 30
const FACT_SPACING := 42.0
const MESSAGE_CENTRE := Vector2(960, 1000)
const DELIVER_PROMPT := Rect2(760, 940, 400, 116)
const STAMP_CARD := Rect2(560, 800, 700, 256)
const STAMP_SECONDS := 4.5
const STAMP_POP := 0.35

var sim: SpacePost
var atlas: PlanetAtlas
var font: Font
var hint: ControlsHint
var flash := 0.0
var stamp := -1
var stamp_t := 0.0


func _init(space_post: SpacePost, planet_atlas: PlanetAtlas, hud_font: Font) -> void:
	sim = space_post
	atlas = planet_atlas
	font = hud_font


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint = ControlsHint.new()
	hint.shows_jump = false
	hint.shows_act_button = true
	hint.shows_stick = true
	add_child(hint)


func celebrate() -> void:
	flash = 1.0


func show_stamp(parcel: int) -> void:
	stamp = parcel
	stamp_t = STAMP_SECONDS


func stamp_shown() -> int:
	return stamp if stamp_t > 0.0 else -1


func card_world() -> int:
	return sim.orbit


func name_plate_world() -> int:
	return sim.passing_world()


func shows_deliver_prompt() -> bool:
	return sim.orbit >= 0 and stamp_shown() < 0 and sim.message_t <= 0.0


func errand(parcel: int) -> String:
	return "Deliver the %s" % (SpacePost.PARCELS[parcel]["contents"] as String).to_lower()


func riddle_font_size(text: String) -> int:
	return Paper.fitting_size(font, text, BANNER.size.x - BANNER_TEXT_LEFT - 28.0, 44, 32)


func card_rect(world: int) -> Rect2:
	var prose: String = SpacePost.WORLDS[world]["prose"]
	var facts: Array = SpacePost.WORLDS[world]["facts"]
	var prose_height := font.get_multiline_string_size(prose, HORIZONTAL_ALIGNMENT_LEFT, CARD_WIDTH - CARD_PADDING * 2.0, FACT_SIZE).y
	var height := CARD_HEADER + FACT_SPACING * facts.size() + prose_height + CARD_PADDING * 1.5
	return Rect2(1920.0 - 24.0 - CARD_WIDTH, CARD_TOP, CARD_WIDTH, height)


func _process(delta: float) -> void:
	stamp_t = maxf(stamp_t - delta, 0.0)
	flash = move_toward(flash, 0.0, delta * 1.5)
	hint.caption = "Fly away with the stick" if sim.orbit >= 0 else "Hold A to zoom"
	queue_redraw()


func _draw() -> void:
	_draw_banner()
	if card_world() >= 0:
		_draw_world_card(card_world())
	elif name_plate_world() >= 0:
		_draw_world_heading(name_plate_world(), Rect2(card_rect(name_plate_world()).position, Vector2(CARD_WIDTH, CARD_HEADER)))
	_draw_map()
	if stamp_shown() >= 0:
		_draw_stamp_card()
	elif sim.message_t > 0.0:
		_draw_message()
	elif shows_deliver_prompt():
		_draw_deliver_prompt()


func _draw_banner() -> void:
	Paper.draw_card(self, BANNER, Color.WHITE.lerp(PaintColours.YELLOW, flash * 0.6))
	Paper.draw_parcel(self, BANNER.position + Vector2(70, 64), 74.0)
	var left := BANNER.position + Vector2(BANNER_TEXT_LEFT, 0)
	var parcel: Dictionary = SpacePost.PARCELS[sim.riddle]
	draw_string(font, left + Vector2(0, 46), errand(sim.riddle), HORIZONTAL_ALIGNMENT_LEFT, -1, 36, PaintColours.RED.darkened(0.2))
	draw_string(font, left + Vector2(0, 98), parcel["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, riddle_font_size(parcel["text"]), PaintColours.INK)


func _draw_world_card(world: int) -> void:
	var w: Dictionary = SpacePost.WORLDS[world]
	var rect := card_rect(world)
	_draw_world_heading(world, rect)
	var x := rect.position.x + CARD_PADDING
	var y := rect.position.y + CARD_HEADER + 30.0
	for fact: String in w["facts"]:
		var parts := fact.split(": ")
		var label := parts[0] + ": "
		draw_string(font, Vector2(x, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, FACT_SIZE, Paper.FADED)
		var indent := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, FACT_SIZE).x
		draw_string(font, Vector2(x + indent, y), parts[1], HORIZONTAL_ALIGNMENT_LEFT, -1, FACT_SIZE, PaintColours.INK)
		y += FACT_SPACING
	draw_multiline_string(font, Vector2(x, y + 16.0), w["prose"], HORIZONTAL_ALIGNMENT_LEFT, CARD_WIDTH - CARD_PADDING * 2.0,
		FACT_SIZE, -1, PaintColours.INK)


func _draw_world_heading(world: int, card: Rect2) -> void:
	Paper.draw_card(self, card, PaintColours.CREAM)
	atlas.draw_planet(self, world, card.position + Vector2(84, 66), 34.0)
	draw_string(font, card.position + Vector2(162, 84), SpacePost.WORLDS[world]["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 52, PaintColours.INK)


func _draw_deliver_prompt() -> void:
	Paper.draw_card(self, DELIVER_PROMPT, Color.WHITE, 58)
	var button := DELIVER_PROMPT.position + Vector2(66, 58)
	draw_circle(button, 42.0, PaintColours.GREEN, true, -1.0, true)
	var letter_width := font.get_string_size("A", HORIZONTAL_ALIGNMENT_LEFT, -1, 56).x
	draw_string(font, button + Vector2(-letter_width * 0.5, 20), "A", HORIZONTAL_ALIGNMENT_LEFT, -1, 56, Color.WHITE)
	draw_string(font, DELIVER_PROMPT.position + Vector2(130, 78), "Deliver", HORIZONTAL_ALIGNMENT_LEFT, -1, 60, PaintColours.INK)


func _draw_map() -> void:
	Paper.draw_card(self, MAP, Color(0.1, 0.12, 0.25, 0.9), 36)
	var inner := MAP.grow(-10)
	var shrink := inner.size / SpacePost.WORLD_SIZE
	var sun := inner.position + SpacePost.SUN * shrink
	for world in SpacePost.WORLDS.size():
		var points := PackedVector2Array()
		for segment in 65:
			points.append(inner.position + SpacePost.point_on_orbit(world, TAU * segment / 64.0) * shrink)
		draw_polyline(points, Color(1, 1, 1, 0.22), 1.0, true)
	draw_circle(sun, 6.0, PaintColours.YELLOW, true, -1.0, true)
	for i in SpacePost.WORLDS.size():
		draw_circle(inner.position + sim.positions[i] * shrink, maxf(3.5, SpacePost.WORLDS[i]["r"] * 0.08), SpacePost.WORLDS[i]["col"], true, -1.0, true)
	var ship := inner.position + sim.ship_pos * shrink
	draw_circle(ship, 8.0, PaintColours.INK, true, -1.0, true)
	draw_circle(ship, 6.0, Color.WHITE, true, -1.0, true)


func _draw_stamp_card() -> void:
	var pop := minf((STAMP_SECONDS - stamp_t) / STAMP_POP, stamp_t / STAMP_POP)
	var grown: float = Tween.interpolate_value(0.0, 1.0, clampf(pop, 0.0, 1.0), 1.0, Tween.TRANS_BACK, Tween.EASE_OUT)
	var middle := STAMP_CARD.get_center()
	var popped := Transform2D(0.0, Vector2.ONE * maxf(grown, 0.01), 0.0, middle)
	draw_set_transform_matrix(popped)
	var card := Rect2(STAMP_CARD.position - middle, STAMP_CARD.size)
	Paper.draw_card(self, card, PaintColours.CREAM)
	StampArt.draw(self, stamp, card.position + Vector2(130, 128), 216.0, popped)
	var left := card.position + Vector2(256, 0)
	var collected := GameSettings.found_in(SpacePost.STAMPS).size()
	var total := SpacePost.PARCELS.size()
	draw_string(font, left + Vector2(0, 86), "New stamp!", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, PaintColours.RED.darkened(0.2))
	draw_string(font, left + Vector2(0, 142), SpacePost.PARCELS[stamp]["contents"], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, PaintColours.INK)
	var progress := "You have all %d!" % total if collected == total else "%d of %d in your Book" % [collected, total]
	draw_string(font, left + Vector2(0, 200), progress, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Paper.FADED)
	draw_set_transform(Vector2.ZERO)


func message_rect(text: String) -> Rect2:
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
	return Rect2(MESSAGE_CENTRE - Vector2(width * 0.5 + 40, 40), Vector2(width + 80, 80))


func _draw_message() -> void:
	var pill := message_rect(sim.message)
	Paper.draw_card(self, pill, Color.WHITE, 40)
	draw_string(font, pill.position + Vector2(40, 54), sim.message, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, PaintColours.INK)
