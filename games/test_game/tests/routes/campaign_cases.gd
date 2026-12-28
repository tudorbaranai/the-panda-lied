extends RefCounted

const Touch := preload("res://scripts/ui/touch_controls.gd")
var _touch := false
var _held: Dictionary[String, bool] = {}


func _contact(t, point: Vector2, finger: int, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.pressed = pressed
	event.index = finger
	# The route runs inside physics_frame. Match action_press's next-tick
	# jump edge, while direction (polled as a held state) takes effect now.
	if finger == 2:
		t.root.push_input.call_deferred(event, true)
	else:
		t.root.push_input(event, true)


func _action(t, key: String, pressed: bool) -> void:
	if not _touch:
		if pressed:
			t.press(key)
		else:
			t.release(key)
		return
	if _held.get(key, false) == pressed:
		return
	_held[key] = pressed
	var jumping := key == "jump"
	var rect: Rect2 = t.node("TouchControls").get_button_rect("jump" if jumping else "right")
	_contact(t, rect.get_center(), 2 if jumping else 1, pressed)


## Each number is the takeoff column for a held running jump. Strings
## name ferry stops or saws. Play from spawn with enemies active.
func _play(t, n: int, inputs: Array) -> bool:
	t.scene = t.current_scene
	t.check(t.scene.scene_file_path == "res://scenes/levels/level_%02d.tscn" % n, "entered stage %d" % n)
	var balance: int = GameProgress.account().bank
	var player := t.node("Player") as Player
	var level := t.scene as Level
	var index := 0
	var jumping := 0
	var state := 0
	var stuck := 0
	var last := 0.0
	for _tick in 4200:
		var x := player.position.x / 18
		if player.is_dead or level._finished or stuck > 540:
			break
		stuck = stuck + 1 if absf(x - last) < 0.001 else 0
		last = x
		var run := true
		var jump := false
		if jumping > 0:
			jumping -= 1
			if jumping == 0:
				_action(t, "jump", false)
		if index < inputs.size():
			var cmd: Variant = inputs[index]
			if cmd is String:
				var obj: Node2D = t.node(cmd)
				if cmd.begins_with("Saw"):
					if x >= obj.position.x / 18 - 2.5:
						run = false
						if fmod(obj._time, obj.period) >= 0.9 and fmod(obj._time, obj.period) < 1.0:
							index += 1
				else:
					var dock: float = obj._origin.x / 18
					var end: float = dock + obj.travel.x / 18
					if state == 0 and x >= dock - 2.55:
						run = false
						var phase: float = fmod(obj._time, 2 * (obj.travel.length() / obj.speed + obj.dock_time))
						if phase < 0.22 and player.is_on_floor():
							state = 1
							jump = true
							run = true
					elif state == 1:
						run = x < dock - 0.25
						if player.is_on_floor() and x > dock - 0.8:
							state = 2
					elif state == 2:
						run = false
						if obj.position.x / 18 >= end - 0.5:
							jump = true
							run = true
							state = 0
							index += 1
			elif x >= float(cmd) and player.is_on_floor() and jumping == 0:
				jump = true
				index += 1
		if jump:
			_action(t, "jump", true)
			jumping = 24
		if run:
			_action(t, "move_right", true)
		else:
			_action(t, "move_right", false)
		await t.physics_frame
	_action(t, "move_right", false)
	_action(t, "jump", false)
	t.check(level._finished, "stage %d, input %d, state %d at %s dead=%s" % [n, index, state, player.position / 18, player.is_dead])
	t.note("stage %d in %.2fs with %d coins" % [n, level._time_seconds, level._coins_collected])


	if not level._finished:
		return false
	t.check(GameProgress.account().bank == balance + level._coins_collected, "deposit %d" % n)
	await t.seconds(level.next_level_delay + 0.1)
	return true


func case_campaign(t) -> void:
	await _campaign(t, false)


func case_touch_campaign(t) -> void:
	await _campaign(t, true)


func _campaign(t, touch: bool) -> void:
	_touch = touch
	Touch.testing = touch
	_held.clear()
	if GameProgress.path == "user://progress.cfg":
		t.check(false, "Run the routes folder to isolate the save file")
		return
	await t.open()
	await t.frames(40)
	if _touch:
		var play: Vector2 = t.node("%PlayButton").get_global_rect().get_center()
		_contact(t, play, 1, true)
		await t.frames(2)
		_contact(t, play, 1, false)
	else:
		await t.tap_key(KEY_ENTER)
	await t.frames(30)
	if not await _play(t, 1, [13, 22.7, 29, 34, 39, 42, 47, 52, 57, 62.9, 71.3, 76.8, 84.8]):
		return
	if not await _play(t, 2, [22, 27, 32, 42, 46, 51, 55, 74.9, 79, 83, 88, 94, 111, 115, 117, 122, 127]):
		return
	if not await _play(t, 3, [11, 17, 21, 25, 30.8, 36, 41, 46, 54, 62.3, 67.5, 72, 76.6, 80, 85, 90, 95, 100, 105, 111.2, 115.5, 120.9, 126, 130]):
		return
	if not await _play(t, 4, [12, 18, 22, 35, 42, 46.6, 51, 54, 63.8, 81, 85, 96.8, 104, 109, 113.5, 122, 128.6, 133, 137]):
		return
	if not await _play(t, 5, [7, 12, 17, "Ferry", 43, 47, 53, "Ferry2", 80, 84, 89, "Ferry3", "Ferry4", 128, 132, 137]):
		return
	if not await _play(t, 6, [12, 17.5, "TransportBat", 55.8, 61.5, 65.5, 69, "TransportBat2", 103, 109.8, 115.5, 121.5, 128.85, 135.5, 140]):
		return
	if not await _play(t, 7, [6.8, 12, 17.5, 25, 29.5, 35.5, 40, 44, 48, 55, 60, 71, 77, 82.5, 89, 95.5, 101, 109.5, 116, 122.5, 128.5, 135, 140]):
		return
	if not await _play(t, 8, [6, 11.25, 16.5, "Saw", 38, 42, 50, 53, 59, 65, "Saw2", 87, "TransportBat", 115, "Saw3", 131, 135, 139]):
		return
	if not await _play(t, 9, [5.8, 12, 17.5, "Ferry", "TransportBat", 62, "Saw", 77, 85.5, 92, 98, "TransportBat2", "Saw2", 138, 142, 146]):
		return
	if not await _play(t, 10, [5.8, 12, 17.5, "Saw", "Ferry", 53, 57, 64, 70, 76, "Saw2", "TransportBat", "Ferry3", "Saw3", 139, 145.2, 150, 154]):
		return
	t.check(t.current_scene.scene_file_path == "res://scenes/ui/main_menu.tscn", "back at menu")
	t.check(GameProgress.continue_level("start") == "start", "next Play starts fresh")
