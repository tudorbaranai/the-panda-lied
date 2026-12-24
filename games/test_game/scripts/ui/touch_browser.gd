extends RefCounted
## The Web shell belongs to the game iframe. Never read or change the parent page.
signal interrupted
signal canceled(index: int)
var _document: JavaScriptObject
var _probe: JavaScriptObject
var _on_cancel: JavaScriptObject
var _on_visibility: JavaScriptObject


func connect_page() -> void:
	_document = JavaScriptBridge.get_interface("document")
	_on_cancel = JavaScriptBridge.create_callback(_touch_cancel)
	_on_visibility = JavaScriptBridge.create_callback(_visibility)
	# 4.7.2's Web runtime translates touchcancel to touchend. Cancel the
	# original contact in the capture phase before Godot receives that up.
	_document.addEventListener("touchcancel", _on_cancel, true)
	_document.addEventListener("visibilitychange", _on_visibility)
	_probe = _document.createElement("div")
	_probe.style.cssText = "position:fixed;visibility:hidden;pointer-events:none;inset:env(safe-area-inset-top,0px) env(safe-area-inset-right,0px) env(safe-area-inset-bottom,0px) env(safe-area-inset-left,0px)"
	_document.body.appendChild(_probe)


func disconnect_page() -> void:
	if _document:
		_document.removeEventListener("touchcancel", _on_cancel, true)
		_document.removeEventListener("visibilitychange", _on_visibility)
		_probe.remove()


func _visibility(_args: Array) -> void:
	if _document.hidden:
		interrupted.emit()


func _touch_cancel(args: Array) -> void:
	var touches: JavaScriptObject = args[0].changedTouches
	for i in int(touches.length):
		canceled.emit(int(touches.item(i).identifier))


func safe_rect(viewport: Viewport) -> Rect2:
	var view := viewport.get_visible_rect()
	if not _probe:
		return view
	var canvas: JavaScriptObject = _document.getElementById("canvas")
	if not canvas:
		return view
	var bounds: JavaScriptObject = canvas.getBoundingClientRect()
	if bounds.width <= 0 or bounds.height <= 0:
		return view
	var safe: JavaScriptObject = _probe.getBoundingClientRect()
	var scale := Vector2(canvas.width / bounds.width, canvas.height / bounds.height)
	var origin := Vector2(safe.left - bounds.left, safe.top - bounds.top)
	var area := Rect2(origin * scale, Vector2(safe.width, safe.height) * scale)
	var inside := view.intersection(viewport.get_screen_transform().affine_inverse() * area)
	if not inside.has_area():
		return view
	return Rect2(inside.position.ceil(), inside.end.floor() - inside.position.ceil())
