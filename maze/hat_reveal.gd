class_name HatReveal
extends Control
## The big moment when he wins a hat: the blob up close, sunrays turning behind, and the hat dropping onto
## its head. In the biggest mazes the blob on the grass is far too small to show it off.

const BLOB_SCALE: float = 3.6
const SECONDS_TO_POP_IN: float = 0.35
const SECONDS_TO_DROP: float = 0.45
const SECONDS_TO_LAND: float = SECONDS_TO_POP_IN + SECONDS_TO_DROP
const MIDDLE: Vector2 = Vector2(960, 560)
const RAYS: int = 14

var hat: String
var look: PaintBlobLook = PaintBlobLook.new()
## Draws the falling hat and the words, in front of the blob.
var front: Node2D = Node2D.new()
var age: float = 0.0
var has_landed: bool = false


func _init(won_hat: String, colour: Color) -> void:
	hat = won_hat
	look.paint_colour = colour
	look.stretch_follows_look = false
	look.position = MIDDLE
	look.scale = Vector2.ZERO
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	add_child(look)
	add_child(front)
	front.draw.connect(draw_front)
	Sound.play("jump", 0.0)
	create_tween().tween_property(look, "scale", Vector2.ONE * BLOB_SCALE, SECONDS_TO_POP_IN) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	age += delta
	look.look_direction = Vector2.UP if not has_landed else look.look_direction.lerp(Vector2(0, 0.3), minf(delta * 5.0, 1.0))
	if not has_landed and age >= SECONDS_TO_LAND:
		land()
	queue_redraw()
	front.queue_redraw()


func land() -> void:
	has_landed = true
	look.hat = hat
	look.squash_stretch.kick(Vector2(-14, 14))
	Sound.play("pop", 0.0, 0.7)
	Sound.play("chime", 0.0)
	add_child(Confetti.new())


func _draw() -> void:
	var shown: float = clampf(age / SECONDS_TO_POP_IN, 0.01, 1.0)
	draw_rect(Rect2(Vector2.ZERO, MazeLayout.SCREEN), Color(PaintColours.INK, 0.45 * shown))
	for ray in RAYS:
		var angle: float = TAU * ray / RAYS + age * 0.25
		draw_colored_polygon(PackedVector2Array([MIDDLE, MIDDLE + Vector2.from_angle(angle - 0.12) * 620.0 * shown,
			MIDDLE + Vector2.from_angle(angle + 0.12) * 620.0 * shown]), Color(1.0, 0.93, 0.5, 0.3))
	draw_circle(MIDDLE, 290.0 * shown, Color(1.0, 0.95, 0.65, 0.9), true, -1.0, true)


func draw_front() -> void:
	if has_landed:
		draw_words()
	elif age > SECONDS_TO_POP_IN:
		var falling: float = (age - SECONDS_TO_POP_IN) / SECONDS_TO_DROP
		var above: float = lerpf(-700.0, 0.0, falling * falling)
		Hats.draw(front, hat, MIDDLE + Vector2(0, above), BLOB_SCALE, sin(falling * 9.0) * 0.2 * (1.0 - falling))


func draw_words() -> void:
	var font: Font = get_theme_default_font()
	var words: String = "You won the %s!" % hat
	var font_size: int = 96
	var width: float = font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var at: Vector2 = Vector2(960.0 - width / 2.0, 990.0)
	front.draw_string_outline(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 30, Color.WHITE)
	front.draw_string(font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, PaintColours.PURPLE)
