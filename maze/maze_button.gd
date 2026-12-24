class_name MazeButton
extends Node2D
## A big round button in the grass. Driving over it presses it down for good and opens its gate.

var index: int
var radius: float
var is_pressed: bool = false
var time: float = 0.0
## 1 is popped up, 0 is pushed in.
var height: float = 1.0:
	set(new_height):
		height = new_height
		queue_redraw()


func _init(button_index: int, layout: MazeLayout) -> void:
	index = button_index
	radius = layout.cell_size * 0.27
	position = layout.centre_of(layout.grid.gates[index].button)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func press() -> void:
	is_pressed = true
	# Only the pulse needs drawing every frame, and that's over
	set_process(false)
	Sound.play("click", 0.0)
	create_tween().tween_property(self, "height", 0.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var colour: Color = MazeShapes.colour_of(index)
	if not is_pressed:
		var pulse: float = fmod(time, 1.4) / 1.4
		draw_circle(Vector2.ZERO, radius * (1.0 + pulse * 0.45), Color(1, 1, 1, 0.55 * (1.0 - pulse)), true, -1.0, true)
	draw_circle(Vector2(0, radius * 0.08), radius * 1.08, PaintColours.INK, true, -1.0, true)
	draw_circle(Vector2(0, radius * 0.08), radius * 0.98, Color(0.93, 0.9, 0.84), true, -1.0, true)
	var lift: Vector2 = Vector2(0, -radius * 0.26 * height)
	draw_circle(Vector2.ZERO, radius * 0.78, colour.darkened(0.35), true, -1.0, true)
	draw_circle(lift, radius * 0.78, colour if not is_pressed else colour.lerp(Color.WHITE, 0.25), true, -1.0, true)
	MazeShapes.draw(self, index, lift, radius * 0.42)
