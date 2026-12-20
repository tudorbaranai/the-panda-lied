extends RefCounted
## Rules introduced after the hand-painted orchard and quay.
const STAGES := Level.Campaign.MAP


func _cloud(layer: TileMapLayer, cell: Vector2i) -> bool:
	var tile := layer.get_cell_atlas_coords(cell)
	match layer.get_cell_source_id(cell):
		0: return tile.y == 7 and tile.x in [13, 14, 15, 16]
		2: return tile.y == 4 and tile.x in [8, 9, 10]
	return false


func case_cloud_platforms(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGES % n)
		var count := 0
		var used := {}
		var clouds: Array[Vector2i] = []
		var sky: TileMapLayer = t.node("TerrainClouds")
		var solid := {}
		for layer in t.scene.get_children():
			if not layer is TileMapLayer:
				continue
			for cell in layer.get_used_cells():
				used[cell] = used.get(cell, 0) + 1
				if not _cloud(layer, cell):
					continue
				count += 1
				if layer.name != "SnowCaps":
					clouds.append(cell)
				var tile: Vector2i = layer.get_cell_atlas_coords(cell)
				var part := tile.x - (8 if layer.get_cell_source_id(cell) == 2 else 13)
				if part in [0, 1]:
					t.check(_cloud(layer, cell + Vector2i.RIGHT), "stage %d missing right cloud at %s" % [n, cell])
				if part in [1, 2]:
					t.check(_cloud(layer, cell + Vector2i.LEFT), "stage %d missing left cloud at %s" % [n, cell])
				if layer.name == "SnowCaps":
					t.check(n in [6, 9] and not layer.collision_enabled, "snow stays on the scenery")
					continue
				var data: TileData = layer.get_cell_tile_data(cell)
				t.check(layer.modulate.a == 1 and layer.self_modulate.a == 1, "opaque cloud %d at %s" % [n, cell])
				t.check(layer.collision_enabled and data.get_collision_polygons_count(0) == 1 and data.is_collision_polygon_one_way(0, 0), "stage %d jump-through cloud %s" % [n, cell])
				solid[cell] = true
				if n == 7:
					t.check(layer.get_cell_source_id(cell) == 2, "candy clouds use Food")
		t.check(sky != null and not sky.get_used_cells().is_empty() and count > 0, "stage %d sky platforms" % n)
		for cell in clouds:
			t.check(used[cell] == 1, "stage %d clear cloud %s" % [n, cell])
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					var near := cell + Vector2i(dx, dy)
					if dy == 0 and solid.has(near):
						continue
					# The author planted sprouts on four Level 5 clouds.
					if n == 5 and dy == -1 and solid.has(near + Vector2i.DOWN):
						var rig: TileMapLayer = t.node("Rigging")
						if rig.get_cell_source_id(near) == 1 and rig.get_cell_atlas_coords(near) in [Vector2i(6, 3), Vector2i(7, 3)]:
							continue
					t.check(not used.has(near), "stage %d breathing room at %s beside %s" % [n, near, cell])
		if n in [6, 9]:
			var snow: TileMapLayer = t.node("SnowCaps")
			t.check(not snow.collision_enabled, "snow is paint")
			for cell in snow.get_used_cells():
				t.check(used[cell] > 1 or used.has(cell + Vector2i.DOWN), "snow rests on a surface at %s" % cell)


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
	var strokes := {}
	var changes := 0
	var last: int = ferry._stroke
	for tick in 100:
		strokes[ferry._stroke] = true
		if ferry._stroke != last:
			last = ferry._stroke
			changes += 1
		t.check(sprite.frame == 21, "the swimmer keeps its eyes open")
		if tick < 36:
			t.check(ferry.position == origin, "paddling never moves a docked deck")
		await t.physics_frame
	t.check(strokes.size() == 3 and changes in [4, 5], "one small stroke cycle in 100 ticks")
	await t.open(STAGES % 9)
	var bat: AnimatableBody2D = t.node("TransportBat")
	t.check(bat.scene_file_path.ends_with("/transport_bat.tscn") and bat.get_script() != t.node("Ferry").get_script(), "independently editable rides")
	var wing: Sprite2D = bat.get_node("Sprite")
	var first := wing.frame
	await t.frames(10)
	t.check(first != wing.frame and wing.frame in [24, 25], "transport bat flaps")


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
	t.check(GameProgress.journal.progress("sky") == 1, "pink cloud landing counted once")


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


func _has_perch(scene: Node, pos: Vector2) -> bool:
	for layer in scene.get_children():
		if not layer is TileMapLayer or layer.name == "Terrain":
			continue
		var cell: Vector2i = layer.local_to_map(layer.to_local(pos))
		var tile: Vector2i = layer.get_cell_atlas_coords(cell)
		match layer.get_cell_source_id(cell):
			0:
				if tile.y * 20 + tile.x in [21, 22, 23, 99, 102, 119, 133, 139, 154]:
					return true
			2:
				if tile == Vector2i(9, 0):
					return true
			3:
				if tile.y * 16 + tile.x in [61, 109]:
					return true
	return false


func case_grounded_cast(t) -> void:
	for n in range(1, Level.Campaign.count() + 1):
		await t.open(STAGES % n)
		var ground: TileMapLayer = t.node("Terrain")
		var birds := 0
		for actor in t.scene.get_children():
			var bird: bool = actor.scene_file_path == "res://scenes/actors/pigeon.tscn"
			if not (actor is TrailGuide or bird):
				continue
			if bird:
				birds += 1
			if actor == t.node("Shopkeeper"):
				var foot: Vector2i = ground.local_to_map(ground.to_local(actor.global_position))
				t.check(ground.get_cell_source_id(foot) != -1 and ground.get_cell_source_id(foot + Vector2i.UP) == -1, "stage %d clear guide approach" % n)
			else:
				t.check(_has_perch(t.scene, actor.global_position), "stage %d visible perch for %s" % [n, actor.name])
			t.check(actor.is_playing() and actor.sprite_frames.get_frame_count(actor.animation) > 1, "%s animated" % actor.name)
		t.check(t.scene.has_node("Shopkeeper") and birds in [1, 2], "stage %d guide and one or two pigeons" % n)
		for layer in t.scene.get_children():
			if layer is TileMapLayer:
				for cell in layer.get_used_cells_by_id(0, Vector2i(16, 0)):
					t.check(ground.get_cell_source_id(cell + Vector2i.DOWN) == -1, "stage %d a leaf cannot stand on soil at %s" % [n, cell])


func case_two_speakers_and_a_bird(t) -> void:
	await t.open(STAGES % 5)
	var rows: VBoxContainer = t.node("Wayside/Center/Conversation/Rows")
	var bird: AnimatedSprite2D = t.node("Pigeon1")
	var before := bird.frame
	await t.frames(20)
	t.check(before != bird.frame, "the pigeon moves while perched")
	await t.place("Player", bird.position)
	await t.tap_key(KEY_N)
	t.check(not t.paused, "the pigeon is scenery")
	for name in ["Shopkeeper", "RedPanda"]:
		var guide: TrailGuide = t.node(name)
		await t.place("Player", guide.position + guide.talk_offset + Vector2(-16, 0))
		await t.tap_key(KEY_N)
		t.check(t.paused and rows.get_node("Speaker/Speech/Header/Title").text == guide.speaker, "talk to " + guide.speaker)
		t.check(not guide.advice.is_empty() and rows.get_node("Speaker/Speech/Message").text == guide.advice, "show this actor's advice")
		t.check(not t.node("Wayside/Center/Paper").visible, "advice has no purchases")
		await t.tap_key(KEY_ESCAPE)
		t.check(not t.paused and GameProgress.account().bank == 0, "return to play")


func _check_base(t, building: Node2D, floor_map: TileMapLayer) -> void:
	var checked := 0
	for layer in building.get_children():
		if not layer is TileMapLayer:
			continue
		for cell in layer.get_used_cells():
			if cell.y != -1:
				continue
			var centre: Vector2 = layer.to_global(layer.map_to_local(cell))
			var base := floor_map.local_to_map(floor_map.to_local(centre + Vector2(0, 18)))
			t.check(floor_map.get_cell_source_id(base) >= 0 and floor_map.get_cell_source_id(base + Vector2i.UP) == -1, "%s base at %s" % [building.name, base])
			checked += 1
	t.check(checked > 0, "checked footprint of %s" % building.name)


func case_studio_and_market_bases(t) -> void:
	var shops := {6: "SnowLodge", 8: "ToolBooth", 10: "HarvestStall"}
	await t.open("res://scenes/levels/design_studio.tscn")
	for name in shops.values():
		_check_base(t, t.node(name), t.node("DisplayShelves"))
	for n in shops:
		await t.open(STAGES % n)
		_check_base(t, t.node(shops[n]), t.node("Terrain"))


func case_industrial_joins(t) -> void:
	for n in [8, 9, 10]:
		await t.open(STAGES % n)
		var art: TileMapLayer = t.node("Scenery")
		for cell in art.get_used_cells_by_id(3, Vector2i(10, 2)):
			t.check(art.get_cell_atlas_coords(cell + Vector2i.UP) == Vector2i(10, 1), "stage %d complete sign at %s" % [n, cell])
		for cell in art.get_used_cells_by_id(3, Vector2i(9, 5)):
			var left := art.get_cell_atlas_coords(cell + Vector2i.LEFT)
			var right := art.get_cell_atlas_coords(cell + Vector2i.RIGHT)
			t.check(left in [Vector2i(7, 5), Vector2i(9, 5)] and right in [Vector2i(9, 5), Vector2i(10, 5)], "stage %d closed crane at %s" % [n, cell])
		for layer in t.scene.get_children():
			if layer is TileMapLayer:
				for cell in layer.get_used_cells_by_id(3, Vector2i(8, 2)):
					t.check(layer.get_cell_alternative_tile(cell) == 0 and layer.get_cell_atlas_coords(cell + Vector2i.UP) == Vector2i(8, 1), "stage %d upright chain hook at %s" % [n, cell])


func case_panda_from_the_path(t) -> void:
	for n in [2, 5, 7, 9]:
		await t.open(STAGES % n)
		var panda: TrailGuide = t.node("RedPanda")
		var player: Player = t.node("Player")
		await t.place("Player", panda.position + Vector2(0, 18), 45)
		t.check(player.is_on_floor() and player.position.y - panda.position.y > 38, "stage %d safely below the perch" % n)
		t.check("Red Panda" in t.node("HUD/Hint").text, "stage %d hint at rest" % n)
		await t.tap_key(KEY_N)
		t.check(t.paused and t.node("Wayside/Center/Conversation/Rows/Speaker/Speech/Header/Title").text == panda.speaker, "talk from below on %d" % n)
		if t.paused:
			await t.tap_key(KEY_ESCAPE)
		await t.hold("move_left" if n in [2, 5, 9] else "move_right", 0.55)
		t.check("Red Panda" not in t.node("HUD/Hint").text, "leave the panda on %d" % n)


func case_cake_landing(t) -> void:
	await t.open(STAGES % 7)
	var player: Player = t.node("Player")
	await t.place("Player", Vector2(38.5, 13) * 18)
	t.press("jump")
	await t.frames(26)
	t.release("jump")
	t.check(player.position.y < 11 * 18, "rise through cake icing")
	await t.frames(40)
	t.check(player.is_on_floor() and absf(player.position.y - 11 * 18) < 1, "stand on cake")


func case_sugar_return(t) -> void:
	await t.open(STAGES % 7)
	var player: Player = t.node("Player")
	t.press("move_left")
	for tick in 520:
		if tick in [6, 85, 155, 227]:
			t.press("jump")
		if tick in [42, 120, 190, 262]:
			t.release("jump")
		await t.physics_frame
		if player.is_dead:
			break
	t.release("move_left")
	t.check(player.is_on_floor() and not player.is_dead and player.position.x < -22 * 18, "explore the far left safely at %s" % player.position)
	if player.is_dead:
		return
	t.press("move_right")
	for tick in 310:
		if player.is_dead:
			break
		if tick in [22, 72]:
			t.press("jump")
		if tick in [50, 100]:
			t.release("jump")
		await t.physics_frame
		if player.position.x >= 4 * 18:
			break
	t.release("move_right")
	t.check(player.position.x >= 4 * 18 and not player.is_dead, "return to spawn at %s" % player.position)


func case_complete_assemblies(t) -> void:
	for n in [4, 5]:
		await t.open(STAGES % n)
		var details: TileMapLayer = t.node("FrontDetails")
		var parts := {Vector2i(1, 12): [20, 36], Vector2i(25, 11): [21, 37]} if n == 4 else {Vector2i(47, 10): [26, 42, 74], Vector2i(50, 11): [11, 27, 43]}
		for top: Vector2i in parts:
			for i in parts[top].size():
				var cell: Vector2i = top + Vector2i.DOWN * i
				var tile := details.get_cell_atlas_coords(cell)
				t.check(details.get_cell_source_id(cell) == (1 if n == 4 else 3) and tile.x + tile.y * 16 == parts[top][i], "complete stage %d prop at %s" % [n, cell])
	for n in range(4, Level.Campaign.count() + 1):
		await t.open(STAGES % n)
		var bank: TileMapLayer = t.node("TerrainFront")
		for tile in [Vector2i(2, 1), Vector2i(2, 5)]:
			for cell in bank.get_used_cells_by_id(0, tile):
				t.check(bank.get_cell_source_id(cell + Vector2i.LEFT) >= 0 and bank.get_cell_source_id(cell + Vector2i.RIGHT) >= 0, "exposed middle on stage %d at %s" % [n, cell])


func case_outer_bank_02(t) -> void:
	await _explore_bank(t, 2)


func case_outer_bank_06(t) -> void:
	await _explore_bank(t, 6)


func case_outer_bank_10(t) -> void:
	await _explore_bank(t, 10)


func _explore_bank(t, n: int) -> void:
	await t.open(STAGES % n)
	var player: Player = t.node("Player")
	t.press("move_left")
	for tick in 470:
		if tick % 59 == 12:
			t.press("jump")
		if tick % 59 == 40:
			t.release("jump")
		await t.physics_frame
		if player.is_dead:
			break
	t.release("move_left")
	t.release("jump")
	t.check(not player.is_dead and player.position.x < -7 * 18, "stage %d explore behind spawn" % n)
	t.press("move_right")
	for tick in 480:
		if tick % 55 == 7:
			t.press("jump")
		if tick % 55 == 40:
			t.release("jump")
		await t.physics_frame
		if player.is_dead or player.position.x >= 90:
			break
	t.release("move_right")
	t.release("jump")
	t.check(not player.is_dead and player.position.x >= 90, "stage %d return from left" % n)


func case_finish_details(t) -> void:
	await t.open(STAGES % 7)
	var candy: TileMapLayer = t.node("Scenery")
	var exit_cell := candy.local_to_map(candy.to_local(t.node("GoalFlag").global_position))
	for dx in range(-1, 2):
		t.check(candy.get_cell_source_id(exit_cell + Vector2i(dx, 0)) == -1, "leave air around the flag")
	var shelf: TileMapLayer = t.node("FrontDetails")
	for cell in shelf.get_used_cells_by_id(2):
		var tile := shelf.get_cell_atlas_coords(cell)
		t.check(tile not in [Vector2i(6, 0), Vector2i(6, 3)], "no loose cake interiors at %s" % cell)
	await t.open(STAGES % 10)
	var trim: TileMapLayer = t.node("TerrainFrontTrim")
	for name in ["Terrain", "TerrainFront"]:
		var bank: TileMapLayer = t.node(name)
		for cell in bank.get_used_cells_by_id(0):
			var tile := bank.get_cell_atlas_coords(cell)
			if cell.x >= 142 and tile.y == 1 and tile.x in [1, 2, 3]:
				t.check(trim.get_cell_source_id(cell) == 3 and trim.get_cell_atlas_coords(cell) == tile, "pavement at %s" % cell)
	var tree: TileMapLayer = t.node("Scenery")
	for cell in tree.get_used_cells_by_id(1, Vector2i(13, 4)):
		t.check(tree.get_cell_atlas_coords(cell + Vector2i.UP) == Vector2i(14, 1), "joint inside crown at %s" % cell)
