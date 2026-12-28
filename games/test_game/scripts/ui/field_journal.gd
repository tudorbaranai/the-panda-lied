extends "res://scripts/ui/journal_art.gd"
## Four visible rows in the smallest 480 x 270 viewport.
signal closed
const ENTRIES := GameProgress.Journal.ENTRIES
const PAGE := 4
const ROW_HEIGHT := 42
var _index := 0
var _first := 0
var _scroll := 0.0
const RAIL := Rect2(423, 48, 12, 164)
const Art := preload("res://scripts/ui/journal_art.gd")
var _rows := Art.new()
var _pixels := 0.0
var _speed := 0.0
var _last_y := 0.0
var _last_ms := 0
var _grip := -1.0


func _ready() -> void:
	MenuButtons.setup([$Back], &"")
	$Back.pressed.connect(_close)
	$Back.focus_entered.connect(_rows.queue_redraw)
	$Back.focus_exited.connect(_rows.queue_redraw)
	# Clip just the moving entries. The header, rail and Back stay fixed.
	_rows.position = Vector2(12, 47)
	_rows.size = Vector2(406, PAGE * ROW_HEIGHT - 2)
	_rows.clip_contents = true
	_rows.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_rows)
	_rows.draw.connect(_draw_rows)
	set_process(false)


func open() -> void:
	$Earned.text = "%d / %d earned" % [GameProgress.journal.total(), ENTRIES.size()]
	show()
	_select(0)
	queue_redraw()


func _close() -> void:
	set_process(false)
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
	set_process(false)
	_set_pixels(_first * ROW_HEIGHT)


func _limit() -> int:
	return maxi(0, ENTRIES.size() - PAGE) * ROW_HEIGHT


func _thumb() -> Rect2:
	var height := clampi(roundi(RAIL.size.y * PAGE / ENTRIES.size()), 12, int(RAIL.size.y))
	var offset := roundf(_pixels * (RAIL.size.y - height) / maxi(1, _limit()))
	return Rect2(RAIL.position + Vector2.DOWN * offset, Vector2(RAIL.size.x, height))


func _set_pixels(value: float) -> void:
	_pixels = clampf(value, 0, _limit())
	_first = floori(_pixels / ROW_HEIGHT)
	_index = clampi(_index, _first, _first + PAGE - 1)
	queue_redraw()
	_rows.queue_redraw()


func touch_begin(point: Vector2) -> void:
	set_process(false)
	_speed = 0.0
	_scroll = 0.0
	_last_y = point.y
	_last_ms = Time.get_ticks_msec()
	_grip = -1.0
	if RAIL.grow(10).has_point(point):
		var thumb := _thumb()
		_grip = clampf(point.y - thumb.position.y, 0, thumb.size.y)
		if not thumb.grow(5).has_point(point):
			_grip = thumb.size.y / 2
			touch_drag(point)


func touch_drag(point: Vector2) -> void:
	if _grip >= 0:
		var travel := RAIL.size.y - _thumb().size.y
		_set_pixels((point.y - RAIL.position.y - _grip) * _limit() / maxf(1, travel))
	elif point.y != _last_y:
		var now := Time.get_ticks_msec()
		var dy := _last_y - point.y
		var instant := dy * 1000 / maxi(8, now - _last_ms)
		_speed = lerpf(_speed, clampf(instant, -1050, 1050), 0.6)
		_last_ms = now
		_last_y = point.y
		_set_pixels(_pixels + dy)


func touch_end(canceled: bool) -> void:
	if canceled or _grip >= 0 or Time.get_ticks_msec() - _last_ms > 85:
		_speed = 0
	_grip = -1
	set_process(not canceled and is_visible_in_tree())


func _process(delta: float) -> void:
	# Glide after a flick, then settle on a complete row. Never coast past an end.
	if absf(_speed) > 60:
		var decay := exp(-6 * delta)
		_set_pixels(_pixels + _speed * (1 - decay) / 6)
		_speed *= decay
		if _pixels == 0 or _pixels == _limit():
			_speed = 0
	else:
		var target := snappedf(_pixels, ROW_HEIGHT)
		_set_pixels(move_toward(_pixels, target, 165 * delta))
		if _pixels == target:
			set_process(false)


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
	panel(0, 4, 442, 250, INK)
	panel(0, 0, 442, 250, PAPER)
	var wood := get_theme_stylebox("normal", "Button")
	draw_style_box(wood, Rect2(4, 4, 434, 38))
	draw_style_box(wood, Rect2(422, 47, 14, 166))
	box(426, 51, 6, 158, Color("773e42"))
	var thumb := _thumb()
	draw_style_box(get_theme_stylebox("focus", "Button"), thumb)
	for i in [-2, 0, 2]:
		box(426, floori(thumb.get_center().y) + i, 6, 1, Color("99533b"))


func refresh_selection() -> void:
	_rows.queue_redraw()


func _draw_rows() -> void:
	var book := GameProgress.journal
	var ids := ENTRIES.keys()
	for row in mini(PAGE + 1, ids.size() - _first):
		var index := row + _first
		var id: String = ids[index]
		var entry: Array = ENTRIES[id]
		var y := index * ROW_HEIGHT - roundi(_pixels)
		var locked := not book.earned(id)
		var selected: bool = not MenuButtons.touch_mode and index == _index and not $Back.has_focus()
		_rows.panel(0, y, 406, 40, GOLD if selected else Color("e6c699"), Color("c58557"))
		_rows.panel(4, y + 3, 34, 34, WHITE)
		_rows.badge(id, 8, y + 7, locked)
		_rows.text_at(48, y + 17, entry[0])
		_rows.text_at(48, y + 32, entry[1], Color("593549"))
		var state := "Earned"
		if locked:
			state = "Locked" if book.target(id) == 1 else "%d / %d" % [book.progress(id), book.target(id)]
		_rows.text_at(337, y + 23, state, TEAL)
