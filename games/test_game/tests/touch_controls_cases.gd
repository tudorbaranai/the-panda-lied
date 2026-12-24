extends RefCounted

const Touch := preload("res://scripts/ui/touch_controls.gd")


func _level(t) -> Player:
	Touch.testing = true
	await t.open(Level.Campaign.FIRST, 15)
	return t.node("Player") as Player


func _point(t, key: String) -> Vector2:
	return t.node("TouchControls").get_button_rect(key).get_center()


func _contact(t, id: int, key: String, pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.pressed = pressed
	event.canceled = canceled
	event.position = _point(t, key)
	t.root.push_input(event, true)


func _drag(t, id: int, point: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = point
	t.root.push_input(event, true)


func case_one_thumb_reverses_without_stealing_jump(t) -> void:
	var player: Player = await _level(t)
	_contact(t, 7, "right", true)
	_contact(t, 8, "jump", true)
	_contact(t, 9, "left", true)
	await t.frames(4)
	t.check(player.velocity.x > 0 and player.velocity.y < 0, "run and jump, ignoring a third finger")
	_drag(t, 7, _point(t, "right").lerp(_point(t, "left"), 0.5))
	t.check(player.touch_direction == 0, "gap stops movement without releasing ownership")
	_drag(t, 7, _point(t, "left"))
	_contact(t, 9, "left", false)
	_contact(t, 8, "action", false)
	t.check(player.touch_direction == -1 and not t.paused, "jump ends outside without a second action")
	_contact(t, 7, "left", false, true)
	t.check(player.touch_direction == 0, "canceled movement stops")
	_contact(t, 7, "right", true)
	t.check(player.touch_direction == 1, "the same ID can be reused")
	_contact(t, 7, "right", false)


func case_fast_tap_hold_and_cancel(t) -> void:
	var player: Player = await _level(t)
	_contact(t, 0, "jump", true)
	_contact(t, 0, "jump", false, true)
	await t.frames(3)
	t.check(player.is_on_floor(), "cancellation drops a pending jump")
	_contact(t, 0, "jump", true)
	_contact(t, 0, "jump", false)
	await t.frames(2)
	var short_jump := player.velocity.y
	t.check(short_jump < 0 and short_jump >= player.jump_velocity * player.jump_cut_multiplier,
			"both edges within a tick give a short jump")
	await t.frames(40)
	_contact(t, 0, "jump", true)
	_contact(t, 3, "right", true)
	_contact(t, 3, "right", false)
	await t.frames(2)
	t.check(player.velocity.y < short_jump and player.touch_direction == 0, "movement can end before a held jump")
	_contact(t, 0, "jump", false)


func case_hybrid_input_and_lost_focus(t) -> void:
	var player: Player = await _level(t)
	t.press("move_right")
	_contact(t, 12, "left", true)
	await t.frames(3)
	t.check(is_zero_approx(player.velocity.x), "opposing directions cancel")
	_contact(t, 12, "left", false)
	await t.frames(4)
	t.check(player.velocity.x > 0, "keyboard is still held")
	t.release("move_right")
	_contact(t, 12, "right", true)
	_contact(t, 14, "jump", true)
	t.node("TouchControls").interrupt()
	await t.frames(16)
	t.check(t.paused and t.node("PauseMenu").visible and player.touch_direction == 0, "focus loss pauses and clears movement")
	_contact(t, 12, "right", false)
	await t.tap_key(KEY_ESCAPE)
	await t.frames(10)
	t.check(not t.paused and player.is_on_floor() and player.velocity.is_zero_approx(), "no stale jump or run after resume")


func case_lost_action_and_death(t) -> void:
	var player: Player = await _level(t)
	await t.place("Player", Vector2(160, 204), 8)
	t.check(t.scene.interaction_target() is TrailGuide, "Grandpa in range")
	_contact(t, 3, "action", true)
	await t.place("Player", Vector2(80, 204), 6)
	_contact(t, 3, "action", false)
	t.check(not t.paused, "release outside range does not open Talk")
	t.scene._account.lives = 1
	_contact(t, 3, "right", true)
	player.die()
	await t.frames(3)
	t.check(player.touch_direction == 0, "death clears movement")
	t.node("TouchControls").interrupt()
	t.check(not t.node("PauseMenu").visible, "no pause over death")
	t.check(await t.until(func() -> bool: return t.paused, 3.0), "Game Over appears")
	await t.frames(30)
	var retry: Vector2 = t.node("DeathScreen/%RetryButton").get_global_rect().get_center()
	for pressed in [true, false]:
		var tap := InputEventScreenTouch.new()
		tap.pressed = pressed
		tap.position = retry
		t.root.push_input(tap, true)
	await t.frames(32)
	t.check(not t.paused and t.current_scene != t.scene and t.current_scene.scene_file_path == Level.Campaign.FIRST,
			"Game Over can restart by touch")


func case_safe_area_and_targets(t) -> void:
	await _level(t)
	var pad = t.node("TouchControls")._pad
	for size in [Vector2(480, 270), Vector2(624, 288), Vector2(720, 405)]:
		var safe := Rect2(Vector2(42, 6), size - Vector2(84, 26))
		pad.layout(size, safe)
		pad.show_keys("Talk", [])
		for key in pad.keys:
			var rect: Rect2 = pad.keys[key]
			t.check(safe.encloses(rect) and pad.hit(rect.get_center()) == key, key + " clears simulated cutouts")
			for other in pad.keys:
				if key != other:
					t.check(not rect.grow(3).intersects(pad.keys[other].grow(3)), "no overlapping controls")
