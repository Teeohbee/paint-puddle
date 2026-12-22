class_name ControlsHint
extends Control
## A soft reminder of the controls in the top corner: the D-pad (or stick) to move and,
## in the hills, the A button to jump. Each part lights up while it's
## pressed, so it shows which thumb does what.

const CARD_SIZE: Vector2 = Vector2(300, 120)
const DPAD_ONLY_CARD_SIZE: Vector2 = Vector2(172, 120)
const DPAD_CENTRE: Vector2 = Vector2(86, 60)
const BUTTON_CENTRE: Vector2 = Vector2(220, 60)
const ARM_LENGTH: float = 40.0
const ARM_WIDTH: float = 34.0
const BUTTON_RADIUS: float = 36.0
const RESTING_COLOUR: Color = Color(1, 1, 1, 0.85)
const ARROW_COLOUR: Color = Color(PaintColours.INK, 0.45)
const FADE_SPEED: float = 3.0
const STICK_BASE_RADIUS: float = 46.0
const STICK_KNOB_RADIUS: float = 29.0
const STICK_TRAVEL: float = 22.0
const STICK_SPEED: float = 18.0

## Set before adding: false shows all four arrows and no jump button.
var shows_jump: bool = true
## With shows_jump off: all four arrows and the A button, for places where A does something else.
var shows_act_button: bool = false
## Set before adding: a stick in place of the D-pad, for places where how far you push matters.
var shows_stick: bool = false
## False for places where left does nothing (the clock only winds on): no
## left arrow, and the left arm never lights. Can change while showing.
var shows_left: bool = true:
	set(new_shows_left):
		shows_left = new_shows_left
		if not shows_left:
			actions.erase("left")
			glow.erase("left")
		elif not actions.is_empty():
			actions["left"] = "move_left"
			glow["left"] = 0.0
		queue_redraw()
## A short line under the card, for controls that need words
## ("Tap: 1 minute · Hold: 5 minutes"). Empty for none.
var caption: String = "":
	set(new_caption):
		caption = new_caption
		queue_redraw()
## How lit each part is, from 0 (resting) to 1 (pressed).
var glow: Dictionary = {}
var actions: Dictionary = {}
## Where the drawn stick is, from the middle (zero) to pushed all the way (length 1).
var stick_push: Vector2 = Vector2.ZERO


func _ready() -> void:
	position = Vector2(24, 14)
	size = CARD_SIZE if (shows_jump or shows_act_button) else DPAD_ONLY_CARD_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not shows_stick:
		actions = {"left": "move_left", "right": "move_right"}
		if not shows_jump:
			actions["up"] = "move_up"
			actions["down"] = "move_down"
	if shows_jump or shows_act_button:
		actions["jump"] = "act"
	if not shows_left:
		actions.erase("left")
	for part in actions:
		glow[part] = 0.0


func _process(delta: float) -> void:
	for part in glow:
		if Input.is_action_pressed(actions[part]):
			glow[part] = 1.0
		else:
			glow[part] = move_toward(glow[part], 0.0, FADE_SPEED * delta)
	if shows_stick:
		var pushed: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		stick_push = stick_push.lerp(pushed, 1.0 - exp(-STICK_SPEED * delta))
	queue_redraw()


func _draw() -> void:
	var card: StyleBoxFlat = StyleBoxFlat.new()
	card.bg_color = Color(1, 1, 1, 0.3)
	card.set_corner_radius_all(44)
	card.anti_aliasing = true
	draw_style_box(card, Rect2(Vector2.ZERO, size))
	if shows_stick:
		draw_stick()
	else:
		draw_dpad()
	if glow.has("jump"):
		draw_jump_button()
	if caption != "":
		draw_caption()


func draw_dpad() -> void:
	var arms: Dictionary = {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}
	# One shape for the whole cross, so see-through pieces don't overlap
	var half_width: float = ARM_WIDTH / 2.0
	var reach: float = half_width + ARM_LENGTH
	var w: float = half_width
	var cross: PackedVector2Array = PackedVector2Array()
	for point in [Vector2(-w, -reach), Vector2(w, -reach), Vector2(w, -w), Vector2(reach, -w), Vector2(reach, w), Vector2(w, w),
			Vector2(w, reach), Vector2(-w, reach), Vector2(-w, w), Vector2(-reach, w), Vector2(-reach, -w), Vector2(-w, -w)]:
		cross.append(DPAD_CENTRE + point)
	draw_colored_polygon(cross, RESTING_COLOUR)
	for arm in arms:
		var direction: Vector2 = arms[arm]
		var lit: float = glow.get(arm, 0.0)
		var arm_centre: Vector2 = DPAD_CENTRE + direction * (half_width + ARM_LENGTH / 2.0)
		var arm_size: Vector2 = Vector2(ARM_LENGTH, ARM_WIDTH) if direction.y == 0.0 else Vector2(ARM_WIDTH, ARM_LENGTH)
		if lit > 0.0:
			draw_rect(Rect2(arm_centre - arm_size / 2.0, arm_size), Color(PaintColours.YELLOW, lit))
		if not glow.has(arm):
			continue
		var tip: Vector2 = arm_centre + direction * (8.0 + lit * 3.0)
		var side: Vector2 = direction.orthogonal() * 10.0
		var back: Vector2 = tip - direction * 14.0
		draw_colored_polygon(PackedVector2Array([tip, back + side, back - side]), ARROW_COLOUR.lerp(PaintColours.INK, lit))


func draw_stick() -> void:
	draw_circle(DPAD_CENTRE, STICK_BASE_RADIUS, Color(PaintColours.INK, 0.35), true, -1.0, true)
	draw_circle(DPAD_CENTRE, STICK_BASE_RADIUS, RESTING_COLOUR, false, 5.0, true)
	var knob: Vector2 = DPAD_CENTRE + stick_push * STICK_TRAVEL
	var knob_colour: Color = Color(RESTING_COLOUR, 1.0).lerp(PaintColours.YELLOW, stick_push.length())
	draw_circle(knob, STICK_KNOB_RADIUS, knob_colour, true, -1.0, true)
	draw_circle(knob, STICK_KNOB_RADIUS * 0.62, ARROW_COLOUR, false, 4.0, true)


func draw_jump_button() -> void:
	var lit: float = glow["jump"]
	var radius: float = BUTTON_RADIUS * (1.0 + lit * 0.12)
	draw_circle(BUTTON_CENTRE, radius, RESTING_COLOUR.lerp(PaintColours.GREEN, lit))
	var letter_colour: Color = ARROW_COLOUR.lerp(Color.WHITE, lit)
	var font: Font = get_theme_default_font()
	var font_size: int = int(radius * 1.3)
	var letter_size: Vector2 = font.get_string_size("A", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_string(font, BUTTON_CENTRE + Vector2(-letter_size.x / 2.0, font_size * 0.36), "A", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, letter_colour)


func draw_caption() -> void:
	var font: Font = get_theme_default_font()
	var caption_size: int = 28
	var width: float = font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size).x
	var pill: StyleBoxFlat = StyleBoxFlat.new()
	pill.bg_color = Color(1, 1, 1, 0.6)
	pill.set_corner_radius_all(22)
	pill.anti_aliasing = true
	draw_style_box(pill, Rect2(Vector2(0, size.y + 10), Vector2(width + 36, 46)))
	draw_string(font, Vector2(18, size.y + 10 + 33), caption, HORIZONTAL_ALIGNMENT_LEFT, -1, caption_size, PaintColours.INK)
