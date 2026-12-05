class_name PauseMenu
extends OverlayMenu
## "Paused" panel opened with Esc, the death screen's twin with Continue on top.
## Esc again does the same as Continue.

signal continue_pressed

@onready var _continue_button: Button = %ContinueButton


func _ready() -> void:
	super()
	_continue_button.pressed.connect(continue_pressed.emit)


func _menu_buttons() -> Array[Button]:
	return [_continue_button, _retry_button, _options_button, _menu_button]


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SoundEffects.play(&"MenuBack")
		continue_pressed.emit()
