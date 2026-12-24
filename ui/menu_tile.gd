class_name MenuTile
extends Button
## A big friendly menu tile: a picture and a word on a paint-coloured card.
## It grows, glows and bounces when the D-pad lands on it. A locked tile
## shows a padlock and wobbles when picked, and never does anything else.
## A tile under construction is locked too, with builders' tape in place of the padlock.

signal chosen

const CORNER_RADIUS: int = 48

@export var word: String = ""
@export var icon_kind: String = "play"
@export var paint_colour: Color = PaintColours.BLUE
@export var is_locked: bool = false:
	set(new_is_locked):
		is_locked = new_is_locked
		queue_redraw()
## Locked tiles show a padlock, unless it's something not found yet in the book.
@export var shows_padlock: bool = true
## A place being rebuilt: locked (it wobbles and never opens), no padlock,
## and yellow "UNDER CONSTRUCTION" tape across the middle.
@export var is_under_construction: bool = false:
	set(new_is_under_construction):
		is_under_construction = new_is_under_construction
		if is_under_construction:
			is_locked = true
			shows_padlock = false
		queue_redraw()
## A full-colour picture in place of the icon, like "thing:dog" - see MenuIcons.draw_picture.
@export var picture: String = ""
## A smaller line under the word, like a friend's recipe in the book.
@export var subtitle: String = ""
## A "New!" sticker in the top left corner: this tile leads to something new (see WhatsNew).
@export var has_new_sticker: bool = false:
	set(new_has_new_sticker):
		has_new_sticker = new_has_new_sticker
		queue_redraw()
## A gold star in the top corner, for a part of the Book that's all found.
@export var has_gold_star: bool = false
## A little picture hanging off the top corner, like the hat won in a maze - see MenuIcons.draw_picture.
@export var badge: String = ""
## How big the icon is, as a share of the tile's shorter side. A thin tile,
## like a Book page tab, wants a bigger share or its arrow comes out tiny.
@export var icon_scale: float = 0.42
## How far down the tile the icon sits. A tile with no word can centre it.
@export var icon_height: float = 0.42
## The word's size, when a menu wants all its tiles to match. 0 picks a size
## that fits this tile alone.
@export var word_font_size: int = 0

var bounce_time: float = 0.0
var scale_tween: Tween
var stay_quiet_on_next_focus: bool = false


func _init() -> void:
	custom_minimum_size = Vector2(300, 300)
	focus_mode = Control.FOCUS_ALL
	flat = true
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _ready() -> void:
	pivot_offset = size / 2.0
	resized.connect(func(): pivot_offset = size / 2.0)
	focus_entered.connect(on_focus_entered)
	focus_exited.connect(on_focus_exited)
	pressed.connect(on_pressed)
	mouse_entered.connect(grab_focus)


func _process(delta: float) -> void:
	if has_focus():
		bounce_time += delta
		queue_redraw()
	elif picture.begins_with("friend:"):
		# Friends ripple even when the D-pad isn't on them
		queue_redraw()


## For the tile a screen starts on: no click sound just for arriving.
func grab_focus_quietly() -> void:
	stay_quiet_on_next_focus = true
	grab_focus()


func on_focus_entered() -> void:
	if not stay_quiet_on_next_focus:
		Sound.play("move")
	stay_quiet_on_next_focus = false
	bounce_time = 0.0
	tween_scale_to(Vector2(1.12, 1.12), 0.25)


func on_focus_exited() -> void:
	tween_scale_to(Vector2.ONE, 0.2)
	queue_redraw()


func on_pressed() -> void:
	if is_locked:
		Sound.play("locked", 0.0)
		var wobble: Tween = create_tween().set_ignore_time_scale(true)
		for swing in [0.12, -0.1, 0.07, -0.04, 0.0]:
			wobble.tween_property(self, "rotation", swing, 0.06)
		return
	Sound.play("pick", 0.0)
	scale = Vector2(1.25, 0.9)
	tween_scale_to(Vector2(1.12, 1.12), 0.3)
	chosen.emit()


func tween_scale_to(target_scale: Vector2, seconds: float) -> void:
	if scale_tween != null:
		scale_tween.kill()
	# Menus move at full speed even when the grown-ups have slowed the game down
	scale_tween = create_tween().set_ignore_time_scale(true)
	scale_tween.tween_property(self, "scale", target_scale, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var is_focused: bool = has_focus()
	var lift: float = -absf(sin(bounce_time * 4.0)) * 8.0 if is_focused else 0.0
	var card: Rect2 = Rect2(Vector2(0, lift), size)
	var card_colour: Color = paint_colour.lerp(Color(0.75, 0.75, 0.78), 0.55) if is_locked else paint_colour
	if is_focused:
		for glow_step in 4:
			var glow: StyleBoxFlat = rounded_box(Color(1, 1, 1, 0.12), CORNER_RADIUS + 8 + glow_step * 6)
			draw_style_box(glow, card.grow(10 + glow_step * 8))
	draw_style_box(rounded_box(Color(0, 0, 0, 0.18), CORNER_RADIUS), Rect2(card.position + Vector2(0, 12), card.size))
	draw_style_box(rounded_box(card_colour.darkened(0.25), CORNER_RADIUS), card)
	draw_style_box(rounded_box(card_colour, CORNER_RADIUS - 6), card.grow(-10))
	if is_focused:
		var outline: StyleBoxFlat = rounded_box(Color(0, 0, 0, 0), CORNER_RADIUS)
		outline.set_border_width_all(10)
		outline.border_color = Color.WHITE
		draw_style_box(outline, card)
	var icon_centre: Vector2 = card.position + Vector2(size.x / 2.0, size.y * icon_height)
	var icon_size: float = minf(size.x, size.y) * icon_scale
	if picture != "":
		MenuIcons.draw_picture(self, picture, icon_centre, icon_size * 1.4)
	else:
		MenuIcons.draw_icon(self, icon_kind, icon_centre + Vector2(0, 5), icon_size, Color(0, 0, 0, 0.15))
		MenuIcons.draw_icon(self, icon_kind, icon_centre, icon_size, Color.WHITE)
	if is_locked and shows_padlock:
		MenuIcons.draw_padlock(self, card.position + Vector2(size.x * 0.78, size.y * 0.2), size.x * 0.28, PaintColours.INK)
	if is_under_construction:
		draw_construction_tape(icon_centre)
	if has_gold_star:
		MenuIcons.draw_gold_star(self, card.position + Vector2(size.x * 0.93, size.y * 0.07), size.x * 0.32)
	if badge != "":
		MenuIcons.draw_picture(self, badge, card.position + Vector2(size.x * 0.86, size.y * 0.1), size.x * 0.46)
	if has_new_sticker:
		draw_new_sticker(card.position + Vector2(size.x * 0.12, size.y * 0.08))
	draw_word(card)


## A tilted magenta label hanging off the top left corner.
func draw_new_sticker(centre: Vector2) -> void:
	var font: Font = get_theme_default_font()
	var font_size: int = 40
	var text_size: Vector2 = font.get_string_size("New!", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var label: Rect2 = Rect2(-text_size / 2.0 - Vector2(18, 8), text_size + Vector2(36, 16))
	draw_set_transform(centre, -0.2)
	draw_style_box(rounded_box(Color(0, 0, 0, 0.2), 24), Rect2(label.position + Vector2(0, 5), label.size))
	var sticker: StyleBoxFlat = rounded_box(PaintColours.MAGENTA, 24)
	sticker.set_border_width_all(5)
	sticker.border_color = Color.WHITE
	draw_style_box(sticker, label)
	draw_string(font, Vector2(-text_size.x / 2.0, text_size.y * 0.32), "New!", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
	draw_set_transform(Vector2.ZERO)


func draw_word(card: Rect2) -> void:
	var font: Font = get_theme_default_font()
	var font_size: int = word_font_size if word_font_size > 0 else word_size_to_fit(size)
	var word_width: float = font.get_string_size(word, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size).x
	var word_height: float = 0.76 if subtitle != "" else 0.86
	var baseline: Vector2 = card.position + Vector2((size.x - word_width) / 2.0, size.y * word_height)
	draw_string_outline(font, baseline, word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 14, paint_colour.darkened(0.45))
	draw_string(font, baseline, word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
	if subtitle != "":
		var subtitle_size: int = int(font_size * 0.5)
		var subtitle_width: float = font.get_string_size(subtitle, HORIZONTAL_ALIGNMENT_CENTER, -1, subtitle_size).x
		draw_string(font, card.position + Vector2((size.x - subtitle_width) / 2.0, size.y * 0.9), subtitle,
			HORIZONTAL_ALIGNMENT_LEFT, -1, subtitle_size, paint_colour.darkened(0.55))


## Menu-sized tiles all share one size; only extra-big tiles (a close-up) grow it,
## and a long word shrinks to fit.
func word_size_to_fit(tile_size: Vector2) -> int:
	var font: Font = get_theme_default_font()
	var font_size: int = 48 if tile_size.y <= 400.0 else int(tile_size.y * 0.16)
	if tile_size.y < 160.0:
		font_size = 30
	while font_size > 24 and font.get_string_size(word, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size).x > tile_size.x - 36:
		font_size -= 2
	return font_size


## A strip of yellow builders' tape, tilted across the icon, with black
## stripes at each end and UNDER / CONSTRUCTION on two lines in the middle.
func draw_construction_tape(icon_centre: Vector2) -> void:
	var tape_size: Vector2 = Vector2(size.x * 1.1, size.y * 0.27)
	var tape: Rect2 = Rect2(-tape_size / 2.0, tape_size)
	draw_set_transform(icon_centre - Vector2(0, size.y * 0.04), -0.12, Vector2.ONE)
	draw_rect(Rect2(tape.position + Vector2(0, 6), tape.size), Color(0, 0, 0, 0.18))
	draw_rect(tape, PaintColours.YELLOW)
	# Two slanted stripes at each end, in the outer seventh of the tape
	var end_width: float = tape_size.x * 0.14
	var stripe_width: float = end_width / 4.0
	for end in [-1.0, 1.0]:
		for stripe_index in 2:
			var stripe_left: float = (tape.position.x + stripe_index * stripe_width * 2.0) if end < 0.0 \
				else (tape.end.x - end_width + stripe_index * stripe_width * 2.0)
			draw_colored_polygon(PackedVector2Array([
				Vector2(stripe_left, tape.end.y), Vector2(stripe_left + stripe_width, tape.position.y),
				Vector2(stripe_left + stripe_width * 2.0, tape.position.y), Vector2(stripe_left + stripe_width, tape.end.y),
			]), PaintColours.INK)
	draw_rect(tape, PaintColours.INK, false, 3.0)
	var font: Font = get_theme_default_font()
	var lines: Array[String] = ["UNDER", "CONSTRUCTION"]
	var words_room: float = tape_size.x - end_width * 2.0 - 12.0
	var font_size: int = int(tape_size.y * 0.4)
	while font_size > 10 and font.get_string_size(lines[1], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > words_room:
		font_size -= 1
	for line_index in lines.size():
		var line_width: float = font.get_string_size(lines[line_index], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var baseline_y: float = (line_index - 0.5) * font_size * 1.05 + font_size * 0.36
		draw_string(font, Vector2(-line_width / 2.0, baseline_y), lines[line_index], HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, PaintColours.INK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func rounded_box(colour: Color, corner_radius: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = colour
	box.set_corner_radius_all(corner_radius)
	box.anti_aliasing = true
	return box
