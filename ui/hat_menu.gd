class_name HatMenu
extends MenuScreen
## The dressing-up box: every hat, and a big blob trying on whichever the D-pad is on. Picking one wears it
## all over the game. A hat not won yet says which maze it's in.

const HAT_TILE_SIZE: Vector2 = Vector2(168, 168)
const HATS_PER_ROW: int = 4
const ROWS_PER_PAGE: int = 4
const TILE_GAP: int = 22
const MIRROR: Vector2 = Vector2(560, 620)
const BLOB_SCALE: float = 3.4
const NO_HAT: String = "No hat"
const BLOB_COLOURS: Array[Color] = [PaintColours.RED, PaintColours.BLUE, PaintColours.ORANGE, PaintColours.PURPLE]

var pages: TilePages = TilePages.new(HATS_PER_ROW, ROWS_PER_PAGE, HAT_TILE_SIZE, TILE_GAP)
var hat_tiles: Dictionary[String, MenuTile] = {}
var look: PaintBlobLook = PaintBlobLook.new()
var name_label: Label
var time: float = 0.0


func _ready() -> void:
	Music.play_track("title")
	add_child(MenuBackdrop.new())
	make_heading("Dressing-up box", 40)
	var back: MenuTile = make_back_tile()
	back.position = Vector2(40, 480)
	add_child(back)
	back.chosen.connect(func(): SceneManager.go_to("res://ui/maze_menu.tscn"))
	var mirror: Node2D = Node2D.new()
	mirror.draw.connect(func(): mirror.draw_circle(MIRROR + Vector2(0, -30), 300.0, Color(1, 1, 1, 0.5), true, -1.0, true))
	add_child(mirror)
	look.scale = Vector2.ONE * BLOB_SCALE
	look.position = MIRROR
	look.stretch_follows_look = false
	look.look_direction = Vector2(0, 0.3)
	look.paint_colour = BLOB_COLOURS[0]
	add_child(look)
	name_label = make_heading("", 870)
	name_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	name_label.position = Vector2(MIRROR.x - 350, 860)
	name_label.size = Vector2(700, 100)
	name_label.add_theme_font_size_override("font_size", 60)
	pages.position = Vector2(1010, 214)
	add_child(pages)
	for hat in [NO_HAT] + Hats.ORDER:
		hat_tiles[hat] = make_hat_tile(hat)
		pages.add_tile(hat_tiles[hat])
	show_what_is_worn()
	link_focus(back)
	try_on(worn_or_none())
	first_focus = hat_tiles[worn_or_none()]
	pages.open_at(pages.page_of(pages.tiles.find(first_focus)))
	first_focus.grab_focus_quietly.call_deferred()


func make_hat_tile(hat: String) -> MenuTile:
	var tile: MenuTile = make_tile("", "", PaintColours.BLUE, HAT_TILE_SIZE)
	tile.icon_height = 0.5
	tile.icon_scale = 0.5
	if hat == NO_HAT:
		tile.icon_kind = "text:X"
	elif Hats.is_won(hat):
		tile.picture = "hat:" + hat
	else:
		tile.icon_kind = "text:?"
		tile.is_locked = true
		tile.shows_padlock = false
	tile.focus_entered.connect(try_on.bind(hat))
	tile.chosen.connect(wear.bind(hat))
	return tile


## Left off the start of any row is Back, and right from Back is the first tile on the page.
func link_focus(back: MenuTile) -> void:
	pages.link_focus(func(_row): return back, func(_row): return null)
	pages.turned.connect(func(): back.focus_neighbor_right = pages.on_this_page(0, 0).get_path())
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_BOTTOM]:
		back.set_focus_neighbor(side, back.get_path())


func try_on(hat: String) -> void:
	look.hat = hat if Hats.is_won(hat) else ""
	name_label.text = hat if Hats.is_won(hat) or hat == NO_HAT else "It's in Maze %d" % (MazeLevels.level_with(hat) + 1)
	look.squash_stretch.kick(Vector2(-4, 4))


func wear(hat: String) -> void:
	Hats.wear(hat)
	show_what_is_worn()
	Sound.play("chime", 0.0)
	look.squash_stretch.kick(Vector2(-16, 16))
	look.paint_colour = BLOB_COLOURS[(BLOB_COLOURS.find(look.paint_colour) + 1) % BLOB_COLOURS.size()]
	FloatingText.show_at(self, MIRROR + Vector2(0, -330), "Ta-da!", PaintColours.MAGENTA, 90, 1.1, 50.0)


func worn_or_none() -> String:
	return Hats.worn() if Hats.worn() != "" else NO_HAT


func show_what_is_worn() -> void:
	var worn: String = worn_or_none()
	for hat in hat_tiles:
		hat_tiles[hat].paint_colour = PaintColours.ORANGE if hat == worn else PaintColours.BLUE
		hat_tiles[hat].queue_redraw()


func _process(delta: float) -> void:
	super(delta)
	time += delta
	look.position = MIRROR - Vector2(0, absf(sin(time * 2.6)) * 14.0)
