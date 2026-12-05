class_name PauseMenu
extends CanvasLayer
## Two-panel pause menu opened with Esc: Continue / Retry / Options / Main menu
## on the left, the level name and the level stats block on the right.
## It keeps running while the game is paused (process mode Always);
## Esc again does the same as Continue.

signal continue_pressed
signal retry_pressed
signal options_pressed
signal menu_pressed

## Seconds before the buttons react, so the key that opened the menu can't press one.
@export var input_delay: float = 0.15

@onready var _level_name: Label = %LevelName
@onready var _stats: LevelStats = %LevelStats
@onready var _continue_button: Button = %ContinueButton
@onready var _retry_button: Button = %RetryButton
@onready var _options_button: Button = %OptionsButton
@onready var _menu_button: Button = %MenuButton
@onready var _buttons: Array[Button] = [_continue_button, _retry_button, _options_button, _menu_button]


func _ready() -> void:
	hide()
	_continue_button.pressed.connect(continue_pressed.emit)
	_retry_button.pressed.connect(retry_pressed.emit)
	_options_button.pressed.connect(options_pressed.emit)
	_menu_button.pressed.connect(menu_pressed.emit)
	MenuButtons.setup(_buttons)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		continue_pressed.emit()


func open(level_name: String, progress: LevelProgress) -> void:
	_level_name.text = level_name
	_stats.show_progress(progress)
	MenuButtons.set_enabled(_buttons, false)
	show()
	await get_tree().create_timer(input_delay, true).timeout
	if not visible:
		return
	MenuButtons.set_enabled(_buttons, true)
	_continue_button.grab_focus()


func close() -> void:
	hide()
	MenuButtons.set_enabled(_buttons, false)
