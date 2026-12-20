class_name EarthMap
extends RefCounted

const OUTLINES_PATH: String = "res://prototype/space_post/bop/earth_continents.json"
const MASK_WIDTH: int = 2048
const MASK_HEIGHT: int = 1024
const SOFT_WIDTH: int = 256
const SOFT_HEIGHT: int = 128

static var _land_mask: ImageTexture


static func land_mask_texture() -> ImageTexture:
	if _land_mask != null:
		return _land_mask
	var outlines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OUTLINES_PATH))
	var mask := Image.create(MASK_WIDTH, MASK_HEIGHT, false, Image.FORMAT_L8)
	mask.fill(Color.BLACK)
	for outline: Array in outlines["polygons"]:
		_fill_polygon(mask, outline)
	mask.resize(SOFT_WIDTH, SOFT_HEIGHT, Image.INTERPOLATE_LANCZOS)
	_land_mask = ImageTexture.create_from_image(mask)
	return _land_mask


static func _to_pixel(longitude_latitude: Array) -> Vector2:
	return Vector2(
		(float(longitude_latitude[0]) + 180.0) / 360.0 * MASK_WIDTH,
		(90.0 - float(longitude_latitude[1])) / 180.0 * MASK_HEIGHT)


static func _fill_polygon(mask: Image, outline: Array) -> void:
	var points: Array[Vector2] = []
	for longitude_latitude: Array in outline:
		points.append(_to_pixel(longitude_latitude))
	var top_row := maxi(int(floor(points.map(func(point: Vector2) -> float: return point.y).min())), 0)
	var bottom_row := mini(int(ceil(points.map(func(point: Vector2) -> float: return point.y).max())), MASK_HEIGHT - 1)
	for row in range(top_row, bottom_row + 1):
		var scan_y := float(row) + 0.5
		var crossings: Array[float] = []
		for point_index in range(points.size()):
			var start := points[point_index]
			var end := points[(point_index + 1) % points.size()]
			if (start.y <= scan_y) != (end.y <= scan_y):
				crossings.append(start.x + (scan_y - start.y) / (end.y - start.y) * (end.x - start.x))
		crossings.sort()
		for pair_index in range(0, crossings.size() - 1, 2):
			var from_column := clampi(int(round(crossings[pair_index])), 0, MASK_WIDTH - 1)
			var to_column := clampi(int(round(crossings[pair_index + 1])), 0, MASK_WIDTH - 1)
			mask.fill_rect(Rect2i(from_column, row, to_column - from_column + 1, 1), Color.WHITE)
