class_name MazeGoal
extends Node2D
## What's waiting at the finish: a rainbow flag on a sunny patch, glowing so it's easy to spot across the maze.

const DRAWN_FOR_RADIUS: float = 57.0

var time: float = 0.0


func _init(layout: MazeLayout) -> void:
	position = layout.centre_of(layout.grid.finish)
	# A little bigger than its cell in the big mazes, or it's hard to spot from the sofa
	scale = Vector2.ONE * maxf(layout.blob_radius() / DRAWN_FOR_RADIUS, 0.55)


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	draw_glow()
	draw_flag()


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
