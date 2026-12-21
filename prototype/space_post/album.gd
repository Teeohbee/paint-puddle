extends Control

const SpacePost := preload("space_post.gd")
const PlanetAtlas := preload("planet_atlas.gd")
const Paper := preload("paper.gd")

const TOGGLE := &"space_post_album"
const PAGE := Rect2(210, 110, 1500, 800)
const STAMP_SIZE := Vector2(400, 480)
const STAMP_GAP := 50.0

var sim: SpacePost
var atlas: PlanetAtlas
var font: Font
var page := 0


func _init(space_post: SpacePost, planet_atlas: PlanetAtlas, album_font: Font) -> void:
	sim = space_post
	atlas = planet_atlas
	font = album_font
	visible = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if InputMap.has_action(TOGGLE):
		return
	InputMap.add_action(TOGGLE)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_TAB
	InputMap.action_add_event(TOGGLE, key)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_Y
	button.device = -1
	InputMap.action_add_event(TOGGLE, button)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(TOGGLE) or (visible and event.is_action_pressed("ui_cancel")):
		visible = not visible
		Sound.play("pop")
		get_viewport().set_input_as_handled()
	elif visible:
		var step := int(event.is_action_pressed("ui_right")) - int(event.is_action_pressed("ui_left"))
		if step != 0:
			page = wrapi(page + step, 0, SpacePost.WORLDS.size())
			Sound.play("move")
			queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.04, 0.05, 0.13, 0.88))
	Paper.draw_card(self, PAGE, PaintColours.CREAM, 60)
	var world: Dictionary = SpacePost.WORLDS[page]
	Paper.draw_centred(self, font, world["name"], Vector2(960, PAGE.position.y + 84), 72)
	var left := 960.0 - STAMP_SIZE.x * 1.5 - STAMP_GAP
	var slot := 0
	for i in SpacePost.PARCELS.size():
		if SpacePost.PARCELS[i]["to"] != world["name"]:
			continue
		var rect := Rect2(Vector2(left + (STAMP_SIZE.x + STAMP_GAP) * slot, PAGE.position.y + 160), STAMP_SIZE)
		if sim.stamps.has(i):
			_draw_stamp(rect, i)
		else:
			_draw_space(rect)
		slot += 1
	for side in [-1.0, 1.0]:
		_draw_arrow(Vector2(960 + side * (PAGE.size.x * 0.5 + 90), PAGE.get_center().y), side)
	for dot in SpacePost.WORLDS.size():
		var centre := Vector2(960 + (dot - (SpacePost.WORLDS.size() - 1) * 0.5) * 40, PAGE.end.y - 70)
		draw_circle(centre, 13 if dot == page else 9, PaintColours.ORANGE if dot == page else Color(PaintColours.INK, 0.2), true, -1.0, true)
	var button := Vector2(880, 985)
	draw_circle(button, 30, PaintColours.YELLOW, true, -1.0, true)
	Paper.draw_centred(self, font, "Y", button, 38)
	draw_string(font, button + Vector2(48, 15), "Close", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color.WHITE)


func _draw_arrow(centre: Vector2, side: float) -> void:
	draw_circle(centre, 56, PaintColours.ORANGE, true, -1.0, true)
	draw_colored_polygon(PackedVector2Array([centre + Vector2(side * 28, 0), centre + Vector2(-side * 16, -28), centre + Vector2(-side * 16, 28)]), Color.WHITE)


func _draw_space(rect: Rect2) -> void:
	var space := StyleBoxFlat.new()
	space.bg_color = Color(PaintColours.INK, 0.05)
	space.border_color = Color(PaintColours.INK, 0.18)
	space.set_border_width_all(5)
	space.set_corner_radius_all(20)
	space.anti_aliasing = true
	draw_style_box(space, rect)
	Paper.draw_centred(self, font, "?", rect.get_center(), 130, Color(PaintColours.INK, 0.2))


func _draw_stamp(rect: Rect2, index: int) -> void:
	var parcel: Dictionary = SpacePost.PARCELS[index]
	draw_rect(rect, Color.WHITE)
	var holes := Vector2i(16, 20)
	for x in holes.x + 1:
		for y in [rect.position.y, rect.end.y]:
			draw_circle(Vector2(rect.position.x + rect.size.x * x / holes.x, y), 8, PaintColours.CREAM, true, -1.0, true)
	for y in holes.y + 1:
		for x in [rect.position.x, rect.end.x]:
			draw_circle(Vector2(x, rect.position.y + rect.size.y * y / holes.y), 8, PaintColours.CREAM, true, -1.0, true)
	var frame := rect.grow(-26)
	draw_rect(frame, PaintColours.RAINBOW[index % PaintColours.RAINBOW.size()].lerp(PaintColours.INK, 0.55))
	Paper.draw_centred(self, font, "SPACE POST", Vector2(frame.get_center().x, frame.position.y + 42), 34, Color.WHITE)
	atlas.draw_planet(self, page, frame.get_center() - Vector2(0, 8), 82)
	var contents: String = parcel["contents"]
	Paper.draw_centred(self, font, contents, Vector2(frame.get_center().x, frame.end.y - 44),
		Paper.fitting_size(font, contents, frame.size.x - 30, 38, 26), Color.WHITE)
	var mark := frame.end - Vector2(52, 118)
	var postmark := Color(1, 1, 1, 0.55)
	draw_arc(mark, 40, 0.0, TAU, 48, postmark, 4.0, true)
	for line in 3:
		var from := mark + Vector2(-26, line * 14 - 14)
		draw_line(from, from + Vector2(52, 0), postmark, 3.0, true)
