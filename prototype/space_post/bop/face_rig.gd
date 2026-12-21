extends RefCounted

const BLINK_PERIOD := 4.5
const BLINK_LENGTH := 0.2
const EYE_HIDDEN_BELOW := 0.06
const EXPRESSION_RAMP := 0.15
const LOOK_FOLLOW := 4.0

var face: Node3D
var eyes: Array[Node3D] = []
var smile: Array[Node3D] = []
var grin: Node3D
var now := 0.0
var grin_until := -1.0
var grin_length := 0.0
var look := Vector2.ZERO


func _init(face_node: Node3D, seed_name: String) -> void:
	face = face_node
	for child: Node3D in face.get_children():
		if child.name.begins_with("Eye"):
			eyes.append(child)
		elif child.name.begins_with("Smile"):
			smile.append(child)
	grin = face.get_node("MouthGrin")
	now = float(hash(seed_name) % 1000) / 1000.0 * BLINK_PERIOD


func show_grin(seconds: float) -> void:
	grin_until = now + seconds
	grin_length = seconds


## `towards` is a direction in the face's parent space; `amount` 0 faces front, 1 turns fully to it.
func update(delta: float, towards := Vector3.BACK, amount := 0.0) -> void:
	now += delta
	var left := grin_until - now
	var weight := 0.0
	if left > 0.0:
		weight = minf(smoothstep(0.0, EXPRESSION_RAMP, grin_length - left), smoothstep(0.0, EXPRESSION_RAMP, left))
	grin.scale = grin.get_meta("base_scale", Vector3.ONE) * maxf(weight, 0.001)
	grin.visible = weight > 0.01
	for part in smile:
		part.visible = weight < 0.5

	var phase := fposmod(now, BLINK_PERIOD)
	var open := 1.0 - (sin(PI * phase / BLINK_LENGTH) * 0.9 if phase < BLINK_LENGTH else 0.0)
	for eye in eyes:
		eye.scale = Vector3(1.0, maxf(open, 0.001), 1.0)
		eye.visible = open > EYE_HIDDEN_BELOW

	var aim := Vector2(towards.x, towards.y).limit_length(1.0) * amount
	look = look.lerp(aim, 1.0 - exp(-LOOK_FOLLOW * delta))
	face.rotation = Vector3(-look.y * 0.5, look.x * 0.5, 0.0)
