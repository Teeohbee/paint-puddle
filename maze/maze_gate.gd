class_name MazeGate
extends Node2D
## A painted gate across a path, the colour and shape of the button that opens it.

const POSTS: Color = Color(0.99, 0.95, 0.86)

var index: int
var width: float
var thickness: float
## 0 is shut, 1 is folded right back against the hedges.
var openness: float = 0.0:
	set(new_openness):
		openness = new_openness
		queue_redraw()


func _init(gate_index: int, layout: MazeLayout) -> void:
	index = gate_index
	var gate: Dictionary = layout.grid.gates[index]
	position = layout.side_centre(gate.cell, gate.direction)
	# Drawn as if it crossed a path going up the screen
	rotation = 0.0 if gate.direction % 2 == 0 else PI / 2.0
	width = layout.cell_size - layout.hedge_thickness() * 0.7
	thickness = maxf(layout.hedge_thickness() * 0.9, 16.0)


func open() -> void:
	Sound.play("gate", 0.0)
	create_tween().tween_property(self, "openness", 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var colour: Color = MazeShapes.colour_of(index)
	for side in [-1.0, 1.0]:
		var leaf: float = width / 2.0 * clampf(1.0 - openness, 0.0, 1.0)
		var outer: float = side * width / 2.0
		var from: Vector2 = Vector2(minf(outer, outer - side * leaf), -thickness / 2.0)
		var panel: Rect2 = Rect2(from, Vector2(leaf, thickness))
		if leaf > thickness * 0.5:
			draw_rect(panel.grow(3.0), PaintColours.INK)
			draw_rect(panel, colour)
			draw_rect(Rect2(panel.position, Vector2(panel.size.x, thickness * 0.3)), colour.lightened(0.3))
		draw_circle(Vector2(outer, 0), thickness * 0.5 + 3.0, PaintColours.INK, true, -1.0, true)
		draw_circle(Vector2(outer, 0), thickness * 0.5, POSTS, true, -1.0, true)
	if openness < 0.5:
		var badge: float = maxf(thickness * 0.72, 14.0) * minf(1.0 - openness * 2.0, 1.0)
		draw_circle(Vector2.ZERO, badge + 3.0, PaintColours.INK, true, -1.0, true)
		draw_circle(Vector2.ZERO, badge, colour, true, -1.0, true)
		draw_set_transform(Vector2.ZERO, -rotation)
		MazeShapes.draw(self, index, Vector2.ZERO, badge * 0.6)
		draw_set_transform(Vector2.ZERO)
