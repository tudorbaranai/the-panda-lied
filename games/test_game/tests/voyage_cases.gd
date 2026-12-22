extends RefCounted

const ORCHARD := "res://scenes/levels/level_04.tscn"
const QUAY := "res://scenes/levels/level_05.tscn"


func case_campaign_links(t) -> void:
	for n in range(1, Level.Campaign.count()):
		await t.open(Level.Campaign.MAP % n)
		t.check(t.scene.next_level == Level.Campaign.MAP % (n + 1), "stage %d links forward" % n)
		if n >= 4:
			t.check(t.scene.has_node("Market") == (n % 2 == 0), "markets on even stages")


func case_guide_and_market(t) -> void:
	GameProgress.save_level(ORCHARD, 45)
	var data := GameProgress.account()
	data.lives = 2
	GameProgress.store_account(data)
	await t.open(ORCHARD)
	await t.place("Player", Vector2(153, 198))
	await t.tap_key(KEY_E)
	t.check(not t.paused, "can't buy from the guide")
	await t.tap_key(KEY_N)
	t.check(t.paused and t.node("Wayside").visible, "talk pauses the level")
	await t.tap_key(KEY_ESCAPE)
	await t.hold("move_right", 1.22)
	t.note("after walk %s market %s" % [t.node("Player").position,t.node("Market").position])
	await t.tap_key(KEY_N)
	t.check(not t.paused, "can't talk from the shop")
	await t.tap_key(KEY_E)
	await t.frames(18)
	t.check(t.paused and t.node("Wayside").visible, "shop open")
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().lives == 3 and GameProgress.account().bank == 30, "paid once for one life")
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().bank == 30 and GameProgress.account().lives == 3, "full hearts cost nothing")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().suit == 1 and GameProgress.account().bank == 0, "Frost purchased")
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	t.check(GameProgress.account().suit == 1 and GameProgress.account().owned.size() == 2, "can't overspend")
	await t.tap_key(KEY_ESCAPE)
	t.check(not t.paused and GameProgress.continue_level("") == ORCHARD, "close without losing progress")
	await t.open(QUAY)
	var sprite: AnimatedSprite2D = t.node("Player/AnimatedSprite2D")
	var frame := sprite.sprite_frames.get_frame_texture("idle", 0) as AtlasTexture
	t.check(frame.region.position.x == 48, "equipped suit carried into next level")


func case_water_and_three_hearts(t) -> void:
	GameProgress.save_level(QUAY, 15)
	var data := GameProgress.account()
	data.hoodie = true
	data.owned = [0, 1]
	data.suit = 1
	data.panda_deals = [0]
	GameProgress.store_account(data)
	GameProgress.remember("A question")
	await t.open(QUAY)
	for remaining in [2, 1, 0]:
		var player: Player = t.node("Player")
		var start := player.position
		await t.place("Player", Vector2(101 * 18, 14 * 18 - 8), 0)
		t.check(await t.until(func(): return player.is_dead, 0.4), "water kills on contact")
		var contact := player.position
		await t.frames(10)
		t.check(player.position.y > contact.y and player.position.x != contact.x, "sink with sideways motion")
		var hearts: HBoxContainer = t.node("HUD/Hearts")
		t.check(hearts.get_child_count() == 3, "three fixed heart slots")
		for i in 3:
			var atlas: AtlasTexture = hearts.get_child(i).texture
			t.check(atlas.region.position.x == (72 if i < remaining else 108), "heart %d" % i)
		await t.seconds(1.05)
		if remaining > 0:
			t.check(t.current_scene != t.scene and not t.paused, "automatic respawn")
			t.scene = t.current_scene
			t.check(t.scene.scene_file_path == QUAY and t.node("Player").position.distance_to(start) < 1, "same spawn")
			t.check(GameProgress.account().lives == remaining, "life saved")
			t.check(t.node("Shopkeeper").dressed and GameProgress.asked("A question"), "respawn keeps run")
	t.check(t.paused and t.node("DeathScreen").visible, "last heart ends run")
	data = GameProgress.account()
	t.check(not data.hoodie and not GameProgress.asked("A question") and data.panda_deals.is_empty(), "reset on last heart")
	t.check(data.owned == [0, 1] and data.suit == 1, "keep suit on game over")
	t.check(GameProgress.continue_level("first") == "first", "continue reset immediately")
	await t.tap_key(KEY_ENTER)
	await t.frames(8)
	t.check(t.current_scene.scene_file_path.ends_with("level_01.tscn"), "start over on level one")
	t.check(GameProgress.account().lives == 3 and GameProgress.account().bank == 0, "fresh lives, wallet emptied")


func case_drill_from_above(t) -> void:
	await t.open(ORCHARD)
	var drill: EnemyWalker = t.node("Enemies/Drill")
	# Lead the walking drill so the feet hit the centre of the spike.
	await t.place("Player", drill.position + Vector2(signf(drill.velocity.x) * 7, -46), 0)
	await t.frames(24)
	t.check(t.node("Player").is_dead and is_instance_valid(drill), "red spike beats a stomp")


func case_drill_near_miss(t) -> void:
	await t.open(ORCHARD)
	var drill: EnemyWalker = t.node("Enemies/Drill")
	await t.place("Player", drill.position + Vector2(-signf(drill.velocity.x) * 7, -46), 0)
	await t.frames(24)
	var player: Player = t.node("Player")
	t.check(player.is_on_floor() and not player.is_dead, "clear the trailing side of the narrow spike")


func case_bank_at_flag(t) -> void:
	await t.open(ORCHARD)
	var coin: Node2D = t.node("Coins/Coin02")
	await t.place("Player", coin.position, 4)
	t.check(t.scene.get_progress().wallet == 1 and GameProgress.account().bank == 0, "spendable before deposit")
	await t.place("Player", t.node("GoalFlag").position, 6)
	t.check(GameProgress.account().bank == 1 and GameProgress.continue_level("") == QUAY, "flag saves stage and deposit")


func case_saw_contact(t) -> void:
	await t.open("res://scenes/levels/level_08.tscn")
	await t.place("Player", t.node("Saw").position + Vector2(0, 7), 3)
	t.check(t.node("Player").is_dead, "a low wheel hits the player")


func case_last_light_message(t) -> void:
	await t.open(Level.Campaign.MAP % Level.Campaign.count())
	await t.place("Player", t.node("GoalFlag").position, 6)
	t.check(t.node("HUD/MessageLabel").text.begins_with("All %d levels clear!" % Level.Campaign.count()), "campaign clear message")


func case_palette_and_no_checkpoint(t) -> void:
	for n in range(4, Level.Campaign.count() + 1):
		await t.open(Level.Campaign.MAP % n)
		t.check(not t.scene.has_node("Beacon") and not t.scene.has_node("HUD/Status"), "no checkpoint or status text")
		for layer in t.scene.get_children():
			if layer is TileMapLayer:
				t.check(layer.tile_set == t.node("Terrain").tile_set and layer.tile_set.get_source_count() >= 4, "shared palette")
				if not layer.name.begins_with("Terrain"):
					t.check(not layer.collision_enabled, "decorations never block movement")


func _ride_back(t, path: String, shore: Vector2, run_up: int) -> void:
	await t.open(path)
	var ferry: AnimatableBody2D = t.node("Ferry" if path == QUAY else "TransportBat")
	var far: float = ferry.position.x + ferry.travel.x
	var start := ferry.position.x
	await t.place("Player", (shore + Vector2(run_up, 0)) * 18)
	var player: Player = t.node("Player")
	t.check(await t.until(func(): return ferry.position.x > far - 1, 7.0), "reaches far shore")
	t.press("move_left")
	await t.until(func(): return player.position.x <= shore.x * 18 + 8, 1.0)
	t.press("jump")
	await t.until(func(): return player.position.x <= far + 5, 1.0)
	t.release("move_left")
	t.release("jump")
	await t.frames(33)
	t.check(player.is_on_floor() and absf(player.position.x - ferry.position.x) < 18, "board from right with %d tiles" % run_up)
	await t.until(func(): return ferry.position.x < start + 1, 7.0)
	t.check(not player.is_dead and absf(player.position.x - start) < 18, "ride to left bank")
	t.press("move_left")
	await t.hold("jump", 0.41)
	t.release("move_left")
	await t.frames(35)
	t.check(player.is_on_floor() and player.position.x < start - 28, "jump back onto land")


func case_blue_return_run_up_1(t) -> void:
	await _ride_back(t, QUAY, Vector2(38, 11), 1)


func case_blue_return_run_up_2(t) -> void:
	await _ride_back(t, QUAY, Vector2(38, 11), 2)


func case_bat_return_run_up_1(t) -> void:
	await _ride_back(t, "res://scenes/levels/level_06.tscn", Vector2(49, 9), 1)


func case_bat_return_run_up_2(t) -> void:
	await _ride_back(t, "res://scenes/levels/level_06.tscn", Vector2(49, 9), 2)


func case_terrain_edges_and_openings(t) -> void:
	var profiles: Array = []
	for n in range(4, Level.Campaign.count() + 1):
		await t.open(Level.Campaign.MAP % n)
		var stage := t.scene as Node2D
		var floor_map: TileMapLayer = t.node("Terrain")
		var front: TileMapLayer = t.node("TerrainFront")
		var trim := stage.get_node_or_null("TerrainFrontTrim") as TileMapLayer
		var arrows := 0
		for layer in stage.get_children():
			if layer is TileMapLayer:
				arrows += layer.get_used_cells_by_id(0, Vector2i(5, 4)).size()
		t.check(arrows <= 1, "direction signs on stage %d" % n)
		var profile: Array[int] = []
		for x in range(0, 20):
			var height := 18
			while height > 0 and floor_map.get_cell_source_id(Vector2i(x, height - 1)) != -1:
				height -= 1
			profile.append(height)
		t.check(not profiles.has(profile), "distinct opening terrain on stage %d" % n)
		profiles.append(profile)
		if not trim:
			continue
		var seams: Array[Vector2i] = []
		for cell in trim.get_used_cells():
			var coords := trim.get_cell_atlas_coords(cell)
			if coords.x > 3 or coords.y > 1:
				continue
			var base := front if front.get_cell_source_id(cell) != -1 else floor_map
			var underneath := base.get_cell_atlas_coords(cell)
			if underneath.x < 0 or underneath.x > 3 or underneath.y not in [1, 5]:
				continue
			if coords.y != 1 or coords.x != underneath.x:
				seams.append(cell)
		t.check(seams.is_empty(), "open trim matches dirt edges on stage %d %s" % [n, seams])


func case_orchard_presets(t) -> void:
	await t.open("res://scenes/levels/design_studio.tscn")
	for name in ["OrchardFork", "OrchardLeft", "OrchardCurl", "OrchardWide"]:
		var trunk: TileMapLayer = t.node(name + "/Trunk")
		t.check(not trunk.collision_enabled, "pass through " + name)
		t.check(trunk.get_used_cells_by_id(1, Vector2i(13, 6)) == [Vector2i(0, -1)], "root at ground " + name)
		var joints := trunk.get_used_cells_by_id(1, Vector2i(13, 4))
		t.check(joints.size() == 1, "single crown joint " + name)
		for joint in joints:
			for y in range(joint.y + 1, -1):
				var tile := trunk.get_cell_atlas_coords(Vector2i(0, y))
				t.check(tile.y * 16 + tile.x in [76, 92, 93, 108, 110], "continuous trunk " + name)


func case_later_markets(t) -> void:
	for n in [6, 8, 10]:
		var path := Level.Campaign.MAP % n
		GameProgress.save_level(path)
		var data := GameProgress.account()
		data.bank = 30
		data.lives = 1
		GameProgress.store_account(data)
		await t.open(path)
		var counter: Node2D = t.node("Market")
		await t.place("Player", counter.position + Vector2(0, -8), 18)
		await t.tap_key(KEY_E)
		await t.frames(18)
		t.check(t.paused and t.node("Wayside").visible, "counter reachable on stage %d" % n)
		for press in 3:
			await t.tap_key(KEY_ENTER)
		t.check(GameProgress.account().lives == 3 and GameProgress.account().bank == 0, "buy only two missing hearts")
		await t.tap_key(KEY_ESCAPE)
