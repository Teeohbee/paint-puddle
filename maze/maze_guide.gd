class_name MazeGuide
extends Node2D
## Help for when he's stuck: a butterfly that flies the next few cells of the way, then off into the sky.

const CELLS_SHOWN: int = 8
const SECONDS_PER_CELL: float = 0.34
const BUTTERFLY_SCALE: float = 0.42

var path: PackedVector2Array
var butterfly: Butterfly = Butterfly.new()
var age: float = 0.0


func _init(route: Array[int], layout: MazeLayout) -> void:
	for cell in route.slice(0, CELLS_SHOWN + 1):
		path.append(layout.centre_of(cell))
	butterfly.colour = PaintColours.YELLOW
	butterfly.scale = Vector2.ONE * BUTTERFLY_SCALE
	add_child(butterfly)
	butterfly.position = path[0]


func _ready() -> void:
	add_child(MazeSparkles.new(path, PaintColours.YELLOW, SECONDS_PER_CELL * (path.size() - 1)))


func _process(delta: float) -> void:
	age += delta
	var along: float = age / SECONDS_PER_CELL
	var last: int = path.size() - 1
	if along < last:
		var from: int = int(along)
		butterfly.position = path[from].lerp(path[from + 1], along - from) + Vector2(0, sin(age * 7.0) * 7.0)
		return
	butterfly.position += Vector2(260, -420) * delta
	if butterfly.position.y < -80.0 or butterfly.position.x > MazeLayout.SCREEN.x + 80.0:
		queue_free()
