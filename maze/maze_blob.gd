class_name MazeBlob
extends Node2D
## The paint blob in a maze: MazeWalker does the driving, this does the looks.

var walker: MazeWalker
var look: PaintBlobLook = PaintBlobLook.new()
## Off while he's cheering or down a burrow.
var can_drive: bool = true


func _init(maze_walker: MazeWalker, colour: Color) -> void:
	walker = maze_walker
	look.paint_colour = colour
	look.scale = Vector2.ONE * walker.layout.blob_radius() / PaintBlobLook.BODY_RADIUS
	add_child(look)
	position = walker.position


func _physics_process(delta: float) -> void:
	if not can_drive:
		return
	var push: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	walker.step(push, delta)
	position = walker.position
	look.react_to_steering(push, delta)


func how_fast() -> float:
	return walker.velocity.length() / walker.layout.blob_speed() if can_drive else 0.0


## A happy hop to a spot and two more on it, for the finish.
func hop_to(spot: Vector2) -> void:
	var hop: Tween = create_tween()
	add_hop(hop, position, spot, 0.35)
	hop.tween_callback(land)
	for bounce in 2:
		hop.tween_interval(0.18)
		add_hop(hop, spot, spot, 0.35)
		hop.tween_callback(land)


func add_hop(tween: Tween, from: Vector2, to: Vector2, seconds: float) -> void:
	tween.tween_method(func(along): position = from.lerp(to, along) - hop_height(along), 0.0, 1.0, seconds)


func hop_height(along: float) -> Vector2:
	return Vector2(0, sin(along * PI) * walker.layout.blob_radius() * 1.6)


func land() -> void:
	look.squash_stretch.kick(Vector2(-10, 10))
	Sound.play("pop", 0.05, 0.9)


## Jumps into a burrow and shrinks away down it. Wait for it: he's gone when it's done.
func go_down(hole: Vector2) -> void:
	can_drive = false
	look.was_moving = false
	walker.velocity = Vector2.ZERO
	var dive: Tween = create_tween()
	add_hop(dive, position, hole, 0.28)
	dive.tween_callback(Sound.play.bind("burrow"))
	dive.tween_property(self, "scale", Vector2.ZERO, 0.16).set_ease(Tween.EASE_IN)
	await dive.finished


func come_up() -> void:
	position = walker.position
	Sound.play("plop", 0.0, 0.9)
	var pop: Tween = create_tween()
	pop.tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	look.squash_stretch.kick(Vector2(-12, 12))
	can_drive = true
