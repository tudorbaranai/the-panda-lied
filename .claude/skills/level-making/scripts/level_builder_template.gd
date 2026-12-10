extends SceneTree
## Level builder template (level-making skill). Copy it to the session scratchpad,
## set the constants, write the layout in _layout(), then run from the game folder:
##   godot --headless --path . --script <scratchpad>/build_level_NN.gd
## It starts from SRC's structure (sky, HUD, player, flag), clears its tiles, coins,
## hazards and enemies, paints the new layout and saves OUT. Re-running rebuilds OUT
## from scratch: once the user has edited OUT in the editor, edit it in place instead.
## Tile indexes are Kenney Pixel Platformer's (20 tiles per row of tiles_packed.png).

const SRC := "res://scenes/levels/level_01.tscn"
const OUT := "res://scenes/levels/level_NN.tscn"
const NAME := "LevelNN"
const NEXT_LEVEL := ""   # the level after this one; empty for the last level
const COIN: PackedScene = preload("res://scenes/objects/coin.tscn")
const SPIKES: PackedScene = preload("res://scenes/objects/spikes.tscn")
const WALKER: PackedScene = preload("res://scenes/actors/enemy_walker.tscn")
const W := 134          # columns
const BOTTOM := 17      # last ground row (camera_limit_bottom 288 shows down to row 15)
const GRASS := 0        # terrain_set 0 terrains: 0 grass, 1 sand (jump-through), 2 snow, 3 mushroom cap
const CAP := 3

var lvl: Node2D
var terrain: TileMapLayer
var deco: TileMapLayer
var ground_cells: Array[Vector2i] = []
var counts := {"Coin": 0, "Spikes": 0, "EnemyWalker": 0}

func _initialize() -> void:
	lvl = (load(SRC) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	lvl.name = NAME
	lvl.scene_file_path = ""
	terrain = lvl.get_node("Terrain")
	deco = lvl.get_node("Decorations")
	terrain.clear()
	deco.clear()
	for group in ["Coins", "Hazards", "Enemies"]:
		for child in lvl.get_node(group).get_children():
			lvl.get_node(group).remove_child(child)
			child.free()
	_layout()
	set_cells()
	for sprite: Sprite2D in [lvl.get_node("Background/Clouds"), lvl.get_node("Background/Haze")]:
		sprite.region_rect.size.x = W * 18
	lvl.set("next_level", NEXT_LEVEL)
	var packed := PackedScene.new()
	var err := packed.pack(lvl)
	if err == OK:
		err = ResourceSaver.save(packed, OUT)
	print("%s: %s, coins %d, spikes %d, walkers %d" % [OUT, error_string(err), counts.Coin, counts.Spikes, counts.EnemyWalker])
	lvl.free()
	quit(0 if err == OK else 1)

# --- layout -------------------------------------------------------------------

func _layout() -> void:
	# Walls at both ends, like level 1.
	for x in [0, 1, W - 2, W - 1]:
		for y in range(4, BOTTOM + 1):
			ground_cells.append(Vector2i(x, y))
	# Ground: [from, to, surface row]. Pits are the gaps between.
	for g in [[2, 29, 13], [35, W - 6, 13], [W - 5, W - 3, 12]]:
		_ground(g[0], g[1], g[2])
	player_at(4, 13)

	# Example beats; replace with the level's own (see SKILL.md, "Plan the beats").
	# 1. Calm start: decoration, one easy coin on a low cap.
	cap(8, 12, 10, 13)
	coin(10, 9)
	big_tree(17, 13, 5, {1: "bare", 3: "curl_right"})
	plant(3, 13); small_mushroom(6, 13, 128); bush(20, 13)
	# 2. First walker alone on flat ground, then a pit with a cap over it.
	walker(26, 13)
	cap(30, 34, 10, BOTTOM)
	# ... more beats ...
	flag_at(W - 4, 12)

func _ground(x0: int, x1: int, top: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(top, BOTTOM + 1):
			ground_cells.append(Vector2i(x, y))

func set_cells() -> void:
	terrain.set_cells_terrain_connect(ground_cells, 0, GRASS, false)

# --- pieces -------------------------------------------------------------------

## A mushroom cap from x0 to x1 on row y, its stem going down to ground_row - 1.
func cap(x0: int, x1: int, y: int, ground_row: int) -> void:
	var cells: Array[Vector2i] = []
	for x in range(x0, x1 + 1):
		cells.append(Vector2i(x, y))
	terrain.set_cells_terrain_connect(cells, 0, CAP, false)
	var stem := (x0 + x1) / 2
	terrain.set_cell(Vector2i(stem, y), 0, Vector2i(12, 0))
	var last := ground_row - 1 if ground_row < BOTTOM else BOTTOM
	for row in range(y + 1, last + 1):
		var tile := Vector2i(12, 2)
		if row == y + 1:
			tile = Vector2i(12, 1)
		elif row == last:
			tile = Vector2i(12, 3)
		deco.set_cell(Vector2i(stem, row), 0, tile)

const FLIP := TileSetAtlasSource.TRANSFORM_FLIP_H

## A big tree: a 3x3 canopy, then trunk_len trunk tiles and its roots. branches maps
## a trunk row (0 = just under the canopy) to "bare", "bare_long_right", "leafy_left",
## "leafy_right", "curl_left" or "curl_right"; other trunk rows are plain trunk.
## Every branch ends in an end piece: 118 (flipped on the right), a leaf tuft
## (98, 99) or the curl (139). 119 is a middle piece and never ends a branch.
func big_tree(x: int, ground_row: int, trunk_len: int, branches: Dictionary = {}) -> void:
	var top := ground_row - 1 - trunk_len - 3
	var canopy := [[17, 18, 19], [37, 38, 39], [57, 97, 59]]
	for r in 3:
		for k in 3:
			_tile(x - 1 + k, top + r, canopy[r][k])
	_trunk(x, top + 3, trunk_len, branches)
	_tile(x, ground_row - 1, 137)

## A tall thin tree: a 2-tile bush on a short leafy trunk with one branch, and roots.
func tall_tree(x: int, ground_row: int, branch: String) -> void:
	var top := ground_row - 6
	_tile(x, top, 36)
	_tile(x, top + 1, 56)
	_trunk(x, top + 2, 3, {1: branch})
	_tile(x, ground_row - 1, 137)

func _trunk(x: int, top: int, length: int, branches: Dictionary) -> void:
	for k in length:
		var y := top + k
		match branches.get(k, ""):
			"bare":
				_tile(x - 1, y, 118); _tile(x, y, 117); _tile(x + 1, y, 118, FLIP)
			"bare_long_right":
				_tile(x - 1, y, 118); _tile(x, y, 117); _tile(x + 1, y, 119); _tile(x + 2, y, 118, FLIP)
			"leafy_left":
				_tile(x - 2, y, 98); _tile(x - 1, y, 99); _tile(x, y, 117)
			"leafy_right":
				_tile(x, y, 117); _tile(x + 1, y, 99, FLIP); _tile(x + 2, y, 98, FLIP)
			"curl_right":
				_tile(x, y, 138); _tile(x + 1, y, 139)
			"curl_left":
				_tile(x, y, 138, FLIP); _tile(x - 1, y, 139, FLIP)
			_:
				_tile(x, y, 96 if k == 0 else (116 if k % 2 == 1 else 136))

## A decoration tile by its index in the tile sheet (20 per row).
func _tile(x: int, y: int, index: int, flags: int = 0) -> void:
	deco.set_cell(Vector2i(x, y), 0, Vector2i(index % 20, index / 20), flags)

func bush(x: int, ground_row: int) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(16, 0))

func bush_wide(x: int, ground_row: int) -> void:
	for k in 3:
		deco.set_cell(Vector2i(x + k, ground_row - 1), 0, Vector2i(17 + k, 3))

func plant(x: int, ground_row: int, index: int = 124) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(index % 20, index / 20))

func small_mushroom(x: int, ground_row: int, index: int) -> void:
	plant(x, ground_row, index)

func fence(x: int, ground_row: int) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(5, 5))

func sign_right(x: int, ground_row: int) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(5, 4))

# --- objects ------------------------------------------------------------------

func _add(scene: PackedScene, group: String, base: String, pos: Vector2) -> Node2D:
	counts[base] += 1
	var node := scene.instantiate() as Node2D
	node.name = "%s%02d" % [base, counts[base]]
	node.position = pos
	lvl.get_node(group).add_child(node)
	node.owner = lvl
	return node

func coin(x: int, y: int) -> void:
	_add(COIN, "Coins", "Coin", Vector2(x * 18 + 9, y * 18 + 9))

func coins_row(x0: int, x1: int, y: int) -> void:
	for x in range(x0, x1 + 1):
		coin(x, y)

## Spikes standing on the ground whose surface is surface_row.
func spikes(x: int, surface_row: int) -> void:
	_add(SPIKES, "Hazards", "Spikes", Vector2(x * 18 + 9, (surface_row - 1) * 18 + 9))

func walker(x: int, surface_row: int, direction: int = -1) -> void:
	var node := _add(WALKER, "Enemies", "EnemyWalker", Vector2(x * 18 + 9, surface_row * 18))
	node.set("start_direction", direction)

func player_at(x: int, surface_row: int) -> void:
	(lvl.get_node("Player") as Node2D).position = Vector2(x * 18 + 9, surface_row * 18)

func flag_at(x: int, surface_row: int) -> void:
	(lvl.get_node("GoalFlag") as Node2D).position = Vector2(x * 18 + 9, surface_row * 18 - 9)
