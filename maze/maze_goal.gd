class_name MazeGoal
extends Node2D
## What's waiting at the finish, glowing so it's easy to spot across the maze: a hat on a tree stump, or a
## rainbow flag when there's no hat to win.

const DRAWN_FOR_RADIUS: float = 57.0

var time: float = 0.0
var hat: String = ""
## The blob stands where the flag was, so only the glow is left.
var is_reached: bool = false


func _init(layout: MazeLayout, hat_to_win: String = "") -> void:
	hat = hat_to_win
	position = layout.centre_of(layout.grid.finish)
	# A little bigger than its cell in the big mazes, or it's hard to spot from the sofa
	scale = Vector2.ONE * maxf(layout.blob_radius() / DRAWN_FOR_RADIUS, 0.55)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	draw_glow()
	if is_reached:
		return
	if hat == "":
		draw_flag()
	else:
		draw_hat_on_a_stump()


func draw_hat_on_a_stump() -> void:
	draw_rect(Rect2(-27, 20, 54, 28), PaintColours.INK)
	draw_rect(Rect2(-24, 20, 48, 25), Hats.LEATHER.darkened(0.15))
	Hats.shape(self, Hats.oval(Vector2(0, 20), 27, 10), Hats.LEATHER.lightened(0.35))
	var float_up: float = 5.0 * sin(time * 3.0)
	Hats.draw_alone(self, hat, Vector2(0, -15 - float_up), 70.0)


func draw_glow() -> void:
	for ray in 10:
		var angle: float = TAU * ray / 10.0 + time * 0.3
		var length: float = 74.0 + 8.0 * sin(time * 3.0 + ray * 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2.ZERO, Vector2.from_angle(angle - 0.14) * length, Vector2.from_angle(angle + 0.14) * length,
		]), Color(1.0, 0.95, 0.55, 0.5))
	draw_circle(Vector2.ZERO, 54.0 + 3.0 * sin(time * 3.0), Color(1.0, 0.96, 0.65, 0.75), true, -1.0, true)


func draw_flag() -> void:
	var foot: Vector2 = Vector2(-24, 44)
	draw_line(foot, foot + Vector2(0, -104), PaintColours.INK, 11.0, true)
	draw_line(foot, foot + Vector2(0, -104), Color.WHITE, 5.0, true)
	var stripe_height: float = 9.0
	for stripe in PaintColours.RAINBOW.size():
		var top: PackedVector2Array = PackedVector2Array()
		var bottom: PackedVector2Array = PackedVector2Array()
		for step in 9:
			var along: float = step / 8.0
			var wave: float = sin(time * 5.0 - along * 4.0) * 7.0 * along
			var at: Vector2 = foot + Vector2(5.0 + along * 66.0, -102.0 + stripe * stripe_height + wave)
			top.append(at)
			bottom.append(at + Vector2(0, stripe_height + 0.5))
		bottom.reverse()
		draw_colored_polygon(top + bottom, PaintColours.RAINBOW[stripe])
