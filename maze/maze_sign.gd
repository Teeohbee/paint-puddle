class_name MazeSign
extends Control
## The maze's name, and what's new about it, dropping in at the top and leaving once it's been read.

const SECONDS_TO_SHOW: float = 2.4
const SECONDS_TO_SHOW_A_TIP: float = 4.2

var title: String
var tip: String
var colour: Color


func _init(sign_title: String, sign_tip: String, sign_colour: Color) -> void:
	title = sign_title
	tip = sign_tip
	colour = sign_colour
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var font: Font = get_theme_default_font()
	var width: float = maxf(font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x,
		font.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x) + 110.0
	size = Vector2(width, 170.0 if tip != "" else 110.0)
	position = Vector2((1920.0 - width) / 2.0, -size.y - 20.0)
	var drop: Tween = create_tween()
	drop.tween_property(self, "position:y", 26.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	drop.tween_interval(SECONDS_TO_SHOW_A_TIP if tip != "" else SECONDS_TO_SHOW)
	drop.tween_property(self, "position:y", -size.y - 20.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	drop.tween_callback(queue_free)


func _draw() -> void:
	var card: StyleBoxFlat = StyleBoxFlat.new()
	card.bg_color = PaintColours.CREAM
	card.border_color = colour
	card.set_border_width_all(9)
	card.set_corner_radius_all(40)
	card.shadow_color = Color(0, 0, 0, 0.2)
	card.shadow_size = 10
	card.anti_aliasing = true
	draw_style_box(card, Rect2(Vector2.ZERO, size))
	draw_line_of_text(title, 76.0, 64, colour.darkened(0.25))
	if tip != "":
		draw_line_of_text(tip, 138.0, 46, PaintColours.INK)


func draw_line_of_text(text: String, baseline: float, font_size: int, text_colour: Color) -> void:
	var font: Font = get_theme_default_font()
	var width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, Vector2((size.x - width) / 2.0, baseline), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, text_colour)
