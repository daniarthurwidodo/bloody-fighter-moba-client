extends SceneTree
## Loads every script in src/ so that Godot's analyzer reports its warnings and errors.
## Run by scripts/test.sh with --debug. Exit code 1 if a script does not load.

const SCRIPT_ROOT: String = "res://src"
const SCRIPT_EXTENSION: String = "gd"
const EXIT_FAILURE: int = 1


func _initialize() -> void:
	var failed: Array[String] = []
	var loaded: int = _load_dir(SCRIPT_ROOT, failed)
	for path in failed:
		Log.error("load_all", "script did not load: %s" % path)
	print("load_all_scripts: %d loaded, %d failed" % [loaded, failed.size()])
	quit(EXIT_FAILURE if not failed.is_empty() else 0)


func _load_dir(dir_path: String, failed: Array[String]) -> int:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		failed.append(dir_path)
		return 0
	var count: int = 0
	for sub_dir in dir.get_directories():
		count += _load_dir("%s/%s" % [dir_path, sub_dir], failed)
	for file_name in dir.get_files():
		if file_name.get_extension() != SCRIPT_EXTENSION:
			continue
		var path: String = "%s/%s" % [dir_path, file_name]
		if load(path) == null:
			failed.append(path)
		count += 1
	return count
