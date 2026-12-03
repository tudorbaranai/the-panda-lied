class_name DeathScreen
extends CanvasLayer
## "Ouch!" panel shown when the player dies: this level's coins and distance,
## deaths across all levels, and Retry / Options / Main menu buttons.
## It keeps running while the game is paused (process mode Always).

signal retry_pressed
signal options_pressed
signal menu_pressed

## Seconds before the buttons react, so a jump press while dying doesn't retry by accident.
@export var input_delay: float = 0.3

@onready var _coins_value: Label = %CoinsValue
@onready var _distance_value: Label = %DistanceValue
@onready var _deaths_value: Label = %DeathsValue
@onready var _retry_button: Button = %RetryButton
@onready var _options_button: Button = %OptionsButton
@onready var _menu_button: Button = %MenuButton


func _ready() -> void:
	hide()
	_retry_button.pressed.connect(retry_pressed.emit)
	_options_button.pressed.connect(options_pressed.emit)
	_menu_button.pressed.connect(menu_pressed.emit)
	# The highlighted (gold) button is the focused one; hovering with the mouse moves the focus.
	# Dark text on gold reads best without the outline that white text on wood needs.
	for button: Button in [_retry_button, _options_button, _menu_button]:
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(button.add_theme_constant_override.bind("outline_size", 0))
		button.focus_exited.connect(button.remove_theme_constant_override.bind("outline_size"))


func open(coins: int, coins_total: int, distance_percent: int, deaths: int) -> void:
	_coins_value.text = "%d / %d" % [coins, coins_total]
	_distance_value.text = "%d%%" % distance_percent
	_deaths_value.text = str(deaths)
	_set_buttons_enabled(false)
	show()
	await get_tree().create_timer(input_delay, true).timeout
	_set_buttons_enabled(true)
	_retry_button.grab_focus()


func _set_buttons_enabled(enabled: bool) -> void:
	for button: Button in [_retry_button, _options_button, _menu_button]:
		button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
