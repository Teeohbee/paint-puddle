extends RefCounted

const BLINK_PERIOD := 4.5
const BLINK_LENGTH := 0.2
const EYE_HIDDEN_BELOW := 0.06
const EXPRESSION_RAMP := 0.15
const LOOK_FOLLOW := 4.0

var face: Node3D
var eyes: Array[Node3D] = []
var blink_offset := 0.0
var expression := "smile"
var expression_until := -1.0
var expression_length := 0.0
var look := Vector2.ZERO


func _init(face_node: Node3D, seed_name: String) -> void:
	face = face_node
	for child in face.get_children():
		if child.name.begins_with("Eye"):
			eyes.append(child)
	blink_offset = float(hash(seed_name) % 1000) / 1000.0 * BLINK_PERIOD


func show_expression(expression_name: String, now: float, seconds: float) -> void:
	expression = expression_name
	expression_until = now + seconds
	expression_length = seconds


## `towards` is a direction in the face's parent space; `amount` 0 faces front, 1 turns fully to it.
func update(now: float, delta: float, towards := Vector3.BACK, amount := 0.0) -> void:
	var left := expression_until - now
	var weight := 0.0
	if left > 0.0:
		var into := expression_length - left
		weight = minf(smoothstep(0.0, EXPRESSION_RAMP, into), smoothstep(0.0, EXPRESSION_RAMP, left))
	var state := _state_for(expression, weight)
	_scale_part(face.get_node_or_null("MouthO"), state["o"])
	_scale_part(face.get_node_or_null("MouthGrin"), state["grin"])
	for part_name in ["Smile", "SmileCapA", "SmileCapB"]:
		var part := face.get_node_or_null(part_name) as Node3D
		if part != null:
			part.visible = state["smile"] > 0.5

	var phase := fposmod(now + blink_offset, BLINK_PERIOD)
	var squash := sin(PI * phase / BLINK_LENGTH) * 0.9 if phase < BLINK_LENGTH else 0.0
	for eye in eyes:
		var open := 1.0 - squash
		eye.scale = Vector3(1.0, maxf(open, 0.001), 1.0)
		eye.visible = open > EYE_HIDDEN_BELOW

	var aim := Vector2(towards.x, towards.y).limit_length(1.0) * amount
	look = look.lerp(aim, 1.0 - exp(-LOOK_FOLLOW * delta))
	face.rotation = Vector3(-look.y * 0.5, look.x * 0.5, 0.0)


static func _state_for(expression_name: String, weight: float) -> Dictionary:
	var blend := clampf(weight, 0.0, 1.0)
	return {
		"smile": 1.0 if expression_name == "smile" else 1.0 - blend,
		"o": blend if expression_name == "o_mouth" else 0.0,
		"grin": blend if expression_name == "grin" else 0.0,
	}


static func _scale_part(part: Node3D, amount: float) -> void:
	if part == null:
		return
	var base_scale: Vector3 = part.get_meta("base_scale", Vector3.ONE)
	part.scale = base_scale * maxf(amount, 0.001)
	part.visible = amount > 0.01
