class_name MenuScreen
extends Control
## Shared by every menu: puts the D-pad on the first tile, and if focus ever
## goes missing (a mouse click on nothing, say), puts it back.

## Every menu's Back tile is this size, so it looks the same wherever you meet it.
const BACK_TILE_SIZE: Vector2 = Vector2(200, 200)

var first_focus: Control

## The tile last picked on each screen, so coming back to a screen lands on
## where you were rather than its usual first tile. Kept until the game
## closes, never saved: every launch starts fresh.
static var last_choices: Dictionary = {}


static func remember_choice(screen: String, choice: String) -> void:
	last_choices[screen] = choice


static func last_choice(screen: String, usual_choice: String) -> String:
	return last_choices.get(screen, usual_choice)


## Set by the pause menu to the pad that opened it. Otherwise a menu belongs to player one's pad.
var locked_device: int = -1


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)


## With two players, only one pad drives a menu, so the other can't pause,
## pick or argue. Keyboard and mouse always work, and so does any pad if the
## owner's has gone, so nobody is ever locked out.
func _input(event: InputEvent) -> void:
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return
	if not PlayerSession.is_two_player():
		return
	var owner_device: int = locked_device if locked_device >= 0 else PlayerSession.device_of(0)
	if event.device != owner_device and PlayerSession.is_pad_usable(owner_device):
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if first_focus != null and get_viewport().gui_get_focus_owner() == null and not SceneManager.is_changing_scene:
		first_focus.grab_focus.call_deferred()


func make_tile(word: String, icon_kind: String, colour: Color, tile_size: Vector2 = Vector2(300, 300)) -> MenuTile:
	var tile: MenuTile = MenuTile.new()
	tile.word = word
	tile.icon_kind = icon_kind
	tile.paint_colour = colour
	tile.custom_minimum_size = tile_size
	return tile


## "New!" stickers on this screen's tiles that lead to something new. The screen is named
## as in remember_choice ("title", "play_menu", "meadow_difficulty").
func put_on_new_stickers(screen: String) -> void:
	for tile in find_children("*", "MenuTile", true, false):
		tile.has_new_sticker = WhatsNew.leads_somewhere_new(screen, tile.word)


## The purple Back arrow, sized and centred the same on every menu.
func make_back_tile() -> MenuTile:
	var tile: MenuTile = make_tile("Back", "back", PaintColours.PURPLE, BACK_TILE_SIZE)
	tile.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return tile


## A row of tiles centred across the screen, with its top at the given height.
func make_tile_row(top: float, gap: int = 70) -> HBoxContainer:
	var holder: CenterContainer = CenterContainer.new()
	holder.set_anchors_preset(Control.PRESET_TOP_WIDE)
	holder.offset_top = top
	holder.offset_bottom = top + 420
	add_child(holder)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", gap)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_child(row)
	return row


func make_heading(text: String, top: float) -> Label:
	var heading: Label = Label.new()
	heading.text = text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.set_anchors_preset(Control.PRESET_TOP_WIDE)
	heading.offset_top = top
	heading.add_theme_font_size_override("font_size", 80)
	heading.add_theme_color_override("font_color", PaintColours.INK)
	heading.add_theme_color_override("font_outline_color", Color.WHITE)
	heading.add_theme_constant_override("outline_size", 26)
	add_child(heading)
	return heading
