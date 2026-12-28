extends CanvasLayer
## One router per scene, above the HUD and below menus. Mobile Web only.
const Browser := preload("res://scripts/ui/touch_browser.gd")
const Menu := preload("res://scripts/ui/touch_menu.gd")
const Pad := preload("res://scripts/ui/touch_pad.gd")
static var testing := false
static var _touch_mode := OS.has_feature("web_android") or OS.has_feature("web_ios") or (
	OS.has_feature("web_macos") and DisplayServer.is_touchscreen_available())

var _page := Browser.new()
var _menu := Menu.new()
var _pad := Pad.new()
var _player: Player
var _sprite: AnimatedSprite2D
var _fingers: Dictionary[int, String] = {}
var _target: Node2D
var _active := false
var _playing := false
var _rotating := false
var _pause_pending := false
var _hint: Label
var _fullscreen: Button
var _fullscreen_on := false
var _bounds_dirty := false
var _last_safe := Rect2()


static func install(scene: Node, player: Player = null) -> void:
	if not OS.has_feature("web") and not testing:
		return
	var controls := new()
	controls._player = player
	controls.name = "TouchControls"
	scene.add_child(controls)


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	layer = 5
	_hint = get_parent().get_node_or_null("HUD/Hint")
	if _player:
		_sprite = _player.get_node("AnimatedSprite2D")
	if get_parent() is MainMenu:
		var sky: TextureRect = get_parent().get_node("Background")
		# Let the art shrink as well as expand. Its native width is 720px.
		sky.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sky.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if testing or GameSettings.web_can_fullscreen():
			_fullscreen = Button.new()
			_fullscreen.name = "TouchFullscreen"
			_fullscreen.size = Vector2(36, 36)
			_fullscreen.focus_mode = Control.FOCUS_CLICK
			_fullscreen.draw.connect(_draw_arrows)
			_fullscreen.accessibility_name = "Enter fullscreen"
			get_parent().get_node("UI/Screen").add_child(_fullscreen)
			# Arrow direction alone reflects fullscreen. Leave the menu theme intact.
			var wood := _fullscreen.get_theme_stylebox("normal")
			for state in ["focus", "pressed", "hover_pressed"]:
				_fullscreen.add_theme_stylebox_override(state, wood)
			MenuButtons.setup([_fullscreen])
			_fullscreen.pressed.connect(_toggle_fullscreen)
	add_child(_pad)
	_active = testing or _touch_mode
	MenuButtons.switch_input(_active, get_viewport())
	if OS.has_feature("web"):
		_page.canceled.connect(_cancel)
		_page.interrupted.connect(interrupt)
		_page.bounds_changed.connect(func() -> void: _bounds_dirty = true)
		_page.connect_page()
	get_viewport().size_changed.connect(_resize)
	_resize()


func _exit_tree() -> void:
	MenuButtons.touch_mode = false
	_page.disconnect_page()
	_clear()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		interrupt()


func interrupt() -> void:
	_clear()
	if _active and _player and _playing:
		_pause_pending = _transitioning()
		if not _pause_pending:
			get_parent().try_pause()


func _transitioning() -> bool:
	return get_tree().root.has_node("SceneSlide")


func _resize() -> void:
	_clear()
	var view := get_viewport().get_visible_rect().size
	var safe := _page.safe_rect(get_viewport()) if _active else Rect2(Vector2.ZERO, view)
	_last_safe = safe
	_pad.layout(view, safe)
	if get_parent() is MainMenu:
		var credit: Label = get_parent().get_node("%Credit")
		credit.position = safe.end - credit.size - Vector2(11, 6)
	if _fullscreen:
		_fullscreen.position = Vector2(safe.end.x - _fullscreen.size.x - 8, safe.position.y + 8)
	if _hint:
		# Move the counters only if a cutout extends inside the rendered game.
		var hud := _hint.get_parent()
		hud.get_node("CoinCounter").position = safe.position + Vector2(8, 6)
		hud.get_node("Hearts").position = Vector2(safe.end.x - 70, safe.position.y + 6)
	var window := get_window().size
	_rotating = _active and window.y > window.x
	_pad.rotating = _rotating
	if _rotating and _pad.material:
		_pad.protect_player(Vector2(-100, -100))
	# A paused Camera2D otherwise keeps the tall portrait transform on return.
	if _player and not _rotating and get_tree().paused:
		_refresh_camera.call_deferred()
	layer = 40 if _rotating else 5
	if _rotating and _player and not get_tree().paused:
		_pause_pending = true
	_sync()


func _refresh_camera() -> void:
	var camera := get_viewport().get_camera_2d()
	if camera and get_tree().paused and not _rotating:
		# Godot ignores force_update_scroll on a paused camera. Recalculate
		# the transform synchronously without advancing even one physics tick.
		var mode := camera.process_mode
		camera.process_mode = Node.PROCESS_MODE_ALWAYS
		camera.force_update_scroll()
		camera.process_mode = mode


## Mirror the same pixel arrow into all four corners of the plank.
func _draw_arrows() -> void:
	var center := _fullscreen.size * 0.5
	for outline in [true, false]:
		var tint := Pad.INK if outline else Color.WHITE
		for sx in [-1, 1]:
			for sy in [-1, 1]:
				for i in 5:
					var j := i if _fullscreen_on else 4 - i
					var end := 0 if _fullscreen_on else 4
					var points := [Vector2(i, i), Vector2(i + 0.5, i), Vector2(i, i + 0.5)]
					if i < 3:
						points.append(Vector2(j, end))
						points.append(Vector2(end, j))
					for point: Vector2 in points:
						var pos := center + (point * 2 + Vector2(3, 3)) * Vector2(sx, sy)
						var pixel := Rect2(pos - Vector2.ONE, Vector2(2, 2))
						_fullscreen.draw_rect(pixel.grow(1) if outline else pixel, tint)


func _toggle_fullscreen() -> void:
	if OS.has_feature("web"):
		GameSettings.fullscreen = not GameSettings.web_fullscreen()
		GameSettings.apply_fullscreen()


func _process(_delta: float) -> void:
	if _bounds_dirty:
		_bounds_dirty = false
		# Several browser events can describe the same resize. A duplicate
		# must never cancel a contact that began after the first event.
		if _active and _page.safe_rect(get_viewport()) != _last_safe:
			_resize()
	if _active:
		_sync()


func _sync() -> void:
	if _fullscreen:
		# Home and Play Again share UI/Screen. Other menus hide that parent.
		_fullscreen.visible = _active and not _rotating
		if _fullscreen.is_visible_in_tree() and OS.has_feature("web"):
			var actual := GameSettings.web_fullscreen()
			if actual != _fullscreen_on:
				_fullscreen_on = actual
				_fullscreen.accessibility_name = "Exit fullscreen" if actual else "Enter fullscreen"
				_fullscreen.queue_redraw()
	if _pause_pending and not _transitioning():
		_pause_pending = false
		get_parent().try_pause()
	var playing: bool = _active and not _rotating and _player != null and not get_tree().paused \
		and not _player.is_dead and not get_parent()._finished
	if playing != _playing:
		_clear()
		_playing = playing
	_pad.visible = playing or _rotating
	if _hint:
		_hint.visible = not _active
	if playing:
		var actor: Node2D = get_parent().interaction_target()
		if _target and actor != _target:
			_target = null
		var caption := ""
		if actor:
			caption = "Talk" if actor is TrailGuide else "Shop"
		_pad.protect_player(_sprite.get_global_transform_with_canvas().origin)
		_pad.show_keys(caption, _fingers.values())


func _mode(touch: bool) -> void:
	if touch == _active:
		return
	_active = touch
	MenuButtons.switch_input(touch, get_viewport())
	var journal := get_parent().get_node_or_null("Journal/Page" if not _player else "PauseMenu/Page")
	if journal and journal.is_visible_in_tree():
		journal.refresh_selection()
	if not testing:
		_touch_mode = touch
	_resize()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if _rotating:
			get_viewport().set_input_as_handled()
		elif _fingers.is_empty():
			_mode(false)
		return
	if not (event is InputEventScreenTouch or event is InputEventScreenDrag):
		return
	get_viewport().set_input_as_handled()
	if event is InputEventScreenTouch and event.pressed:
		_mode(true)
	_sync()
	# The new level begins simulating during the reveal. Like keyboard
	# movement, a fresh contact can start running then. Never activate a
	# hidden menu, interaction or pause button through the wipe.
	if _rotating or (not _playing and _transitioning()):
		return
	var id: int = event.index
	var point: Vector2 = event.position
	if event is InputEventScreenDrag:
		if _playing:
			_drag(id, point)
		else:
			_menu.drag(id, point)
	elif event.canceled:
		_cancel(id)
	elif not _playing:
		if event.pressed:
			_menu.begin(get_parent(), id, point)
		else:
			_menu.end(id, point)
	elif event.pressed:
		_begin(id, point)
	else:
		_end(id, point)


func get_button_rect(key: String) -> Rect2:
	return _pad.keys[key]


func _begin(id: int, point: Vector2) -> void:
	var key := _pad.hit(point)
	if key.is_empty() or _fingers.has(id) or key in _fingers.values():
		return
	if key in ["left", "right"]:
		if _player.touch_direction != 0 or "move" in _fingers.values():
			return
		_player.touch_direction = -1 if key == "left" else 1
	elif key == "jump":
		_player.touch_jump(true)
	elif _transitioning():
		return
	elif key == "action":
		_target = get_parent().interaction_target()
	_fingers[id] = key


func _drag(id: int, point: Vector2) -> void:
	if not _fingers.has(id):
		return
	var key := _fingers[id]
	if key in ["left", "right", "move"]:
		# Keep ownership through the narrow gap between the planks.
		var hit := _pad.hit(point)
		_fingers[id] = hit if hit in ["left", "right"] else "move"
		_player.touch_direction = -1 if hit == "left" else (1 if hit == "right" else 0)
	elif key != "jump" and _pad.hit(point) != key:
		_cancel(id)


func _end(id: int, point: Vector2) -> void:
	if not _fingers.has(id):
		return
	var key := _fingers[id]
	var target := _target
	_cancel(id, false)
	if _transitioning() or _pad.hit(point) != key:
		return
	if key == "pause":
		get_parent().try_pause()
	elif key == "action" and is_instance_valid(target) and target == get_parent().interaction_target():
		get_parent().interact(target)


func _cancel(id: int, canceled := true) -> void:
	if not _fingers.has(id):
		_menu.cancel(id)
		return
	match _fingers[id]:
		"left", "right", "move":
			_player.touch_direction = 0
		"jump":
			if canceled:
				_player.cancel_touch_jump()
			else:
				_player.touch_jump(false)
		"action":
			_target = null
	_fingers.erase(id)


func _clear() -> void:
	_target = null
	_fingers.clear()
	_menu.clear()
	if is_instance_valid(_player):
		_player.clear_touch()
