class_name PauseMenu
extends OverlayMenu
## Keep the same paused level and dim layer while browsing achievements.

signal continue_pressed

@onready var _continue_button: Button = %ContinueButton
@onready var _awards: Button = %AchievementsButton
@onready var _journal := $Page


func _ready() -> void:
	super()
	_continue_button.pressed.connect(continue_pressed.emit)
	_awards.pressed.connect(_open_journal)
	_journal.closed.connect(_close_journal)


func _menu_buttons() -> Array[Button]:
	return [_continue_button, _retry_button, _awards, _options_button, _menu_button]


func _open_journal() -> void:
	MenuButtons.set_enabled(_buttons, false)
	$Center.hide()
	_journal.open()


func _close_journal() -> void:
	$Center.show()
	MenuButtons.set_enabled(_buttons, true)
	MenuButtons.focus_quietly(_awards)


func _unhandled_input(event: InputEvent) -> void:
	if visible and not _journal.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		SoundEffects.play(&"MenuBack")
		continue_pressed.emit()
