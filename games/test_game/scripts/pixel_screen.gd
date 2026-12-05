class_name PixelScreen
extends RefCounted
## Fills the whole window or screen with the game, with no black bars, on any
## screen size, and keeps every game pixel a whole number of screen pixels.
## It picks the largest whole scale at which the 480x270 base view still fits,
## then grows the view to fill the rest. So a bigger or wider screen shows a
## little more of the level around the player instead of black bars.
## Godot's own "expand" aspect only fixes the shape; with integer scaling it
## still leaves borders, so the level calls watch() once and this keeps the view
## sized to the window whenever it changes (fullscreen, resize, other monitor).
## It checks the size every frame: on macOS the window's size_changed signal
## misses the last step of a resize animation.

const BASE_SIZE := Vector2i(480, 270)

static var _window: Window
static var _fitted_size := Vector2i(-1, -1)
static var _watching: bool = false


## Sizes the view to the window now and whenever the window size changes.
static func watch(window: Window) -> void:
	_window = window
	if not _watching:
		_watching = true
		window.get_tree().process_frame.connect(_on_frame)
	fit()


static func fit() -> void:
	if is_instance_valid(_window):
		_fitted_size = _window.size
		_window.content_scale_size = view_size_for(_window.size)


static func _on_frame() -> void:
	if is_instance_valid(_window) and _window.size != _fitted_size:
		fit()


## The game view for a window of this many pixels: the window divided by the
## largest whole scale that still shows the whole base view. Windows smaller
## than the base view keep the base view.
static func view_size_for(window_size: Vector2i) -> Vector2i:
	var scale := mini(window_size.x / BASE_SIZE.x, window_size.y / BASE_SIZE.y)
	if scale < 1:
		return BASE_SIZE
	return Vector2i(window_size.x / scale, window_size.y / scale)
