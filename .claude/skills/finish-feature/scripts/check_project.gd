extends SceneTree
## Loads every script, scene and resource of a Godot project and fails on any
## error or warning Godot logs while doing it. Catches what a short headless
## run misses: scripts and scenes the main scene never reaches, broken
## res:// paths, missing resources, parse errors.
##
## godot --headless --path <game> --script <this file>
## Exit code: 0 clean, 1 problems found (listed one per line).

const EXTENSIONS: PackedStringArray = ["gd", "tscn", "tres", "res"]
const SKIP_DIRS: PackedStringArray = [".godot", ".mcp", ".git", "addons"]

var _logger: LoadLogger


## Collects errors and warnings while resources load.
class LoadLogger extends Logger:
	var _mutex := Mutex.new()
	var lines: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
		var text := rationale if not rationale.is_empty() else code
		_mutex.lock()
		lines.append("%s: %s (%s:%d %s)" % [kind, text, file.get_file(), line, function])
		_mutex.unlock()


func _initialize() -> void:
	_logger = LoadLogger.new()
	OS.add_logger(_logger)
	var files: Array[String] = []
	_collect("res://", files)
	var problems: Array[String] = []
	for path in files:
		var before := _logger.lines.size()
		var resource := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if resource == null:
			problems.append("%s: does not load" % path)
		elif resource is PackedScene and not (resource as PackedScene).can_instantiate():
			problems.append("%s: scene cannot be instantiated" % path)
		for i in range(before, _logger.lines.size()):
			problems.append("%s: %s" % [path, _logger.lines[i]])
	OS.remove_logger(_logger)
	for problem in problems:
		print(problem)
	print("check_project.gd: %d file(s) loaded, %d problem(s)" % [files.size(), problems.size()])
	quit(1 if not problems.is_empty() else 0)


func _collect(dir_path: String, files: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for sub in dir.get_directories():
		if not sub in SKIP_DIRS:
			_collect(dir_path.path_join(sub), files)
	for file in dir.get_files():
		if file.get_extension() in EXTENSIONS:
			files.append(dir_path.path_join(file))
