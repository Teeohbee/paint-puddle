extends GdUnitTestSuite
# Every word with a picture draws without an error.

class ErrorCatcher extends Logger:
	var errors: Array[String] = []

	func _log_error(function: String, _file: String, _line: int, code: String, rationale: String, _editor_notify: bool,
			_error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		errors.append("%s: %s %s" % [function, code, rationale])

class Easel extends Node2D:
	var thing_name: String
	var has_drawn: bool = false

	func _draw() -> void:
		ThingDrawings.draw(self, thing_name)
		has_drawn = true

func test_every_thing_draws_without_an_error() -> void:
	for thing_name in ThingDrawings.NAMES:
		var catcher := ErrorCatcher.new()
		var easel: Easel = auto_free(Easel.new())
		easel.thing_name = thing_name
		OS.add_logger(catcher)
		add_child(easel)
		await get_tree().process_frame
		await get_tree().process_frame
		OS.remove_logger(catcher)
		assert_bool(easel.has_drawn).override_failure_message("%s was never drawn" % thing_name).is_true()
		assert_array(catcher.errors).override_failure_message("drawing a %s: %s" % [thing_name, catcher.errors]).is_empty()

func test_small_shapes_have_a_thinner_rim() -> void:
	var beak := PackedVector2Array([Vector2(0, -6), Vector2(-20, 0), Vector2(0, 6)])
	var roof := PackedVector2Array([Vector2(-60, 0), Vector2(0, -50), Vector2(60, 0)])
	assert_float(ThingDrawings.rim_width_for(beak)).is_less(ThingDrawings.OUTLINE_WIDTH)
	assert_float(ThingDrawings.rim_width_for(roof)).is_equal(ThingDrawings.OUTLINE_WIDTH)

func test_nearly_black_things_have_a_lighter_rim() -> void:
	var black := ThingDrawings.NEAR_BLACK
	var orange := ThingDrawings.FUR_ORANGE
	assert_float(ThingDrawings.rim_of(black).get_luminance()).is_greater(black.get_luminance())
	assert_float(ThingDrawings.rim_of(orange).get_luminance()).is_less(orange.get_luminance())
