extends GameSuite
# Medium's own cards, data/tasks_medium.json: harder words, each coming to life as a picture for the Book, lots of bigger sums with
# close choices, rainbows as a breather, half of them painted in order, and "Make this colour!" cards: a swatch or
# a riddle, never the colour's name, for the light paints the white puddle opens (and brown). No collect, visit or
# change cards: those are Easy's, and too easy for Medium.

const PACK := "res://data/tasks_medium.json"

func medium() -> Array[MeadowTask]:
	return MeadowTask.load_list(PACK)

func easy() -> Array[MeadowTask]:
	return MeadowTask.load_list(TaskRunner.TASKS_PATH)

func count_of(tasks: Array[MeadowTask], type: String) -> int:
	return tasks.filter(func(task): return task.type == type).size()

func test_every_card_loads() -> void:
	var raw_count: int = JSON.parse_string(FileAccess.get_file_as_string(PACK)).size()
	check(medium().size() == raw_count, "no Medium card is skipped: %d of %d" % [medium().size(), raw_count])
	check(medium().size() >= 30, "a proper pack, not a starter: %d" % medium().size())

func test_no_word_repeats_an_easy_word() -> void:
	var easy_words := {}
	for task in easy():
		easy_words[task.word] = true
		easy_words[task.from_word] = true
	for task in medium():
		check(task.word == "" or not easy_words.has(task.word), "%s is an Easy word" % task.word)

func test_no_word_comes_up_twice() -> void:
	var seen := {}
	for task in medium():
		if task.word != "":
			check(not seen.has(task.word), "%s comes up twice" % task.word)
			seen[task.word] = true

func test_every_word_fits_in_the_grass() -> void:
	for task in medium():
		check(task.stone_values().size() <= MeadowTask.MOST_THINGS_IN_THE_GRASS, "%s has too many stones" % task.word)

const ANIMALS: Array[String] = ["sheep", "shark", "snail", "bird", "crab", "snake", "spider", "whale", "chick", "goat",
	"tiger", "zebra", "monkey"]

func spells() -> Array[MeadowTask]:
	return medium().filter(func(task): return task.type == "spell")

func test_the_animals_come_to_life() -> void:
	for animal in ANIMALS:
		check(ThingDrawings.can_draw(animal), "there's a drawing of a %s" % animal)
		check(spells().any(func(task): return task.thing == animal), "a Medium card brings the %s to life" % animal)

func test_every_medium_word_comes_to_life() -> void:
	check(spells().size() >= 42, "42 words, doubling the Book: %d" % spells().size())
	for task in spells():
		check(task.thing != "", "%s comes to life as a picture" % task.word)

func test_a_word_with_a_drawing_always_comes_to_life() -> void:
	for task in spells():
		if ThingDrawings.can_draw(task.word.to_lower()):
			check(task.thing == task.word.to_lower(), "%s has a drawing, so it comes to life" % task.word)

func shows_the_word(task: MeadowTask) -> bool:
	return task.text.begins_with("Spell %s" % task.word)

func test_only_a_spell_card_shows_its_word() -> void:
	for task in spells():
		if not shows_the_word(task):
			check(not task.text.to_upper().contains(task.word), "a picture or riddle card hides the word: " + task.text)

func test_riddles_and_pictures_as_well_as_spell_cards() -> void:
	var pictured: Array[MeadowTask] = spells().filter(func(task): return task.thing != "")
	var clues: int = pictured.filter(func(task): return task.is_clue).size()
	var riddles: int = pictured.filter(func(task): return not task.is_clue and not shows_the_word(task)).size()
	check(clues * 4 >= pictured.size(), "about a third are picture clues: %d of %d" % [clues, pictured.size()])
	check(riddles * 4 >= pictured.size(), "about a third are riddles: %d of %d" % [riddles, pictured.size()])

func test_only_spell_sum_rainbow_and_make_cards() -> void:
	for task in medium():
		check(["spell", "sum", "rainbow", "make"].has(task.type), "no %s cards in Medium: %s" % [task.type, task.text])

func makes() -> Array[MeadowTask]:
	return medium().filter(func(task): return task.type == "make")

## The paints only Medium's white puddle can make, by mixing it with something (white on its own is no puzzle).
func light_paints() -> Array[String]:
	var paints: Array[String] = []
	for paint in PaintMixing.paint_names():
		if paint != "white" and MeadowTask.can_be_made_in_the_meadow(paint, true) and not MeadowTask.can_be_made_in_the_meadow(paint, false):
			paints.append(paint)
	return paints

func is_riddle(task: MeadowTask) -> bool:
	return task.text.contains("the colour of")

func test_a_make_card_never_names_its_colour() -> void:
	for task in makes():
		var text := task.text.to_lower()
		check(not text.contains(task.paint), "%s card names it: %s" % [task.paint, task.text])
		check(not text.contains(PaintMixing.DISPLAY_NAMES.get(task.paint, task.paint)), "%s card names it: %s" % [task.paint, task.text])

func test_every_make_colour_takes_some_mixing() -> void:
	check(light_paints().size() == 7, "white opens seven light paints: %s" % [light_paints()])
	for task in makes():
		check(MeadowTask.can_be_made_in_the_meadow(task.paint, true), "%s can be made in Medium" % task.paint)
		check(light_paints().has(task.paint) or task.paint == "brown", "%s needs white, or all three" % task.paint)

func test_every_light_paint_has_a_swatch() -> void:
	for paint in light_paints() + ["brown"]:
		check(makes().any(func(task): return task.paint == paint and not is_riddle(task)), "a swatch card for %s" % paint)

func test_a_couple_of_colour_riddles() -> void:
	check(makes().filter(is_riddle).size() >= 2, "riddles: %d" % makes().filter(is_riddle).size())

func test_lots_of_sums() -> void:
	check(count_of(medium(), "sum") >= 25, "plenty of tricky sums: %d" % count_of(medium(), "sum"))

func test_sums_have_close_choices() -> void:
	for task in medium():
		if task.type == "sum":
			var numbers: Array = Array(task.question.split(" ")).filter(func(part): return part.is_valid_int()).map(func(part): return int(part))
			check(numbers.max() >= 10 or task.answer >= 10, "bigger numbers: " + task.question)
			for choice in task.choices:
				check(absi(choice - task.answer) <= 2, "%s: %d is close to %d" % [task.question, choice, task.answer])

func test_rainbows_as_a_breather_half_in_order() -> void:
	var rainbows: Array[MeadowTask] = medium().filter(func(task): return task.type == "rainbow")
	var in_order: int = rainbows.filter(func(task): return task.in_order).size()
	check(rainbows.size() > count_of(easy(), "rainbow"), "more rainbows than Easy: %d" % rainbows.size())
	check(in_order * 2 == rainbows.size(), "half painted in order: %d of %d" % [in_order, rainbows.size()])
	check(not easy().any(func(task): return task.in_order), "Easy's rainbows never ask for an order")

func test_every_picture_exists() -> void:
	for task in medium():
		check(task.thing == "" or ThingDrawings.can_draw(task.thing), "no picture of a %s" % task.thing)

func test_the_book_has_medium_pictures_after_easys() -> void:
	var book_words: Array[String] = load("res://ui/book.gd").words_in_the_book()
	check(book_words[0] == "cat", "Easy's first")
	for task in medium():
		if task.thing != "":
			check(book_words.has(task.thing), "the Book has a page for %s" % task.thing)
