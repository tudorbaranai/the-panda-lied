extends RefCounted
## Options menu: opens from the pause menu and the death screen, Back returns there,
## every control changes and saves its setting, Reset brings back the defaults.
## Uses its own settings file, so the player's real settings are never touched.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const TEST_SETTINGS := "user://test_settings.cfg"


func _use_test_settings() -> void:
	GameSettings.path = TEST_SETTINGS
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	GameSettings.reset_values()
	GameSettings.apply()


func _clean_up() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SETTINGS))
	GameSettings.reset_values()
	GameSettings.apply()


func _options(t) -> OptionsMenu:
	return t.node("OptionsMenu") as OptionsMenu


## Esc, then Options (third button): Options opens over the paused game, Fullscreen selected.
func _open_from_pause(t) -> void:
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	await t.seconds(0.3)


func _check_vertical_order(t) -> void:
	var options := _options(t)
	var order := ["%FullscreenCheck", "%VolumeSlider", "%MusicSlider", "%EffectsSlider",
			"%ShakeCheck", "%BackButton", "%ResetButton"]
	var initial_shake := GameSettings.screen_shake
	for keys in [[KEY_DOWN, KEY_UP], [KEY_S, KEY_W]]:
		for i in range(1, order.size()):
			await t.tap_key(keys[0])
			t.check(options.get_node(order[i]).has_focus(), "down to " + order[i])
		for i in range(order.size() - 2, -1, -1):
			await t.tap_key(keys[1])
			t.check(options.get_node(order[i]).has_focus(), "up to " + order[i])
	t.check(GameSettings.screen_shake == initial_shake, "moving focus leaves shake unchanged")


func case_vertical_order_from_home(t) -> void:
	await t.open("res://scenes/ui/main_menu.tscn")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	await t.seconds(0.3)
	await _check_vertical_order(t)
	await t.tap_key(KEY_ESCAPE)
	t.check(t.node("%OptionsButton").has_focus(), "Back restores Options focus")


func case_opens_from_pause_and_back_returns(t) -> void:
	_use_test_settings()
	await t.open(LEVEL_01)
	await _open_from_pause(t)
	var pause: PauseMenu = t.node("PauseMenu")
	t.check(_options(t).visible and not pause.visible, "Options replaces the pause menu")
	t.check(t.paused, "the game stays paused")
	t.check(_options(t).get_node("%FullscreenCheck").has_focus(), "Fullscreen is selected first")
	var row: PanelContainer = _options(t).get_node("%FullscreenCheck").get_parent().get_parent()
	t.check(row.theme_type_variation == &"OptionRowFocused", "the selected row is gold")
	await _check_vertical_order(t)
	await t.tap_key(KEY_ESCAPE)
	t.check(not _options(t).visible and pause.visible, "Esc goes back to the pause menu")
	t.check(pause.get_node("%OptionsButton").has_focus(), "Options button is selected again")
	t.check(t.paused, "still paused after Back")
	_clean_up()


func case_opens_from_death_screen_and_back_returns(t) -> void:
	_use_test_settings()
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
	await t.tap_key(KEY_ENTER)
	await t.seconds(0.3)
	var death: DeathScreen = t.node("DeathScreen")
	t.check(_options(t).visible and not death.visible, "Options replaces the death screen")
	await _check_vertical_order(t)
	var back: Button = _options(t).get_node("%BackButton")
	back.grab_focus()
	await t.tap_key(KEY_ENTER)
	t.check(not _options(t).visible and death.visible, "Back goes back to the death screen")
	t.check(death.get_node("%OptionsButton").has_focus(), "Options button is selected again")
	_clean_up()


func case_fullscreen_checkbox_saves(t) -> void:
	_use_test_settings()
	await t.open(LEVEL_01)
	await _open_from_pause(t)
	var check: CheckBox = _options(t).get_node("%FullscreenCheck")
	await t.tap_key(KEY_ENTER)
	t.check(check.button_pressed and GameSettings.fullscreen, "Enter ticks Fullscreen")
	var saved := ConfigFile.new()
	t.check(saved.load(TEST_SETTINGS) == OK and saved.get_value("display", "fullscreen") == true, "fullscreen saved")
	await t.tap_key(KEY_ENTER)
	t.check(not check.button_pressed and not GameSettings.fullscreen, "Enter again unticks it")
	_clean_up()


func case_volume_sliders_change_the_buses(t) -> void:
	_use_test_settings()
	await t.open(LEVEL_01)
	await _open_from_pause(t)
	await t.tap_key(KEY_DOWN)
	t.check(_options(t).get_node("%VolumeSlider").has_focus(), "Down selects Volume")
	var master_expected := GameSettings.DEFAULT_MASTER_VOLUME - 20
	await t.tap_key(KEY_LEFT)
	await t.tap_key(KEY_LEFT)
	t.check(GameSettings.master_volume == master_expected, "two Lefts lower Volume to %d (%d)" % [master_expected, GameSettings.master_volume])
	t.check(_options(t).get_node("%VolumeValue").text == "%d%%" % master_expected, "the value shows it")
	var master := AudioServer.get_bus_index("Master")
	t.check(is_equal_approx(AudioServer.get_bus_volume_db(master), GameSettings.percent_to_db(master_expected)),
		"Master bus follows the slider curve (%.1f dB)" % AudioServer.get_bus_volume_db(master))
	await t.tap_key(KEY_DOWN)
	for i in 10:
		await t.tap_key(KEY_LEFT)
	var music := AudioServer.get_bus_index("Music")
	t.check(music != -1, "the Music bus exists")
	t.check(GameSettings.music_volume == 0 and AudioServer.is_bus_mute(music), "Music at 0 mutes its bus")
	t.check(is_finite(AudioServer.get_bus_volume_db(music)), "Music at 0 keeps a real dB value, not -inf")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_LEFT)
	var effects_expected := GameSettings.DEFAULT_EFFECTS_VOLUME - 10
	t.check(GameSettings.effects_volume == effects_expected, "Effects lowered one step to %d (%d)" % [effects_expected, GameSettings.effects_volume])
	t.check(AudioServer.get_bus_index("Effects") != -1, "the Effects bus exists")
	await t.tap_key(KEY_RIGHT)
	t.check(GameSettings.effects_volume == GameSettings.DEFAULT_EFFECTS_VOLUME, "Right restores Effects")
	_clean_up()


func case_reset_brings_back_defaults(t) -> void:
	_use_test_settings()
	await t.open(LEVEL_01)
	GameSettings.screen_shake = false
	GameSettings.music_volume = 30
	await _open_from_pause(t)
	t.check(not _options(t).get_node("%ShakeCheck").button_pressed, "the menu shows the current values")
	var reset: Button = _options(t).get_node("%ResetButton")
	reset.grab_focus()
	await t.tap_key(KEY_ENTER)
	t.check(GameSettings.screen_shake == GameSettings.DEFAULT_SCREEN_SHAKE, "screen shake back to default")
	t.check(GameSettings.music_volume == GameSettings.DEFAULT_MUSIC_VOLUME, "music back to default")
	t.check(_options(t).get_node("%MusicValue").text == "%d%%" % GameSettings.DEFAULT_MUSIC_VOLUME, "the menu shows it")
	_clean_up()


## The sliders follow a curve: each step sounds like the same change, 50 % is about
## half as loud (-12 dB), 100 % is the mix as made (0 dB).
func case_volume_slider_curve(t) -> void:
	var expected := {100: 0.0, 70: -6.2, 50: -12.0, 30: -20.9, 10: -40.0}
	for percent: int in expected:
		var db := GameSettings.percent_to_db(percent)
		t.check(absf(db - expected[percent]) < 0.1, "%d %% is %.1f dB (%.1f)" % [percent, expected[percent], db])
	var previous := GameSettings.percent_to_db(100)
	for percent in range(90, 0, -10):
		var db := GameSettings.percent_to_db(percent)
		t.check(db < previous - 0.9, "every step down is quieter by at least 1 dB (%d %%: %.1f dB)" % [percent, db])
		previous = db


## The defaults keep the game quiet enough for a laptop at full volume (see the
## loudness targets in the game notes): Volume 80, Music 70, Effects 50.
func case_quiet_defaults(t) -> void:
	_use_test_settings()
	t.check(GameSettings.master_volume == 80 and GameSettings.music_volume == 70 and GameSettings.effects_volume == 50,
		"defaults are 80 / 70 / 50 (%d / %d / %d)" % [GameSettings.master_volume, GameSettings.music_volume, GameSettings.effects_volume])
	_clean_up()


## A settings file from before the slider curve (no version): its volumes go back to
## the defaults, its fullscreen and screen shake are kept; a file saved now keeps everything.
func case_old_settings_reset_once(t) -> void:
	_use_test_settings()
	var old := ConfigFile.new()
	old.set_value("audio", "master", 20)
	old.set_value("audio", "music", 20)
	old.set_value("audio", "effects", 10)
	old.set_value("display", "fullscreen", not GameSettings.DEFAULT_FULLSCREEN)
	old.set_value("gameplay", "screen_shake", not GameSettings.DEFAULT_SCREEN_SHAKE)
	old.save(TEST_SETTINGS)
	GameSettings.load_saved()
	t.check(GameSettings.master_volume == GameSettings.DEFAULT_MASTER_VOLUME and GameSettings.music_volume == GameSettings.DEFAULT_MUSIC_VOLUME
		and GameSettings.effects_volume == GameSettings.DEFAULT_EFFECTS_VOLUME, "an old file's volumes go back to the defaults")
	t.check(GameSettings.fullscreen != GameSettings.DEFAULT_FULLSCREEN and GameSettings.screen_shake != GameSettings.DEFAULT_SCREEN_SHAKE,
		"its fullscreen and screen shake are kept")
	GameSettings.master_volume = 30
	GameSettings.save()
	GameSettings.reset_values()
	GameSettings.load_saved()
	t.check(GameSettings.master_volume == 30, "a file saved now keeps its values (%d)" % GameSettings.master_volume)
	_clean_up()


## Saved settings come back after a restart (load from the file).
func case_settings_survive_a_restart(t) -> void:
	_use_test_settings()
	GameSettings.fullscreen = true
	GameSettings.master_volume = 40
	GameSettings.screen_shake = false
	GameSettings.save()
	GameSettings.reset_values()
	GameSettings.load_saved()
	t.check(GameSettings.fullscreen and GameSettings.master_volume == 40 and not GameSettings.screen_shake,
		"values read back from the file")
	_clean_up()


## Fullscreen left another way (macOS green button): Options shows the real window, and saves it.
func case_fullscreen_follows_the_real_window(t) -> void:
	_use_test_settings()
	await t.open(LEVEL_01)
	t.check(GameSettings.path != "user://settings.cfg", "tests never use the player's settings file")
	GameSettings.fullscreen = true
	GameSettings.save()
	var mode := DisplayServer.window_get_mode()
	t.note("window mode %d" % mode)
	await _open_from_pause(t)
	var real := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	t.check(_options(t).get_node("%FullscreenCheck").button_pressed == real, "the checkbox shows the real window")
	var saved := ConfigFile.new()
	t.check(saved.load(TEST_SETTINGS) == OK and saved.get_value("display", "fullscreen") == real, "the real state is saved")
	_clean_up()
