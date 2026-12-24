class_name WhatsNew
## Something new in a release - a mode, a difficulty - announced on the title: a rainbow line along the
## bottom, and "New!" stickers on the tiles that lead to it. It shows only once he can get there (a trail
## that ends at a padlock is a tease), and goes for good once he's played it.

## Newest last. Each: its id, the title's line, and its trail - each menu screen (named as in
## MenuScreen.remember_choice) and the tile there that leads on.
const NEW_THINGS: Array[Dictionary] = [
	{"id": "meadow_medium", "line": "New: Meadow Medium!",
		"trail": {"title": "Play", "play_menu": "Meadow", "meadow_difficulty": "Medium"}},
	{"id": "space_post", "line": "New: Space Post!", "trail": {"title": "Play", "play_menu": "Space Post"}},
	{"id": "maze", "line": "New: Maze!", "trail": {"title": "Play", "play_menu": "Maze"}},
]


## The new things to show now, newest last.
static func showing() -> Array[Dictionary]:
	return NEW_THINGS.filter(func(new_thing): return not has_tried(new_thing.id) and can_get_to(new_thing.id))


static func can_get_to(id: String) -> bool:
	match id:
		"meadow_medium":
			return TaskRunner.is_medium_unlocked()
	return true


static func has_tried(id: String) -> bool:
	return GameSettings.has_found("new_things_tried", id)


static func mark_tried(id: String) -> void:
	GameSettings.record_found("new_things_tried", id)


## The title's line for the newest thing still to try, or "" for none.
static func title_line() -> String:
	var new_things: Array[Dictionary] = showing()
	return new_things.back().line if not new_things.is_empty() else ""


static func leads_somewhere_new(screen: String, tile_word: String) -> bool:
	return showing().any(func(new_thing): return new_thing.trail.get(screen, "") == tile_word)
