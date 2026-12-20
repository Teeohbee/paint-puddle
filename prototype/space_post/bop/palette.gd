class_name Palette
extends RefCounted

const PLANETS: Dictionary = {
	"sun": {"body": "#ffb320"},
	"mercury": {"body": "#a98aff", "crater_color": "#6a3fe6"},
	"venus": {"body": "#ff6fa6", "swirl_color": "#ffb8d4", "deep_color": "#ff3d86"},
	"earth": {"body": "#2a8cff"},
	"mars": {"body": "#ff5a44", "patch_color": "#c8303a"},
	"jupiter": {"body": "#ffb070", "cream_color": "#ffd98a", "orange_color": "#f58a2c",
		"brown_color": "#f0507a"},
	"saturn": {"body": "#ffe14d", "band_color": "#ffa726"},
	"uranus": {"body": "#3fdcf5", "band_color": "#6fe8ff"},
	"neptune": {"body": "#4f6bff", "band_color": "#aebcff", "spot_color": "#221c70"},
}


static func body(planet_type: String) -> Color:
	return Color(str(PLANETS[planet_type]["body"]))


static func shader_parameters(planet_type: String) -> Dictionary:
	var parameters: Dictionary = {}
	for key: String in PLANETS[planet_type]:
		if key != "body":
			parameters[key] = Color(str(PLANETS[planet_type][key]))
	return parameters


const PROPS: Dictionary = {
	"star": ["#ffd21f", "#ff4d4d", "#2ec4ff", "#ffb3d9"],
	"moon": ["#fff2cf", "#bfe3ff", "#d4c2ff"],
	"comet": [
		{"body": "#8fd8ff", "tail": ["#c3a8ff", "#8ff0d0", "#ffb3d9"]},
		{"body": "#c3a8ff", "tail": ["#8fd8ff", "#ffb3d9", "#8ff0d0"]},
		{"body": "#8ff0d0", "tail": ["#8fd8ff", "#c3a8ff", "#ffb3d9"]},
	],
	"sparkle": ["#fff7a8", "#a8ecff", "#ffb8e6", "#ffffff"],
	"snowflake": ["#ffffff", "#c4e8ff", "#dcd0ff", "#c8f7ec"],
}


static func prop_color(prop_type: String, variant: int) -> Color:
	var options: Array = PROPS[prop_type]
	var entry: Variant = options[posmod(variant, options.size())]
	if entry is Dictionary:
		return Color(str(entry["body"]))
	return Color(str(entry))


static func comet_tail_colors(variant: int) -> Array[Color]:
	var options: Array = PROPS["comet"]
	var entry: Dictionary = options[posmod(variant, options.size())]
	var colors: Array[Color] = []
	for hex: String in entry["tail"]:
		colors.append(Color(hex))
	return colors
