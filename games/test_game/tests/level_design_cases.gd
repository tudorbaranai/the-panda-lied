extends RefCounted
## Level design rules that hold for every level: built to look complete in the
## biggest view the game ever shows (PixelScreen.MAX_VIEW, 720x405), so players
## on bigger screens never see undrawn space.

const LEVELS := ["res://scenes/levels/level_01.tscn", "res://scenes/levels/level_02.tscn",
	"res://scenes/levels/level_03.tscn",
	"res://scenes/levels/level_04.tscn",
	"res://scenes/levels/level_05.tscn",
	"res://scenes/levels/level_06.tscn",
	"res://scenes/levels/level_07.tscn",
	"res://scenes/levels/level_08.tscn",
	"res://scenes/levels/level_09.tscn",
	"res://scenes/levels/level_10.tscn"]
## Props that stand on the ground one tile wide: signs, fences, plants, small
## mushrooms. No two of them stand side by side (the user's rule); fence pieces may
## join each other, since a fence is one prop several tiles long.
const PROPS := [84, 85, 86, 87, 88, 105, 106, 124, 125, 126, 127, 128, 129]
const FENCE := [105, 106]
## Levels built to the user's newer spacing rule: at least 2 empty tiles between props.
## Level 3 tries rules first; levels 1 and 2 follow when they are brought up to it.
const SPREAD_OUT := ["res://scenes/levels/level_03.tscn",
	"res://scenes/levels/level_04.tscn",
	"res://scenes/levels/level_05.tscn",
	"res://scenes/levels/level_06.tscn",
	"res://scenes/levels/level_07.tscn",
	"res://scenes/levels/level_08.tscn",
	"res://scenes/levels/level_09.tscn",
	"res://scenes/levels/level_10.tscn"]
## Tree branch tiles and the sides they are open on (unflipped; flipping swaps L and R).
## An open side must join a tile open toward it, or the branch looks cut off.
const BRANCH_OPEN := {117: "LR", 99: "LR", 119: "LR", 136: "L", 138: "R", 118: "R", 98: "R", 139: "L"}
## Water: lake top 33 (its second frame, 53, sits below it in the sheet), plain water 73,
## waterfall top 34, falling water 54, foam 74 (second frames 35, 55, 75 beside them).
const LAKE_TOP := 33
const WATER := 73
const ANIMATED_WATER := [33, 34, 54, 74]
const SECOND_FRAMES := [53, 35, 55, 75]


## The ground layers: Terrain, and the layers drawn in front of it where a level has
## them (TerrainFront, TerrainFront2: shelves with depth). All are solid.
func _ground_layers(t) -> Array[TileMapLayer]:
	var layers: Array[TileMapLayer] = [t.node("Terrain")]
	for child in t.scene.get_children():
		if child is TileMapLayer and child.name.begins_with("TerrainFront"):
			layers.append(child)
	return layers


## True when any ground layer has a tile in the cell.
func _solid(layers: Array[TileMapLayer], cell: Vector2i) -> bool:
	for layer in layers:
		if layer.get_cell_source_id(cell) != -1:
			return true
	return false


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
	var layers := _ground_layers(t)
	var used := layers[0].get_used_rect()
	for layer in layers:
		used = used.merge(layer.get_used_rect())
	var tile := layers[0].tile_set.tile_size
	var bottom_row := used.end.y - 1
	var shallow: Array[int] = []
	for x in range(used.position.x, used.end.x):
		if _solid(layers, Vector2i(x, bottom_row)):
			continue
		var lowest := -1
		for y in range(used.position.y, used.end.y):
			if _solid(layers, Vector2i(x, y)):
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
		var layers := _ground_layers(t)
		var terrain := layers[0]
		var coins: Array = t.node("Coins").get_children()
		t.check(coins.size() >= 3 and coins.size() <= 8, "%s: %d coins (3 to 8 per level)" % [path, coins.size()])
		for coin: Node2D in coins:
			var cell := terrain.local_to_map(terrain.to_local(coin.global_position))
			var reachable := false
			for dx in range(-2, 3):
				for dy in range(1, 5):
					var below := cell + Vector2i(dx, dy)
					if _solid(layers, below) and not _solid(layers, below + Vector2i.UP):
						reachable = true
			t.check(reachable, "%s: %s at %s has a surface to jump from" % [path, coin.name, cell])


## Spikes only where a fall would otherwise be safe: next to every spike (up to 3
## columns either side, at its own ground level or up to 2 rows lower) there is
## floor without spikes. Spikes on a pillar in a pit add nothing: the pit kills anyway.
func case_spikes_have_safe_floor_beside_them(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var layers := _ground_layers(t)
		var terrain := layers[0]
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
					if _solid(layers, Vector2i(c, r)) and not _solid(layers, Vector2i(c, r - 1)):
						safe = true
			t.check(safe, "%s: %s at %s has safe floor beside it" % [path, spike.name, cell])


## "No two decorations one next to each other": a one-tile prop never has another
## one-tile prop in the column beside it on the same row (fence pieces join fences).
func case_props_never_stand_side_by_side(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var deco: TileMapLayer = t.node("Decorations")
		var source := deco.tile_set.get_source(0) as TileSetAtlasSource
		var columns := source.get_atlas_grid_size().x
		var props := {}
		for cell in deco.get_used_cells():
			if deco.get_cell_source_id(cell) != 0:
				continue
			var coords := deco.get_cell_atlas_coords(cell)
			var index := coords.y * columns + coords.x
			if index in PROPS:
				props[cell] = index
		var pairs: Array[Vector2i] = []
		for cell: Vector2i in props:
			var right := cell + Vector2i.RIGHT
			if props.has(right) and not (props[cell] in FENCE and props[right] in FENCE):
				pairs.append(cell)
		t.check(pairs.is_empty(), "%s: no two props side by side %s" % [path, pairs])


## The user's spacing rule (level 3 first): one-tile props stand at least 2 empty
## tiles apart, on the same row or a row next to it (fence pieces may join fences).
func case_props_have_room_between_them(t) -> void:
	for path: String in SPREAD_OUT:
		await t.open(path)
		var deco: TileMapLayer = t.node("Decorations")
		var props := {}
		for cell in deco.get_used_cells():
			var index := _index(deco, cell)
			if index in PROPS:
				props[cell] = index
		var close: Array[String] = []
		for a: Vector2i in props:
			for b: Vector2i in props:
				if b.x > a.x and b.x - a.x <= 2 and absi(b.y - a.y) <= 1 \
						and not (props[a] in FENCE and props[b] in FENCE):
					close.append("%s-%s" % [a, b])
		t.check(close.is_empty(), "%s: props at least 2 tiles apart %s" % [path, close])


## "Every tree needs an ending": every open side of a branch tile joins a branch tile
## open toward it, so no branch runs off into nothing and no stub goes nowhere.
func case_every_branch_ends(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var open_ends: Array[String] = []
		for layer_name in ["Decorations", "DecorationsBack", "Grove"]:
			if not t.scene.has_node(layer_name):
				continue
			var deco: TileMapLayer = t.node(layer_name)
			if deco == null:
				continue
			for cell in deco.get_used_cells():
				var sides := _branch_sides(deco, cell)
				if "L" in sides and not "R" in _branch_sides(deco, cell + Vector2i.LEFT):
					open_ends.append("%s open left" % cell)
				if "R" in sides and not "L" in _branch_sides(deco, cell + Vector2i.RIGHT):
					open_ends.append("%s open right" % cell)
		t.check(open_ends.is_empty(), "%s: every branch ends %s" % [path, open_ends])


## Lakes show one wave line (33 over plain water 73, never two 33s stacked) and the
## water moves: the lake top and the waterfall pieces are animated in the tileset, and
## no level places a second animation frame as a tile of its own.
func case_water_has_one_wave_line_and_moves(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var deco: TileMapLayer = t.node("Decorations")
		var source := deco.tile_set.get_source(0) as TileSetAtlasSource
		var columns := source.get_atlas_grid_size().x
		for index: int in ANIMATED_WATER:
			var coords := Vector2i(index % columns, index / columns)
			t.check(source.get_tile_animation_frames_count(coords) == 2, "water tile %d is animated (2 frames)" % index)
		var wrong: Array[String] = []
		for cell in deco.get_used_cells():
			var index := _index(deco, cell)
			if index in SECOND_FRAMES:
				wrong.append("%s holds %d" % [cell, index])
			if index == LAKE_TOP:
				var below := deco.get_cell_atlas_coords(cell + Vector2i.DOWN)
				if below.x >= 0 and _index(deco, cell + Vector2i.DOWN) != WATER:
					wrong.append("%s has %d under the wave line" % [cell, _index(deco, cell + Vector2i.DOWN)])
		t.check(wrong.is_empty(), "%s: one wave line over plain water %s" % [path, wrong])


## A waterfall pours down between two pieces of land: ground on both sides of its
## column, at or below the row where it starts (not hanging beside one hill alone).
func case_waterfalls_fall_between_two_lands(t) -> void:
	for path: String in LEVELS:
		await t.open(path)
		var deco: TileMapLayer = t.node("Decorations")
		var layers := _ground_layers(t)
		for cell in deco.get_used_cells():
			if _index(deco, cell) != 34:
				continue
			var sides := 0
			for dx in [-1, 1]:
				for y in range(cell.y, cell.y + 6):
					if _solid(layers, Vector2i(cell.x + dx, y)):
						sides += 1
						break
			t.check(sides == 2, "%s: the waterfall at %s has land on both sides" % [path, cell])


## The tile index (20 per row in the sheet) of a decoration cell.
func _index(layer: TileMapLayer, cell: Vector2i) -> int:
	if layer.get_cell_source_id(cell) != 0:
		return -1
	var coords := layer.get_cell_atlas_coords(cell)
	return coords.y * (layer.tile_set.get_source(0) as TileSetAtlasSource).get_atlas_grid_size().x + coords.x


## The sides a branch tile is open on ("L", "R", "LR" or ""), after its flip.
func _branch_sides(layer: TileMapLayer, cell: Vector2i) -> String:
	if layer.get_cell_source_id(cell) == -1:
		return ""
	var sides: String = BRANCH_OPEN.get(_index(layer, cell), "")
	if layer.get_cell_alternative_tile(cell) & TileSetAtlasSource.TRANSFORM_FLIP_H:
		sides = sides.replace("L", "x").replace("R", "L").replace("x", "R")
	return sides
