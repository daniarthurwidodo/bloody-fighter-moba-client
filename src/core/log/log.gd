class_name Log
extends RefCounted
## Game logger for core. Static, so any core class can call it.
## Console output lives only in `write_console`. Tests swap `sink` to assert logs.

enum Level { DEBUG, INFO, WARN, ERROR }

const DEFAULT_MIN_LEVEL: Level = Level.INFO
const LINE_FORMAT: String = "[%s] [%s] %s"

static var min_level: Level = DEFAULT_MIN_LEVEL
static var sink: Callable = Callable(Log, "write_console")


static func debug(tag: String, message: String) -> void:
	_emit(Level.DEBUG, tag, message)


static func info(tag: String, message: String) -> void:
	_emit(Level.INFO, tag, message)


static func warn(tag: String, message: String) -> void:
	_emit(Level.WARN, tag, message)


static func error(tag: String, message: String) -> void:
	_emit(Level.ERROR, tag, message)


static func format(level: Level, tag: String, message: String) -> String:
	return LINE_FORMAT % [Level.keys()[level], tag, message]


static func reset() -> void:
	min_level = DEFAULT_MIN_LEVEL
	sink = Callable(Log, "write_console")


static func write_console(level: Level, tag: String, message: String) -> void:
	var line: String = format(level, tag, message)
	match level:
		Level.ERROR:
			push_error(line)
		Level.WARN:
			push_warning(line)
		_:
			print(line)


static func _emit(level: Level, tag: String, message: String) -> void:
	if level < min_level:
		return
	sink.call(level, tag, message)
