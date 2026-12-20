class_name PixelScreen
extends RefCounted
## Fills the whole window or screen with the game, with no black bars, on any
## screen size, and keeps every game pixel a whole number of screen pixels.
## It picks the largest whole scale at which the base view (the project's
## viewport size, 480x270) still fits,
## then grows the view to fill the rest. So a bigger or wider screen shows a
## little more of the level around the player instead of black bars.
## Godot's own "expand" aspect only fixes the shape; with integer scaling it
## still leaves borders, so the main menu and the level call watch() and this keeps the view
## sized to the window whenever it changes (fullscreen, resize, other monitor).
## The view never grows past MAX_VIEW, the biggest view every level is built to
## look complete in (a small window at 1x or a very wide screen gets bars instead).
## It checks the size every frame: on macOS the window's size_changed signal
## misses the last step of a resize animation.

## The project's viewport size (Project Settings > Display > Window).
static var base_size := Vector2i(
	ProjectSettings.get_setting("display/window/size/viewport_width"),
	ProjectSettings.get_setting("display/window/size/viewport_height"))

## The most of a level the game ever shows (1.5x the base view). Levels are designed
## so everything inside a view this big is drawn (see the game's level rules).
const MAX_VIEW := Vector2i(720, 405)

static var _window: Window
static var _fitted_size := Vector2i(-1, -1)
static var _watching: bool = false


## Sizes the view to the window now and whenever the window size changes.
static func watch(window: Window) -> void:
	_window = window
	if not _watching:
		_watching = true
		MenuButtons.configure_input()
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
## largest whole scale that still shows the whole base view, at most MAX_VIEW.
## Windows smaller than the base view keep the base view.
static func view_size_for(window_size: Vector2i) -> Vector2i:
	var scale := mini(window_size.x / base_size.x, window_size.y / base_size.y)
	if scale < 1:
		return base_size
	return Vector2i(mini(window_size.x / scale, MAX_VIEW.x), mini(window_size.y / scale, MAX_VIEW.y))
