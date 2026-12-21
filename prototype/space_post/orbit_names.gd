extends Control

const SpacePost := preload("space_post.gd")
const Hud := preload("hud.gd")

const FONT_SIZE := 32
const PILL_HEIGHT := 56.0
const PADDING := 24.0
const ARROW_ROOM := 34.0
const SAFE := Rect2(16, 16, 1888, 1048)
const BOP_ROOM := 90.0
const REACH := 1300.0
const STEP := 24.0
const FOLLOW := 6.0
## How much further away a spot on the planet's side may be and still win.
const AHEAD_BIAS := 1.8

var hud: Hud
var font: Font
var to_screen: Callable
var offsets := PackedFloat32Array()
var angles := PackedFloat32Array()
var ways := PackedFloat32Array()
var boxes: Array[Rect2] = []


func _init(space_hud: Hud, name_font: Font, projector: Callable) -> void:
	hud = space_hud
	font = name_font
	to_screen = projector
	var count := SpacePost.WORLDS.size()
	offsets.resize(count)
	offsets.fill(NAN)
	angles.resize(count)
	ways.resize(count)
	boxes.resize(count)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Where the name is on screen, arrow included. Empty when its orbit is out of sight.
func box(world: int) -> Rect2:
	return boxes[world]


func angle(world: int) -> float:
	return angles[world]


## 1 when the planet is nearer going up in angle, -1 going down.
func way(world: int) -> float:
	return ways[world]


func follow(ship: Vector2, worlds: PackedVector2Array, delta: float) -> void:
	var blocked: Array[Rect2] = hud.panels()
	var bop: Vector2 = to_screen.call(ship)
	blocked.append(Rect2(bop - Vector2.ONE * BOP_ROOM, Vector2.ONE * BOP_ROOM * 2.0))
	for i in worlds.size():
		if ship.distance_to(worlds[i]) < REACH:
			var r: float = SpacePost.WORLDS[i]["r"]
			var middle: Vector2 = to_screen.call(worlds[i])
			var edge: Vector2 = to_screen.call(worlds[i] + Vector2(r, 0))
			blocked.append(Rect2(middle, Vector2.ZERO).grow(middle.distance_to(edge) * 1.1))
	for i in worlds.size():
		var nearest := SpacePost.orbit_angle_of(i, ship)
		var planet := SpacePost.orbit_angle_of(i, worlds[i])
		var target := _best_offset(i, ship, nearest, planet, blocked)
		if is_nan(target):
			offsets[i] = NAN
			boxes[i] = Rect2()
			continue
		var eased := target if is_nan(offsets[i]) else lerpf(offsets[i], target, 1.0 - exp(-FOLLOW * delta))
		if _is_blocked(_box_at(i, nearest + eased), blocked):
			eased = target
		offsets[i] = eased
		angles[i] = nearest + eased
		ways[i] = signf(wrapf(planet - angles[i], -PI, PI))
		boxes[i] = _box_at(i, angles[i])
		blocked.append(boxes[i])
	queue_redraw()


func _best_offset(world: int, ship: Vector2, nearest: float, planet: float, blocked: Array[Rect2]) -> float:
	if SpacePost.point_on_orbit(world, nearest).distance_to(ship) > REACH:
		return NAN
	var step := STEP / float(SpacePost.WORLDS[world]["distance"])
	var ahead := signf(wrapf(planet - nearest, -PI, PI))
	var best := NAN
	var best_cost := INF
	for side: float in [ahead, -ahead]:
		var bias := 1.0 if side == ahead else AHEAD_BIAS
		for k in int(minf(REACH / STEP, PI / step)):
			var cost := (k + 1) * bias
			if cost >= best_cost:
				break
			if not _is_blocked(_box_at(world, nearest + side * k * step), blocked):
				best = side * k * step
				best_cost = cost
				break
	return best


func _is_blocked(name_box: Rect2, blocked: Array[Rect2]) -> bool:
	if not SAFE.encloses(name_box):
		return true
	for rect in blocked:
		if rect.intersects(name_box):
			return true
	return false


func _box_at(world: int, at_angle: float) -> Rect2:
	var centre: Vector2 = to_screen.call(SpacePost.point_on_orbit(world, at_angle))
	return Rect2(centre, Vector2.ZERO).grow_individual(_pill_width(world) * 0.5 + ARROW_ROOM, PILL_HEIGHT * 0.5 + ARROW_ROOM,
		_pill_width(world) * 0.5 + ARROW_ROOM, PILL_HEIGHT * 0.5 + ARROW_ROOM)


func _pill_width(world: int) -> float:
	return font.get_string_size(SpacePost.WORLDS[world]["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x + PADDING * 2.0


func _draw() -> void:
	for i in boxes.size():
		if boxes[i].has_area():
			_draw_name(i)


func _draw_name(world: int) -> void:
	var pill := boxes[world].grow(-ARROW_ROOM)
	var centre := pill.get_center()
	var colour := (SpacePost.WORLDS[world]["col"] as Color).lerp(Color.WHITE, 0.25)
	var card := StyleBoxFlat.new()
	card.bg_color = Color(0.07, 0.08, 0.18, 0.95)
	card.border_color = colour
	card.set_border_width_all(4)
	card.set_corner_radius_all(int(PILL_HEIGHT * 0.5))
	card.anti_aliasing = true
	draw_style_box(card, pill)
	draw_string(font, Vector2(pill.position.x + PADDING, centre.y + FONT_SIZE * 0.36), SpacePost.WORLDS[world]["name"],
		HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, Color.WHITE)
	var on: Vector2 = to_screen.call(SpacePost.point_on_orbit(world, angles[world] + ways[world] * 0.02))
	var direction := (on - centre).normalized()
	var half := pill.size * 0.5
	var out := minf(half.x / maxf(absf(direction.x), 0.001), half.y / maxf(absf(direction.y), 0.001))
	var tip := centre + direction * (out + 30.0)
	var side := direction.orthogonal() * 15.0
	draw_colored_polygon(PackedVector2Array([tip, tip - direction * 22.0 + side, tip - direction * 22.0 - side]), PaintColours.YELLOW)
