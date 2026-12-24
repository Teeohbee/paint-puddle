class_name TilePages
extends Control
## More tiles than fit on the screen, a page at a time. Down off the last row slides to the next page, and up off
## the first row slides back.

const SECONDS_TO_SLIDE: float = 0.35
## Room round a page for a focused tile's glow, and for anything that hangs off its corners.
const MARGIN: float = 52.0

## The page showing has changed, so ways in from the sides should lead to it.
signal turned

var across: int
var down: int
var tile_size: Vector2
var gap: float
var tiles: Array[MenuTile] = []
var page: int = 0
var window: Control = Control.new()
var strip: Control = Control.new()
var arrows: Array[PageArrow] = []
var sliding: Tween


func _init(tiles_across: int, rows_down: int, size_of_tile: Vector2, gap_between: float) -> void:
	across = tiles_across
	down = rows_down
	tile_size = size_of_tile
	gap = gap_between
	custom_minimum_size = Vector2(across, down) * (tile_size + Vector2.ONE * gap) - Vector2.ONE * gap
	window.clip_contents = true
	window.position = -Vector2.ONE * MARGIN
	window.size = custom_minimum_size + Vector2.ONE * MARGIN * 2.0
	add_child(window)
	strip.position = Vector2(MARGIN, top_of(0))
	window.add_child(strip)
	for direction in [-1, 1]:
		var arrow: PageArrow = PageArrow.new(direction)
		var middle: float = -32.0 if direction < 0 else custom_minimum_size.y + 32.0
		arrow.position = Vector2(custom_minimum_size.x / 2.0, middle) - PageArrow.SIZE / 2.0
		arrow.chosen.connect(turn.bind(direction))
		arrows.append(arrow)
		add_child(arrow)


func add_tile(tile: MenuTile) -> void:
	var index: int = tiles.size()
	tile.position = Vector2(index % across, index / across % down) * (tile_size + Vector2.ONE * gap)
	tile.position.y += MARGIN - top_of(page_of(index))
	tile.size = tile_size
	tile.focus_entered.connect(func(): show_page(page_of(index)))
	tiles.append(tile)
	strip.add_child(tile)


func page_of(index: int) -> int:
	return index / (across * down)


func last_page() -> int:
	return page_of(tiles.size() - 1)


func top_of(which: int) -> float:
	return MARGIN - which * (custom_minimum_size.y + MARGIN * 2.0)


## A tile on the page that's showing, or the last one if the page is that short.
func on_this_page(row: int, column: int) -> MenuTile:
	return tiles[mini(page * across * down + row * across + column, tiles.size() - 1)]


## Links every tile to those round it. The ends of each row lead to whatever left_of and right_of give for that
## row of the page, or stay put.
func link_focus(left_of: Callable, right_of: Callable) -> void:
	var last: int = tiles.size() - 1
	for index in tiles.size():
		var tile: MenuTile = tiles[index]
		var row: int = index / across % down
		var is_last_row: bool = index / across == last / across
		var before: Control = tiles[index - 1] if index % across > 0 else left_of.call(row)
		var after: Control = tiles[index + 1] if index % across < across - 1 and index < last else right_of.call(row)
		tile.focus_neighbor_left = (before if before != null else tile).get_path()
		tile.focus_neighbor_right = (after if after != null else tile).get_path()
		tile.focus_neighbor_top = tiles[index - across if index >= across else index].get_path()
		tile.focus_neighbor_bottom = (tile if is_last_row else tiles[mini(index + across, last)]).get_path()


## Straight to a page without sliding, for when the screen opens.
func open_at(which: int) -> void:
	page = clampi(which, 0, last_page())
	strip.position.y = top_of(page)
	settle()


func show_page(which: int) -> void:
	if which == page:
		return
	page = which
	if sliding != null:
		sliding.kill()
	sliding = create_tween()
	sliding.tween_property(strip, "position:y", top_of(page), SECONDS_TO_SLIDE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	settle()


func settle() -> void:
	arrows[0].visible = page > 0
	arrows[1].visible = page < last_page()
	turned.emit()


## For a mouse on an arrow: to the nearest row of the page that way.
func turn(direction: int) -> void:
	var first: int = (page + direction) * across * down
	tiles[first if direction > 0 else first + across * (down - 1)].grab_focus()
