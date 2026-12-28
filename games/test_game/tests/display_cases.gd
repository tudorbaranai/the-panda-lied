extends RefCounted
## Desktop gameplay keeps integer zoom where it fits and bounds the camera.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

## Common screens: window size -> expected game view.
const SCREENS := {
	Vector2i(1440, 810): Vector2i(480, 270),    # the game's own window, 3x
	Vector2i(1920, 1080): Vector2i(480, 270),   # Full HD laptop or monitor, 4x
	Vector2i(1366, 768): Vector2i(683, 384),    # small Windows laptop, 2x
	Vector2i(1280, 800): Vector2i(640, 400),    # 16:10 laptop, 2x
	Vector2i(2560, 1440): Vector2i(512, 288),   # 1440p monitor, 5x
	Vector2i(3584, 2240): Vector2i(512, 320),   # this Mac in fullscreen, 7x
	Vector2i(3440, 1440): Vector2i(688, 288),   # ultrawide, 5x
	Vector2i(900, 1200): Vector2i(720, 405),   # portrait
	Vector2i(1600, 450): Vector2i(720, 405),   # 32:9 short window
	Vector2i(400, 240): Vector2i(480, 270),     # smaller than the game: base view
	Vector2i(900, 500): Vector2i(720, 405),     # small window at 1x: capped at the biggest view
	Vector2i(5120, 1440): Vector2i(720, 288),   # super ultrawide, 5x: capped width
}


## Each screen gets the view the table says, at one whole scale for both sides,
## leaving less than one game pixel of the screen unused.
func case_view_fills_common_screens(t) -> void:
	for window: Vector2i in SCREENS:
		var view := PixelScreen.view_size_for(window)
		t.check(view == SCREENS[window], "%s -> %s (got %s)" % [window, SCREENS[window], view])
		if window.x < PixelScreen.base_size.x:
			continue
		var scale := mini(window.x / view.x, window.y / view.y)
		t.check(view.x <= PixelScreen.MAX_VIEW.x and view.y <= PixelScreen.MAX_VIEW.y,
			"%s: never more than the biggest view %s" % [window, PixelScreen.MAX_VIEW])
		var capped := view.x == PixelScreen.MAX_VIEW.x or view.y == PixelScreen.MAX_VIEW.y
		t.check(view * scale <= window and (capped or window - view * scale < Vector2i(scale, scale)),
			"%s: %dx fills the screen to the last game pixel (unless capped)" % [window, scale])
		t.check(view.x >= PixelScreen.base_size.x and view.y >= PixelScreen.base_size.y,
			"%s: the whole 480x270 view still shows" % window)


## The menu can expand beyond the level bounds. A level must undo that policy.
func case_level_sizes_the_view_to_the_window(t) -> void:
	await t.open("res://scenes/ui/main_menu.tscn")
	await t.open(LEVEL_01)
	var window: Window = t.scene.get_window()
	var visible := window.get_visible_rect().size
	t.check(visible.x <= PixelScreen.MAX_VIEW.x and visible.y <= PixelScreen.MAX_VIEW.y,
		"the rendered camera stays within level bounds after Home")
	t.check(PixelScreen._window == window, "the level hands its window to PixelScreen")
	t.check(window.content_scale_size == PixelScreen.view_size_for(window.size),
		"view %s fits window %s" % [window.content_scale_size, window.size])
	t.check(window.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP, "the engine cannot expand beyond the chosen camera")
	var fits := window.size.x >= PixelScreen.base_size.x and window.size.y >= PixelScreen.base_size.y
	t.check((window.content_scale_stretch == Window.CONTENT_SCALE_STRETCH_INTEGER) == fits,
		"whole pixels unless the window is smaller than the base view")


func case_web_zoom_and_limits(t) -> void:
	for screen in [Vector2i(900, 506), Vector2i(1024, 768), Vector2i(843, 390), Vector2i(843, 321)]:
		for density in [1, 2, 3]:
			t.check(PixelScreen.web_size_for(screen * density) == PixelScreen.base_size,
				"%s uses the same browser zoom at %dx" % [screen, density])
	t.check(PixelScreen.web_size_for(Vector2i(3440, 960)) == Vector2i(720, 270), "bound an extreme ultrawide")
	t.check(PixelScreen.web_size_for(Vector2i(950, 930)) == Vector2i(480, 405), "bound a nearly square screen")
	t.check(PixelScreen.web_size_for(Vector2i(3440, 960), true) == PixelScreen.base_size, "the menu art can fill an ultrawide")
	t.check(PixelScreen.web_size_for(Vector2i(900, 1200)) == Vector2i(480, 405), "cap portrait desktop gameplay")
	t.check(PixelScreen.web_size_for(Vector2i(900, 1200), false, true) == PixelScreen.base_size,
		"the touch rotate screen uses the whole frame")
