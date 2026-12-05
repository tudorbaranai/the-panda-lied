class_name DeathScreen
extends CanvasLayer
## "Ouch!" panel shown when the player dies: the level stats block (coins,
## distance with its bar, deaths, time) and Retry / Options / Main menu buttons.
## It keeps running while the game is paused (process mode Always).

signal retry_pressed
signal options_pressed
signal menu_pressed

## Seconds before the buttons react, so a jump press while dying doesn't retry by accident.
@export var input_delay: float = 0.3

@onready var _stats: LevelStats = %LevelStats
@onready var _retry_button: Button = %RetryButton
@onready var _options_button: Button = %OptionsButton
@onready var _menu_button: Button = %MenuButton
@onready var _buttons: Array[Button] = [_retry_button, _options_button, _menu_button]


func _ready() -> void:
	hide()
	_retry_button.pressed.connect(retry_pressed.emit)
	_options_button.pressed.connect(options_pressed.emit)
	_menu_button.pressed.connect(menu_pressed.emit)
	MenuButtons.setup(_buttons)


func open(progress: LevelProgress) -> void:
	_stats.show_progress(progress)
	MenuButtons.set_enabled(_buttons, false)
	show()
	await get_tree().create_timer(input_delay, true).timeout
	MenuButtons.set_enabled(_buttons, true)
	_retry_button.grab_focus()
