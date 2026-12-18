extends RefCounted
## Rules introduced after the hand-painted orchard and quay.
const STAGES := "res://scenes/levels/level_%02d.tscn"


func _cloud(layer: TileMapLayer, cell: Vector2i) -> bool:
	var tile := layer.get_cell_atlas_coords(cell)
	match layer.get_cell_source_id(cell):
		0: return tile.y == 7 and tile.x in [13, 14, 15, 16]
		2: return tile.y == 4 and tile.x in [8, 9, 10]
	return false


func case_cloud_platforms(t) -> void:
	for n in range(6, 11):
		await t.open(STAGES % n)
		var count := 0
		var used := {}
		var clouds := []
		for layer in t.scene.get_children():
			if not layer is TileMapLayer:
				continue
			for cell in layer.get_used_cells():
				used[cell] = used.get(cell, 0) + 1
				if not _cloud(layer, cell):
					continue
				count += 1
				clouds.append(cell)
				var tile: Vector2i = layer.get_cell_atlas_coords(cell)
				var part := tile.x - (8 if layer.get_cell_source_id(cell) == 2 else 13)
				if part in [0, 1]:
					t.check(_cloud(layer, cell + Vector2i.RIGHT), "stage %d missing right cloud at %s" % [n, cell])
				if part in [1, 2]:
					t.check(_cloud(layer, cell + Vector2i.LEFT), "stage %d missing left cloud at %s" % [n, cell])
				var data: TileData = layer.get_cell_tile_data(cell)
				t.check(layer.collision_enabled and data.get_collision_polygons_count(0) == 1 and data.is_collision_polygon_one_way(0, 0), "stage %d jump-through cloud %s" % [n, cell])
				if n == 7:
					t.check(layer.get_cell_source_id(cell) == 2, "candy clouds use Food")
		for cell in clouds:
			t.check(used[cell] == 1, "stage %d clear cloud %s" % [n, cell])
		t.check(count > 0, "clouds on stage %d" % n)


func case_jump_coins_and_visible_spikes(t) -> void:
	for n in range(6, 11):
		await t.open(STAGES % n)
		for layer in t.scene.get_children():
			if not layer is TileMapLayer:
				continue
			for coin: Node2D in t.node("Coins").get_children():
				var cell: Vector2i = layer.local_to_map(layer.to_local(coin.global_position))
				t.check(layer.get_cell_source_id(cell) == -1, "stage %d clear %s on %s" % [n, coin.name, layer.name])
				if layer.collision_enabled:
					t.check(layer.get_cell_source_id(cell + Vector2i.DOWN) == -1, "stage %d jump for %s" % [n, coin.name])
			for spike: Node2D in t.node("Hazards").get_children():
				var cell: Vector2i = layer.local_to_map(layer.to_local(spike.global_position))
				t.check(layer.get_cell_source_id(cell) == -1, "stage %d clear spike %s" % [n, cell])
				if layer.collision_enabled:
					for dy in range(1, 5):
						t.check(layer.get_cell_source_id(cell + Vector2i.UP * dy) == -1, "stage %d open landing above spike %s" % [n, cell])


func case_bats_and_swimming(t) -> void:
	await t.open(STAGES % 5)
	t.check(t.node("SkyBat1").modulate.a == 1.0, "opaque wildlife")
	var ferry: AnimatableBody2D = t.node("Ferry")
	var origin := ferry.position
	var sprite: Sprite2D = ferry.get_node("Sprite")
	var frames := {}
	for tick in 36:
		frames[sprite.frame] = true
		await t.physics_frame
	t.check(frames.size() >= 3, "three different swim poses")
	t.check(ferry.position == origin, "swimming never shifts a docked deck")


func case_sugar_cloud_landing(t) -> void:
	await t.open(STAGES % 7)
	var player := t.node("Player") as Player
	await t.place("Player", Vector2(11 * 18, 9 * 18), 10)
	var jumped := false
	t.press("move_right")
	for tick in 90:
		await t.physics_frame
		if not jumped and player.position.x >= 12 * 18:
			jumped = true
			t.press("jump")
		if player.position.x >= 15 * 18:
			break
	t.release("move_right")
	t.release("jump")
	await t.frames(45)
	t.check(player.is_on_floor() and not player.is_dead and absf(player.position.y - 108) < 1 and player.position.x >= 14 * 18 and player.position.x < 17 * 18, "land on first pink cloud at %s" % player.position)


func case_suspended_beams(t) -> void:
	for n in [8, 10]:
		await t.open(STAGES % n)
		var trim: TileMapLayer = t.node("TerrainFrontTrim")
		var supports: TileMapLayer = t.node("Suspension")
		var ends := 0
		for cell in trim.get_used_cells_by_id(3):
			if trim.get_cell_atlas_coords(cell) not in [Vector2i(4, 0), Vector2i(6, 0)]:
				continue
			ends += 1
			var link := cell + Vector2i.UP
			t.check(supports.get_cell_source_id(link) == 3 and supports.get_cell_atlas_coords(link) == Vector2i(8, 1), "stage %d chain at beam end %s" % [n, cell])
		t.check(ends >= 2 and ends % 2 == 0, "stage %d has paired ends" % n)
