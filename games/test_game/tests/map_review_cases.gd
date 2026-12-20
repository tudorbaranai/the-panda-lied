extends RefCounted
## Check every painted instance, including banks behind spawn and past the flag.
const STAGE := Level.Campaign.MAP


func _tile(layer: TileMapLayer, cell: Vector2i, source: int) -> int:
	if layer.get_cell_source_id(cell) != source:
		return -1
	var uv := layer.get_cell_atlas_coords(cell)
	return uv.x + uv.y * (20 if source == 0 else 16)


func case_complete_farm_props(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGE % n)
		for layer in t.scene.get_children():
			if not layer is TileMapLayer:
				continue
			for c in layer.get_used_cells_by_id(1):
				var i := _tile(layer, c, 1)
				var where := "%d %s %s" % [n, layer.name, c]
				if i in [20, 21, 36, 37]:
					var top: Vector2i = c if i < 36 else c + Vector2i.UP
					t.check(_tile(layer, top, 1) == (20 if i in [20, 36] else 21) and _tile(layer, top + Vector2i.DOWN, 1) == (36 if i in [20, 36] else 37), "two halves on one layer " + where)
					for cover in t.scene.get_children():
						if cover is TileMapLayer and cover.get_index() > layer.get_index():
							t.check(cover.get_cell_source_id(c) == -1, "unobscured prop " + where)
				if i in [39, 40]:
					t.check(_tile(layer, c + Vector2i.RIGHT, 1) in [40, 41], "missing fence end " + where)
				if i in [40, 41]:
					t.check(_tile(layer, c + Vector2i.LEFT, 1) in [39, 40], "missing fence start " + where)


func _is_soil(layer: TileMapLayer, cell: Vector2i) -> bool:
	var i := _tile(layer, cell, 0)
	return (i >= 0 and i % 20 in [1, 2, 3] and i < 144) or _tile(layer, cell, 1) == 34


func case_bank_silhouettes(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGE % n)
		var main: TileMapLayer = t.node("Terrain")
		var bounds := main.get_used_rect()
		for layer in t.scene.get_children():
			if not layer is TileMapLayer:
				continue
			for c in layer.get_used_cells_by_id(0):
				var i := _tile(layer, c, 0)
				if i in [22, 42, 62, 102, 122, 142]:
					for side in [Vector2i.LEFT, Vector2i.RIGHT]:
						var adjacent: Vector2i = c + side
						if bounds.has_point(adjacent):
							t.check(_is_soil(layer, adjacent), "stage %d exposed dirt on %s at %s" % [n, layer.name, c])
				if layer.name in [&"TerrainFront", &"FrontBanks", &"TerrainFront2"] and i in [21, 23, 101, 103]:
					for dy in range(1, 9):
						t.check(_tile(main, c + Vector2i.UP * dy, 0) != i, "stage %d aligned front edge at %s" % [n, c])


func case_sky_boundary(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGE % n)
		var camera: Camera2D = t.node("Player/Camera2D")
		for layer in t.scene.get_children():
			if not layer is TileMapLayer:
				continue
			for c in layer.get_used_cells():
				if layer.name == "TerrainClouds":
					# One full jump (67 px), helmet and a little headroom.
					t.check(c.y * 18 - 100 >= camera.limit_top, "stage %d high cloud at %s" % [n, c])
				if c.y >= 0 or c.y * 18 < camera.limit_top - 3:
					continue
				if _tile(layer, c, 0) in [69, 115] or _tile(layer, c, 3) in [8, 23, 24, 59]:
					var joined := false
					for other in t.scene.get_children():
						if other is TileMapLayer and other.get_cell_source_id(c + Vector2i.UP) >= 0:
							joined = true
							break
					t.check(joined, "stage %d exposed pipe or support on %s at %s" % [n, layer.name, c])


func case_lake_surfaces(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGE % n)
		var level: Level = t.scene
		var player: Player = t.node("Player")
		for layer in level.get_children():
			if layer is TileMapLayer:
				for c in layer.get_used_cells_by_id(0, Vector2i(13, 1)):
					player.global_position = layer.to_global(layer.map_to_local(c))
					t.check(level._touches_water(), "lake on stage %d %s %s" % [n, layer.name, c])


func case_drown_on_painted_water(t) -> void:
	for n in [5, 8]:
		await t.open(STAGE % n)
		var player: Player = t.node("Player")
		await t.place("Player", Vector2(-7.5 if n == 5 else 8.5, 13) * 18, 0)
		t.check(await t.until(func(): return player.is_dead, 0.4), "water contact on %d" % n)
		t.check(player._sinking and player.position.y < 15 * 18, "drown at surface before kill plane on %d" % n)
		await t.seconds(0.9)


func case_bat_back_stays_under_rider(t) -> void:
	await t.open(STAGE % 6)
	var bat: AnimatableBody2D = t.node("TransportBat")
	var sprite: Sprite2D = bat.get_node("Sprite")
	var deck: CollisionShape2D = bat.get_node("Deck")
	var rider: AnimatedSprite2D = t.node("Player/AnimatedSprite2D")
	var top: float = deck.position.y - deck.shape.get_rect().size.y / 2.0
	var poses := {}
	for tick in 24:
		await t.physics_frame
		poses[sprite.frame] = true
		# Native rows 9 and 8 are the first opaque pixels at the centre.
		var back := sprite.position.y + (-3 if sprite.frame == 24 else -4) * sprite.scale.y
		t.check(absf(back - top) <= 2 and rider.z_index > sprite.z_index, "feet meet the visible deck")
	t.check(poses.size() == 2, "checked both wing poses")


func case_jump_above_winter_clouds(t) -> void:
	await t.open(STAGE % 6)
	var player: Player = t.node("Player")
	var camera: Camera2D = t.node("Player/Camera2D")
	var sky: TileMapLayer = t.node("TerrainClouds")
	var highest := sky.get_used_rect().position.y
	var spot: Vector2i
	for cell in sky.get_used_cells():
		if cell.y == highest:
			spot = cell
			break
	await t.place("Player", sky.to_global(sky.map_to_local(spot)) + Vector2.UP * 14, 12)
	t.check(player.is_on_floor(), "land on highest winter cloud")
	t.check(GameProgress.journal.progress("sky") == 1, "one cloud landing")
	var start := player.position.y
	var apex := start
	camera.reset_smoothing()
	t.press("jump")
	for tick in 50:
		await t.physics_frame
		apex = minf(apex, player.position.y)
		var upper: float = camera.get_screen_center_position().y - t.root.get_visible_rect().size.y / 2
		t.check(upper >= camera.limit_top - 1 and player.position.y - upper > 24, "helmet and pipe tops framed")
	t.release("jump")
	t.check(apex < start - 55 and player.is_on_floor(), "full jump back to the cloud")
	t.check(GameProgress.journal.progress("sky") == 2, "landing again counts once")


func case_mill_boundary(t) -> void:
	await t.open(STAGE % 10)
	var player: Player = t.node("Player")
	t.check(t.node("StartWall").position.x == -200, "limit just past last tree")
	await t.place("Player", Vector2(-94, 157), 22)
	await t.hold("move_left", 1.3)
	t.press("jump")
	await t.hold("move_left", 0.35)
	t.release("jump")
	t.note("leftmost jump x = %.1f" % player.position.x)
	t.check(player.position.x > -200 and player.position.x < -178, "wall stops the jump")
	await t.frames(36)
	t.press("jump")
	await t.hold("move_right", 0.85)
	t.release("jump")
	t.check(player.position.x > -140 and player.is_on_floor(), "can jump back onto the tree bank")
