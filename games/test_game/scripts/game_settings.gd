class_name GameSettings
extends RefCounted
## The player's Options: fullscreen, volumes, screen shake. Saved to a small
## file in the user folder and applied when the first scene (the main menu) starts.
## Static, so every scene reads the same values without an autoload.

const DEFAULT_FULLSCREEN := false
const DEFAULT_MASTER_VOLUME := 80
const DEFAULT_MUSIC_VOLUME := 70
const DEFAULT_EFFECTS_VOLUME := 50
const DEFAULT_SCREEN_SHAKE := true

## Version of the saved file. From a file saved by an older version, the volumes are
## replaced with the defaults (2: the volume sliders started following a curve, so an
## old percentage would mean a different loudness); fullscreen and screen shake are kept.
const SETTINGS_VERSION := 2

## Where settings are saved. Tests point it at their own file.
static var path: String = "user://settings.cfg"

static var fullscreen: bool = DEFAULT_FULLSCREEN
## Volumes in percent (0 to 100), for the Master, Music and Effects audio buses.
## The sliders follow a curve (percent_to_db): each step sounds like the same change.
static var master_volume: int = DEFAULT_MASTER_VOLUME
static var music_volume: int = DEFAULT_MUSIC_VOLUME
static var effects_volume: int = DEFAULT_EFFECTS_VOLUME
static var screen_shake: bool = DEFAULT_SCREEN_SHAKE

static var _loaded: bool = false


## Loads the saved settings and applies them, once per run.
static func load_once() -> void:
	if _loaded:
		return
	_loaded = true
	load_saved()
	# Browsers require a fresh gesture. A previous session cannot grant it.
	if OS.has_feature("web"):
		fullscreen = web_fullscreen()
	apply()


static func load_saved() -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		reset_values()
		return
	fullscreen = file.get_value("display", "fullscreen", DEFAULT_FULLSCREEN)
	screen_shake = file.get_value("gameplay", "screen_shake", DEFAULT_SCREEN_SHAKE)
	if file.get_value("meta", "version", 1) < SETTINGS_VERSION:
		master_volume = DEFAULT_MASTER_VOLUME
		music_volume = DEFAULT_MUSIC_VOLUME
		effects_volume = DEFAULT_EFFECTS_VOLUME
		return
	master_volume = clampi(file.get_value("audio", "master", DEFAULT_MASTER_VOLUME), 0, 100)
	music_volume = clampi(file.get_value("audio", "music", DEFAULT_MUSIC_VOLUME), 0, 100)
	effects_volume = clampi(file.get_value("audio", "effects", DEFAULT_EFFECTS_VOLUME), 0, 100)


static func save() -> void:
	var file := ConfigFile.new()
	file.set_value("meta", "version", SETTINGS_VERSION)
	file.set_value("display", "fullscreen", false if OS.has_feature("web") else fullscreen)
	file.set_value("audio", "master", master_volume)
	file.set_value("audio", "music", music_volume)
	file.set_value("audio", "effects", effects_volume)
	file.set_value("gameplay", "screen_shake", screen_shake)
	file.save(path)


static func reset_values() -> void:
	fullscreen = DEFAULT_FULLSCREEN
	master_volume = DEFAULT_MASTER_VOLUME
	music_volume = DEFAULT_MUSIC_VOLUME
	effects_volume = DEFAULT_EFFECTS_VOLUME
	screen_shake = DEFAULT_SCREEN_SHAKE


static func apply() -> void:
	apply_fullscreen()
	apply_volumes()


## Fullscreen on: true fullscreen. Off: back to the maximized window the game starts in.
## A window the player resized by hand is left alone.
static func apply_fullscreen() -> void:
	if OS.has_feature("web"):
		if fullscreen != web_fullscreen():
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		return
	var mode := DisplayServer.window_get_mode()
	var is_fullscreen := mode == DisplayServer.WINDOW_MODE_FULLSCREEN \
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if fullscreen and not is_fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not fullscreen and is_fullscreen:
		_maximize_after_fullscreen()


## Reads the real window back into the setting, in case the player left or entered
## fullscreen another way (the macOS green button, Cmd+Ctrl+F). Saves if it changed.
static func sync_fullscreen() -> void:
	if OS.has_feature("web"):
		fullscreen = web_fullscreen()
		return
	var mode := DisplayServer.window_get_mode()
	var is_fullscreen := mode == DisplayServer.WINDOW_MODE_FULLSCREEN \
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if is_fullscreen != fullscreen:
		fullscreen = is_fullscreen
		save()


## Limit fullscreen to the game document, including when embedded in an iframe.
static func web_fullscreen() -> bool:
	var document := JavaScriptBridge.get_interface("document")
	return document != null and document.fullscreenElement != null


static func web_can_fullscreen() -> bool:
	var document := JavaScriptBridge.get_interface("document")
	return document != null and document.fullscreenEnabled == true


## macOS ignores "maximize" while its leave-fullscreen animation runs and leaves a
## smaller window (so the game draws at a smaller whole-number scale). Ask again
## every quarter second until it sticks, for up to 2 seconds.
static func _maximize_after_fullscreen() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	for attempt in 8:
		if fullscreen:
			return
		var mode := DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_MAXIMIZED:
			return
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
		await tree.create_timer(0.25, true, false, true).timeout


static func apply_volumes() -> void:
	_set_bus_volume("Master", master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("Effects", effects_volume)


## A slider percentage as decibels. Hearing works in ratios, so a straight line from
## 0 to 100 % would barely change anything in the top half and drop off a cliff at
## the bottom. The volume is the percentage squared instead: 100 % = 0 dB,
## 70 % = -6 dB, 50 % = -12 dB (about half as loud), 30 % = -21 dB, 10 % = -40 dB.
static func percent_to_db(percent: int) -> float:
	return linear_to_db(pow(percent / 100.0, 2.0))


static func _set_bus_volume(bus_name: String, percent: int) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index == -1:
		return
	# At 0 only mute: linear_to_db(0) is -inf, which turns later fades into NaN.
	AudioServer.set_bus_mute(index, percent <= 0)
	if percent > 0:
		AudioServer.set_bus_volume_db(index, percent_to_db(percent))
