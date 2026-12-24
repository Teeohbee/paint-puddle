@abstract
class_name GameSuite
extends GdUnitTestSuite
# Base for suites that touch the game's autoloads or screens. Every suite runs in one Godot process, so
# each test starts from what a fresh boot would give: default settings and progress saved somewhere
# scratch, one player, no screen and no scene change in flight, nothing paused, normal speed, no music.
# Anything a test hangs on the root is freed after it.

# One file per process, so two runs side by side never share it
var scratch_path := "user://test_save_%d.json" % OS.get_process_id()
var real_path: String
var root_children_before: Array[Node] = []

# Static vars outlive a scene, so a fresh boot is the only other thing that resets them
const MenuScreenScript = preload("res://ui/menu_screen.gd")
const HillsLevelScript = preload("res://hills/hills_level.gd")
const PaintStudioScript = preload("res://paint/paint_studio.gd")
const ClockModeScript = preload("res://clock/clock_mode.gd")
const TracingModeScript = preload("res://tracing/tracing_mode.gd")
const MazeModeScript = preload("res://maze/maze_mode.gd")
const MeadowScript = preload("res://meadow/meadow.gd")

func before_test() -> void:
	real_path = GameSettings.save_file_path
	GameSettings.save_file_path = scratch_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch_path))
	GameSettings.load_from_disk()
	reset_world()
	root_children_before = get_tree().root.get_children()

func after_test() -> void:
	while SceneManager.is_changing_scene:
		await get_tree().process_frame
	get_tree().unload_current_scene()
	for child in get_tree().root.get_children():
		if not root_children_before.has(child) and child != get_tree().current_scene:
			child.queue_free()
	reset_world()
	Music.stop()
	for player in Sound.players:
		player.stop()
	Input.flush_buffered_events()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(scratch_path))
	GameSettings.save_file_path = real_path
	await get_tree().process_frame

func reset_world() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	PlayerSession.player_devices.clear()
	PlayerSession.missing_slots.clear()
	SceneManager.coverage = 0.0
	MenuScreenScript.last_choices = {}
	HillsLevelScript.level_to_play = 0
	ClockModeScript.rung_to_play = 1
	ClockModeScript.rung_just_finished = 0
	ClockModeScript.tricky_replay = false
	ClockModeScript.free_play = false
	TracingModeScript.letter_to_play = 0
	TracingModeScript.letter_just_finished = -1
	MazeModeScript.level_to_play = 0
	MazeModeScript.level_just_finished = -1
	MazeModeScript.one_off = null
	MazeModeScript.is_surprise = false
	HillsLevelScript.difficulty = HillsLevels.EASY
	MeadowScript.difficulty = TaskRunner.EASY
	HillsLevelScript.level_just_finished = -1
	PaintStudioScript.colour_set = "paint"

# An assertion that reads like the game: the message says what should be true
func check(condition: bool, message: String) -> void:
	assert_bool(condition).override_failure_message(message).is_true()

# Everything the D-pad can get to from here
func reachable_from(first: Control) -> Array[Control]:
	var reached: Array[Control] = [first]
	# The list grows as it's walked, until there's nothing new to reach
	for control in reached:
		for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
			var neighbour := control.find_valid_focus_neighbor(side)
			if neighbour != null and not reached.has(neighbour):
				reached.append(neighbour)
	return reached

# count physics frames, then the frame that draws them
func frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
	await get_tree().process_frame
