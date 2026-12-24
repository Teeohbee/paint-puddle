class_name MazeMenu
extends MenuScreen
## Pick a maze: five rows to a page, each maze opening once the one before it is finished. Down off the last row
## slides to the next page. A finished maze has a gold star, or the hat that was won there. On the right are the
## dressing-up box and the surprise mazes.

const MAZE_TILE_SIZE: Vector2 = Vector2(132, 132)
const SIDE_TILE_SIZE: Vector2 = Vector2(330, 330)
const TILE_GAP: int = 20
const GRID_TOP: float = 214.0
const ROWS_PER_PAGE: int = 5

var maze_tiles: Array[MenuTile] = []
var back: MenuTile
var pages: TilePages = TilePages.new(MazeLevels.PER_ROW, ROWS_PER_PAGE, MAZE_TILE_SIZE, TILE_GAP)
var hats: MenuTile
var surprise: MenuTile


func _ready() -> void:
	Music.play_track("title")
	add_child(MenuBackdrop.new())
	make_heading("Mazes", 30)
	var row: HBoxContainer = make_tile_row(GRID_TOP, 60)
	row.get_parent().offset_bottom = GRID_TOP + pages.custom_minimum_size.y
	back = make_back_tile()
	back.chosen.connect(func(): SceneManager.go_to("res://ui/play_menu.tscn"))
	row.add_child(back)
	row.add_child(pages)
	for index in MazeLevels.count():
		maze_tiles.append(make_maze_tile(index))
		pages.add_tile(maze_tiles[index])
	var side: VBoxContainer = VBoxContainer.new()
	side.add_theme_constant_override("separation", 50)
	side.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(side)
	hats = make_hats_tile()
	surprise = make_tile("Surprise!", "maze", PaintColours.RED, SIDE_TILE_SIZE)
	surprise.is_locked = not MazeMode.are_surprises_open()
	surprise.chosen.connect(play_surprise)
	side.add_child(hats)
	side.add_child(surprise)
	link_focus()
	first_focus = tile_to_start_on()
	pages.turned.connect(link_ways_in)
	pages.open_at(pages.page_of(maze_tiles.find(first_focus) if maze_tiles.has(first_focus) else GameSettings.get_progress("mazes_finished")))
	first_focus.grab_focus_quietly.call_deferred()


func make_maze_tile(index: int) -> MenuTile:
	var tile: MenuTile = make_tile("", "text:%d" % (index + 1), MazeThemes.colour_for_row(MazeLevels.row_of(index)), MAZE_TILE_SIZE)
	tile.icon_height = 0.5
	tile.shows_padlock = false
	tile.is_locked = not MazeLevels.is_open(index)
	if Hats.is_won(MazeLevels.hat_for(index)):
		tile.badge = "hat:" + MazeLevels.hat_for(index)
	elif index < GameSettings.get_progress("mazes_finished"):
		tile.has_gold_star = true
	tile.chosen.connect(play_maze.bind(index))
	return tile


func make_hats_tile() -> MenuTile:
	var tile: MenuTile = make_tile("Hats", "", PaintColours.BLUE, SIDE_TILE_SIZE)
	tile.picture = "hat:" + (Hats.worn() if Hats.worn() != "" else Hats.ORDER[0])
	tile.icon_scale = 0.38
	tile.subtitle = "%d of %d" % [GameSettings.found_in("hats_won").size(), Hats.ORDER.size()]
	tile.chosen.connect(open_hats)
	return tile


## Off the left of the grid is Back; off the right, the top half is the hats and the bottom half the surprise.
func link_focus() -> void:
	pages.link_focus(func(_row): return back, func(row): return hats if row <= ROWS_PER_PAGE / 2 else surprise)
	hats.focus_neighbor_bottom = surprise.get_path()
	surprise.focus_neighbor_top = hats.get_path()
	for edge in [[back, SIDE_LEFT], [back, SIDE_TOP], [back, SIDE_BOTTOM], [hats, SIDE_TOP], [hats, SIDE_RIGHT],
			[surprise, SIDE_RIGHT], [surprise, SIDE_BOTTOM]]:
		edge[0].set_focus_neighbor(edge[1], edge[0].get_path())


## Back into the mazes from either side lands on the page that's showing.
func link_ways_in() -> void:
	var last_column: int = MazeLevels.PER_ROW - 1
	back.focus_neighbor_right = pages.on_this_page(ROWS_PER_PAGE / 2, 0).get_path()
	hats.focus_neighbor_left = pages.on_this_page(1, last_column).get_path()
	surprise.focus_neighbor_left = pages.on_this_page(ROWS_PER_PAGE - 1, last_column).get_path()


## Wherever he's just been: the hats, a surprise, or the maze after the one he's finished.
func tile_to_start_on() -> MenuTile:
	var just_finished: int = MazeMode.level_just_finished
	MazeMode.level_just_finished = -1
	match last_choice("maze_menu", "maze"):
		"hats": return hats
		"surprise": return surprise
	var next: int = just_finished + 1 if just_finished >= 0 else GameSettings.get_progress("mazes_finished")
	return maze_tiles[clampi(next, 0, maze_tiles.size() - 1)]


func play_maze(index: int) -> void:
	remember_choice("maze_menu", "maze")
	MazeMode.play_level(index)


func play_surprise() -> void:
	remember_choice("maze_menu", "surprise")
	MazeMode.play_surprise()


func open_hats() -> void:
	remember_choice("maze_menu", "hats")
	SceneManager.go_to("res://ui/hat_menu.tscn")
