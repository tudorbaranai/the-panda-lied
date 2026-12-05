extends SceneTree
## Headless playtest runner: plays scripted cases the way a player would
## (inputs held for real game time) and prints a pass/fail table.
##
## godot --headless --fixed-fps 60 --path <game> --script <this file> -- \
##     --cases <cases.gd> [--only <text>] [--timeout 20]
##
## The cases file is a GDScript that extends RefCounted. Every method named
## `case_<something>(t) -> void` is one case; `t` is this object (see API).
## A case fails when a check fails, when Godot logs an error or a warning while
## it runs, or when it does not finish within --timeout seconds of game time
## (per case). A case that times out stops the run: it is still running and
## would leak into the next case, so the rest are reported as not run.
## Exit code: 0 all passed, 1 a case failed, 2 the cases file is broken.

var scene: Node

var _checks: Array[Dictionary] = []
var _notes: Array[String] = []
var _case_done: bool = false
var _logger: CaseLogger


## Collects errors and warnings Godot logs while a case runs.
class CaseLogger extends Logger:
	var _mutex := Mutex.new()
	var _lines: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR"
		var text := rationale if not rationale.is_empty() else code
		_mutex.lock()
		_lines.append("%s: %s (%s:%d %s)" % [kind, text, file.get_file(), line, function])
		_mutex.unlock()

	func take() -> Array[String]:
		_mutex.lock()
		var result := _lines.duplicate()
		_lines.clear()
		_mutex.unlock()
		return result


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := _parse_args(OS.get_cmdline_user_args())
	var cases_path: String = args.get("cases", "")
	var only: String = args.get("only", "")
	var timeout: float = float(args.get("timeout", "20"))
	var cases := _load_cases(cases_path)
	if cases == null:
		quit(2)
		return
	var names: Array[String] = []
	for method in cases.get_method_list():
		var method_name: String = method.name
		if method_name.begins_with("case_") and (only.is_empty() or only in method_name):
			names.append(method_name)
	if names.is_empty():
		printerr("playtest.gd: no case_ methods to run in %s" % cases_path)
		quit(2)
		return

	_logger = CaseLogger.new()
	OS.add_logger(_logger)
	var results: Array[Dictionary] = []
	var stopped_by := ""
	for method_name in names:
		if not stopped_by.is_empty():
			results.append({"name": method_name.trim_prefix("case_"), "passed": false, "notes": [],
				"problems": ["not run: %s timed out and may still be running" % stopped_by]})
			continue
		var result := await _run_case(cases, method_name, timeout)
		results.append(result)
		if result.timed_out:
			stopped_by = result.name
	OS.remove_logger(_logger)

	var failed := 0
	print("\n| Case | Result | Details |\n| --- | --- | --- |")
	for result in results:
		if not result.passed:
			failed += 1
		var details: Array = result.problems + result.notes
		print("| %s | %s | %s |" % [result.name, "PASS" if result.passed else "FAIL",
			"<br>".join(details).replace("|", "/")])
	print("\nplaytest.gd: %d passed, %d failed" % [results.size() - failed, failed])
	quit(1 if failed > 0 else 0)


# --- API for cases files -------------------------------------------------------

## Opens a scene fresh (res:// path; empty = the project's main scene).
func open(path: String = "", settle_frames: int = 5) -> void:
	paused = false
	_release_all()
	if path.is_empty():
		path = ProjectSettings.get_setting("application/run/main_scene")
	if change_scene_to_file(path) != OK:
		check(false, "cannot open scene %s" % path)
		return
	await process_frame
	await process_frame
	scene = current_scene
	await frames(settle_frames)


## Returns a node by path relative to the open scene, or null.
func node(path: String) -> Node:
	if scene == null:
		return null
	return scene.get_node_or_null(path)


## Teleports a Node2D (usually the player). Check first that the spot is over
## solid ground and clear of hazards, or the case tests the wrong thing.
func place(path: String, world_position: Vector2, settle_frames: int = 10) -> void:
	var target := node(path) as Node2D
	if target == null:
		check(false, "place: no Node2D at %s" % path)
		return
	target.global_position = world_position
	if target is CharacterBody2D:
		(target as CharacterBody2D).velocity = Vector2.ZERO
	target.reset_physics_interpolation()
	await frames(settle_frames)


## Waits rendered frames.
func frames(count: int) -> void:
	for i in count:
		await process_frame


## Waits game time.
func seconds(time: float) -> void:
	await create_timer(time).timeout


## Holds an input action for some seconds of game time, then releases it.
func hold(action: String, time: float) -> void:
	Input.action_press(action)
	await create_timer(time).timeout
	Input.action_release(action)


## Presses an action and keeps it held (release it with release()).
func press(action: String) -> void:
	Input.action_press(action)


func release(action: String) -> void:
	Input.action_release(action)


## Waits until condition.call() is true or time runs out. Returns the result.
func until(condition: Callable, timeout: float = 5.0) -> bool:
	var waited := 0.0
	while not condition.call():
		if waited >= timeout:
			return false
		await physics_frame
		waited += 1.0 / Engine.physics_ticks_per_second
	return true


## Records a check. A false check fails the case; the case goes on running.
func check(condition: bool, what: String) -> bool:
	_checks.append({"ok": condition, "what": what})
	return condition


## Adds a line to the case's details (a measured value, say).
func note(text: String) -> void:
	_notes.append(text)


# --- Internals ------------------------------------------------------------------

func _run_case(cases: Object, method_name: String, timeout: float) -> Dictionary:
	_checks.clear()
	_notes.clear()
	_logger.take()
	_case_done = false
	_call_case(cases, method_name)
	var waited := 0.0
	while not _case_done and waited < timeout:
		await process_frame
		waited += 1.0 / Engine.physics_ticks_per_second
	await process_frame
	_release_all()

	var problems: Array[String] = []
	if not _case_done:
		problems.append("did not finish within %.0f s" % timeout)
	for entry in _checks:
		if not entry.ok:
			problems.append("check failed: %s" % entry.what)
	problems.append_array(_logger.take())
	if _checks.is_empty() and _case_done:
		problems.append("no check ran")
	var name := method_name.trim_prefix("case_")
	return {"name": name, "passed": problems.is_empty(), "problems": problems,
		"notes": _notes.duplicate(), "timed_out": not _case_done}


func _call_case(cases: Object, method_name: String) -> void:
	await cases.call(method_name, self)
	_case_done = true


func _release_all() -> void:
	for action in InputMap.get_actions():
		if Input.is_action_pressed(action):
			Input.action_release(action)


func _load_cases(path: String) -> Object:
	var source := FileAccess.get_file_as_string(path)
	if source.is_empty():
		printerr("playtest.gd: cannot read cases file %s" % path)
		return null
	var script := GDScript.new()
	script.source_code = source
	if script.reload() != OK:
		printerr("playtest.gd: cases file does not compile: %s" % path)
		return null
	return script.new()


func _parse_args(args: PackedStringArray) -> Dictionary:
	var result := {}
	var i := 0
	while i < args.size():
		if args[i].begins_with("--") and i + 1 < args.size():
			result[args[i].substr(2)] = args[i + 1]
			i += 2
		else:
			i += 1
	return result
