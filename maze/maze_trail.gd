class_name MazeTrail
extends Node2D
## The paint the blob leaves on the path. It stays for the whole maze, so he can see where he's been.

const MOST_DABS: int = 6000

var dab_radius: float
var dabbed: Dictionary[Vector2i, bool] = {}
var rim: MultiMesh
var paint: MultiMesh


func _init(blob_radius: float, colour: Color) -> void:
	dab_radius = blob_radius * 0.62
	# Paler than the blob, so he always stands out from his own paint
	rim = add_layer(colour.lerp(Color.WHITE, 0.2))
	paint = add_layer(colour.lerp(Color.WHITE, 0.45))


func add_layer(colour: Color) -> MultiMesh:
	var layer: MultiMeshInstance2D = MazeHedge.circle_layer(MOST_DABS, colour)
	layer.multimesh.visible_instance_count = 0
	add_child(layer)
	return layer.multimesh


func dab(at: Vector2) -> void:
	var spot: Vector2i = Vector2i((at / (dab_radius * 0.4)).round())
	if dabbed.has(spot) or dabbed.size() >= MOST_DABS:
		return
	dabbed[spot] = true
	var radius: float = dab_radius * randf_range(0.85, 1.12)
	var place: Vector2 = at + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * dab_radius * 0.12
	add_to(rim, place, radius * 1.16)
	add_to(paint, place, radius)


func add_to(multimesh: MultiMesh, at: Vector2, radius: float) -> void:
	var index: int = multimesh.visible_instance_count
	multimesh.set_instance_transform_2d(index, Transform2D(0.0, Vector2.ONE * radius, 0.0, at))
	multimesh.visible_instance_count = index + 1
