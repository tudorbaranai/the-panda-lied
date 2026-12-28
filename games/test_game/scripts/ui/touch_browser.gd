extends RefCounted
## The Web shell belongs to the game iframe. Never read or change the parent page.
signal interrupted
signal bounds_changed
signal canceled(index: int)
var _document: JavaScriptObject
var _probe: JavaScriptObject
var _on_cancel: JavaScriptObject
var _on_visibility: JavaScriptObject
var _window: JavaScriptObject
var _visual: JavaScriptObject
var _on_resize: JavaScriptObject
var _observer: JavaScriptObject


func connect_page() -> void:
	_document = JavaScriptBridge.get_interface("document")
	_window = JavaScriptBridge.get_interface("window")
	_visual = _window.visualViewport
	var meta: JavaScriptObject = _document.querySelector("meta[name=viewport]")
	if meta and not "viewport-fit" in str(meta.content):
		meta.content += ", viewport-fit=cover"
	_on_cancel = JavaScriptBridge.create_callback(_touch_cancel)
	_on_visibility = JavaScriptBridge.create_callback(_visibility)
	# 4.7.2's Web runtime translates touchcancel to touchend. Cancel the
	# original contact in the capture phase before Godot receives that up.
	_document.addEventListener("touchcancel", _on_cancel, true)
	_document.addEventListener("visibilitychange", _on_visibility)
	_window.addEventListener("pagehide", _on_visibility)
	_window.addEventListener("pageshow", _on_visibility)
	_on_resize = JavaScriptBridge.create_callback(_resize)
	_window.addEventListener("resize", _on_resize)
	_document.addEventListener("fullscreenchange", _on_resize)
	if _visual:
		_visual.addEventListener("resize", _on_resize)
		_visual.addEventListener("scroll", _on_resize)
	_probe = _document.createElement("div")
	_probe.style.cssText = "position:fixed;visibility:hidden;pointer-events:none;inset:env(safe-area-inset-top,0px) env(safe-area-inset-right,0px) env(safe-area-inset-bottom,0px) env(safe-area-inset-left,0px)"
	_document.body.appendChild(_probe)
	if JavaScriptBridge.get_interface("ResizeObserver") != null:
		_observer = JavaScriptBridge.create_object("ResizeObserver", _on_resize)
		_observer.observe(_probe)
	_sync_visibility.call_deferred()


func disconnect_page() -> void:
	if _document:
		_document.removeEventListener("touchcancel", _on_cancel, true)
		_document.removeEventListener("visibilitychange", _on_visibility)
		_window.removeEventListener("pagehide", _on_visibility)
		_window.removeEventListener("pageshow", _on_visibility)
		_window.removeEventListener("resize", _on_resize)
		_document.removeEventListener("fullscreenchange", _on_resize)
		if _visual:
			_visual.removeEventListener("resize", _on_resize)
			_visual.removeEventListener("scroll", _on_resize)
		if _observer:
			_observer.unobserve(_probe)
		_probe.remove()
		_document = null


func _resize(_args: Array) -> void:
	bounds_changed.emit()


func _visibility(args: Array) -> void:
	_sync_visibility(args[0].type == "pagehide")


func _sync_visibility(leaving := false) -> void:
	if not _document:
		return
	var hidden: bool = leaving or _document.hidden
	Music.set_page_hidden(hidden)
	if hidden:
		interrupted.emit()


func _touch_cancel(args: Array) -> void:
	var touches: JavaScriptObject = args[0].changedTouches
	for i in int(touches.length):
		canceled.emit(int(touches.item(i).identifier))


## JS may return integral dimensions. GDScript would truncate width / width
## to 2 on a 2.625x phone. Vector2 keeps the independent fractional ratios.
static func canvas_scale(canvas: Vector2, bounds: Vector2) -> Vector2:
	return canvas / bounds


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
	var scale := canvas_scale(Vector2(canvas.width, canvas.height), Vector2(bounds.width, bounds.height))
	var usable := Rect2(safe.left, safe.top, safe.width, safe.height)
	if _visual:
		usable = usable.intersection(Rect2(_visual.offsetLeft, _visual.offsetTop, _visual.width, _visual.height))
	var origin := usable.position - Vector2(bounds.left, bounds.top)
	var area := Rect2(origin * scale, usable.size * scale)
	var inside := view.intersection(viewport.get_screen_transform().affine_inverse() * area)
	if not inside.has_area():
		return view
	return Rect2(inside.position.ceil(), inside.end.floor() - inside.position.ceil())
