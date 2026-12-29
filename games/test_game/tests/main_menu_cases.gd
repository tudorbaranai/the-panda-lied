extends RefCounted
## Main menu: the game opens on it, Play starts level 1, Options opens and Back returns,
## Quit closes the game, the pause menu's and death screen's Main menu come back here,
## the credit sits in the bottom-right corner, and the Beacon Bay background fills the biggest view.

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
	var title: TextureRect = t.node("UI/Screen/Title")
	t.check(title.texture.resource_path.ends_with("wordmark.png"), "The Panda Lied title artwork")
	t.check(t.node("%PlayButton").text == "Play" and not t.node("%NewRunButton").visible, "fresh menu shows Play")
	var credit: Label = t.node("%Credit")
	t.check(credit.visible and credit.text == "Made by Infertud", "credit reads Made by Infertud")
	t.check(not t.paused, "the menu doesn't pause the tree")


## Play (Enter on the focused button) starts level 1 with a fresh deaths count.
func case_play_starts_level_one(t) -> void:
	await t.open(MAIN_MENU)
	await t.frames(2)
	await t.tap_key(KEY_ENTER)
	var started: bool = await t.until(func() -> bool: return _current_is(t, LEVEL_01), 2.0)
	t.check(started, "Play opens level_01.tscn")
	if started:
		t.check(t.current_scene.get_progress().deaths == 0, "Play starts a fresh count")
		var player: CharacterBody2D = t.current_scene.get_node("Player")
		var x := player.global_position.x
		await t.hold("move_right", 0.5)
		t.check(player.global_position.x > x + 20.0, "the player can run in the level")


## Play continues from the saved level; a saved level that no longer exists falls back to level 1.
func case_play_continues_from_saved_level(t) -> void:
	GameProgress.save_level(LEVEL_02)
	await t.open(LEVEL_02)
	t.node("Player").die()
	await t.seconds(1.4)
	await t.open(MAIN_MENU)
	await t.frames(2)
	await t.tap_key(KEY_ENTER)
	t.check(await t.until(func() -> bool: return _current_is(t, LEVEL_02), 2.0), "Play opens level 2, where the player got to")
	t.check(t.current_scene.get_progress().deaths == 1, "Home and Continue preserve the lost heart count")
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


## Web keeps the embed alive. Try both menu layouts and exit twice on the same page.
func case_web_exit_and_play_again(t) -> void:
	for saved in [false, true]:
		if saved:
			GameProgress.save_level(LEVEL_02, 14)
		await t.open(MAIN_MENU)
		var menu := _menu(t)
		menu._configure_exit(true)
		var replay: Button = t.node("%PlayAgainButton")
		var exit_button: Button = t.node("%QuitButton")
		t.check(exit_button.text == "Exit game" and not replay.visible, "Web offers Exit game")
		for cycle in 2:
			GameProgress.remember("test_topic")
			for i in (4 if saved else 3):
				await t.tap_key(KEY_DOWN)
			t.check(exit_button.has_focus(), "Exit game is last in the menu")
			await t.tap_key(KEY_ENTER)
			t.check(await t.until(func() -> bool: return replay.has_focus(), 1.0), "Play Again gets focus")
			t.check(not Music.player().playing and not SoundEffects.any_playing(), "exit screen is silent")
			t.check(not GameProgress.asked("test_topic"), "temporary dialogue resets on exit")
			t.check(not exit_button.visible and not t.node("%PlayButton").visible, "menu hides on exit")
			await t.tap_key(KEY_UP)
			t.check(replay.has_focus(), "navigation stays on Play Again")
			await t.tap_key(KEY_SPACE if cycle == 0 else KEY_ENTER)
			t.check(not replay.visible and t.node("%PlayButton").has_focus(), "return with Play or Continue focused")
			t.check(t.node("%NewRunButton").visible == saved, "only saved profiles offer New Run")
			t.check(Music.current_song() == menu.music, "menu music returns")
			t.check(GameProgress.account().bank == (14 if saved else 0), "wallet survives exit")
		await t.tap_key(KEY_ENTER)
		var target := LEVEL_02 if saved else LEVEL_01
		t.check(await t.until(func() -> bool: return _current_is(t, target), 2.0), "Play or Continue opens the right level")


## Pause menu: Esc, then Main menu (fifth button) goes to the main menu, unpaused.
func case_pause_menu_goes_to_main_menu(t) -> void:
	await t.open(LEVEL_01)
	await t.hold("move_right", 0.3)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	for i in 4:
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


func case_slim_home_buttons(t) -> void:
	for saved in [false, true]:
		if saved:
			GameProgress.save_level(LEVEL_02)
		await t.open(MAIN_MENU)
		await t.frames(3)
		var column: VBoxContainer = t.node("UI/Screen/Column")
		var row := 0
		for button: Button in column.get_children():
			if not button.visible:
				continue
			var expected := Rect2(0, row * (20 + 7), 128, 20)
			t.check(button.get_rect() == expected, "%s uses the slim plank at %s" % [button.text, expected])
			row += 1
		t.check(row == (5 if saved else 4), "visible Home buttons")


func case_beacon_bay_has_four_matching_extensions(t) -> void:
	await t.open(MAIN_MENU)
	var art: TextureRect = t.node("Background")
	var material := art.material as ShaderMaterial
	if not t.check(material != null, "title uses the landscape material"):
		return
	var scenery := material.get_shader_parameter("scenery") as Texture2D
	if not t.check(scenery != null, "title has the additional scenery atlas"):
		return
	t.check(art.texture.get_size() == Vector2(720, 406), "Beacon Bay uses the center painting without the outer panorama")
	t.check(scenery.get_size() == art.texture.get_size() * 2, "one full painting per side at the original scale")


func case_beacon_bay_fills_the_view(t) -> void:
	GameProgress.save_level(Level.Campaign.MAP % Level.Campaign.count())
	await t.open(MAIN_MENU)
	var window: Window = t.scene.get_window()
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	var art: TextureRect = t.node("Background")
	t.check(art.expand_mode == TextureRect.EXPAND_IGNORE_SIZE and art.material is ShaderMaterial,
		"the painting can shrink to the viewport without cropping")
	t.check(window.content_scale_stretch == Window.CONTENT_SCALE_STRETCH_FRACTIONAL, "Home scales at any aspect ratio")
	t.check(art.texture.resource_path.ends_with("beacon_bay.png"), "approved Beacon Bay artwork")
	for size in [PixelScreen.base_size, Vector2i(720, 270), Vector2i(480, 405), PixelScreen.MAX_VIEW]:
		window.content_scale_size = size
		await t.frames(3)
		var view := Rect2(Vector2.ZERO, Vector2(size))
		t.check(art.get_global_rect().encloses(view), "art fills %s" % size)
		var column: Rect2 = t.node("UI/Screen/Column").get_global_rect()
		t.check(view.encloses(column) and column.size.x == 128, "saved menu fits %s" % size)
		t.check(not column.intersects(t.node("UI/Screen/Title").get_global_rect()), "title clears buttons")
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


func case_cancel_new_run_preserves_save(t) -> void:
	for coins in [0, 1, 13, 123456]:
		GameProgress.save_level(LEVEL_02)
		var profile := GameProgress.account()
		profile.bank = coins
		profile.lives = 2
		GameProgress.store_account(profile)
		await t.open(MAIN_MENU)
		var before := FileAccess.get_file_as_bytes(GameProgress.path)
		t.check(t.node("%PlayButton").text == "Continue", "saved game uses the plain Continue label")
		await t.tap_key(KEY_DOWN)
		var dialog: Control = t.node("UI/NewRun")
		for key in [KEY_ENTER, KEY_ESCAPE, KEY_Q]:
			await t.tap_key(KEY_ENTER)
			t.check(dialog.visible and dialog.get_node("%Cancel").has_focus(), "Cancel is the safe default")
			t.check(dialog.get_viewport_rect().encloses(dialog.get_node("Panel").get_global_rect()), "warning fits")
			var amount := "1 coin " if coins == 1 else "%d coins " % coins
			t.check(amount in dialog.get_node("%Warning").text, "warning names " + amount)
			await t.tap_key(key)
			t.check(not dialog.visible and t.node("%NewRunButton").has_focus(), "focus returns to New Run")
		t.check(before == FileAccess.get_file_as_bytes(GameProgress.path), "cancel leaves save byte-identical")
		t.check(GameProgress.account().lives == 2, "cancel keeps the current run")


func case_confirm_new_run(t) -> void:
	GameProgress.save_level(LEVEL_02, 13)
	var profile := GameProgress.account()
	profile.owned = [0, 1]
	profile.suit = 1
	profile.lives = 1
	profile.deaths = 4
	profile.hoodie = true
	GameProgress.store_account(profile)
	GameProgress.remember("cards")
	GameProgress.journal.record("dance")
	await t.open(MAIN_MENU)
	await t.tap_key(KEY_S)
	await t.tap_key(KEY_ENTER)
	await t.tap_key(KEY_D)
	t.check(t.node("UI/NewRun/%Confirm").has_focus(), "explicitly select Start New Run")
	t.check(GameProgress.account().bank == 13, "selection alone never spends coins")
	await t.tap_key(KEY_ENTER)
	await t.frames(6)
	t.check(_current_is(t, LEVEL_01), "confirmed restart loads first level")
	var fresh := GameProgress.account()
	t.check(fresh.deaths == 0 and fresh.lives == GameProgress.MAX_LIVES and fresh.bank == 0, "full hearts, empty wallet")
	t.check(GameProgress.continue_level("") == "" and not fresh.hoodie and not GameProgress.asked("cards"), "run cleared")
	t.check(fresh.owned == [0, 1] and fresh.suit == 1, "owned and equipped suits survive")
	GameProgress.journal = null
	t.check(GameProgress.journal.earned("dance"), "achievement survives a profile reload")


func case_winner_plays_with_surplus(t) -> void:
	var profile := GameProgress.account()
	profile.deaths = 3
	GameProgress.store_account(profile)
	GameProgress.save_level("", 18)
	t.check(GameProgress.account().deaths == 0, "finishing clears deaths")
	await t.open(MAIN_MENU)
	t.check(t.node("%PlayButton").text == "Play" and not t.node("%NewRunButton").visible, "no active checkpoint")
	await t.tap_key(KEY_ENTER)
	await t.frames(6)
	t.check(_current_is(t, LEVEL_01) and GameProgress.account().bank == 18, "Play keeps winnings")


func case_held_enter_does_not_restart(t) -> void:
	GameProgress.save_level(LEVEL_02, 5)
	await t.open(MAIN_MENU)
	await t.tap_key(KEY_DOWN)
	var accept := InputEventKey.new()
	accept.keycode = KEY_ENTER
	accept.pressed = true
	t.root.push_input(accept, true)
	await t.frames(5)
	accept.echo = true
	for i in 5:
		t.root.push_input(accept, true)
		await t.frames(2)
	accept.echo = false
	accept.pressed = false
	t.root.push_input(accept, true)
	await t.frames(3)
	t.check(t.node("UI/NewRun/%Cancel").has_focus(), "held Enter leaves Cancel selected")
	t.check(GameProgress.account().bank == 5 and GameProgress.continue_level("") == LEVEL_02, "save intact")
