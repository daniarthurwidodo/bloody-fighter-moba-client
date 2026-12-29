extends GutTest

const TAG: String = "sim"
const MESSAGE: String = "tick started"

var _entries: Array = []


func before_each() -> void:
	Log.reset()
	_entries = []
	Log.sink = func(level: int, tag: String, message: String) -> void:
		_entries.append([level, tag, message])


func after_each() -> void:
	Log.reset()


func test_info_reaches_sink_with_level_tag_and_message() -> void:
	Log.info(TAG, MESSAGE)
	assert_eq(_entries, [[Log.Level.INFO, TAG, MESSAGE]])


func test_message_below_min_level_is_dropped() -> void:
	Log.min_level = Log.Level.WARN
	Log.debug(TAG, MESSAGE)
	Log.info(TAG, MESSAGE)
	assert_eq(_entries.size(), 0)


func test_message_at_min_level_is_kept() -> void:
	Log.min_level = Log.Level.WARN
	Log.warn(TAG, MESSAGE)
	Log.error(TAG, MESSAGE)
	assert_eq(_entries.size(), 2)


func test_default_min_level_drops_debug() -> void:
	Log.debug(TAG, MESSAGE)
	assert_eq(_entries.size(), 0)


func test_format_has_level_tag_and_message() -> void:
	assert_eq(Log.format(Log.Level.WARN, TAG, MESSAGE), "[WARN] [sim] tick started")


func test_reset_restores_default_level_and_console_sink() -> void:
	Log.min_level = Log.Level.ERROR
	Log.reset()
	assert_eq(Log.min_level, Log.DEFAULT_MIN_LEVEL)
	assert_true(Log.sink == Callable(Log, "write_console"))
