extends RefCounted
## Level design rules that hold for every level: built to look complete in the
## biggest view the game ever shows (PixelScreen.MAX_VIEW, 720x405), so players
## on bigger screens never see undrawn space.

const LEVELS := ["res://scenes/levels/level_01.tscn", "res://scenes/levels/level_02.tscn"]


## Shows the level at the biggest view and puts the camera at a spot (x in world pixels).
func _view_at(t, x: float) -> Rect2:
	var player: CharacterBody2D = t.node("Player")
	await t.place("Player", Vector2(x, player.global_position.y - 200.0), 2)
	var camera: Camera2D = t.node("Player/Camera2D")
	camera.reset_smoothing()
	await t.frames(3)
	var size: Vector2 = t.scene.get_viewport_rect().size
	return Rect2(camera.get_screen_center_position() - size / 2.0, size)


## The screen rectangle a background sprite covers now (after its parallax scroll).
func _screen_rect(sprite: Sprite2D) -> Rect2:
	return sprite.get_global_transform_with_canvas() * sprite.get_rect()


func case_levels_are_complete_at_the_biggest_view(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var window: Window = t.scene.get_window()
		# Exactly the biggest view: "keep" stops the test window's own shape from stretching it.
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		window.content_scale_size = PixelScreen.MAX_VIEW
		await t.frames(2)
		var view_size: Vector2 = t.scene.get_viewport_rect().size
		t.check(view_size == Vector2(PixelScreen.MAX_VIEW), "%s: shown at the biggest view (%s)" % [path, view_size])
		var camera: Camera2D = t.node("Player/Camera2D")
		var level_width := camera.limit_right - camera.limit_left
		t.check(level_width >= PixelScreen.MAX_VIEW.x,
			"%s: the level (%d px) is wider than the biggest view, so the camera never shows past its ends" % [path, level_width])
		for x in [camera.limit_left + 10.0, (camera.limit_left + camera.limit_right) / 2.0, camera.limit_right - 10.0]:
			var view: Rect2 = await _view_at(t, x)
			for sprite_name in ["Background/Clouds", "Background/Haze"]:
				var rect := _screen_rect(t.node(sprite_name))
				t.check(rect.position.x <= 0.0 and rect.end.x >= view_size.x,
					"%s: %s covers the view's width with the camera at x %d (covers %d..%d of 0..%d)"
					% [path, sprite_name, view.position.x, rect.position.x, rect.end.x, view_size.x])
			var haze := _screen_rect(t.node("Background/Haze"))
			t.check(haze.end.y >= view_size.y, "%s: the haze reaches the bottom of the view at x %d" % [path, view.position.x])
		_check_ground_depth(t, path, camera)
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		PixelScreen.fit()


## Ground (a column whose tiles reach the terrain's bottom row) goes down past the
## lowest point the camera shows; floating platforms are left alone.
func _check_ground_depth(t, path: String, camera: Camera2D) -> void:
	var terrain: TileMapLayer = t.node("Terrain")
	var used := terrain.get_used_rect()
	var tile := terrain.tile_set.tile_size
	var bottom_row := used.end.y - 1
	var shallow: Array[int] = []
	for x in range(used.position.x, used.end.x):
		if terrain.get_cell_source_id(Vector2i(x, bottom_row)) != -1:
			continue
		var lowest := -1
		for y in range(used.position.y, used.end.y):
			if terrain.get_cell_source_id(Vector2i(x, y)) != -1:
				lowest = y
		# A column with tiles near the bottom but not on it is ground that stops short.
		if lowest != -1 and (lowest + 1) * tile.y >= camera.limit_bottom - tile.y * 2 and (lowest + 1) * tile.y < camera.limit_bottom:
			shallow.append(x)
	t.check(bottom_row * tile.y + tile.y >= camera.limit_bottom,
		"%s: the terrain goes below the camera's lowest point (%d px)" % [path, camera.limit_bottom])
	t.check(shallow.is_empty(), "%s: no ground column stops above the bottom of the view %s" % [path, shallow])


## Coins stay scarce (the player counts them: about 5 in level 1, about 7 later),
## and every coin can be reached: a surface the player stands on (ground or a
## jump-through cap) lies at most 2 tiles to the side and at most 4 tiles below it.
func case_coins_are_scarce_and_reachable(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var terrain: TileMapLayer = t.node("Terrain")
		var coins: Array = t.node("Coins").get_children()
		t.check(coins.size() >= 3 and coins.size() <= 8, "%s: %d coins (3 to 8 per level)" % [path, coins.size()])
		for coin: Node2D in coins:
			var cell := terrain.local_to_map(terrain.to_local(coin.global_position))
			var reachable := false
			for dx in range(-2, 3):
				for dy in range(1, 5):
					var below := cell + Vector2i(dx, dy)
					if terrain.get_cell_source_id(below) != -1 and terrain.get_cell_source_id(below + Vector2i.UP) == -1:
						reachable = true
			t.check(reachable, "%s: %s at %s has a surface to jump from" % [path, coin.name, cell])


## Spikes only where a fall would otherwise be safe: next to every spike (up to 3
## columns either side, at its own ground level or up to 2 rows lower) there is
## floor without spikes. Spikes on a pillar in a pit add nothing: the pit kills anyway.
func case_spikes_have_safe_floor_beside_them(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var terrain: TileMapLayer = t.node("Terrain")
		var spiked := {}
		for spike: Node2D in t.node("Hazards").get_children():
			spiked[terrain.local_to_map(terrain.to_local(spike.global_position)).x] = true
		for spike: Node2D in t.node("Hazards").get_children():
			var cell := terrain.local_to_map(terrain.to_local(spike.global_position))
			var safe := false
			for c in range(cell.x - 3, cell.x + 4):
				if spiked.has(c):
					continue
				for r in range(cell.y + 1, cell.y + 4):
					if terrain.get_cell_source_id(Vector2i(c, r)) != -1 and terrain.get_cell_source_id(Vector2i(c, r - 1)) == -1:
						safe = true
			t.check(safe, "%s: %s at %s has safe floor beside it" % [path, spike.name, cell])
