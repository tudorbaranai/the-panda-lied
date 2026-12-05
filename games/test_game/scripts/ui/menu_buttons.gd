class_name MenuButtons
## Shared button behaviour for every menu: the gold (focused) button follows
## the mouse, dark text on gold drops the outline that white text on wood
## needs, and buttons can be switched off while a menu opens.


static func setup(buttons: Array[Button]) -> void:
	for button in buttons:
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(button.add_theme_constant_override.bind("outline_size", 0))
		button.focus_exited.connect(button.remove_theme_constant_override.bind("outline_size"))


static func set_enabled(buttons: Array[Button], enabled: bool) -> void:
	for button in buttons:
		button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
		button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE
