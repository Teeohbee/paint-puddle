extends GameSuite
# Something new in a release - a mode, a difficulty - is announced on the title: a rainbow line along the bottom
# and "New!" stickers on the tiles that lead to it. It only shows once he can get there, and it goes for good
# once he's played it. Maze is the newest, so the tests for older things start with it already tried.

const BirthdayScript = preload("res://core/birthday.gd")

var birthday_path := "user://test_whats_new_birthday_%d.json" % OS.get_process_id()

func before_test() -> void:
	super()
	BirthdayScript.file_path = birthday_path
	WhatsNew.mark_tried("maze")

func after_test() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(birthday_path))
	BirthdayScript.file_path = "user://birthday.json"
	BirthdayScript.today_for_testing = {}
	super()

func open(scene_path: String):
	get_tree().change_scene_to_file(scene_path)
	await frames(4)
	return get_tree().current_scene

func open_title():
	return await open("res://ui/title_screen.tscn")

func tile(word: String) -> MenuTile:
	for each in get_tree().current_scene.find_children("*", "MenuTile", true, false):
		if each.word == word:
			return each
	return null

func stickered_words() -> Array[String]:
	var words: Array[String] = []
	for each in get_tree().current_scene.find_children("*", "MenuTile", true, false):
		if each.has_new_sticker:
			words.append(each.word)
	return words

func open_medium() -> void:
	WhatsNew.mark_tried("space_post")
	GameSettings.set_setting("open_hills_medium", 1)

func test_the_title_announces_meadow_medium() -> void:
	open_medium()
	var title = await open_title()
	check(title.whats_new_line != null and title.whats_new_line.text == "New: Meadow Medium!", "the rainbow line says what's new")
	check(stickered_words() == ["Play"], "a New! sticker on Play: %s" % [stickered_words()])

func test_the_trail_leads_to_medium() -> void:
	open_medium()
	await open("res://ui/play_menu.tscn")
	check(stickered_words() == ["Meadow"], "the play menu points at the Meadow: %s" % [stickered_words()])
	await open("res://ui/meadow_difficulty_menu.tscn")
	check(stickered_words() == ["Medium"], "then at Medium: %s" % [stickered_words()])
	await open("res://ui/hills_difficulty_menu.tscn")
	check(stickered_words().is_empty(), "the Hills' Medium isn't new: %s" % [stickered_words()])

func test_nothing_new_while_medium_is_locked() -> void:
	WhatsNew.mark_tried("space_post")
	var title = await open_title()
	check(title.whats_new_line == null, "no line pointing at a padlock")
	check(stickered_words().is_empty(), "and no stickers: %s" % [stickered_words()])
	await open("res://ui/play_menu.tscn")
	check(stickered_words().is_empty(), "nor in the play menu: %s" % [stickered_words()])

func test_playing_medium_once_puts_it_away_for_good() -> void:
	open_medium()
	MeadowScript.difficulty = TaskRunner.MEDIUM
	await open("res://meadow/meadow.tscn")
	GameSettings.load_from_disk()
	var title = await open_title()
	check(title.whats_new_line == null, "no line once he's played it, even after a reload")
	check(stickered_words().is_empty(), "no stickers either: %s" % [stickered_words()])

func test_playing_easy_doesnt_count() -> void:
	open_medium()
	MeadowScript.difficulty = TaskRunner.EASY
	await open("res://meadow/meadow.tscn")
	var title = await open_title()
	check(title.whats_new_line != null, "Medium is still new")

func test_a_birthday_has_the_bottom_line() -> void:
	open_medium()
	var file := FileAccess.open(birthday_path, FileAccess.WRITE)
	file.store_string('{"name": "Sam", "born": "2020-05-09"}')
	file.close()
	BirthdayScript.today_for_testing = {"year": 2026, "month": 5, "day": 9}
	var title = await open_title()
	check(title.birthday_message != null and title.whats_new_line == null, "the birthday message, not the new line")
	check(stickered_words() == ["Play"], "the sticker stays: %s" % [stickered_words()])

func test_space_post_is_announced_until_it_is_played() -> void:
	var title = await open_title()
	check(title.whats_new_line != null and title.whats_new_line.text == "New: Space Post!", "the title says Space Post is new")
	check(stickered_words() == ["Play"], "with a sticker on Play: %s" % [stickered_words()])
	await open("res://ui/play_menu.tscn")
	check(stickered_words() == ["Space Post"], "and on its tile: %s" % [stickered_words()])
	await open("res://prototype/space_post/space_post.tscn")
	title = await open_title()
	check(title.whats_new_line == null and stickered_words().is_empty(), "playing it once puts that away")

func test_maze_is_announced_until_it_is_played() -> void:
	GameSettings.collections["new_things_tried"] = ["space_post"] as Array[String]
	var title = await open_title()
	check(title.whats_new_line != null and title.whats_new_line.text == "New: Maze!", "the title says Maze is new")
	await open("res://ui/play_menu.tscn")
	check(stickered_words() == ["Maze"], "a sticker on its tile: %s" % [stickered_words()])
	await open("res://maze/maze_mode.tscn")
	title = await open_title()
	check(title.whats_new_line == null and stickered_words().is_empty(), "playing it once puts that away")
