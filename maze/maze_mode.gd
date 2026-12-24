class_name MazeMode
extends Node2D
## A hedge maze, seen whole from above. Drive from one end to the flag at the other.

const SCENE: String = "res://maze/maze_mode.tscn"
const PAINTS: Array[String] = ["red", "blue", "orange", "purple", "yellow"]
const SECONDS_TO_CHEER: float = 3.2
## A press can move on once the cheer has had its moment.
const SECONDS_BEFORE_SKIPPING: float = 0.9
const SECONDS_OF_HINT: float = 1.5

## The maze to play, as its place in MazeLevels.
static var level_to_play: int = 0
## The maze just finished, so a menu can start on the one after (-1 for none).
static var level_just_finished: int = -1
## A maze to play in place of a level, or null.
static var one_off: MazeGrid = null

var level: int = 0
var grid: MazeGrid
var layout: MazeLayout
var walker: MazeWalker
var hedge: MazeHedge
var trail: MazeTrail
var goal: MazeGoal
var blob: MazeBlob
var effects_layer: Node2D
var hud: CanvasLayer
var controls_hint: ControlsHint
var seconds_driven: float = 0.0
var is_cheering: bool = false
var seconds_cheering: float = 0.0
var has_moved_on: bool = false


func _ready() -> void:
	Music.play_track("meadow")
	add_to_group("gameplay")
	level = clampi(level_to_play, 0, MazeLevels.count() - 1)
	grid = one_off if one_off != null else MazeLevels.make(level)
	layout = MazeLayout.new(grid)
	walker = MazeWalker.new(layout)
	walker.entered_cell.connect(on_entered_cell)
	var theme: MeadowTheme = MeadowTheme.day()
	var paint_colour: Color = PaintMixing.colour_of(PAINTS[level % PAINTS.size()])
	var ground: MeadowGround = MeadowGround.new()
	ground.theme = theme
	# A parent draws before its children, so the grass goes behind everything
	ground.z_index = -1
	add_child(ground)
	trail = MazeTrail.new(layout.blob_radius(), paint_colour)
	add_child(trail)
	goal = MazeGoal.new(layout)
	add_child(goal)
	hedge = MazeHedge.new(layout, theme)
	add_child(hedge)
	blob = MazeBlob.new(walker, paint_colour)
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
	var pause_menu: PauseMenu = PauseMenu.new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)
	hedge.grow()


func _physics_process(delta: float) -> void:
	hedge.brush_past(blob.position, blob.how_fast(), delta)
	if is_cheering:
		seconds_cheering += delta
		if seconds_cheering >= SECONDS_TO_CHEER:
			move_on()
		return
	trail.dab(blob.position + Vector2(0, layout.blob_radius() * 0.25))
	if blob.look.was_moving:
		seconds_driven += delta
	if seconds_driven > SECONDS_OF_HINT:
		# The biggest mazes run under the reminder, so it goes once he's off
		controls_hint.modulate.a = move_toward(controls_hint.modulate.a, 0.0, delta * 2.0)


func _unhandled_input(event: InputEvent) -> void:
	if is_cheering and seconds_cheering > SECONDS_BEFORE_SKIPPING and event.is_action_pressed("act"):
		get_viewport().set_input_as_handled()
		move_on()


func on_entered_cell(cell: int) -> void:
	if cell == grid.finish and not is_cheering:
		finish()


func finish() -> void:
	is_cheering = true
	blob.can_drive = false
	if one_off == null:
		level_just_finished = level
	if one_off == null and level == GameSettings.get_progress("mazes_finished"):
		GameSettings.record_progress("mazes_finished", level + 1)
	Sound.play("chime", 0.0)
	effects_layer.add_child(Confetti.new())
	FloatingText.show_at(effects_layer, Vector2(960, 540), "You did it!", PaintColours.PURPLE, 130, 2.4, 60.0)
	blob.hop_to(goal.position + Vector2(0, layout.blob_radius() * 0.3))


func move_on() -> void:
	if has_moved_on:
		return
	has_moved_on = true
	if level + 1 < MazeLevels.count():
		level_to_play = level + 1
		SceneManager.go_to(SCENE)
	else:
		SceneManager.go_to("res://ui/play_menu.tscn")
