class_name MainMenu
extends Node2D
## The screen the game opens on: the winter scene (main_menu_background.tscn)
## blurred behind the title, Play / Options / Achievements / Quit on the left and the credit
## in the bottom-right corner. Play continues from the level the player reached
## (GameProgress; level 1 at first) with the deaths count reset;
## Options opens the same Options panel as the level; Quit closes the game.

## The song the menu plays (the level's song fades out into it).
@export var music: AudioStream = preload("res://assets/audio/music/zane_little_interstellar_fleet_1/interstellar_fleet_1_loop.ogg")
## The level Play starts when no progress is saved (or after the last level).
@export_file("*.tscn") var first_level: String = Level.Campaign.FIRST

## Seconds Quit waits before closing, so its click sound (0.35 s) is heard to the end.
@export var quit_delay: float = 0.4

## What Quit does: closes the game. Tests swap it so Quit doesn't end the test run.
var quit_game: Callable

var _buttons: Array[Button] = []

@onready var _ui: CanvasLayer = $UI
@onready var _play_button: Button = %PlayButton
@onready var _options_button: Button = %OptionsButton
@onready var _awards: Button = %AchievementsButton
@onready var _journal = $Journal/Page
@onready var _quit_button: Button = %QuitButton
@onready var _options_menu: OptionsMenu = $OptionsMenu


func _ready() -> void:
	GameSettings.load_once()
	PixelScreen.watch(get_window())
	SoundEffects.start(get_tree())
	Music.start(get_tree())
	Music.play(music)
	quit_game = get_tree().quit
	preload("res://scripts/ui/unlock.gd").install(self)
	_buttons = [_play_button, _options_button, _awards, _quit_button]
	_awards.pressed.connect(_open_journal)
	_journal.closed.connect(_close_journal)
	MenuButtons.setup(_buttons)
	_play_button.pressed.connect(_on_play_pressed)
	_options_button.pressed.connect(_on_options_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)
	_options_menu.closed.connect(_on_options_closed)
	MenuButtons.focus_quietly.call_deferred(_play_button)


func _on_play_pressed() -> void:
	MenuButtons.set_enabled(_buttons, false)
	Level.total_deaths = 0
	get_tree().change_scene_to_file(GameProgress.continue_level(first_level))


func _on_options_pressed() -> void:
	_ui.hide()
	MenuButtons.set_enabled(_buttons, false)
	_options_menu.open()


func _on_options_closed() -> void:
	_ui.show()
	MenuButtons.set_enabled(_buttons, true)
	MenuButtons.focus_quietly(_options_button)


func _open_journal() -> void:
	_ui.hide()
	MenuButtons.set_enabled(_buttons, false)
	_journal.open()


func _close_journal() -> void:
	_ui.show()
	MenuButtons.set_enabled(_buttons, true)
	MenuButtons.focus_quietly(_awards)


func _on_quit_pressed() -> void:
	MenuButtons.set_enabled(_buttons, false)
	Music.stop_now()  # audio still playing when the game closes shows up as leaked memory
	await get_tree().create_timer(quit_delay).timeout
	SoundEffects.stop_all()
	for i in 3:  # the audio engine lets go of stopped sounds at its next mix
		await get_tree().process_frame
	quit_game.call()
