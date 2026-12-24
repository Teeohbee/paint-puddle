class_name MazeThemes
extends RefCounted
## Each row of mazes has its own weather: the Meadow's day, blossom, autumn, snow, then dusk. After that they
## come round again.

const COUNT: int = 5
## For anything that stands for a row, like its tiles in the menu.
const ROW_COLOURS: Array[Color] = [PaintColours.GREEN, PaintColours.MAGENTA, PaintColours.ORANGE, PaintColours.CYAN, PaintColours.PURPLE]


static func for_row(row: int) -> MeadowTheme:
	match row % COUNT:
		1: return blossom()
		2: return autumn()
		3: return snow()
		4: return dusk()
	return MeadowTheme.day()


static func colour_for_row(row: int) -> Color:
	return ROW_COLOURS[row % COUNT]


static func blossom() -> MeadowTheme:
	var theme: MeadowTheme = MeadowTheme.new()
	theme.name = "blossom"
	theme.grass_top = Color(0.74, 0.9, 0.62)
	theme.grass_bottom = Color(0.62, 0.84, 0.56)
	theme.hedge_shadow = Color(0.22, 0.42, 0.3)
	theme.hedge = Color(0.36, 0.62, 0.42)
	theme.hedge_highlight = Color(1.0, 0.72, 0.84, 0.95)
	return theme


static func autumn() -> MeadowTheme:
	var theme: MeadowTheme = MeadowTheme.new()
	theme.name = "autumn"
	theme.grass_top = Color(0.87, 0.85, 0.52)
	theme.grass_bottom = Color(0.79, 0.76, 0.44)
	theme.light_patch = Color(1.0, 0.95, 0.65)
	theme.tuft = Color(0.62, 0.55, 0.25, 0.7)
	theme.hedge_shadow = Color(0.45, 0.2, 0.12)
	theme.hedge = Color(0.76, 0.38, 0.17)
	theme.hedge_highlight = Color(0.96, 0.62, 0.24, 0.8)
	return theme


static func snow() -> MeadowTheme:
	var theme: MeadowTheme = MeadowTheme.new()
	theme.name = "snow"
	theme.grass_top = Color(0.86, 0.94, 0.98)
	theme.grass_bottom = Color(0.76, 0.87, 0.95)
	theme.light_patch = Color(1.0, 1.0, 1.0)
	theme.tuft = Color(0.55, 0.7, 0.8, 0.6)
	theme.stem = Color(0.4, 0.6, 0.55)
	theme.petal_paleness = 0.35
	theme.hedge_shadow = Color(0.13, 0.3, 0.36)
	theme.hedge = Color(0.22, 0.47, 0.47)
	theme.hedge_highlight = Color(0.97, 1.0, 1.0, 0.95)
	return theme


## Not the Evening Meadow's colours: its hedge and grass are too alike to read a maze from the sofa.
static func dusk() -> MeadowTheme:
	var theme: MeadowTheme = MeadowTheme.new()
	theme.name = "dusk"
	theme.grass_top = Color(0.62, 0.58, 0.84)
	theme.grass_bottom = Color(0.47, 0.49, 0.76)
	theme.light_patch = Color(0.85, 0.8, 1.0)
	theme.tuft = Color(0.33, 0.33, 0.58, 0.7)
	theme.stem = Color(0.25, 0.32, 0.45)
	theme.petal_paleness = 0.45
	theme.edge_glow = Color(1.0, 0.6, 0.5, 0.3)
	theme.hedge_shadow = Color(0.1, 0.11, 0.25)
	theme.hedge = Color(0.17, 0.25, 0.4)
	theme.hedge_highlight = Color(0.38, 0.52, 0.66, 0.75)
	return theme
