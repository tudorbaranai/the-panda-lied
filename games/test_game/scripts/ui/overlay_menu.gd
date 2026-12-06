class_name OverlayMenu
extends CanvasLayer
## Shared by the death screen and the pause menu: one paper panel with a title,
## the level stats block and a column of buttons, shown over the paused game.
## Runs while the game is paused (process mode Always, set in the scenes).

signal retry_pressed
signal options_pressed
signal menu_pressed

## Seconds before the buttons react, so a key pressed as the menu opens can't press one.
@export var input_delay: float = 0.3

var _buttons: Array[Button] = []
## Counts opens, so a delay from an earlier open can't enable the buttons early.
var _open_count: int = 0

@onready var _stats: LevelStats = %LevelStats
@onready var _retry_button: Button = %RetryButton
@onready var _options_button: Button = %OptionsButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	hide()
	_retry_button.pressed.connect(retry_pressed.emit)
	_options_button.pressed.connect(options_pressed.emit)
	_menu_button.pressed.connect(menu_pressed.emit)
	_buttons = _menu_buttons()
	MenuButtons.setup(_buttons)


## The buttons top to bottom; the first one gets the focus when the menu opens.
func _menu_buttons() -> Array[Button]:
	return [_retry_button, _options_button, _menu_button]


func open(progress: LevelProgress) -> void:
	_stats.show_progress(progress)
	MenuButtons.set_enabled(_buttons, false)
	show()
	_open_count += 1
	var this_open := _open_count
	await get_tree().create_timer(input_delay, true).timeout
	if not visible or this_open != _open_count:
		return
	MenuButtons.set_enabled(_buttons, true)
	MenuButtons.focus_quietly(_buttons[0])


func close() -> void:
	hide()
	MenuButtons.set_enabled(_buttons, false)


## Shows the menu again when Options closes, with Options focused and no input delay.
func return_from_options() -> void:
	show()
	MenuButtons.set_enabled(_buttons, true)
	MenuButtons.focus_quietly(_options_button)
