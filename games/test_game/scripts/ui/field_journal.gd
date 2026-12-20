extends "res://scripts/ui/journal_art.gd"
## Four visible rows in the smallest 480 x 270 viewport.
signal closed
const ENTRIES := GameProgress.Journal.ENTRIES
const PAGE := 4
const ROW_HEIGHT := 42
var _index := 0
var _first := 0
var _scroll := 0.0


func _ready() -> void:
	MenuButtons.setup([$Back], &"")
	$Back.pressed.connect(_close)
	$Back.focus_entered.connect(queue_redraw)
	$Back.focus_exited.connect(queue_redraw)


func open() -> void:
	show()
	_select(0)
	queue_redraw()


func _close() -> void:
	hide()
	_scroll = 0.0
	SoundEffects.play(&"MenuBack")
	closed.emit()


func _select(index: int) -> void:
	var target := clampi(index, 0, ENTRIES.size() - 1)
	if $Back.has_focus():
		$Back.release_focus()
	if _index != target:
		SoundEffects.play(&"MenuMove")
	_index = target
	_first = clampi(_first, maxi(0, _index - PAGE + 1), _index)
	queue_redraw()


## Wheel factors and trackpad gestures can arrive as fractions of a notch.
func _scroll_by(amount: float) -> void:
	if _scroll * amount < 0:
		_scroll = 0.0
	_scroll += amount
	var rows := int(_scroll)
	if rows == 0:
		return
	_scroll -= rows
	_first = clampi(_first + rows, 0, maxi(0, ENTRIES.size() - PAGE))
	_select(_index + rows)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()
	elif event.is_action_pressed("ui_focus_next") or event.is_action_pressed("ui_focus_prev"):
		if $Back.has_focus():
			_select(_index)
		else:
			$Back.grab_focus()
	elif event.is_action_pressed("ui_down", true):
		if _index == ENTRIES.size() - 1:
			$Back.grab_focus()
		else:
			_select(_index + 1)
	elif event.is_action_pressed("ui_up", true):
		_select(_index if $Back.has_focus() else _index - 1)
	elif event.is_action_pressed("ui_page_down", true):
		_select(_index + PAGE)
	elif event.is_action_pressed("ui_page_up", true):
		_select(_index - PAGE)
	elif event is InputEventKey and event.pressed and event.keycode in [KEY_HOME, KEY_END]:
		_select(0 if event.keycode == KEY_HOME else ENTRIES.size() - 1)
	elif event is InputEventPanGesture:
		_scroll_by(event.delta.y)
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var step := 1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1
		_scroll_by(step * (event.factor if event.factor > 0 else 1.0))
	else:
		return
	get_viewport().set_input_as_handled()


func _draw() -> void:
	var book := GameProgress.journal
	panel(0, 4, 442, 250, INK)
	panel(0, 0, 442, 250, PAPER)
	var wood := get_theme_stylebox("normal", "Button")
	draw_style_box(wood, Rect2(4, 4, 434, 38))
	_heading(18, 31, "Achievements", 28)
	_heading(316, 27, "%d / %d earned" % [book.total(), ENTRIES.size()], 16)
	var ids := ENTRIES.keys()
	for row in mini(PAGE, ids.size()):
		var index := row + _first
		var id: String = ids[index]
		var entry: Array = ENTRIES[id]
		var y := 47 + row * ROW_HEIGHT
		var locked := not book.earned(id)
		panel(12, y, 406, 40, GOLD if index == _index and not $Back.has_focus() else Color("e6c699"), Color("c58557"))
		panel(16, y + 3, 34, 34, WHITE)
		badge(id, 20, y + 7, locked)
		text_at(60, y + 17, entry[0])
		text_at(60, y + 32, entry[1], Color("593549"))
		var state := "Earned"
		if locked:
			state = "Locked" if book.target(id) == 1 else "%d / %d" % [book.progress(id), book.target(id)]
		text_at(349, y + 23, state, TEAL)
	draw_style_box(wood, Rect2(422, 47, 14, 166))
	box(426, 51, 6, 158, Color("773e42"))
	var thumb := clampi(roundi(164.0 * PAGE / ids.size()), 12, 164)
	var offset := roundi(float(_first * (164 - thumb)) / maxi(1, ids.size() - PAGE))
	draw_style_box(get_theme_stylebox("focus", "Button"), Rect2(423, 48 + offset, 12, thumb))
	for i in [-2, 0, 2]:
		box(426, 48 + offset + (thumb >> 1) + i, 6, 1, Color("99533b"))


func _heading(x: int, y: int, label: String, height: int) -> void:
	var stroke := get_theme_color("font_outline_color", "Button")
	draw_string_outline(FONT, Vector2(x, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, height, 2, stroke)
	text_at(x, y, label, get_theme_color("font_color", "Button"), height)
