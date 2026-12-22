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
