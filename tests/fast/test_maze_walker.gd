extends GdUnitTestSuite
# Steering round a maze: hedges stop him, and corners are forgiving.

const FRAME: float = 1.0 / 60.0

# A plus of paths: 4 in the middle, open to 1, 3, 5 and 7, with 5 and 7 leading on to 8
func plus() -> MazeWalker:
	var grid := MazeGrid.new(Vector2i(3, 3))
	for direction in 4:
		grid.open(4, direction)
	grid.open(5, 2)
	grid.start = 4
	return MazeWalker.new(MazeLayout.new(grid))

func push(walker: MazeWalker, way: Vector2, seconds: float) -> void:
	for frame in int(seconds / FRAME):
		walker.step(way, FRAME)

func check(condition: bool, message: String) -> void:
	assert_bool(condition).override_failure_message(message).is_true()

func test_he_drives_down_an_open_path_and_stops_at_the_hedge() -> void:
	var walker := plus()
	push(walker, Vector2.RIGHT, 3.0)
	assert_int(walker.cell).is_equal(5)
	var past_middle := walker.position.x - walker.layout.centre_of(5).x
	check(is_equal_approx(past_middle, walker.layout.room_to_wander()), "touching the hedge, not in it: %f" % past_middle)

func test_a_closed_side_never_lets_him_through() -> void:
	var walker := plus()
	push(walker, Vector2.UP, 3.0)
	for way in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2(-1, -1), Vector2(1, -1)]:
		push(walker, way, 1.0)
		assert_int(walker.cell).is_equal(1)

func test_he_can_drive_away_from_a_hedge_he_is_a_hair_inside() -> void:
	var walker := plus()
	walker.put_in(5)
	walker.position.x += walker.layout.room_to_wander() + 0.001
	push(walker, Vector2.LEFT, 1.0)
	check(walker.cell != 5, "away he goes")

func test_pressing_a_turn_late_goes_back_and_takes_it() -> void:
	var walker := plus()
	walker.position.x += walker.layout.cell_size * 0.4
	push(walker, Vector2.UP, 1.5)
	assert_int(walker.cell).is_equal(1)

func test_pressing_a_turn_early_carries_on_and_takes_it() -> void:
	var walker := plus()
	walker.put_in(3)
	push(walker, Vector2.RIGHT, 0.15)
	assert_int(walker.cell).is_equal(3)
	push(walker, Vector2.UP, 2.0)
	assert_int(walker.cell).is_equal(1)

func test_holding_a_diagonal_takes_the_next_turning() -> void:
	var walker := plus()
	walker.put_in(3)
	push(walker, Vector2.RIGHT, 0.1)
	push(walker, Vector2(1, 1), 2.0)
	assert_int(walker.cell).is_equal(7)

func test_he_drifts_to_the_middle_of_the_path() -> void:
	var walker := plus()
	walker.position.y += walker.layout.room_to_wander()
	push(walker, Vector2.RIGHT, 0.5)
	check(absf(walker.position.y - walker.layout.centre_of(4).y) < 2.0, "lined up")

func test_letting_go_stops_him_almost_at_once() -> void:
	var walker := plus()
	push(walker, Vector2.RIGHT, 0.3)
	var let_go_at := walker.position
	push(walker, Vector2.ZERO, 0.5)
	check(walker.velocity == Vector2.ZERO, "stopped")
	check(walker.position.distance_to(let_go_at) < 25.0, "within a nudge")

func test_a_one_way_gap_squeezes_him_through_and_shuts_behind() -> void:
	var grid := MazeGrid.new(Vector2i(2, 1))
	grid.open_one_way(0, 1)
	var walker := MazeWalker.new(MazeLayout.new(grid))
	var last_x := walker.position.x
	var biggest_jump := 0.0
	for frame in 180:
		walker.step(Vector2.RIGHT if walker.cell == 0 else Vector2.ZERO, FRAME)
		biggest_jump = maxf(biggest_jump, walker.position.x - last_x)
		last_x = walker.position.x
	assert_int(walker.cell).is_equal(1)
	check(biggest_jump < walker.layout.blob_speed() * FRAME * 1.5, "no jump: %f" % biggest_jump)
	push(walker, Vector2.LEFT, 2.0)
	assert_int(walker.cell).is_equal(1)

func test_the_biggest_maze_fits_the_screen() -> void:
	for size in [Vector2i(6, 4), Vector2i(24, 12)]:
		var layout := MazeLayout.new(MazeGrid.new(size))
		var far_corner := layout.origin + Vector2(size) * layout.cell_size
		check(layout.origin.x >= 0 and layout.origin.y >= 0 and far_corner.x <= 1920 and far_corner.y <= 1080, "%s fits" % size)
		check(layout.room_to_wander() > 4.0, "%s has room to drive" % size)
