extends SceneTree
## Game evidence capture: runs a shots file against a Godot project and saves
## one raw PNG per shot plus shots.json (captions and red-box rects in
## viewport pixels). compose.py turns that into the final images.
##
## godot --path <game> --fixed-fps 60 --windowed --script <this file> -- \
##     --shots <shots.gd> --out <dir>
##
## The shots file is a GDScript that extends RefCounted and has
## `func shots(ctx) -> void`. `ctx` is this object; see the API section.
## Needs a window (no --headless): the headless renderer draws nothing.

const MARK_PADDING: float = 2.0

var scene: Node

var _out_dir: String = ""
var _shots: Array[Dictionary] = []
var _marks: Array[Dictionary] = []
var _missing: Array[String] = []
var _errors: Array[String] = []
var _logger: CaptureLogger


## Turns every error or warning Godot logs (a crash in the shots file, a
## missing resource) into a capture error, so it cannot pass silently.
class CaptureLogger extends Logger:
	var _mutex := Mutex.new()
	var _lines: Array[String] = []

	func _log_error(function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind := "warning" if error_type == ERROR_TYPE_WARNING else "error"
		var text := rationale if not rationale.is_empty() else code
		_mutex.lock()
		_lines.append("Godot %s: %s (%s:%d %s)" % [kind, text, file.get_file(), line, function])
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
	var shots_path: String = args.get("shots", "")
	_out_dir = args.get("out", "")
	if shots_path.is_empty() or _out_dir.is_empty():
		printerr("capture.gd: usage: -- --shots <shots.gd> --out <dir>")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(_out_dir)

	var source := FileAccess.get_file_as_string(shots_path)
	if source.is_empty():
		printerr("capture.gd: cannot read shots file %s" % shots_path)
		quit(2)
		return
	var script := GDScript.new()
	script.source_code = source
	if script.reload() != OK:
		printerr("capture.gd: shots file does not compile: %s" % shots_path)
		quit(2)
		return
	var runner: Object = script.new()
	if not runner.has_method("shots"):
		printerr("capture.gd: shots file has no func shots(ctx)")
		quit(2)
		return

	_logger = CaptureLogger.new()
	OS.add_logger(_logger)
	await runner.shots(self)
	OS.remove_logger(_logger)
	_errors.append_array(_logger.take())
	_write_manifest()
	print("capture.gd: %d shot(s) saved to %s" % [_shots.size(), _out_dir])
	for message in _errors:
		printerr("capture.gd: %s" % message)
	quit(1 if not _errors.is_empty() else 0)


# --- API for shots files -----------------------------------------------------

## Opens a scene (res:// path) and waits until it has run a few frames.
func open(path: String, settle_frames: int = 10) -> void:
	paused = false
	_marks.clear()
	_missing.clear()
	if change_scene_to_file(path) != OK:
		_errors.append("cannot open scene %s" % path)
		return
	await process_frame
	await process_frame
	scene = current_scene
	await wait_frames(settle_frames)


## Returns a node by path relative to the open scene, or null.
func node(path: String) -> Node:
	if scene == null:
		return null
	return scene.get_node_or_null(path)


## Moves a Node2D (usually the player) to a world position and snaps the
## camera there, so the shot shows that spot right away.
func place(path: String, world_position: Vector2, settle_frames: int = 10) -> void:
	var target := node(path) as Node2D
	if target == null:
		_errors.append("place: no Node2D at %s" % path)
		return
	target.global_position = world_position
	if target is CharacterBody2D:
		(target as CharacterBody2D).velocity = Vector2.ZERO
	target.reset_physics_interpolation()
	await physics_frame
	for camera in target.find_children("*", "Camera2D", true, false):
		(camera as Camera2D).reset_smoothing()
		(camera as Camera2D).force_update_scroll()
	await wait_frames(settle_frames)


## Waits a number of physics steps (what moves the game), so two runs of the
## same shots file show the same moment.
func wait_frames(count: int) -> void:
	for i in count:
		await physics_frame


## Waits game time in seconds (deterministic with --fixed-fps).
func wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout


## Holds an input action for some seconds, then releases it.
func press(action: String, seconds: float = 0.1) -> void:
	Input.action_press(action)
	await create_timer(seconds).timeout
	Input.action_release(action)


## Red box around a node: a Control, a sprite, or a body/area (the union of
## its visible sprites, else of its collision shapes). A node that does not
## exist is listed as missing (normal for a "before" capture of a new thing).
func mark(path: String, label: String = "") -> void:
	var target := node(path)
	if target == null:
		_missing.append(path)
		return
	var rect: Variant = _node_rect(target)
	if rect == null:
		_errors.append("mark: cannot measure %s (no sprite, control or shape)" % path)
		return
	_add_mark(rect, label, path)


## Red box around a world-space rectangle (pixels).
func mark_world(rect: Rect2, label: String = "") -> void:
	_add_mark(_transform_rect(root.canvas_transform, rect), label, "world %s" % rect)


## Red box around tiles of a TileMapLayer, in cell coordinates.
func mark_cells(layer_path: String, cells: Rect2i, label: String = "") -> void:
	var layer := node(layer_path) as TileMapLayer
	if layer == null:
		_missing.append(layer_path)
		return
	var tile_size := Vector2(layer.tile_set.tile_size)
	var top_left := layer.map_to_local(cells.position) - tile_size / 2.0
	var local := Rect2(top_left, Vector2(cells.size) * tile_size)
	_add_mark(_transform_rect(layer.get_global_transform_with_canvas(), local), label, "cells %s" % cells)


## Red box around a rectangle in viewport pixels (e.g. 480x270 space).
func mark_screen(rect: Rect2, label: String = "") -> void:
	_add_mark(rect, label, "screen %s" % rect)


func clear_marks() -> void:
	_marks.clear()
	_missing.clear()


## Saves the current frame. crop = true crops the final image to the marks
## (plus a margin) in compose.py; use it when the change is small.
func shot(shot_name: String, caption: String = "", crop: bool = false) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var file_name := "%s.png" % shot_name
	var error := image.save_png(_out_dir.path_join(file_name))
	if error != OK:
		_errors.append("shot %s: save failed (%s)" % [shot_name, error_string(error)])
		return
	var viewport_rect := Rect2(Vector2.ZERO, Vector2(image.get_size()))
	var marks: Array[Dictionary] = []
	for entry in _marks:
		var clipped: Rect2 = (entry.rect as Rect2).intersection(viewport_rect)
		var partly_off := not viewport_rect.encloses(entry.rect as Rect2)
		clipped = Rect2(clipped.position.floor(), Vector2.ZERO).expand(clipped.end.ceil())
		if clipped.has_area():
			marks.append({"label": entry.label, "target": entry.target, "clipped": partly_off,
				"rect": [clipped.position.x, clipped.position.y, clipped.size.x, clipped.size.y]})
		else:
			_errors.append("shot %s: mark %s is off screen" % [shot_name, entry.target])
	_shots.append({
		"name": shot_name,
		"caption": caption,
		"file": file_name,
		"size": [image.get_width(), image.get_height()],
		"scene": scene.scene_file_path if scene else "",
		"crop": crop,
		"marks": marks,
		"missing": _missing.duplicate(),
	})


# --- Internals ----------------------------------------------------------------

func _add_mark(rect: Rect2, label: String, target: String) -> void:
	_marks.append({"rect": rect.grow(MARK_PADDING), "label": label, "target": target})


func _node_rect(target: Node) -> Variant:
	var visual: Variant = _union_rects(target, false)
	if visual != null:
		return visual
	return _union_rects(target, true)


func _union_rects(target: Node, use_shapes: bool) -> Variant:
	var result: Variant = null
	var items: Array[Node] = [target]
	items.append_array(target.find_children("*", "", true, false))
	for item in items:
		var local: Variant = _shape_rect(item) if use_shapes else _visual_rect(item)
		if local == null:
			continue
		var canvas_item := item as CanvasItem
		if canvas_item == null or not canvas_item.is_visible_in_tree():
			continue
		var rect := _transform_rect(canvas_item.get_global_transform_with_canvas(), local)
		result = rect if result == null else (result as Rect2).merge(rect)
	return result


func _visual_rect(item: Node) -> Variant:
	if item is Control:
		return Rect2(Vector2.ZERO, (item as Control).size)
	if item is Sprite2D:
		return (item as Sprite2D).get_rect()
	if item is AnimatedSprite2D:
		var sprite := item as AnimatedSprite2D
		if sprite.sprite_frames == null:
			return null
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		if texture == null:
			return null
		var size := texture.get_size()
		var top_left := sprite.offset - (size / 2.0 if sprite.centered else Vector2.ZERO)
		return Rect2(top_left, size)
	return null


func _shape_rect(item: Node) -> Variant:
	if item is CollisionShape2D and (item as CollisionShape2D).shape != null:
		return (item as CollisionShape2D).shape.get_rect()
	return null


func _transform_rect(xform: Transform2D, rect: Rect2) -> Rect2:
	var corners := [rect.position, Vector2(rect.end.x, rect.position.y),
		rect.end, Vector2(rect.position.x, rect.end.y)]
	var result := Rect2(xform * rect.position, Vector2.ZERO)
	for corner in corners:
		result = result.expand(xform * (corner as Vector2))
	return result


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


func _write_manifest() -> void:
	var file := FileAccess.open(_out_dir.path_join("shots.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify({"shots": _shots, "errors": _errors}, "  "))
	file.close()
