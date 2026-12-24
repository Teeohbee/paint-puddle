class_name MazeMole
extends Node2D
## The bump of earth that runs from one burrow to its twin while the blob is underground, so the eye can follow.

const SECONDS_TO_DIG: float = 0.55
const SECONDS_TO_FADE: float = 0.4

var from: Vector2
var to: Vector2
var radius: float
var age: float = 0.0


func _init(start: Vector2, end: Vector2, blob_radius: float) -> void:
	from = start
	to = end
	radius = blob_radius * 0.55


func _process(delta: float) -> void:
	age += delta
	if age > SECONDS_TO_DIG + SECONDS_TO_FADE:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var bumps: int = maxi(4, roundi(from.distance_to(to) / (radius * 1.1)))
	for bump in bumps + 1:
		var share: float = float(bump) / bumps
		var own_age: float = age - share * SECONDS_TO_DIG
		if own_age < 0.0 or own_age > SECONDS_TO_FADE:
			continue
		var size: float = radius * sin(own_age / SECONDS_TO_FADE * PI)
		var at: Vector2 = from.lerp(to, share) + Vector2(0, sin(bump * 2.4) * radius * 0.25)
		draw_circle(at, size + 3.0, MazeBurrow.HOLE, true, -1.0, true)
		draw_circle(at, size, MazeBurrow.EARTH, true, -1.0, true)
		draw_circle(at - Vector2(size, size) * 0.3, size * 0.35, MazeBurrow.EARTH.lightened(0.25), true, -1.0, true)
