class_name PixelScreen
extends RefCounted
## Native gameplay uses whole pixels when they fit. Browser frames can change
## while playing. Keep the same play area across changes in screen density.
## Poll because the last frame of a resize can miss the size_changed signal.

## The project's viewport size (Project Settings > Display > Window).
static var base_size := Vector2i(
	ProjectSettings.get_setting("display/window/size/viewport_width"),
	ProjectSettings.get_setting("display/window/size/viewport_height"))

## The most of a level the game ever shows (1.5x the base view). Levels are designed
## so everything inside a view this big is drawn (see the game's level rules).
const MAX_VIEW := Vector2i(720, 405)

static var _window: Window
static var _is_title := false
static var _fitted_size := Vector2i(-1, -1)
static var _watching: bool = false


## Sizes the view to the window now and whenever the window size changes.
static func watch(window: Window, is_title := false) -> void:
	_is_title = is_title
	_window = window
	if not _watching:
		_watching = true
		MenuButtons.configure_input()
		window.get_tree().process_frame.connect(_on_frame)
	fit()


static func fit() -> void:
	if is_instance_valid(_window):
		_fitted_size = _window.size
		if not _is_title and not OS.has_feature("web"):
			# EXPAND can enlarge the actual camera beyond the computed cap.
			_window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
			var fits := _window.size.x >= base_size.x and _window.size.y >= base_size.y
			_window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER if fits else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
			_window.content_scale_size = view_size_for(_window.size)
			return
		# Never stretch a square into a rectangle. Keep nearest sampling.
		var size := web_size_for(_window.size, _is_title, MenuButtons.touch_mode)
		_window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
		_window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND if size == base_size else Window.CONTENT_SCALE_ASPECT_KEEP
		_window.content_scale_size = size


## Expand from the same zoom at every DPR. Extremely wide or square frames
## get equal margins beyond the authored camera bounds. Portrait is covered
## by the rotate screen and needs the full canvas.
static func web_size_for(window_size: Vector2i, is_title := false, touch := false) -> Vector2i:
	if is_title or window_size.y <= 0 or (touch and window_size.x < window_size.y):
		return base_size
	if window_size.x * base_size.y > MAX_VIEW.x * window_size.y:
		return Vector2i(MAX_VIEW.x, base_size.y)
	if window_size.y * base_size.x > MAX_VIEW.y * window_size.x:
		return Vector2i(base_size.x, MAX_VIEW.y)
	return base_size


static func _on_frame() -> void:
	if is_instance_valid(_window) and _window.size != _fitted_size:
		fit()


## The game view for a window of this many pixels: the window divided by the
## largest whole scale that still shows the whole base view, at most MAX_VIEW.
## Windows smaller than the base view keep the base view.
static func view_size_for(window_size: Vector2i) -> Vector2i:
	var scale := mini(window_size.x / base_size.x, window_size.y / base_size.y)
	if scale < 1:
		return base_size
	return Vector2i(mini(window_size.x / scale, MAX_VIEW.x), mini(window_size.y / scale, MAX_VIEW.y))
