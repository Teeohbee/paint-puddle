extends Control

const SpacePost := preload("space_post.gd")
const PlanetAtlas := preload("planet_atlas.gd")
const Paper := preload("paper.gd")

const BANNER := Rect2(330, 14, 1260, 124)
const BANNER_TEXT_LEFT := 128.0
const HINT := Rect2(24, 14, 520, 176)
const ALBUM_PILL := Rect2(24, 722, 360, 76)
const MAP := Rect2(24, 814, 360, 242)
const CARD_WIDTH := 600.0
const CARD_TOP := 160.0
const CARD_PADDING := 34.0
const CARD_HEADER := 124.0
const FACT_SIZE := 30
const FACT_SPACING := 42.0
const MESSAGE_CENTRE := Vector2(960, 1000)

var sim: SpacePost
var atlas: PlanetAtlas
var font: Font
var hint: ControlsHint
var flash := 0.0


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
	add_child(hint)


func celebrate() -> void:
	flash = 1.0


func fixed_panels() -> Array[Rect2]:
	return [BANNER, HINT, ALBUM_PILL, MAP]


func panels() -> Array[Rect2]:
	var all := fixed_panels()
	if sim.shown_world() >= 0:
		all.append(card_rect(sim.shown_world()))
	return all


func riddle_font_size(text: String) -> int:
	return Paper.fitting_size(font, text, BANNER.size.x - BANNER_TEXT_LEFT - 28.0, 44, 32)


func card_rect(world: int) -> Rect2:
	var prose: String = SpacePost.WORLDS[world]["prose"]
	var facts: Array = SpacePost.WORLDS[world]["facts"]
	var prose_height := font.get_multiline_string_size(prose, HORIZONTAL_ALIGNMENT_LEFT, CARD_WIDTH - CARD_PADDING * 2.0, FACT_SIZE).y
	var height := CARD_HEADER + FACT_SPACING * facts.size() + prose_height + CARD_PADDING * 1.5
	return Rect2(1920.0 - 24.0 - CARD_WIDTH, CARD_TOP, CARD_WIDTH, height)


func _process(delta: float) -> void:
	flash = move_toward(flash, 0.0, delta * 1.5)
	hint.caption = "Deliver with A, or fly away" if sim.orbit >= 0 else "Hold A to zoom"
	queue_redraw()


func _draw() -> void:
	_draw_banner()
	if sim.shown_world() >= 0:
		_draw_world_card(sim.shown_world())
	_draw_album_pill()
	_draw_map()
	if sim.message_t > 0.0:
		_draw_message()


func _draw_banner() -> void:
	Paper.draw_card(self, BANNER, Color.WHITE.lerp(PaintColours.YELLOW, flash * 0.6))
	Paper.draw_parcel(self, BANNER.position + Vector2(70, 64), 74.0)
	var left := BANNER.position + Vector2(BANNER_TEXT_LEFT, 0)
	if sim.riddle < 0:
		draw_string(font, left + Vector2(0, 78), "All parcels delivered!", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, PaintColours.INK)
		return
	var parcel: Dictionary = SpacePost.PARCELS[sim.riddle]
	draw_string(font, left + Vector2(0, 46), parcel["contents"], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, PaintColours.RED.darkened(0.2))
	draw_string(font, left + Vector2(0, 98), parcel["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, riddle_font_size(parcel["text"]), PaintColours.INK)


func _draw_world_card(world: int) -> void:
	var w: Dictionary = SpacePost.WORLDS[world]
	var rect := card_rect(world)
	Paper.draw_card(self, rect, PaintColours.CREAM)
	atlas.draw_planet(self, world, rect.position + Vector2(84, 66), 34.0)
	draw_string(font, rect.position + Vector2(162, 84), w["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 52, PaintColours.INK)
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


func _draw_album_pill() -> void:
	Paper.draw_card(self, ALBUM_PILL, PaintColours.CREAM, 38)
	var button := ALBUM_PILL.position + Vector2(42, 38)
	draw_circle(button, 25, PaintColours.YELLOW, true, -1.0, true)
	Paper.draw_centred(self, font, "Y", button, 32)
	draw_string(font, ALBUM_PILL.position + Vector2(82, 50), "Stamps", HORIZONTAL_ALIGNMENT_LEFT, -1, 32, PaintColours.INK)
	draw_string(font, ALBUM_PILL.position + Vector2(0, 50), "%d/%d" % [sim.stamps.size(), SpacePost.PARCELS.size()],
		HORIZONTAL_ALIGNMENT_RIGHT, ALBUM_PILL.size.x - 26, 32, PaintColours.INK)


func _draw_map() -> void:
	Paper.draw_card(self, MAP, Color(0.1, 0.12, 0.25, 0.9), 36)
	var inner := MAP.grow(-10)
	var shrink := inner.size / SpacePost.WORLD_SIZE
	var sun := inner.position + SpacePost.SUN * shrink
	for world: Dictionary in SpacePost.WORLDS:
		var radii := shrink * SpacePost.orbit_radii(world)
		var points := PackedVector2Array()
		for segment in 65:
			points.append(sun + Vector2.from_angle(TAU * segment / 64.0) * radii)
		draw_polyline(points, Color(1, 1, 1, 0.22), 1.0, true)
	draw_circle(sun, 6.0, PaintColours.YELLOW, true, -1.0, true)
	for i in SpacePost.WORLDS.size():
		draw_circle(inner.position + sim.positions[i] * shrink, maxf(3.5, SpacePost.WORLDS[i]["r"] * 0.08), SpacePost.WORLDS[i]["col"], true, -1.0, true)
	var ship := inner.position + sim.ship_pos * shrink
	draw_circle(ship, 8.0, PaintColours.INK, true, -1.0, true)
	draw_circle(ship, 6.0, Color.WHITE, true, -1.0, true)


func _draw_message() -> void:
	var width := font.get_string_size(sim.message, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
	var pill := Rect2(MESSAGE_CENTRE - Vector2(width * 0.5 + 40, 40), Vector2(width + 80, 80))
	Paper.draw_card(self, pill, Color.WHITE, 40)
	Paper.draw_centred(self, font, sim.message, MESSAGE_CENTRE, 40)
