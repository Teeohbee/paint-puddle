class_name MazeSparkles
extends Node2D
## A string of sparkles that runs from one place to another, such as a button to its gate, then fades.

const SPACING: float = 26.0
const SECONDS_TO_FADE: float = 0.55

var colour: Color
var spots: Array[Vector2] = []
var seconds_to_arrive: float
var age: float = 0.0


func _init(path: PackedVector2Array, sparkle_colour: Color, seconds: float) -> void:
	colour = sparkle_colour
	seconds_to_arrive = seconds
	for index in path.size() - 1:
		var steps: int = maxi(1, roundi(path[index].distance_to(path[index + 1]) / SPACING))
		for step in steps:
			spots.append(path[index].lerp(path[index + 1], float(step) / steps))


func _process(delta: float) -> void:
	age += delta
	if age > seconds_to_arrive + SECONDS_TO_FADE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	for index in spots.size():
		var own_age: float = age - seconds_to_arrive * index / spots.size()
		if own_age < 0.0 or own_age > SECONDS_TO_FADE:
			continue
		var size: float = 15.0 * sin(own_age / SECONDS_TO_FADE * PI)
		if size < 1.0:
			continue
		draw_star(spots[index], size + 3.0, colour.darkened(0.3), index)
		draw_star(spots[index], size, colour.lightened(0.45), index)


func draw_star(at: Vector2, size: float, star_colour: Color, turn: int) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for point in 8:
		points.append(at + Vector2.from_angle(point * PI / 4.0 + turn * 0.4) * (size if point % 2 == 0 else size * 0.42))
	draw_colored_polygon(points, star_colour)
