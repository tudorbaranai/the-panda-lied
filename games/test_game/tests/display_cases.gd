extends RefCounted
## Display: the game fills any window or screen with no black bars (PixelScreen),
## with every game pixel a whole number of screen pixels.

## Common screens: window size -> expected game view.
const SCREENS := {
	Vector2i(1440, 810): Vector2i(480, 270),    # the game's own window, 3x
	Vector2i(1920, 1080): Vector2i(480, 270),   # Full HD laptop or monitor, 4x
	Vector2i(1366, 768): Vector2i(683, 384),    # small Windows laptop, 2x
	Vector2i(1280, 800): Vector2i(640, 400),    # 16:10 laptop, 2x
	Vector2i(2560, 1440): Vector2i(512, 288),   # 1440p monitor, 5x
	Vector2i(3584, 2240): Vector2i(512, 320),   # this Mac in fullscreen, 7x
	Vector2i(3440, 1440): Vector2i(688, 288),   # ultrawide, 5x
	Vector2i(400, 240): Vector2i(480, 270),     # smaller than the game: base view
}


## Each screen gets the view the table says, at one whole scale for both sides,
## leaving less than one game pixel of the screen unused.
func case_view_fills_common_screens(t) -> void:
	for window: Vector2i in SCREENS:
		var view := PixelScreen.view_size_for(window)
		t.check(view == SCREENS[window], "%s -> %s (got %s)" % [window, SCREENS[window], view])
		if window.x < PixelScreen.BASE_SIZE.x:
			continue
		var scale := mini(window.x / view.x, window.y / view.y)
		t.check(view * scale <= window and window - view * scale < Vector2i(scale, scale),
			"%s: %dx fills the screen to the last game pixel" % [window, scale])
		t.check(view.x >= PixelScreen.BASE_SIZE.x and view.y >= PixelScreen.BASE_SIZE.y,
			"%s: the whole 480x270 view still shows" % window)


## The level sizes the game view to its window, and stretching keeps whole pixels.
func case_level_sizes_the_view_to_the_window(t) -> void:
	await t.open()
	var window: Window = t.scene.get_window()
	t.check(PixelScreen._window == window, "the level hands its window to PixelScreen")
	t.check(window.content_scale_size == PixelScreen.view_size_for(window.size),
		"view %s fits window %s" % [window.content_scale_size, window.size])
	t.check(window.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_EXPAND, "stretch aspect is expand")
	t.check(window.content_scale_stretch == Window.CONTENT_SCALE_STRETCH_INTEGER, "integer scaling on")
