extends RefCounted
## Main menu: the game opens on it, Play starts level 1, Options opens and Back returns,
## Quit closes the game, the pause menu's and death screen's Main menu come back here,
## the credit sits in the bottom-right corner, and the winter background fills the biggest view.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"
const LEVEL_02 := "res://scenes/levels/level_02.tscn"
const MAIN_MENU := "res://scenes/ui/main_menu.tscn"
const THEME_PATH := "res://assets/themes/ui_theme.tres"


func _menu(t) -> MainMenu:
	return t.scene as MainMenu


func _current_is(t, path: String) -> bool:
	return t.current_scene != null and t.current_scene.scene_file_path == path


## The game starts on the main menu with Play selected, the title and the credit shown.
func case_game_opens_on_the_main_menu(t) -> void:
	await t.open()
	t.check(_menu(t) != null, "the start scene is the main menu (%s)" % ProjectSettings.get_setting("application/run/main_scene"))
	if _menu(t) == null:
		return
	t.check(t.node("%PlayButton").has_focus(), "Play has the focus")
	t.check(t.node("UI/Screen/Column/TitleTop").text + " " + t.node("UI/Screen/Column/TitleBottom").text == "Test Game", "title reads Test Game")
	var credit: Label = t.node("%Credit")
	t.check(credit.visible and credit.text == "Made by Infertud", "credit reads Made by Infertud")
	t.check(not t.paused, "the menu doesn't pause the tree")


## Play (Enter on the focused button) starts level 1 with a fresh deaths count.
func case_play_starts_level_one(t) -> void:
	Level.total_deaths = 5
	await t.open(MAIN_MENU)
	await t.frames(2)
	await t.tap_key(KEY_ENTER)
	var started: bool = await t.until(func() -> bool: return _current_is(t, LEVEL_01), 2.0)
	t.check(started, "Play opens level_01.tscn")
	t.check(Level.total_deaths == 0, "deaths count starts at 0 (%d)" % Level.total_deaths)
	if started:
		var player: CharacterBody2D = t.current_scene.get_node("Player")
		var x := player.global_position.x
		await t.hold("move_right", 0.5)
		t.check(player.global_position.x > x + 20.0, "the player can run in the level")


## Play continues from the saved level; a saved level that no longer exists falls back to level 1.
func case_play_continues_from_saved_level(t) -> void:
	GameProgress.save_level(LEVEL_02)
	await t.open(MAIN_MENU)
	await t.frames(2)
	await t.tap_key(KEY_ENTER)
	t.check(await t.until(func() -> bool: return _current_is(t, LEVEL_02), 2.0), "Play opens level 2, where the player got to")
	GameProgress.save_level("res://scenes/levels/level_99.tscn")
	await t.open(MAIN_MENU)
	await t.frames(2)
	await t.tap_key(KEY_ENTER)
	t.check(await t.until(func() -> bool: return _current_is(t, LEVEL_01), 2.0), "a missing saved level starts level 1")


## Options hides the menu column; Esc (Back) shows it again with Options selected.
func case_options_opens_and_back_returns(t) -> void:
	await t.open(MAIN_MENU)
	await t.frames(2)
	await t.tap_key(KEY_DOWN)
	t.check(t.node("%OptionsButton").has_focus(), "Down selects Options")
	await t.tap_key(KEY_ENTER)
	await t.seconds(0.3)
	var options: OptionsMenu = t.node("OptionsMenu")
	var ui: CanvasLayer = t.node("UI")
	t.check(options.visible and not ui.visible, "Options replaces the menu")
	t.check(options.get_node("%FullscreenCheck").has_focus(), "Fullscreen is selected first")
	await t.tap_key(KEY_ESCAPE)
	t.check(not options.visible and ui.visible, "Esc goes back to the main menu")
	t.check(t.node("%OptionsButton").has_focus(), "Options is selected again")
	await t.tap_key(KEY_UP)
	t.check(t.node("%PlayButton").has_focus(), "the buttons work again after Back")


## Quit (fourth button) closes the game. The test swaps the quit action so the run goes on.
func case_quit_closes_the_game(t) -> void:
	await t.open(MAIN_MENU)
	await t.frames(2)
	var quits: Array[int] = [0]
	var audio_at_quit: Array[bool] = [false]
	_menu(t).quit_game = func() -> void:
		quits[0] += 1
		audio_at_quit[0] = SoundEffects.any_playing() or Music.player().playing
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	t.check(t.node("%QuitButton").has_focus(), "Down three times selects Quit")
	await t.tap_key(KEY_ENTER)
	t.check(quits[0] == 0, "Quit waits for its click sound")
	t.check(Music.player() != null and not Music.player().playing, "Quit stops the music before the game closes")
	await t.seconds(_menu(t).quit_delay * 0.5)
	t.check(quits[0] == 0 and SoundEffects.player_of(&"MenuConfirm").playing, "the click is still playing halfway through the wait")
	await t.seconds(_menu(t).quit_delay)
	t.check(quits[0] == 1, "then asks the game to close once (%d)" % quits[0])
	t.check(not audio_at_quit[0], "no sound or song is playing when the game closes (it would show up as leaked memory)")


## The menu sets its quit action to the tree's quit (a swapped one is only for tests).
func case_quit_uses_the_tree_quit(t) -> void:
	await t.open(MAIN_MENU)
	var quit_action: Callable = _menu(t).quit_game
	t.check(quit_action.get_object() == t and quit_action.get_method() == &"quit", "Quit calls SceneTree.quit")


## Pause menu: Esc, then Main menu (fourth button) goes to the main menu, unpaused.
func case_pause_menu_goes_to_main_menu(t) -> void:
	await t.open(LEVEL_01)
	await t.hold("move_right", 0.3)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	for i in 3:
		await t.tap_key(KEY_DOWN)
	t.check(t.node("PauseMenu/Center/Panel/Rows/MenuButton").has_focus(), "Main menu is selected")
	await t.tap_key(KEY_ENTER)
	var back: bool = await t.until(func() -> bool: return _current_is(t, MAIN_MENU), 2.0)
	t.check(back, "Main menu opens the main menu")
	t.check(not t.paused, "the game is unpaused")
	if back:
		await t.frames(2)
		t.check(t.current_scene.get_node("%PlayButton").has_focus(), "Play has the focus")


## Death screen: Main menu (third button) goes to the main menu, unpaused.
func case_death_screen_goes_to_main_menu(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node("Player")
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place("Player", spikes.global_position + Vector2(0, -40), 0)
	await t.until(func() -> bool: return player.is_dead, 2.0)
	await t.until(func() -> bool: return t.paused, 3.0)
	await t.seconds(0.4)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	t.check(t.node("DeathScreen/Center/Panel/Rows/MenuButton").has_focus(), "Main menu is selected")
	await t.tap_key(KEY_ENTER)
	var back: bool = await t.until(func() -> bool: return _current_is(t, MAIN_MENU), 2.0)
	t.check(back, "Main menu opens the main menu")
	t.check(not t.paused, "the game is unpaused")


## Every text uses the theme font at a crisp size; the credit sits in the bottom-right
## corner and doesn't touch the menu column, at the smallest and the biggest view.
func case_layout_and_text(t) -> void:
	await t.open(MAIN_MENU)
	var theme: Theme = load(THEME_PATH)
	var screen: Control = t.node("UI/Screen")
	t.check(screen.theme == theme, "the menu uses ui_theme.tres")
	for control in screen.find_children("*", "Control", true, false):
		if control is Label or control is Button:
			var size: int = control.get_theme_font_size("font_size")
			t.check(size % 16 == 0 and control.get_theme_font("font") == theme.default_font,
				"%s: BoldPixels at %d" % [control.name, size])
	var window: Window = t.scene.get_window()
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	for view: Vector2i in [Vector2i(480, 270), PixelScreen.MAX_VIEW]:
		window.content_scale_size = view
		await t.frames(3)
		var credit: Rect2 = t.node("%Credit").get_global_rect()
		var column: Rect2 = t.node("UI/Screen/Column").get_global_rect()
		var view_rect := Rect2(Vector2.ZERO, Vector2(view))
		t.check(view_rect.encloses(credit) and view_rect.encloses(column), "%s: column and credit on screen" % view)
		t.check(view_rect.end.x - credit.end.x <= 12.0 and view_rect.end.y - credit.end.y <= 12.0,
			"%s: credit in the bottom-right corner (%s)" % [view, credit])
		t.check(not credit.intersects(column), "%s: credit clear of the column" % view)
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	PixelScreen.fit()


## The winter background looks finished in the biggest view: ground at both sides
## and below the bottom edge, the haze covering the whole width.
func case_background_fills_the_biggest_view(t) -> void:
	await t.open(MAIN_MENU)
	var window: Window = t.scene.get_window()
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	window.content_scale_size = PixelScreen.MAX_VIEW
	await t.frames(3)
	var camera: Camera2D = t.node("Background/Camera2D")
	var size := Vector2(PixelScreen.MAX_VIEW)
	var view := Rect2(camera.get_screen_center_position() - size / 2.0, size)
	var terrain: TileMapLayer = t.node("Background/Terrain")
	var used := terrain.get_used_rect()
	var tile := Vector2(terrain.tile_set.tile_size)
	var ground := Rect2(Vector2(used.position) * tile, Vector2(used.size) * tile)
	t.note("view %s, tiles %s" % [view, ground])
	t.check(ground.position.x <= view.position.x and ground.end.x >= view.end.x, "tiles span the whole width")
	t.check(ground.end.y >= view.end.y, "ground reaches below the bottom edge")
	var haze: Sprite2D = t.node("Background/Sky/Haze")
	var haze_rect := haze.get_global_transform() * haze.get_rect()
	t.check(haze_rect.position.x <= view.position.x and haze_rect.end.x >= view.end.x, "haze covers the whole width")
	t.check(haze_rect.end.y >= view.end.y, "haze reaches the bottom edge")
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	PixelScreen.fit()


func case_pointer_cannot_steal_focus_or_click(t) -> void:
	await t.open(MAIN_MENU)
	await t.frames(2)
	var viewport: Viewport = t.scene.get_viewport()
	var options_button: Button = t.node("%OptionsButton")
	var motion := InputEventMouseMotion.new()
	motion.position = options_button.get_global_rect().get_center()
	viewport.push_input(motion, true)
	await t.frames(2)
	t.check(t.node("%PlayButton").has_focus(), "hover leaves keyboard focus alone")
	var play_center: Vector2 = t.node("%PlayButton").get_global_rect().get_center()
	motion = InputEventMouseMotion.new()
	motion.position = play_center
	viewport.push_input(motion, true)
	await t.frames(2)
	for pressed in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = play_center
		click.pressed = pressed
		viewport.push_input(click, true)
		await t.frames(1)
	t.check(_current_is(t, MAIN_MENU), "clicking Play does nothing")
	await t.tap_key(KEY_S)
	t.check(options_button.has_focus(), "S selects Options")
	await t.tap_key(KEY_ENTER)
	await t.frames(15)
	await t.tap_key(KEY_S)
	var slider: HSlider = t.node("OptionsMenu/%VolumeSlider")
	var start := slider.value
	await t.tap_key(KEY_D)
	t.check(slider.value > start, "D raises volume")
	await t.tap_key(KEY_A)
	t.check(slider.value == start, "A lowers volume")
	await t.tap_key(KEY_Q)
	t.check(options_button.has_focus(), "Q closes Options")
	await t.tap_key(KEY_W)
	t.check(t.node("%PlayButton").has_focus(), "W selects Play")
