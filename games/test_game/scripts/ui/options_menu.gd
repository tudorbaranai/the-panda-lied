class_name OptionsMenu
extends CanvasLayer
## Options panel: fullscreen, volume / music / effects, screen shake, Back and
## Reset to defaults. Every change applies and saves at once (GameSettings).
## Opened from the main menu, the pause menu or the death screen; Back or Esc
## emits closed, and the menu that opened it shows again.

signal closed

## Seconds before the controls react, so the key that opened Options can't change one.
@export var input_delay: float = 0.15

var _controls: Array[Control] = []
## Counts opens, so a delay from an earlier open can't enable the controls early.
var _open_count: int = 0

@onready var _fullscreen_check: CheckBox = %FullscreenCheck
@onready var _volume_slider: HSlider = %VolumeSlider
@onready var _music_slider: HSlider = %MusicSlider
@onready var _effects_slider: HSlider = %EffectsSlider
@onready var _shake_check: CheckBox = %ShakeCheck
@onready var _volume_value: Label = %VolumeValue
@onready var _music_value: Label = %MusicValue
@onready var _effects_value: Label = %EffectsValue
@onready var _back_button: Button = %BackButton
@onready var _reset_button: Button = %ResetButton


func _ready() -> void:
	hide()
	_controls = [_fullscreen_check, _volume_slider, _music_slider, _effects_slider, _shake_check]
	if OS.has_feature("web") and not GameSettings.web_can_fullscreen():
		_row_of(_fullscreen_check).hide()
		_controls.erase(_fullscreen_check)
	for control in _controls:
		_setup_row(control)
	# The narrow shake checkbox sits to the right of Effects. Spatial navigation skips it.
	var order := _controls.duplicate()
	order.append(_back_button)
	order.append(_reset_button)
	for i in range(1, order.size()):
		var above: Control = order[i - 1]
		var below: Control = order[i]
		above.focus_neighbor_bottom = above.get_path_to(below)
		below.focus_neighbor_top = below.get_path_to(above)
	MenuButtons.setup([_back_button], &"")  # close() plays MenuBack, for Esc too
	MenuButtons.setup([_reset_button])
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	_shake_check.toggled.connect(_on_shake_toggled)
	_volume_slider.value_changed.connect(_on_volume_changed)
	_music_slider.value_changed.connect(_on_music_changed)
	_effects_slider.value_changed.connect(_on_effects_changed)
	for slider: HSlider in [_volume_slider, _music_slider, _effects_slider]:
		slider.value_changed.connect(func(_value: float) -> void: SoundEffects.play(&"MenuMove"))
	for check: CheckBox in [_fullscreen_check, _shake_check]:
		check.toggled.connect(func(_on: bool) -> void: SoundEffects.play(&"MenuConfirm"))
	_back_button.pressed.connect(close)
	_reset_button.pressed.connect(_on_reset_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	GameSettings.sync_fullscreen()
	_show_settings()
	_set_enabled(false)
	show()
	_open_count += 1
	var this_open := _open_count
	await get_tree().create_timer(input_delay, true).timeout
	if not visible or this_open != _open_count:
		return
	_set_enabled(true)
	MenuButtons.focus_quietly(_controls[0])


func _process(_delta: float) -> void:
	# Fullscreen is asynchronous. Android Back or the browser can also exit it.
	if visible and OS.has_feature("web"):
		GameSettings.sync_fullscreen()
		_fullscreen_check.set_pressed_no_signal(GameSettings.fullscreen)


func close() -> void:
	SoundEffects.play(&"MenuBack")
	hide()
	_set_enabled(false)
	closed.emit()


func _setup_row(control: Control) -> void:
	var row := _row_of(control)
	control.focus_entered.connect(func() -> void: row.theme_type_variation = &"OptionRowFocused")
	control.focus_entered.connect(MenuButtons.focus_sound)
	control.focus_exited.connect(func() -> void: row.theme_type_variation = &"OptionRow")
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE


## The nearest PanelContainer above the control (its OptionRow), however deep it sits.
func _row_of(control: Control) -> PanelContainer:
	var node := control.get_parent()
	while node != null and not node is PanelContainer:
		node = node.get_parent()
	return node as PanelContainer


func _set_enabled(enabled: bool) -> void:
	for control in _controls:
		control.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
	MenuButtons.set_enabled([_back_button, _reset_button], enabled)


## Puts the saved values into the controls without firing their change signals.
func _show_settings() -> void:
	_fullscreen_check.set_pressed_no_signal(GameSettings.fullscreen)
	_shake_check.set_pressed_no_signal(GameSettings.screen_shake)
	_volume_slider.set_value_no_signal(GameSettings.master_volume)
	_music_slider.set_value_no_signal(GameSettings.music_volume)
	_effects_slider.set_value_no_signal(GameSettings.effects_volume)
	_volume_value.text = "%d%%" % GameSettings.master_volume
	_music_value.text = "%d%%" % GameSettings.music_volume
	_effects_value.text = "%d%%" % GameSettings.effects_volume


func _on_fullscreen_toggled(on: bool) -> void:
	GameSettings.fullscreen = on
	GameSettings.apply_fullscreen()
	if not OS.has_feature("web"):
		GameSettings.save()


func _on_shake_toggled(on: bool) -> void:
	GameSettings.screen_shake = on
	GameSettings.save()


func _on_volume_changed(value: float) -> void:
	GameSettings.master_volume = int(value)
	_volume_value.text = "%d%%" % int(value)
	GameSettings.apply_volumes()
	GameSettings.save()


func _on_music_changed(value: float) -> void:
	GameSettings.music_volume = int(value)
	_music_value.text = "%d%%" % int(value)
	GameSettings.apply_volumes()
	GameSettings.save()


func _on_effects_changed(value: float) -> void:
	GameSettings.effects_volume = int(value)
	_effects_value.text = "%d%%" % int(value)
	GameSettings.apply_volumes()
	GameSettings.save()


func _on_reset_pressed() -> void:
	GameSettings.reset_values()
	GameSettings.apply()
	GameSettings.save()
	_show_settings()
