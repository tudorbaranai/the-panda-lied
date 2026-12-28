extends RefCounted
## Exercise the Web touch path with real press, drag and release events.
## Run through the tests folder so setup.gd isolates both save files.

const Touch := preload("res://scripts/ui/touch_controls.gd")
const HOME := "res://scenes/ui/main_menu.tscn"
const FOREST := "res://scenes/levels/level_02.tscn"
const ORCHARD := "res://scenes/levels/level_04.tscn"
const SHOP := "Wayside/Center/Paper/Rows/"
const TALK := "Wayside/Center/Conversation/Rows/"


func _open(t, path: String = HOME) -> void:
	Touch.testing = true
	await t.open(path)
	await t.frames(3)


func _finger(t, point: Vector2, down: bool, index: int = 0) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = t.root.get_screen_transform() * point
	event.pressed = down
	Input.parse_input_event(event)
	await t.frames(2)


func _tap(t, point: Vector2) -> void:
	await _finger(t, point, true)
	await _finger(t, point, false)


func _control(t, path: String) -> void:
	var target: Control = t.node(path)
	t.check(target.is_visible_in_tree(), path + " visible before tap")
	if target.is_visible_in_tree():
		await _tap(t, target.get_global_rect().get_center())


func _hud(t, action: String) -> void:
	var rect: Rect2 = t.node("TouchControls").get_button_rect(action)
	t.check(rect.has_area(), action + " has a touch target")
	if rect.has_area():
		await _tap(t, rect.get_center())


func _swipe(t, start: Vector2, finish: Vector2) -> void:
	await _finger(t, start, true)
	var previous: Vector2 = t.root.get_screen_transform() * start
	for step in range(1, 5):
		var event := InputEventScreenDrag.new()
		event.index = 0
		event.position = t.root.get_screen_transform() * start.lerp(finish, step / 4.0)
		event.relative = event.position - previous
		event.screen_relative = event.relative
		previous = event.position
		Input.parse_input_event(event)
		await t.frames(2)
	await _finger(t, finish, false)


func case_options_by_touch(t) -> void:
	await _open(t)
	await _control(t, "%OptionsButton")
	await t.frames(15)
	t.check(t.node("OptionsMenu").visible and not t.node("UI").visible, "Options replaces Home")
	await _control(t, "OptionsMenu/%ShakeCheck")
	t.check(not GameSettings.screen_shake, "one tap turns shake off")
	await _control(t, "OptionsMenu/%VolumeSlider")
	t.check(GameSettings.master_volume == 50, "tap the middle of Volume")
	var music: Rect2 = t.node("OptionsMenu/%MusicSlider").get_global_rect()
	await _swipe(t, music.get_center(), Vector2(music.position.x + 1, music.get_center().y))
	t.check(GameSettings.music_volume == 0, "drag Music down to zero")
	var effects: Rect2 = t.node("OptionsMenu/%EffectsSlider").get_global_rect()
	await _tap(t, Vector2(effects.end.x - 1, effects.get_center().y))
	t.check(GameSettings.effects_volume == 100, "tap the high end of Effects")
	await _control(t, "OptionsMenu/%BackButton")
	t.check(t.node("UI").visible and not t.node("OptionsMenu").visible, "Back restores Home")
	GameSettings.load_saved()
	t.check(not GameSettings.screen_shake and GameSettings.master_volume == 50
			and GameSettings.music_volume == 0 and GameSettings.effects_volume == 100, "touch settings persist")


func case_swipe_journal_and_go_back(t) -> void:
	await _open(t)
	await _control(t, "%AchievementsButton")
	var page = t.node("Journal/Page")
	t.check(page.visible and page._first == 0, "journal opens at the first row")
	var center: Vector2 = page.get_global_rect().get_center()
	await _swipe(t, center + Vector2.DOWN * 60, center + Vector2.UP * 60)
	t.check(page.visible and page._first > 0, "swiping up reveals later entries")
	await _control(t, "Journal/Page/Back")
	t.check(not page.visible and t.node("UI").visible, "Back closes the journal")


func case_cancel_new_run_by_touch(t) -> void:
	GameProgress.save_level(FOREST, 14)
	await _open(t)
	var before := FileAccess.get_file_as_bytes(GameProgress.path)
	await _control(t, "%NewRunButton")
	t.check(t.node("UI/NewRun").visible and "14 coins" in t.node("UI/NewRun/%Warning").text,
			"New Run warns about the saved balance")
	await _control(t, "UI/NewRun/%Cancel")
	t.check(not t.node("UI/NewRun").visible and t.node("%PlayButton").is_visible_in_tree()
			and t.node("%PlayButton").text == "Continue",
			"Cancel returns to Continue")
	t.check(before == FileAccess.get_file_as_bytes(GameProgress.path), "Cancel preserves the save")


func case_pause_and_resume_by_touch(t) -> void:
	await _open(t, Level.Campaign.FIRST)
	await _hud(t, "pause")
	await t.frames(15)
	t.check(t.paused and t.node("PauseMenu").visible, "Pause freezes the level")
	await _control(t, "PauseMenu/%ContinueButton")
	t.check(not t.paused and not t.node("PauseMenu").visible, "Resume returns to play")


func case_market_charges_once_per_tap(t) -> void:
	# Two affordable hearts make a duplicate purchase observable.
	GameProgress.save_level(ORCHARD, 30)
	var account := GameProgress.account()
	account.lives = 1
	t.check(GameProgress.store_account(account) == OK, "start with one heart")
	await _open(t, ORCHARD)
	await t.place("Player", t.node("Market").position, 5)
	await _hud(t, "action")
	t.check(t.paused and t.node("Wayside").visible, "action opens Market")
	await _control(t, SHOP + "Life")
	t.check(GameProgress.account().bank == 30, "opening delay blocks an early tap")
	await t.frames(15)
	var life: Vector2 = t.node(SHOP + "Life").get_global_rect().get_center()
	await _finger(t, life, true)
	await _finger(t, life, true, 1)
	await _finger(t, life, false, 1)
	t.check(GameProgress.account().bank == 30, "a second finger cannot confirm the purchase")
	await _finger(t, life, false)
	account = GameProgress.account()
	t.check(account.bank == 15 and account.lives == 2, "one tap buys exactly one heart")
	t.check(t.node(SHOP + "Wallet/Message").text == "15 coins", "Market shows the new balance")
	await _control(t, SHOP + "Back")
	t.check(not t.paused and not t.node("Wayside").visible, "Back leaves the shop")


func case_talk_shortfall_by_touch(t) -> void:
	GameProgress.save_level(FOREST, 1)
	await _open(t, FOREST)
	var panda: TrailGuide = t.node("RedPanda")
	await t.place("Player", panda.position + panda.talk_offset + Vector2.LEFT * 16, 5)
	await _hud(t, "action")
	await t.frames(15)
	t.check(t.paused and t.node(TALK + "Pay").is_visible_in_tree(), "action opens the offer")
	var before := GameProgress.account()
	await _control(t, TALK + "Pay")
	t.check(t.paused and t.node(TALK + "Speaker/Speech/Message").text == panda.shortfall_reply,
			"the panda replies and keeps the offer open")
	t.check(GameProgress.account() == before and not t.scene.has_node("Player/StarTrail"),
			"one coin cannot buy a two-coin trail")
	await _control(t, TALK + "Back")
	t.check(not t.paused and not t.node("Wayside").visible, "No thanks returns to play")


func case_interrupted_confirmation_and_replay(t) -> void:
	GameProgress.save_level(FOREST, 14)
	await _open(t)
	var home := t.scene as MainMenu
	home._configure_exit(true)
	await _control(t, "%NewRunButton")
	var confirm: Vector2 = t.node("UI/NewRun/%Confirm").get_global_rect().get_center()
	await _finger(t, confirm, true)
	t.node("TouchControls").interrupt()
	await _finger(t, confirm, false)
	t.check(t.node("UI/NewRun").visible and GameProgress.account().bank == 14, "interrupted confirm keeps the wallet")
	await _control(t, "UI/NewRun/%Cancel")
	for cycle in 2:
		await _control(t, "%QuitButton")
		await t.frames(40)
		t.check(t.node("UI/Screen/TouchFullscreen").is_visible_in_tree(), "exit keeps fullscreen available")
		await _control(t, "%PlayAgainButton")
		t.check(t.node("%PlayButton").is_visible_in_tree() and GameProgress.account().bank == 14,
				"Web exit and replay keep the save")


func case_market_interruption_and_last_coin(t) -> void:
	GameProgress.save_level(ORCHARD, 14)
	var account := GameProgress.account()
	account.lives = 2
	GameProgress.store_account(account)
	await _open(t, ORCHARD)
	for bank in [14, 15]:
		await t.place("Player", t.node("Market").position, 5)
		await _hud(t, "action")
		await t.frames(15)
		var point: Vector2 = t.node(SHOP + "Life").get_global_rect().get_center()
		await _finger(t, point, true)
		t.node("TouchControls").interrupt()
		await _finger(t, point, false)
		t.check(t.paused and t.node("Wayside").visible and t.scene.get_progress().wallet == bank,
				"interruption stays in Market without buying")
		await _tap(t, point)
		if bank == 14:
			t.check(t.node(SHOP + "Wallet/Message").text == "Need 1 more coin", "one short")
			await _control(t, SHOP + "Back")
			await t.place("Player", t.node("Coins/Coin02").position, 4)
		else:
			t.check(t.scene.get_progress().wallet == 0 and GameProgress.account().lives == 3,
					"14 saved plus one live pickup buys exactly one heart")


func case_journal_follows_finger_and_thumb(t) -> void:
	await _open(t)
	await _control(t, "%AchievementsButton")
	var page = t.node("Journal/Page")
	var menu = t.node("TouchControls")._menu
	var top: Vector2 = page.get_global_position()
	var center: Vector2 = top + Vector2(180, 122)
	menu.begin(t.scene, 1, center)
	menu.drag(1, center - Vector2(0, 17))
	t.check(page.get("_pixels") == 17.0, "a partial row follows the thumb without stepping")
	menu.cancel(1)
	var grip := top + Vector2(429, 62)
	menu.begin(t.scene, 2, grip)
	menu.drag(2, grip + Vector2(0, 147))
	t.check(page._first == page.ENTRIES.size() - page.PAGE, "dragging the scrollbar down reaches Collector")
	menu.drag(2, grip - Vector2(16, 20))
	t.check(page._first == 0, "dragging it up reaches the first entry even outside the rail")
	menu.end(2, grip)
	await _control(t, "Journal/Page/Back")
	t.check(not page.visible, "Back still works after a drag")


func case_big_arrows_and_clear_hero(t) -> void:
	await _open(t, Level.Campaign.FIRST)
	var pad = t.node("TouchControls")._pad
	for size in [Vector2(480, 270), Vector2(770, 360)]:
		pad.layout(size, Rect2(Vector2.ZERO, size))
		var left: Rect2 = pad.keys.left
		var right: Rect2 = pad.keys.right
		t.check(left.size.x >= 64 and left.size.y >= 50 and right.size == left.size, "movement planks enlarged")
		t.check(left.end.x <= 73 and right.position.x >= 89, "spawn sits between the two planks")
		t.check(pad.hit(left.get_center().lerp(right.get_center(), 0.5)) == "", "slide through neutral")


func case_matching_planks_with_cutouts_and_browser_bars(t) -> void:
	await _open(t, Level.Campaign.FIRST)
	var pad = t.node("TouchControls")._pad
	for safe: Rect2 in [Rect2(0, 0, 584, 270), Rect2(31, 0, 528, 257),
			Rect2(0, 7, 643, 247), Rect2(42, 6, 396, 244), Rect2(0, 0, 584, 270)]:
		pad.layout(Vector2(720, 270), safe)
		var left: Rect2 = pad.keys.left
		var right: Rect2 = pad.keys.right
		var jump: Rect2 = pad.keys.jump
		var action: Rect2 = pad.keys.action
		t.check(left.size == right.size and left.position.y == right.position.y,
				"movement controls stay identical at " + str(safe))
		t.check(left.size == Vector2(66, 54) and right.position.x - left.end.x == pad.MOVE_GAP,
				"cutouts never narrow the movement buttons")
		t.check(left.position.x == safe.position.x + 6 and right.end.y == safe.end.y - 12,
				"movement pair follows the bottom left")
		t.check(action.position.x == jump.position.x and action.end.x == jump.end.x
				and action.end.y < jump.position.y and jump.end.x == safe.end.x - 12,
				"action and jump share both edges at " + str(safe))
		for caption in ["Talk", "Shop"]:
			pad.show_keys(caption, ["action"])
			t.check(pad.hit(action.get_center()) == "action" and pad.hit(jump.get_center()) == "jump",
					caption + " has its own hit area above jump")
		pad.show_keys("", [])
		t.check(pad.hit(action.get_center()) == "", "no invisible action tap")


func case_held_controls_keep_wood(t) -> void:
	await _open(t, Level.Campaign.FIRST)
	var pad = t.node("TouchControls")._pad
	var normal: StyleBoxTexture = pad._wood
	var held: StyleBoxTexture = pad._pressed_wood
	t.check(normal.texture == held.texture and normal.region_rect == held.region_rect,
			"pressed controls keep the normal wood plank")
	t.check(held.modulate_color.a > normal.modulate_color.a and held.modulate_color.get_luminance() < normal.modulate_color.get_luminance(),
			"pressed wood is darker and more opaque")
	var right: Vector2 = pad.keys.right.get_center()
	var jump: Vector2 = pad.keys.jump.get_center()
	await _finger(t, right, true, 1)
	await _finger(t, jump, true, 2)
	t.check("right" in pad._held and "jump" in pad._held, "two touches highlight both planks")
	await _finger(t, right, false, 1)
	t.check(pad._held == ["jump"], "releasing movement keeps jump highlighted")
	await _finger(t, jump, false, 2)
	t.check(pad._held.is_empty(), "releasing both restores both planks")


func case_hide_silences_music_only_until_visible(t) -> void:
	await _open(t)
	await t.frames(80)
	var master := AudioServer.get_bus_index("Master")
	var starting_mute := AudioServer.is_bus_mute(master)
	var player := Music.player()
	t.check(player.playing, "music starts on Home")
	for muted in [false, true]:
		AudioServer.set_bus_mute(master, muted)
		Music.set_page_hidden(true)
		Music.set_page_hidden(true)
		t.check(AudioServer.is_bus_mute(master) and player.stream_paused, "hidden stops audio and the song clock")
		Music.set_page_hidden(false)
		Music.set_page_hidden(false)
		t.check(AudioServer.is_bus_mute(master) == muted and not player.stream_paused, "restore once and keep the player's mute")
	player.stream_paused = true
	Music.set_page_hidden(true)
	Music.set_page_hidden(false)
	t.check(player.stream_paused, "a previously paused song stays paused")
	player.stream_paused = false
	AudioServer.set_bus_mute(master, starting_mute)


func case_safe_corners_after_resize(t) -> void:
	await _open(t, Level.Campaign.FIRST)
	var pad = t.node("TouchControls")._pad
	pad.caption = "Talk"
	for bounds in [Rect2(0, 0, 480, 360), Rect2(31, 8, 553, 246), Rect2(0, 0, 695, 252)]:
		pad.layout(Vector2(720, 360), bounds)
		for key in pad.keys:
			var button: Rect2 = pad.keys[key]
			t.check(bounds.encloses(button) and pad.hit(button.get_center()) == key, key + " fits inside safe bounds and responds")
		t.check(pad.keys.left.position.x == bounds.position.x + 6, "movement anchored to usable left")
		t.check(pad.keys.left.size == pad.MOVE and pad.keys.right.size == pad.MOVE,
			"browser chrome moves the pair without narrowing either plank")
		t.check(pad.keys.left.end.y == bounds.end.y - 12 and pad.keys.jump.end.y == pad.keys.left.end.y,
			"both thumbs stay on the same baseline above the browser bar")


func case_fullscreen_shortcut_home_and_replay(t) -> void:
	await _open(t)
	var icon := t.node("UI/Screen/TouchFullscreen") as Button
	t.check(icon.text.is_empty() and icon.size.x == icon.size.y and icon.is_visible_in_tree(), "square icon on Home")
	t.check(icon.size.x >= 34 and icon.size.x < 40, "slightly smaller fullscreen shortcut")
	for state in ["focus", "pressed", "hover_pressed"]:
		t.check(icon.get_theme_stylebox(state) == icon.get_theme_stylebox("normal"),
				"fullscreen retains wood on " + state)
	await _tap(t, icon.get_global_rect().get_center())
	t.check(t.node("%PlayButton").is_visible_in_tree(), "tapping fullscreen stays on Home")
	await _control(t, "%OptionsButton")
	t.check(not icon.is_visible_in_tree(), "Options has its own setting")
	t.scene.get_node("OptionsMenu").close()
	await t.frames(3)
	t.scene._show_replay()
	await t.frames(3)
	t.check(icon.is_visible_in_tree(), "same shortcut on replay")
	await _tap(t, icon.get_global_rect().get_center())
	t.check(t.node("%PlayAgainButton").is_visible_in_tree(), "fullscreen leaves Play Again available")


func case_fractional_pixel_density(t) -> void:
	var browser := preload("res://scripts/ui/touch_browser.gd")
	var css := Vector2(843, 390)
	for density: float in [1.0, 1.25, 1.5, 2.625, 2.75, 3.0]:
		var buffer := (css * density).floor()
		var scale := browser.canvas_scale(buffer, css)
		t.check((css * scale).is_equal_approx(buffer), "map the bottom-right corner at %sx" % density)
		var inset := Vector2(36, 18)
		t.check(((css - inset) * scale).is_equal_approx(buffer - inset * scale), "preserve cutout and gesture margins")


func case_touch_focus_and_press_feedback(t) -> void:
	await _open(t)
	var play := t.node("%PlayButton") as Button
	var options := t.node("%OptionsButton") as Button
	t.check(not play.has_focus() and play.get_theme_constant("outline_size") == 2,
			"no gold selection or missing outline on touch")
	await t.tap_key(KEY_DOWN)
	t.check(options.has_focus() and options.get_theme_constant("outline_size") == 0,
			"keyboard starts at Play and moves to Options with visible focus")
	var point := options.get_global_rect().get_center()
	await _finger(t, point, true)
	t.check(not options.has_focus() and options.get_theme_constant("outline_size") == 2,
			"switching to touch hides keyboard selection")
	t.check(is_equal_approx(options.modulate.r, 0.9), "pressed menu darkens")
	await _finger(t, Vector2(4, 4), false)
	t.check(options.modulate == Color.WHITE and t.node("UI").visible,
			"release outside restores wood without activating")
	await _finger(t, point, true)
	t.node("TouchControls").interrupt()
	await _finger(t, point, false)
	t.check(options.modulate == Color.WHITE and t.node("UI").visible,
			"interruption restores idle state and cancels activation")
	await _control(t, "%OptionsButton")
	await t.frames(15)
	var row: Control = t.node("OptionsMenu/%FullscreenCheck").get_parent().get_parent()
	t.check(row.theme_type_variation == &"OptionRow", "no preselected option")
	var shake := t.node("OptionsMenu/%ShakeCheck") as CheckBox
	var checkbox := shake.get_global_rect().get_center()
	await _finger(t, checkbox, true)
	t.check(is_equal_approx(shake.get_parent().modulate.r, 0.9), "pressed row darkens")
	await _finger(t, checkbox, false)
	t.check(shake.get_parent().modulate == Color.WHITE, "setting tint clears on release")
	t.check(not shake.has_focus() and shake.get_parent().get_parent().theme_type_variation == &"OptionRow",
			"toggling a checkbox leaves no yellow row")
	await t.tap_key(KEY_UP)
	t.check(t.node("OptionsMenu/%EffectsSlider").has_focus(), "keyboard navigation resumes where touch left off")


func case_thumb_misses_and_simultaneous_jump(t) -> void:
	await _open(t, Level.Campaign.FIRST)
	var pad = t.node("TouchControls")._pad
	var right: Rect2 = pad.keys.right
	var jump: Rect2 = pad.keys.jump
	var run_point := right.end + Vector2(8, 8)
	var jump_point := jump.end + Vector2(9, 9)
	await _finger(t, run_point, true, 1)
	await _finger(t, jump_point, true, 2)
	var player := t.node("Player") as Player
	t.check(player.touch_direction == 1 and player.velocity.y < 0, "near misses still make a running jump")
	await _finger(t, jump_point, false, 2)
	await _finger(t, run_point, false, 1)
	t.check(player.touch_direction == 0, "no stuck movement after forgiving hit")
	pad.layout(Vector2(584, 270), Rect2(31, 0, 528, 257))
	for key in ["left", "right", "jump"]:
		var rect: Rect2 = pad.keys[key]
		t.check(pad.hit(Vector2(rect.get_center().x, 256)) == key, key + " accepts bottom edge")
		t.check(pad.hit(Vector2(rect.get_center().x, rect.position.y - 10)) == key, key + " accepts high tap")
	t.check(pad.hit(pad.keys.left.position + Vector2(-10, 12)) == "left", "outer left edge")
	pad.show_keys("Talk", [])
	t.check(pad.hit(pad.keys.action.get_center()) == "action" and pad.hit(pad.keys.jump.position) == "jump",
			"expanded Jump never steals Talk")
	t.check(pad.hit(Vector2(290, 252)) == "", "middle of screen stays free")
