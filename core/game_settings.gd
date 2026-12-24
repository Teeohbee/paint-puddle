extends Node
## Settings, progress and collections, saved to user://save.json. A missing
## or broken save never stops the game: it starts from the defaults and says
## so in the log.

signal setting_changed(setting_name: String, new_value: Variant)

## Version 2 added collections, and the second round of Meadow tasks.
## Version 3 is the Clock mode rework: older Clock progress starts again.
const SAVE_FORMAT_VERSION: int = 3
## The first round of Meadow tasks, as it was in version 1 saves. A version 1
## save that has done them all moves on to the first task of the second round
## (spelling CAT) instead of going round again.
const TASKS_IN_THE_FIRST_ROUND: int = 44
## Where spelling CAT is now: three of the first round's tasks have been cut.
const FIRST_TASK_OF_THE_SECOND_ROUND: int = 41

## Each setting: its default, smallest and largest value.
const SETTING_LIMITS: Dictionary = {
	"music_volume": {"default": 7, "smallest": 0, "largest": 10},
	"sound_volume": {"default": 8, "smallest": 0, "largest": 10},
	"game_speed_percent": {"default": 100, "smallest": 50, "largest": 100},
	"coyote_time_milliseconds": {"default": 250, "smallest": 100, "largest": 500},
	# 1 opens Medium in the Hills and the Meadow without finishing Easy ("Open Medium" in the grown-up settings)
	"open_hills_medium": {"default": 0, "smallest": 0, "largest": 1},
	# 1 opens every Clock rung and tricky face, every Write letter and every maze, without changing how far he's
	# got in any of them ("Open everything" in the grown-up settings; the name is from before Write)
	"open_all_clock_rungs": {"default": 0, "smallest": 0, "largest": 1},
}

const DEFAULT_PROGRESS: Dictionary = {
	"hills_levels_completed": 0,
	"hills_levels_completed_medium": 0,
	"rainbows_painted": 0,
	"tasks_completed": 0,
	"next_task_index": 0,
	# Meadow Medium's own next card. Missing from older saves, so it starts at 0.
	"next_task_index_medium": 0,
	# How far up the Clock mode ladder, 0 to 8. Rungs and tricky faces open from it.
	"clock_rungs_cleared": 0,
	# Climbing rung: cards right first time in a row, and the day (yyyymmdd) of the first run of 5. See ClockMastery.
	"clock_first_try_run": 0,
	"clock_run_day": 0,
	# How many Clock rungs have had their first-time intro
	"clock_rung_intros_seen": 0,
	# How many letters traced, 0 to 26, in TracingLetters order. The next one is open.
	"letters_traced": 0,
	# How many mazes finished, in MazeLevels order. The next one is open.
	"mazes_finished": 0,
	# The hat he's wearing, as its place in Hats.ORDER counting from 1. 0 is none.
	"hat_worn": 0,
}

## Lists of things found, by name, in the order they were found. The last
## one is the Book parts already cheered for being finished ("words",
## "colours"), so the confetti only happens once. Countries found in Map mode
## are by id ("france").
## Everything the Clock reset part (and the version 3 rework) clears.
const CLOCK_PROGRESS_NAMES: Array[String] = ["clock_rungs_cleared", "clock_first_try_run", "clock_run_day", "clock_rung_intros_seen"]

## new_things_tried is the new modes and difficulties played since they were announced (see WhatsNew).
const COLLECTION_NAMES: Array[String] = ["words_spelled", "colours_found", "book_parts_celebrated", "countries_found", "new_things_tried", "stamps_collected", "hats_won"]

var save_file_path: String = "user://save.json"
var settings: Dictionary = {}
var progress: Dictionary = {}
var collections: Dictionary = {}
## Meadow tasks still to come this round, dealt from the end. See TaskRunner.
var task_deck: Array[int] = []
## The same for Meadow Medium's own cards.
var medium_task_deck: Array[int] = []
## The same for Map mode's tasks. See MapTaskRunner.
var map_task_deck: Array[int] = []
## The Clock mode cards left on the climbing rung, as ClockCard saved numbers.
## Replays never save a deck.
var clock_task_deck: Array[int] = []


func _ready() -> void:
	load_from_disk()


func get_setting(setting_name: String) -> int:
	return settings[setting_name]


func set_setting(setting_name: String, new_value: int) -> void:
	var limits: Dictionary = SETTING_LIMITS[setting_name]
	settings[setting_name] = clampi(new_value, limits.smallest, limits.largest)
	save_to_disk()
	setting_changed.emit(setting_name, settings[setting_name])


func game_speed() -> float:
	return get_setting("game_speed_percent") / 100.0


func get_progress(progress_name: String) -> int:
	return progress[progress_name]


func record_progress(progress_name: String, new_value: int) -> void:
	progress[progress_name] = new_value
	save_to_disk()


func reset_progress() -> void:
	progress = DEFAULT_PROGRESS.duplicate()
	collections = empty_collections()
	task_deck.clear()
	medium_task_deck.clear()
	map_task_deck.clear()
	clock_task_deck.clear()
	save_to_disk()


## What the grown-ups can reset on its own, and the name shown for it.
const RESET_PARTS: Dictionary = {
	"everything": "Everything",
	"hills": "Hills",
	"meadow": "Meadow",
	"map": "Map",
	"clock": "Clock",
	"words": "Book words",
	"colours": "Book colours",
	"stamps": "Book stamps",
	"write": "Write",
	"maze": "Maze",
	"hats": "Hats",
}


## Resets one part and leaves the rest. The Meadow is its tasks (Easy and
## Medium) and rainbows; the words spelled there belong to the Book. The Map is the
## countries found and its tasks. The Clock is the rungs cleared, the
## first-try run, intros seen and the climbing rung's deck, never the open-all setting. Emptying a Book part lets its
## finished-it confetti happen again.
func reset_part(part: String) -> void:
	match part:
		"everything":
			reset_progress()
			return
		"hills":
			progress["hills_levels_completed"] = 0
			progress["hills_levels_completed_medium"] = 0
		"meadow":
			for progress_name in ["tasks_completed", "next_task_index", "next_task_index_medium", "rainbows_painted"]:
				progress[progress_name] = 0
			task_deck.clear()
			medium_task_deck.clear()
		"map":
			collections["countries_found"].clear()
			collections["book_parts_celebrated"].erase("countries")
			map_task_deck.clear()
		"clock":
			for progress_name in CLOCK_PROGRESS_NAMES:
				progress[progress_name] = 0
			clock_task_deck.clear()
		"write":
			progress["letters_traced"] = 0
		"maze":
			progress["mazes_finished"] = 0
		"hats":
			collections["hats_won"].clear()
			progress["hat_worn"] = 0
		"words", "colours", "stamps":
			var collection_names: Dictionary = {"words": "words_spelled", "colours": "colours_found", "stamps": "stamps_collected"}
			collections[collection_names[part]].clear()
			collections["book_parts_celebrated"].erase(part)
	save_to_disk()


## A copy, so changing it doesn't change the save.
func get_task_deck() -> Array[int]:
	return task_deck.duplicate()


func set_task_deck(new_deck: Array[int]) -> void:
	task_deck = new_deck.duplicate()
	save_to_disk()


## A copy, so changing it doesn't change the save.
func get_medium_task_deck() -> Array[int]:
	return medium_task_deck.duplicate()


func set_medium_task_deck(new_deck: Array[int]) -> void:
	medium_task_deck = new_deck.duplicate()
	save_to_disk()


## A copy, so changing it doesn't change the save.
func get_map_task_deck() -> Array[int]:
	return map_task_deck.duplicate()


## A copy, so changing it doesn't change the save.
func get_clock_task_deck() -> Array[int]:
	return clock_task_deck.duplicate()


func set_clock_task_deck(new_deck: Array[int]) -> void:
	clock_task_deck = new_deck.duplicate()
	save_to_disk()


func set_map_task_deck(new_deck: Array[int]) -> void:
	map_task_deck = new_deck.duplicate()
	save_to_disk()


func has_found(collection_name: String, thing_name: String) -> bool:
	return collections[collection_name].has(thing_name)


## Adds it to the collection and saves. Returns true if it's newly found.
func record_found(collection_name: String, thing_name: String) -> bool:
	if has_found(collection_name, thing_name):
		return false
	collections[collection_name].append(thing_name)
	save_to_disk()
	return true


## A copy, so changing it doesn't change the save.
func found_in(collection_name: String) -> Array[String]:
	return collections[collection_name].duplicate()


func empty_collections() -> Dictionary:
	var empty: Dictionary = {}
	for collection_name in COLLECTION_NAMES:
		var things: Array[String] = []
		empty[collection_name] = things
	return empty


func load_from_disk() -> void:
	settings = default_settings()
	progress = DEFAULT_PROGRESS.duplicate()
	collections = empty_collections()
	task_deck.clear()
	medium_task_deck.clear()
	map_task_deck.clear()
	clock_task_deck.clear()
	if not FileAccess.file_exists(save_file_path):
		return
	var saved_text: String = FileAccess.get_file_as_string(save_file_path)
	var parser: JSON = JSON.new()
	var parsed_cleanly: bool = parser.parse(saved_text) == OK
	var saved: Variant = parser.data
	if not parsed_cleanly or not saved is Dictionary:
		push_warning("Save file %s couldn't be read, starting from defaults" % save_file_path)
		return
	copy_known_values(saved.get("settings", {}), settings)
	copy_known_values(saved.get("progress", {}), progress)
	for setting_name in SETTING_LIMITS:
		var limits: Dictionary = SETTING_LIMITS[setting_name]
		settings[setting_name] = clampi(settings[setting_name], limits.smallest, limits.largest)
	# Progress only ever counts up from 0; a negative count would lock level 1
	for progress_name in progress:
		progress[progress_name] = maxi(progress[progress_name], 0)
	copy_known_collections(saved.get("collections", {}))
	copy_task_deck(saved.get("task_deck", []), task_deck)
	copy_task_deck(saved.get("medium_task_deck", []), medium_task_deck)
	copy_task_deck(saved.get("map_task_deck", []), map_task_deck)
	copy_task_deck(saved.get("clock_task_deck", []), clock_task_deck)
	progress.clock_rungs_cleared = mini(progress.clock_rungs_cleared, ClockRungs.RUNG_COUNT)
	var saved_version: Variant = saved.get("version", 1)
	var is_from_before_collections: bool = not (saved_version is float or saved_version is int) or saved_version < 2
	if is_from_before_collections and progress.tasks_completed >= TASKS_IN_THE_FIRST_ROUND:
		progress.next_task_index = FIRST_TASK_OF_THE_SECOND_ROUND
	# Rungs cleared before the rework were passed without being taught, so the Clock starts again
	var is_from_before_the_clock_rework: bool = not (saved_version is float or saved_version is int) or saved_version < 3
	if is_from_before_the_clock_rework:
		for progress_name in CLOCK_PROGRESS_NAMES:
			progress[progress_name] = 0
		clock_task_deck.clear()


## Only names we know about are copied, and only whole numbers.
func copy_known_values(saved_values: Variant, into: Dictionary) -> void:
	if not saved_values is Dictionary:
		return
	for value_name in into:
		if saved_values.has(value_name) and (saved_values[value_name] is float or saved_values[value_name] is int):
			into[value_name] = int(saved_values[value_name])


## Only collections we know about, only names (strings), each name once.
func copy_known_collections(saved_collections: Variant) -> void:
	if not saved_collections is Dictionary:
		return
	for collection_name in COLLECTION_NAMES:
		var saved_things: Variant = saved_collections.get(collection_name, [])
		if not saved_things is Array:
			continue
		for thing_name in saved_things:
			if thing_name is String and not collections[collection_name].has(thing_name):
				collections[collection_name].append(thing_name)


## Only whole, non-negative numbers, each once. Indexes past the end of the
## task list are left for TaskRunner to skip, since only it knows the list.
func copy_task_deck(saved_deck: Variant, into: Array[int]) -> void:
	if not saved_deck is Array:
		return
	for entry in saved_deck:
		if not (entry is float or entry is int):
			continue
		var task_index: int = int(entry)
		if task_index >= 0 and not into.has(task_index):
			into.append(task_index)


func save_to_disk() -> void:
	var file: FileAccess = FileAccess.open(save_file_path, FileAccess.WRITE)
	if file == null:
		push_warning("Couldn't write save file %s: %s" % [save_file_path, error_string(FileAccess.get_open_error())])
		return
	file.store_string(JSON.stringify({
		"version": SAVE_FORMAT_VERSION,
		"settings": settings,
		"progress": progress,
		"collections": collections,
		"task_deck": task_deck,
		"medium_task_deck": medium_task_deck,
		"map_task_deck": map_task_deck,
		"clock_task_deck": clock_task_deck,
	}, "\t"))


func default_settings() -> Dictionary:
	var defaults: Dictionary = {}
	for setting_name in SETTING_LIMITS:
		defaults[setting_name] = SETTING_LIMITS[setting_name].default
	return defaults
