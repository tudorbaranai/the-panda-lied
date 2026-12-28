class_name MainMenu
extends Control
## Last Light uses the same landscape for Play and Continue. Only an explicit
## confirmation abandons a saved run and clears its spendable balance.

## The song the menu plays (the level's song fades out into it).
@export var music: AudioStream = preload("res://assets/audio/music/zane_little_interstellar_fleet_1/interstellar_fleet_1_loop.ogg")
## The level Play starts when no progress is saved (or after the last level).
@export_file("*.tscn") var first_level: String = Level.Campaign.FIRST

## Seconds Quit waits before closing, so its click sound (0.35 s) is heard to the end.
@export var quit_delay: float = 0.4

## Desktop closes the process. Web must keep the page responsive after exit.
var quit_game: Callable

var _buttons: Array[Button] = []

@onready var _ui: CanvasLayer = $UI
@onready var _play_button: Button = %PlayButton
@onready var _new_run: Button = %NewRunButton
@onready var _dialog: Control = $UI/NewRun
@onready var _cancel: Button = _dialog.get_node("%Cancel")
@onready var _confirm: Button = _dialog.get_node("%Confirm")
@onready var _options_button: Button = %OptionsButton
@onready var _awards: Button = %AchievementsButton
@onready var _journal = $Journal/Page
@onready var _quit_button: Button = %QuitButton
@onready var _play_again: Button = %PlayAgainButton
@onready var _options_menu: OptionsMenu = $OptionsMenu


func _ready() -> void:
	GameSettings.load_once()
	PixelScreen.watch(get_window(), true)
	# The packed subscene root can lose its anchors during binary export.
	$Background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	SoundEffects.start(get_tree())
	Music.prepare_web_sample(Level.DEFAULT_MUSIC)
	Music.start(get_tree())
	Music.play(music)
	_configure_exit(OS.has_feature("web"))
	preload("res://scripts/ui/touch_controls.gd").install(self)
	preload("res://scripts/ui/unlock.gd").install(self)
	var stage := Level.Campaign.number(GameProgress.continue_level(""))
	_buttons = [_play_button, _options_button, _awards, _quit_button]
	if stage > 0:
		_play_button.text = "Continue"
		_new_run.show()
		_buttons.insert(1, _new_run)
		_new_run.pressed.connect(_open_new_run)
	MenuButtons.setup([_confirm])
	MenuButtons.setup([_cancel], &"")
	_cancel.pressed.connect(_cancel_new_run)
	_confirm.pressed.connect(_confirm_new_run)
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
	var level := GameProgress.continue_level(first_level)
	if OS.has_feature("web"):
		# Cover first-frame setup on slow browsers. Also block a second
		# confirmation while New Run is still on screen.
		_dialog.hide()
		var slide := preload("res://scripts/ui/scene_slide.gd").new()
		slide.enter_level(get_tree(), level, _restore_title)
	else:
		get_tree().change_scene_to_file(level)


func _open_new_run() -> void:
	var balance: int = GameProgress.account().bank
	var amount := "1 coin" if balance == 1 else "%d coins" % balance
	_dialog.get_node("%Hearts").text = "Start at level 1 with %d hearts." % GameProgress.MAX_LIVES
	_dialog.get_node("%Warning").text = "You'll lose %s and your progress." % amount
	MenuButtons.set_enabled(_buttons, false)
	$UI/Screen.hide()
	_dialog.show()
	MenuButtons.focus_quietly(_cancel)


func _unhandled_input(event: InputEvent) -> void:
	if _dialog.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel_new_run()


func _cancel_new_run() -> void:
	SoundEffects.play(&"MenuBack")
	_restore_title(_new_run)


func _restore_title(button: Button = null) -> void:
	_dialog.hide()
	$UI/Screen.show()
	MenuButtons.set_enabled(_buttons, true)
	MenuButtons.focus_quietly(button if button else _play_button)


func _confirm_new_run() -> void:
	if GameProgress.clear_checkpoint_and_wallet() != OK:
		_dialog.get_node("%Warning").text = "Couldn't save. New run cancelled."
		MenuButtons.focus_quietly(_cancel)
		return
	_on_play_pressed()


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


func _configure_exit(web: bool) -> void:
	if not web:
		quit_game = get_tree().quit
		return
	_quit_button.text = "Exit game"
	quit_game = _show_replay
	MenuButtons.setup([_play_again])
	_play_again.pressed.connect(_return_to_title)


func _show_replay() -> void:
	# Match a fresh launch without reloading the iframe or clearing the save.
	GameProgress.reset_run()
	for button in _buttons:
		button.hide()
	_play_again.show()
	MenuButtons.focus_quietly(_play_again)


func _return_to_title() -> void:
	_play_again.hide()
	for button in _buttons:
		button.show()
	MenuButtons.set_enabled(_buttons, true)
	Music.play(music)
	MenuButtons.focus_quietly(_play_button)


func _on_quit_pressed() -> void:
	MenuButtons.set_enabled(_buttons, false)
	Music.stop_now()  # audio still playing when the game closes shows up as leaked memory
	await get_tree().create_timer(quit_delay).timeout
	SoundEffects.stop_all()
	for i in 3:  # the audio engine lets go of stopped sounds at its next mix
		await get_tree().process_frame
	quit_game.call()
