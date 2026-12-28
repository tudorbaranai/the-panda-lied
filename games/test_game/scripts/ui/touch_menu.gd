extends RefCounted
## The Web touch router supplies viewport coordinates. Keep keyboard focus,
## button signals and Options' value handlers in the original menus.

const Journal := preload("res://scripts/ui/field_journal.gd")
const PADDING := 4.0

var _scene: Node
var _target: Control
var _finger := -1
var _pressed: Control
var _original_color: Color


func begin(scene: Node, index: int, point: Vector2) -> void:
	# One gesture at a time, even if another finger lands over a purchase.
	if _finger != -1:
		return
	_target = _pick(scene, point)
	if not _target:
		return
	_scene = scene
	_finger = index
	# A keyboard action can close and reopen a panel before touch release.
	_target.visibility_changed.connect(clear)
	if _target is Journal:
		_target.touch_begin(_target.get_global_transform_with_canvas().affine_inverse() * point)
	else:
		_pressed = _target.get_parent() if _target is CheckBox or _target is HSlider else _target
		_original_color = _pressed.modulate
		_pressed.modulate = _original_color.darkened(0.1)
		if _target is HSlider:
			MenuButtons.focus_quietly(_target)
			_slide(_target, point)


func drag(index: int, point: Vector2) -> void:
	if index != _finger:
		return
	if not is_instance_valid(_target) or not _target.is_visible_in_tree():
		clear()
	elif _target is Journal:
		_target.touch_drag(_target.get_global_transform_with_canvas().affine_inverse() * point)
	elif not _enabled(_target):
		clear()
	elif _target is HSlider:
		_slide(_target, point)
	elif _pick(_scene, point) != _target:
		clear()


func end(index: int, point: Vector2) -> void:
	if index != _finger:
		return
	# Include the last movement and recheck the button under the finger.
	drag(index, point)
	var button := _target as Button
	clear(false)
	if not button:
		return
	MenuButtons.focus_quietly(button)
	if button is CheckBox:
		button.button_pressed = not button.button_pressed
	else:
		button.pressed.emit()


func cancel(index: int) -> void:
	if index == _finger:
		clear()


func clear(canceled := true) -> void:
	if is_instance_valid(_pressed):
		_pressed.modulate = _original_color
	_pressed = null
	if is_instance_valid(_target) and _target.visibility_changed.is_connected(clear):
		_target.visibility_changed.disconnect(clear)
		if _target is Journal:
			_target.touch_end(canceled)
	_target = null
	_scene = null
	_finger = -1


## Search just the visible menu. Home and Pause each host a journal page.
func _pick(scene: Node, point: Vector2) -> Control:
	for path in [^"OptionsMenu", ^"Journal", ^"PauseMenu", ^"DeathScreen", ^"Wayside", ^"UI"]:
		var layer := scene.get_node_or_null(path) as CanvasLayer
		if not layer or not layer.visible:
			continue
		var page := layer.get_node_or_null("Page") as Journal
		if page and page.visible:
			var back := _hit(page, point)
			if not back and page.get_global_rect().has_point(point):
				return page
			return back
		if path != ^"Journal":
			return _hit(layer, point)
	return null


func _hit(panel: Node, point: Vector2) -> Control:
	# Padding can overlap in a tight column. The closest actual row wins,
	# including disabled rows and dynamically created questions or suits.
	var best: Control
	var distance := INF
	for control: Control in panel.find_children("*", "Control", true, false):
		if not (control is Button or control is HSlider) or not control.is_visible_in_tree():
			continue
		var area: Control = control.get_parent() if control is CheckBox else control
		var rect := area.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, area.size)
		if not rect.grow(PADDING).has_point(point):
			continue
		var gap := point.distance_squared_to(point.clamp(rect.position, rect.end))
		if gap < distance:
			distance = gap
			best = control
	return best if best and _enabled(best) else null


func _enabled(control: Control) -> bool:
	# The opening delay switches focus off, even when the control is visible.
	if control.focus_mode == Control.FOCUS_NONE:
		return false
	if control is Button:
		return not control.disabled
	return control is HSlider and control.editable


func _slide(slider: HSlider, point: Vector2) -> void:
	var local := slider.get_global_transform_with_canvas().affine_inverse() * point
	var knob := slider.get_theme_icon(&"grabber").get_width()
	var travel := maxf(1.0, slider.size.x - knob)
	slider.ratio = clampf((local.x - knob * 0.5) / travel, 0.0, 1.0)
