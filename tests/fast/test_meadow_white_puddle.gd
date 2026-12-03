extends GameSuite
# Meadow Medium has a white puddle at the bottom left, along the row with the others, so the light paints
# (pink, sky blue, mint...) can be made there, and no bushes, to keep its busier meadow calm. Easy keeps
# its three puddles and five bushes. Nothing is put down on a puddle, and the butterflies still have their
# ten spots.

const MEDIUM_HAS_WHITE: bool = true
const EASY_HAS_WHITE: bool = false
const LIGHT_PAINTS: Array[String] = ["pink", "lemon", "sky blue", "peach", "mint", "lilac", "light brown"]

var meadow

func open_meadow(difficulty: String) -> void:
	MeadowScript.difficulty = difficulty
	get_tree().change_scene_to_file("res://meadow/meadow.tscn")
	await frames(4)
	meadow = get_tree().current_scene

func test_medium_has_a_white_puddle_along_the_row() -> void:
	await open_meadow(TaskRunner.MEDIUM)
	check(meadow.puddles.keys() == ["red", "yellow", "blue", "white"], "red, yellow, blue and white: %s" % [meadow.puddles.keys()])
	var white: Vector2 = meadow.puddles.white.position
	check(white.x < meadow.puddles.red.position.x and white.y >= meadow.puddles.red.position.y, "bottom left, beside red: %s" % white)

func bushes() -> Array:
	return meadow.find_children("*", "Bush", true, false)

func test_medium_has_no_bushes() -> void:
	await open_meadow(TaskRunner.MEDIUM)
	check(bushes().is_empty(), "no bushes: %d" % bushes().size())

func test_easy_keeps_its_five_bushes() -> void:
	await open_meadow(TaskRunner.EASY)
	check(bushes().size() == 5, "five bushes: %d" % bushes().size())

func test_easy_keeps_its_three_puddles() -> void:
	await open_meadow(TaskRunner.EASY)
	check(meadow.puddles.keys() == ["red", "yellow", "blue"], "no white in Easy: %s" % [meadow.puddles.keys()])

func test_red_and_white_make_pink() -> void:
	await open_meadow(TaskRunner.MEDIUM)
	meadow.blob.change_paint("red")
	meadow.on_puddle_entered(meadow.puddles.white)
	check(meadow.blob.paint_name == "pink", "red and white make pink: " + meadow.blob.paint_name)

func test_the_light_paints_can_be_made_only_in_medium() -> void:
	for paint in LIGHT_PAINTS:
		check(MeadowTask.can_be_made_in_the_meadow(paint, MEDIUM_HAS_WHITE), "%s can be made in Medium" % paint)
		check(not MeadowTask.can_be_made_in_the_meadow(paint, EASY_HAS_WHITE), "but not in Easy: %s" % paint)
	for paint in ["dark blue", "dark red", "black", "grey"]:
		check(not MeadowTask.can_be_made_in_the_meadow(paint, MEDIUM_HAS_WHITE), "there's no black puddle: %s" % paint)

func test_every_easy_card_can_be_made_in_easy() -> void:
	for task in MeadowTask.load_list(TaskRunner.TASKS_PATH):
		if task.type in ["make", "collect"]:
			check(MeadowTask.can_be_made_in_the_meadow(task.paint, EASY_HAS_WHITE), "%s on Easy" % task.paint)

func test_nothing_is_put_down_on_a_puddle() -> void:
	for difficulty in [TaskRunner.EASY, TaskRunner.MEDIUM]:
		await open_meadow(difficulty)
		var spots: Array[Vector2] = meadow.task_runner.free_spots()
		if difficulty == TaskRunner.MEDIUM:
			spots.append_array(TaskRunner.FLYING_SPOTS)
		for spot in spots:
			for puddle in meadow.puddles.values():
				check(spot.distance_to(puddle.position) >= TaskRunner.ROOM_FROM_A_PUDDLE, "%s keeps off the %s puddle on %s" % [spot, puddle.paint_name, difficulty])
		check(meadow.task_runner.free_spots().size() >= MeadowTask.MOST_THINGS_IN_THE_GRASS, "room for every number: %d" % meadow.task_runner.free_spots().size())

func test_easy_puts_things_where_it_always_did() -> void:
	await open_meadow(TaskRunner.EASY)
	check(meadow.task_runner.free_spots() == TaskRunner.FREE_SPOTS, "Easy's free spots don't change")
