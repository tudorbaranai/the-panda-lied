class_name MenuButtons
## Only keyboard focus turns wood gold.
## Dark text on gold drops the outline that white text on wood needs.
## Buttons can be switched off while a menu opens.
## Sounds: moving the focus blips (MenuMove), pressing plays press_sound.

## True while a menu gives the focus on opening, which makes no sound.
static var _quiet: bool = false
## On touch, remember where keyboard navigation can resume without giving
## any button focus. Hidden focus alone still paints the gold style on Web.
static var touch_mode := false
static var _keyboard_anchor: Control


static func switch_input(touch: bool, viewport: Viewport) -> void:
	touch_mode = touch
	if touch:
		_keyboard_anchor = viewport.gui_get_focus_owner()
		if _keyboard_anchor:
			_keyboard_anchor.release_focus()
	else:
		if is_instance_valid(_keyboard_anchor) and _keyboard_anchor.is_visible_in_tree() \
				and _keyboard_anchor.focus_mode == Control.FOCUS_ALL:
			focus_quietly(_keyboard_anchor)
		_keyboard_anchor = null


static func configure_input() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var bindings := {"ui_up": KEY_W, "ui_down": KEY_S, "ui_left": KEY_A, "ui_right": KEY_D, "ui_cancel": KEY_Q}
	for action in bindings:
		var key := InputEventKey.new()
		key.keycode = bindings[action]
		if not InputMap.action_has_event(action, key):
			InputMap.action_add_event(action, key)


static func setup(buttons: Array[Button], press_sound: StringName = &"MenuConfirm") -> void:
	for button in buttons:
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.focus_entered.connect(focus_sound)
		if not press_sound.is_empty():
			button.pressed.connect(SoundEffects.play.bind(press_sound))
		button.focus_entered.connect(_look_focused.bind(button, true))
		button.focus_exited.connect(_look_focused.bind(button, false))


static func _look_focused(button: Button, focused: bool) -> void:
	if focused:
		button.add_theme_constant_override("outline_size", 0)
	else:
		button.remove_theme_constant_override("outline_size")


## The blip when the player moves the focus; silent while a menu opens.
static func focus_sound() -> void:
	if not _quiet:
		SoundEffects.play(&"MenuMove")


## Gives a control the focus without the blip, for a menu that just opened.
static func focus_quietly(control: Control) -> void:
	if touch_mode:
		if control.focus_mode == Control.FOCUS_ALL:
			_keyboard_anchor = control
		return
	_quiet = true
	control.grab_focus()
	_quiet = false


static func set_enabled(buttons: Array[Button], enabled: bool) -> void:
	for button in buttons:
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
