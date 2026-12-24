class_name MazeMode
extends Node2D
## A hedge maze, seen whole from above. Drive from one end to the flag at the other.

const SCENE: String = "res://maze/maze_mode.tscn"
const PAINTS: Array[String] = ["red", "blue", "orange", "purple"]
const SECONDS_TO_CHEER: float = 3.2
const SECONDS_FOR_A_HAT: float = 5.5
const SECONDS_TO_REACH_THE_GOAL: float = 0.55
## A press can move on once the cheer has had its moment.
const SECONDS_BEFORE_SKIPPING: float = 0.9
const SECONDS_OF_HINT: float = 1.5
const SECONDS_FOR_SPARKLES: float = 0.45
const STEP_PITCHES: Array[float] = [1.0, 1.122, 1.26, 1.498, 1.682, 1.498, 1.26, 1.122]

## The maze to play, as its place in MazeLevels.
static var level_to_play: int = 0
## The maze just finished, so a menu can start on the one after (-1 for none).
static var level_just_finished: int = -1
## A maze to play in place of a level, or null. A surprise is made once the paint covers the screen, as a big one
## takes a moment.
static var one_off: MazeGrid = null

## Surprise mazes are made like the mazes in the row just finished, so they're never harder than he's ready for.
static var is_surprise: bool = false


static func play_level(index: int) -> void:
	is_surprise = false
	one_off = null
	level_to_play = index
	SceneManager.go_to(SCENE)


static func play_surprise() -> void:
	is_surprise = true
	level_to_play = randi_range(maxi(levels_done() - MazeLevels.PER_ROW, 0), levels_done() - 1)
	one_off = null
	SceneManager.go_to(SCENE)


static func levels_done() -> int:
	return clampi(GameSettings.get_progress("mazes_finished"), 1, MazeLevels.count())


## Once he's finished the first row.
static func are_surprises_open() -> bool:
	return GameSettings.get_progress("mazes_finished") >= MazeLevels.PER_ROW


var level: int = 0
var grid: MazeGrid
var layout: MazeLayout
var walker: MazeWalker
var hedge: MazeHedge
var trail: MazeTrail
var goal: MazeGoal
## "" when this maze has none, or it's already his.
var hat_to_win: String = ""
var buttons: Array[MazeButton] = []
var gates: Array[MazeGate] = []
## Side (cell and direction) -> the gap there.
var one_ways: Dictionary[Vector2i, MazeOneWay] = {}
var solver: MazeSolver
var helper: MazeHelper
var painted_cells: Dictionary[int, bool] = {}
var last_cell: int = 0
var blob: MazeBlob
var effects_layer: Node2D
var hud: CanvasLayer
var controls_hint: ControlsHint
var maze_sign: MazeSign
var seconds_driven: float = 0.0
var is_cheering: bool = false
var seconds_cheering: float = 0.0
var has_moved_on: bool = false


func _ready() -> void:
	add_to_group("gameplay")
	WhatsNew.mark_tried("maze")
	level = clampi(level_to_play, 0, MazeLevels.count() - 1)
	if is_surprise and one_off == null:
		one_off = MazeLevels.make_another(level)
	grid = one_off if one_off != null else MazeLevels.make(level)
	layout = MazeLayout.new(grid)
	walker = MazeWalker.new(layout)
	walker.entered_cell.connect(on_entered_cell)
	solver = MazeSolver.new(grid)
	helper = MazeHelper.new(solver)
	last_cell = grid.start
	painted_cells[grid.start] = true
	var theme: MeadowTheme = MazeThemes.for_row(MazeLevels.row_of(level))
	Music.play_track("meadow_evening" if theme.name == "dusk" else "maze")
	var paint_colour: Color = PaintMixing.colour_of(PAINTS[level % PAINTS.size()])
	var ground: MeadowGround = MeadowGround.new()
	ground.theme = theme
	# A parent draws before its children, so the grass goes behind everything
	ground.z_index = -1
	add_child(ground)
	trail = MazeTrail.new(layout.blob_radius(), paint_colour)
	add_child(trail)
	add_twists(theme)
	if one_off == null and not Hats.is_won(MazeLevels.hat_for(level)):
		hat_to_win = MazeLevels.hat_for(level)
	goal = MazeGoal.new(layout, hat_to_win)
	add_child(goal)
	hedge = MazeHedge.new(layout, theme)
	add_child(hedge)
	for gate in gates:
		add_child(gate)
	blob = MazeBlob.new(walker, paint_colour)
	blob.look.hat = Hats.worn()
	add_child(blob)
	effects_layer = Node2D.new()
	effects_layer.name = "Effects"
	add_child(effects_layer)
	hud = CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	controls_hint = ControlsHint.new()
	controls_hint.shows_jump = false
	hud.add_child(controls_hint)
	maze_sign = MazeSign.new(title(), "" if one_off != null else MazeLevels.tip_for(level), paint_colour)
	hud.add_child(maze_sign)
	var pause_menu: PauseMenu = PauseMenu.new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	if theme.name == "dusk":
		add_child(Fireflies.new())
	hedge.grow()
	Sound.play("rustle", 0.0, 0.8)


func title() -> String:
	return "Surprise maze!" if is_surprise else "Maze %d" % (level + 1)


func add_twists(theme: MeadowTheme) -> void:
	var pair: int = 0
	for cell in grid.burrows:
		# Each pair is in there both ways round
		if cell < grid.burrows[cell]:
			add_child(MazeBurrow.new(cell, pair, layout))
			add_child(MazeBurrow.new(grid.burrows[cell], pair, layout))
			pair += 1
	for index in grid.gates.size():
		buttons.append(MazeButton.new(index, layout))
		add_child(buttons[index])
		gates.append(MazeGate.new(index, layout))
	for side in grid.one_way_sides():
		one_ways[side] = MazeOneWay.new(side.x, side.y, layout, theme)
		add_child(one_ways[side])


func _physics_process(delta: float) -> void:
	hedge.brush_past(blob.position, blob.how_fast(), delta)
	if is_cheering:
		seconds_cheering += delta
		if seconds_cheering >= (SECONDS_TO_CHEER if hat_to_win == "" else SECONDS_FOR_A_HAT):
			move_on()
		return
	if not blob.can_drive:
		return
	if helper.wait(delta):
		effects_layer.add_child(MazeGuide.new(solver.route_from(walker.cell, walker.pressed), layout))
		Sound.play("pick", 0.0, 1.2)
	trail.dab(blob.position + Vector2(0, layout.blob_radius() * 0.25))
	if blob.look.was_moving:
		seconds_driven += delta
		if is_instance_valid(maze_sign):
			maze_sign.he_is_off()
	if seconds_driven > SECONDS_OF_HINT:
		# The biggest mazes run under the reminder, so it goes once he's off
		controls_hint.modulate.a = move_toward(controls_hint.modulate.a, 0.0, delta * 2.0)


func _unhandled_input(event: InputEvent) -> void:
	# Not until the hat is on, or a held button would skip the best bit
	var wait: float = SECONDS_BEFORE_SKIPPING
	if hat_to_win != "":
		wait += SECONDS_TO_REACH_THE_GOAL + HatReveal.SECONDS_TO_LAND
	if is_cheering and seconds_cheering > wait and event.is_action_pressed("act"):
		get_viewport().set_input_as_handled()
		move_on()


func on_entered_cell(cell: int) -> void:
	if is_cheering:
		return
	push_through_gap(last_cell, cell)
	last_cell = cell
	if not painted_cells.has(cell):
		painted_cells[cell] = true
		# Wanders up and down the scale rather than climbing, as a big maze has a couple of hundred cells
		Sound.play("paint_step", 0.0, STEP_PITCHES[painted_cells.size() % STEP_PITCHES.size()])
	var button: int = grid.button_at(cell)
	if button >= 0 and not buttons[button].is_pressed:
		press_button(button)
	helper.arrived(cell, walker.pressed)
	if grid.burrows.has(cell):
		go_down_burrow(cell)
	elif cell == grid.finish:
		finish()


func push_through_gap(from: int, to: int) -> void:
	for direction in 4:
		if grid.neighbour(from, direction) == to and one_ways.has(Vector2i(from, direction)):
			one_ways[Vector2i(from, direction)].push_through()


func press_button(index: int) -> void:
	walker.pressed |= 1 << index
	buttons[index].press()
	blob.look.squash_stretch.kick(Vector2(-8, 8))
	var path: PackedVector2Array = [buttons[index].position, gates[index].position]
	effects_layer.add_child(MazeSparkles.new(path, MazeShapes.colour_of(index), SECONDS_FOR_SPARKLES))
	create_tween().tween_callback(gates[index].open).set_delay(SECONDS_FOR_SPARKLES)


func go_down_burrow(cell: int) -> void:
	var twin: int = grid.burrows[cell]
	await blob.go_down(layout.centre_of(cell))
	if not is_inside_tree():
		return
	effects_layer.add_child(MazeMole.new(layout.centre_of(cell), layout.centre_of(twin), layout.blob_radius()))
	await get_tree().create_timer(MazeMole.SECONDS_TO_DIG, false).timeout
	if not is_inside_tree():
		return
	walker.put_in(twin)
	last_cell = twin
	painted_cells[twin] = true
	helper.arrived(twin, walker.pressed)
	blob.come_up()


func finish() -> void:
	is_cheering = true
	blob.can_drive = false
	if one_off == null:
		level_just_finished = level
	if one_off == null and level == GameSettings.get_progress("mazes_finished"):
		GameSettings.record_progress("mazes_finished", level + 1)
	blob.hop_to(goal.position + Vector2(0, layout.blob_radius() * 0.3))
	if hat_to_win != "":
		win_the_hat()
		return
	create_tween().tween_property(goal, "is_reached", true, 0.0).set_delay(0.3)
	Sound.play("chime", 0.0)
	effects_layer.add_child(Confetti.new())
	FloatingText.show_at(effects_layer, Vector2(960, 540), "You did it!", PaintColours.PURPLE, 130, 2.4, 60.0)


## His straight away, before anything is shown, so leaving early can't lose it.
func win_the_hat() -> void:
	GameSettings.record_found("hats_won", hat_to_win)
	Hats.wear(hat_to_win)
	create_tween().tween_callback(show_the_hat).set_delay(SECONDS_TO_REACH_THE_GOAL)


func show_the_hat() -> void:
	goal.visible = false
	blob.look.hat = hat_to_win
	hud.add_child(HatReveal.new(hat_to_win, blob.look.paint_colour))


func move_on() -> void:
	if has_moved_on:
		return
	has_moved_on = true
	if is_surprise:
		play_surprise()
	elif level + 1 < MazeLevels.count():
		play_level(level + 1)
	else:
		SceneManager.go_to("res://ui/maze_menu.tscn")
