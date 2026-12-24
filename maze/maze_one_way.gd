class_name MazeOneWay
extends Node2D
## A one-way gap: springy leaves that only bend one way, with arrows running through them.

const ARROWS: int = 3
const SECONDS_TO_SETTLE: float = 0.7

var theme: MeadowTheme
var width: float
var thickness: float
var time: float = 0.0
var seconds_since_push: float = 10.0


func _init(cell: int, direction: int, layout: MazeLayout, meadow_theme: MeadowTheme) -> void:
	theme = meadow_theme
	position = layout.side_centre(cell, direction)
	# Drawn as if it went up the screen
	rotation = direction * PI / 2.0
	width = layout.cell_size - layout.hedge_thickness() * 0.6
	thickness = layout.hedge_thickness()


func push_through() -> void:
	seconds_since_push = 0.0
	Sound.play("rustle", 0.08, 1.5)


func _process(delta: float) -> void:
	time += delta
	seconds_since_push += delta
	queue_redraw()


func _draw() -> void:
	var settling: float = clampf(1.0 - seconds_since_push / SECONDS_TO_SETTLE, 0.0, 1.0)
	var swing: float = settling * cos(seconds_since_push * 16.0) * 0.7
	for side in [-1.0, 1.0]:
		for leaf in 3:
			var root: Vector2 = Vector2(side * width / 2.0, thickness * (0.35 - 0.35 * leaf))
			var angle: float = -PI / 2.0 - side * (0.95 - 0.12 * leaf) + side * swing
			draw_leaf(root, angle, width * 0.36)
	for arrow in ARROWS:
		var along: float = fposmod(time * 0.8 + float(arrow) / ARROWS, 1.0)
		var at: Vector2 = Vector2(0, lerpf(width * 0.42, -width * 0.42, along))
		draw_arrow(at, width * 0.15, sin(along * PI))


func draw_leaf(root: Vector2, angle: float, length: float) -> void:
	var along: Vector2 = Vector2.from_angle(angle)
	var across: Vector2 = along.orthogonal() * length * 0.2
	var points: PackedVector2Array = PackedVector2Array([root, root + along * length * 0.4 + across,
		root + along * length, root + along * length * 0.4 - across])
	draw_colored_polygon(points, theme.hedge.lerp(theme.hedge_highlight, 0.6))
	points.append(root)
	draw_polyline(points, theme.hedge_shadow, 2.0, true)


func draw_arrow(tip: Vector2, size: float, strength: float) -> void:
	var points: PackedVector2Array = PackedVector2Array([tip + Vector2(-size, size), tip, tip + Vector2(size, size)])
	draw_polyline(points, Color(PaintColours.INK, 0.75 * strength), size * 0.62, true)
	draw_polyline(points, Color(1, 1, 1, strength), size * 0.36, true)
