class_name MenuButtons
## Shared button behaviour for every menu. Only the focused button is gold:
## the mouse moves the focus, and a hovered button that lost the focus to the
## arrow keys looks like any other wood button (the theme's hover style is wood).
## Dark text on gold drops the outline that white text on wood needs.
## Buttons can be switched off while a menu opens.

const INK := Color(0.243, 0.255, 0.333, 1)


static func setup(buttons: Array[Button]) -> void:
	for button in buttons:
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_look_focused.bind(button, true))
		button.focus_exited.connect(_look_focused.bind(button, false))


## Godot uses the hover text colour even on the focused button while the mouse is on it,
## so the focused button overrides it with the dark ink too.
static func _look_focused(button: Button, focused: bool) -> void:
	if focused:
		button.add_theme_constant_override("outline_size", 0)
		button.add_theme_color_override("font_hover_color", INK)
	else:
		button.remove_theme_constant_override("outline_size")
		button.remove_theme_color_override("font_hover_color")


static func set_enabled(buttons: Array[Button], enabled: bool) -> void:
	for button in buttons:
		button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
