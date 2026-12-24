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
