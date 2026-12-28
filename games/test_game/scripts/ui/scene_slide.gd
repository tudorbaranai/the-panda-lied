extends Control
## A short-lived overlay above both scenes. The cover stays closed until
## Godot has installed the new scene, even on a slow load.
const DURATION := 0.24
const INK := Color("292542")
var _forward := false
var _amount := 0.0


## Web Play and Continue. Present the cover before doing synchronous work.
## Hold physics until the new map has drawn once under the cover.
func enter_level(tree: SceneTree, path: String, on_failure: Callable) -> void:
	var previous_song := Music.current_song()
	Music.fade_for_transition(DURATION)
	await _cover(tree, true)
	await RenderingServer.frame_post_draw
	var result := tree.change_scene_to_file(path)
	if result == OK:
		tree.paused = true
		await tree.scene_changed
		await RenderingServer.frame_post_draw
		tree.paused = false
	else:
		Music.play(previous_song)
		push_error("Cannot open level (%s)" % error_string(result))
		if on_failure.is_valid():
			on_failure.call()
	await _reveal()


func start(tree: SceneTree, forward: bool, at_cover: Callable, changing_scene: bool) -> void:
	await _cover(tree, forward)
	if at_cover.is_valid():
		at_cover.call()
		if changing_scene:
			await tree.scene_changed
	await _reveal()


func _cover(tree: SceneTree, forward: bool) -> void:
	var overlay := CanvasLayer.new()
	overlay.name = "SceneSlide"
	overlay.layer = 100
	overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	_forward = forward
	tree.root.add_child(overlay)
	overlay.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _slide(1.0)


func _reveal() -> void:
	await _slide(0.0)
	get_parent().queue_free()


func _slide(target: float) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_method(_set_amount, _amount, target, DURATION)
	await tween.finished


func _set_amount(value: float) -> void:
	_amount = value
	queue_redraw()


func _draw() -> void:
	var stripe := Color("ffbf4a") if _forward else Color("69dccf")
	var h := ceilf(size.y / 12)
	for i in 12:
		var w := roundf((size.x + 82) * _amount - (i % 3) * 32)
		if w <= 0:
			continue
		var edge := w if _forward else size.x - w
		draw_rect(Rect2(0 if _forward else edge, i*h, w, h), INK)
		draw_rect(Rect2(edge - 10 if _forward else edge + 2, i*h, 8, h), stripe)
