extends Node2D
## The meadow: paint puddles to drive through and mix, a fountain to wash
## off in, and a rainbow to paint by filling its pots with the right colour.

const BLOB_SCENE: PackedScene = preload("res://blob/meadow_blob.tscn")
const BUSH_LAYOUT: Array[Dictionary] = [
	{"position": Vector2(250, 250), "radius": 72.0, "berries": PaintColours.RED},
	{"position": Vector2(1670, 250), "radius": 72.0, "berries": PaintColours.PURPLE},
	{"position": Vector2(1690, 640), "radius": 62.0, "berries": PaintColours.YELLOW},
	{"position": Vector2(690, 975), "radius": 48.0, "berries": PaintColours.BLUE},
	{"position": Vector2(1230, 975), "radius": 48.0, "berries": PaintColours.RED},
]
const PUDDLE_LAYOUT: Dictionary = {
	"red": Vector2(470, 830),
	"yellow": Vector2(960, 900),
	"blue": Vector2(1450, 830),
}
## Medium's meadow adds white, at the end of the row in the bottom-left corner.
const MEDIUM_PUDDLES: Dictionary = {
	"white": Vector2(175, 915),
}
const FOUNTAIN_POSITION: Vector2 = Vector2(240, 600)
const RAINBOW_CENTRE: Vector2 = Vector2(960, 500)

## TaskRunner.EASY or TaskRunner.MEDIUM, picked on the Easy / Medium screen.
static var difficulty: String = TaskRunner.EASY

var blob: MeadowBlob
var rainbow: RainbowBoard
var puddles: Dictionary = {}
var fountain: Fountain
var sum_card: ColourSumCard
var effects_layer: Node2D
var task_runner: TaskRunner
var spelled_things: ThingsInTheMeadow
var controls_hint: ControlsHint
var is_celebrating: bool = false


func _ready() -> void:
	var is_evening: bool = difficulty == TaskRunner.MEDIUM
	if is_evening:
		WhatsNew.mark_tried("meadow_medium")
	var theme: MeadowTheme = MeadowTheme.evening() if is_evening else MeadowTheme.day()
	Music.play_track("meadow_evening" if is_evening else "meadow")
	add_to_group("gameplay")
	var ground: MeadowGround = MeadowGround.new()
	ground.theme = theme
	add_child(ground)
	spelled_things = ThingsInTheMeadow.new()
	spelled_things.name = "SpelledThings"
	spelled_things.keep_clear_of(RAINBOW_CENTRE + Vector2(0, -60), RainbowBoard.OUTER_RADIUS + 60)
	spelled_things.keep_clear_of(FOUNTAIN_POSITION, 150)
	for puddle_position in puddle_layout().values():
		spelled_things.keep_clear_of(puddle_position, 150)
	for bush_details in bush_layout():
		spelled_things.keep_clear_of(bush_details.position, bush_details.radius + 50)
	rainbow = RainbowBoard.new()
	rainbow.position = RAINBOW_CENTRE
	rainbow.pot_entered.connect(on_pot_entered)
	rainbow.rainbow_finished.connect(celebrate)
	add_child(rainbow)
	for paint_name in puddle_layout():
		var puddle: PaintPuddle = PaintPuddle.new()
		puddle.paint_name = paint_name
		puddle.position = puddle_layout()[paint_name]
		puddle.blob_entered.connect(on_puddle_entered)
		add_child(puddle)
		puddles[paint_name] = puddle
	fountain = Fountain.new()
	fountain.position = FOUNTAIN_POSITION
	fountain.blob_entered.connect(on_fountain_entered)
	add_child(fountain)

	var trail: PaintTrail = PaintTrail.new()
	add_child(trail)
	var things_on_the_grass: Node2D = Node2D.new()
	things_on_the_grass.name = "ThingsOnTheGrass"
	things_on_the_grass.y_sort_enabled = true
	add_child(things_on_the_grass)
	things_on_the_grass.add_child(spelled_things)
	for bush_details in bush_layout():
		var bush: Bush = Bush.new()
		bush.position = bush_details.position
		bush.radius = bush_details.radius
		bush.berry_colour = bush_details.berries
		bush.theme = theme
		things_on_the_grass.add_child(bush)
	blob = BLOB_SCENE.instantiate()
	blob.position = Vector2(960, 740)
	blob.uses_magnet = difficulty == TaskRunner.EASY
	things_on_the_grass.add_child(blob)
	blob.look.hat = Hats.worn()
	trail.follow(blob)
	effects_layer = Node2D.new()
	add_child(effects_layer)
	var hedge: Hedge = Hedge.new()
	hedge.theme = theme
	add_child(hedge)
	add_child(Fireflies.new() if is_evening else CloudShadows.new())

	var hud: CanvasLayer = CanvasLayer.new()
	hud.layer = 10
	add_child(hud)
	sum_card = ColourSumCard.new()
	hud.add_child(sum_card)
	var task_banner: TaskBanner = TaskBanner.new()
	hud.add_child(task_banner)
	controls_hint = ControlsHint.new()
	controls_hint.shows_jump = false
	hud.add_child(controls_hint)
	var stones_layer: Node2D = Node2D.new()
	stones_layer.name = "StonesAndDrops"
	things_on_the_grass.add_sibling(stones_layer)
	move_child(stones_layer, things_on_the_grass.get_index())
	spelled_things.stones_to_keep_clear_of = stones_layer
	task_runner = TaskRunner.new(stones_layer, effects_layer, task_banner)
	task_runner.difficulty = difficulty
	task_runner.letters_fly = difficulty == TaskRunner.MEDIUM
	task_runner.places_to_keep_clear = places_for_flying_letters_to_keep_clear()
	task_runner.puddle_positions.assign(puddle_layout().values())
	task_runner.blob_to_keep_clear_of = blob
	task_runner.word_came_to_life.connect(bring_word_to_life)
	task_runner.task_started.connect(on_task_started)
	task_runner.thing_changed.connect(change_thing)
	add_child(task_runner)
	var pause_menu: PauseMenu = PauseMenu.new()
	pause_menu.name = "PauseMenu"
	add_child(pause_menu)


## The bushes in this meadow: Easy's five, and none in Medium, whose flying letters and extra puddle
## make it busy enough.
static func bush_layout() -> Array[Dictionary]:
	if difficulty == TaskRunner.MEDIUM:
		return []
	return BUSH_LAYOUT


## Where each puddle goes: Easy's three, and white as well in Medium.
static func puddle_layout() -> Dictionary:
	var layout: Dictionary = PUDDLE_LAYOUT.duplicate()
	if difficulty == TaskRunner.MEDIUM:
		layout.merge(MEDIUM_PUDDLES)
	return layout


func on_puddle_entered(puddle: PaintPuddle) -> void:
	var paint_before: String = blob.paint_name
	var paint_after: String = PaintMixing.mix(paint_before, puddle.paint_name)
	PaintSplash.burst(effects_layer, blob.position, PaintMixing.colour_of(puddle.paint_name))
	Sound.play("plop")
	task_runner.handle({"kind": "visited", "target": "puddle:" + puddle.paint_name})
	task_runner.handle({"kind": "paint_changed", "paint": paint_after})
	if paint_after == paint_before:
		blob.look.squash_stretch.kick(Vector2(-6, 6))
		return
	blob.change_paint(paint_after)
	if GameSettings.record_found("colours_found", paint_after):
		PuddleFriend.say_hello(effects_layer, blob.position, paint_after, paint_before, puddle.paint_name)
	if paint_before != "clean":
		sum_card.show_sum(paint_before, puddle.paint_name, paint_after)
		Sound.play("chime", 0.0, 1.2)


func bring_word_to_life(thing_name: String, at: Vector2) -> void:
	spelled_things.bring_to_life(thing_name, at)
	GameSettings.record_found("words_spelled", thing_name)
	PaintSplash.burst(effects_layer, at, PaintColours.YELLOW, 20, 650)
	Sound.play("pop", 0.0, 0.8)
	FloatingText.show_at(effects_layer, at - Vector2(0, 110), thing_name.to_upper(), PaintColours.INK, 64)


## A change task needs its old word's thing in the meadow to change.
func on_task_started(task: MeadowTask) -> void:
	if task.type != "change":
		return
	var from_name: String = task.from_word.to_lower()
	if spelled_things.find_staying(from_name) == null:
		spelled_things.bring_to_life(from_name, spelled_things.good_spot_away_from(blob.position))


func change_thing(from_name: String, to_name: String) -> void:
	var new_thing: SpelledThing = spelled_things.change_thing(from_name, to_name)
	GameSettings.record_found("words_spelled", to_name)
	PaintSplash.burst(effects_layer, new_thing.position, PaintColours.PURPLE, 24, 700)
	Sound.play("pop", 0.0, 0.8)
	FloatingText.show_at(effects_layer, new_thing.position - Vector2(0, 110), to_name.to_upper(), PaintColours.INK, 64)


func on_fountain_entered() -> void:
	task_runner.handle({"kind": "visited", "target": "fountain"})
	if blob.paint_name == "clean":
		return
	PaintSplash.burst(effects_layer, blob.position, Color(0.85, 0.97, 1.0), 18, 600)
	Sound.play("wash", 0.0)
	blob.change_paint("clean")


## The same as spelled things, but the rainbow as it really is: the arch (the
## top half of a circle) and its row of pots. Spelled things keep clear of a
## whole circle round it, which would leave flying letters no room.
func places_for_flying_letters_to_keep_clear() -> Array[Dictionary]:
	var places: Array[Dictionary] = []
	var room_for_a_stone: float = LetterStone.RADIUS + 16.0
	places.append({"centre": RAINBOW_CENTRE, "radius": RainbowBoard.OUTER_RADIUS + room_for_a_stone,
		"only_above_y": RAINBOW_CENTRE.y + 60.0})
	for pot in rainbow.pots:
		places.append({"centre": pot.global_position, "radius": PaintPot.RADIUS + room_for_a_stone})
		# Its name, written underneath
		places.append({"centre": pot.global_position + Vector2(0, 80), "radius": 60.0 + room_for_a_stone})
	var rainbow_circle_centre: Vector2 = RAINBOW_CENTRE + Vector2(0, -60)
	for place in spelled_things.places_to_keep_clear:
		if place.centre != rainbow_circle_centre:
			places.append(place)
	return places


func on_pot_entered(pot: PaintPot) -> void:
	if pot.is_filled or is_celebrating:
		return
	if blob.paint_name != pot.paint_name or not task_runner.allows_pot(pot.paint_name, rainbow.next_empty_pot()):
		pot.wobble()
		Sound.play("wobble", 0.0)
		return
	PaintSplash.burst(effects_layer, pot.global_position, PaintMixing.colour_of(pot.paint_name), 18, 600)
	var stripes_painted_before: int = 0
	for other_pot in rainbow.pots:
		if other_pot.is_filled:
			stripes_painted_before += 1
	Sound.play("pick", 0.0, 1.0 + stripes_painted_before * 0.08)
	rainbow.paint_stripe(pot.paint_name)
	task_runner.handle({"kind": "pot_filled", "paint": pot.paint_name})


func celebrate() -> void:
	is_celebrating = true
	task_runner.handle({"kind": "rainbow_finished"})
	Sound.play("chime", 0.0)
	var confetti: Confetti = Confetti.new()
	$PauseMenu.add_sibling(confetti)
	blob.look.squash_stretch.kick(Vector2(-16, 16))
	GameSettings.record_progress("rainbows_painted", GameSettings.get_progress("rainbows_painted") + 1)
	await get_tree().create_timer(5.0).timeout
	await rainbow.start_again()
	is_celebrating = false
