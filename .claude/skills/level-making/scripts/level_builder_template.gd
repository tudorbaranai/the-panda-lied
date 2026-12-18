extends SceneTree
## Level builder template (level-making skill). Copy it to the session scratchpad,
## set the constants, write the layout in _layout(), then run from the game folder:
##   godot --headless --path . --script <scratchpad>/build_level_NN.gd
## It starts from SRC's structure (sky, HUD, player, flag), clears its tiles, coins,
## hazards and enemies, paints the new layout and saves OUT. Re-running rebuilds OUT
## from scratch: once the user has edited OUT in the editor, edit it in place instead.
## Tile indexes are Kenney Pixel Platformer's (20 tiles per row of tiles_packed.png).
## Layers, back to front: DecorationsBack (back canopy blocks), Decorations, Terrain,
## FrontDetails (complete shelf props), TerrainFront (shelves with depth).
## The builder adds missing layers. Columns with no ground at the bottom fill
## with a lake when LAKES is on (Kenney's samples never show an empty pit).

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
const LAKES := true     # water in every pit (surface on row 14); false leaves pits empty

var lvl: Node2D
var terrain: TileMapLayer
var deco: TileMapLayer
var deco_back: TileMapLayer   # behind Decorations: back canopy blocks
var sky: TileMapLayer
var front: TileMapLayer       # ground drawn in front of Terrain
var ground_cells: Array[Vector2i] = []
var front_cells: Array[Vector2i] = []
var counts := {"Coin": 0, "Spikes": 0, "EnemyWalker": 0}

func _initialize() -> void:
	lvl = (load(SRC) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	lvl.name = NAME
	lvl.scene_file_path = ""
	terrain = lvl.get_node("Terrain")
	deco = lvl.get_node("Decorations")
	deco_back = _layer("DecorationsBack", deco, 0)
	deco_back.collision_enabled = false
	var details := _layer("FrontDetails", terrain, 1)
	details.collision_enabled = false
	front = _layer("TerrainFront", details, 1)
	sky = _layer("TerrainClouds", deco_back, 0)
	sky.collision_enabled = true
	sky.modulate.a = 1.0
	for layer in lvl.get_children():
		if layer is TileMapLayer:
			layer.clear()
		elif layer is TrailGuide or layer.name.begins_with("Pigeon"):
			layer.free()  # Never inherit another map's perches or conversation.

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

## The level's layer called layer_name, or a new one next to beside (offset 0: just
## behind it, 1: just in front), with beside's tileset.
func _layer(layer_name: String, beside: TileMapLayer, offset: int) -> TileMapLayer:
	var layer := lvl.get_node_or_null(layer_name) as TileMapLayer
	if layer != null:
		return layer
	layer = TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = beside.tile_set
	lvl.add_child(layer)
	lvl.move_child(layer, beside.get_index() + offset)
	layer.owner = lvl
	return layer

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
	var guide := preload("res://scenes/actors/shopkeeper.tscn").instantiate() as TrailGuide
	lvl.add_child(guide)
	guide.owner = lvl
	guide.position = Vector2(7.5, 13) * 18
	guide.advice = "Jump up through any cloud.\nLand on top to catch your breath."
	var bird := preload("res://scenes/actors/pigeon.tscn").instantiate() as AnimatedSprite2D
	bird.name = "Pigeon1"
	lvl.add_child(bird)
	bird.owner = lvl
	# Perch on the near shelf below the route so only the guide invites dialogue.
	bird.position = Vector2(15.5, 14) * 18

	# Example beats; replace with the level's own (see SKILL.md, "Plan the beats").
	# 1. Calm start: a lower shelf in front of the start ground, a tree with depth,
	# one easy coin on a low cap; one prop per spot, a tile or more apart.
	_front(10, 16, 14)
	cap(8, 12, 10, 13)
	coin(10, 9)
	tree("depth_full", 19, 13)
	plant(3, 13); sign_right(14, 13)
	# 2. First walker alone on flat ground, then a lake with clouds to hop.
	walker(26, 13)
	cloud(30, 31, 11)
	_ground(33, 33, 13)        # a low rock in the lake...
	waterfall(34, 13)          # ...and the waterfall between it and the ground it pours off
	_island(40, 46, 7, 8)       # a floating island: vines under it, 4 tiles of headroom
	vine(41, 9, 125); vine(45, 9, 124)
	# Add sky detail after the playable route and the prop silhouettes.
	sky_cloud(5, 7, 5)
	sky_cloud(13, 13, 2)
	sky_cloud(26, 27, 4)
	# ... more beats ...
	flag_at(W - 4, 12)

func _ground(x0: int, x1: int, top: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(top, BOTTOM + 1):
			ground_cells.append(Vector2i(x, y))

## A floating block of ground from x0 to x1, rows top to bottom.
func _island(x0: int, x1: int, top: int, bottom: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(top, bottom + 1):
			ground_cells.append(Vector2i(x, y))

## Ground drawn in front of Terrain: a shelf from x0 to x1 with its top on row top,
## down to the bottom. Where it overlaps higher Terrain it shows as a slab in front.
func _front(x0: int, x1: int, top: int) -> void:
	for x in range(x0, x1 + 1):
		for y in range(top, BOTTOM + 1):
			front_cells.append(Vector2i(x, y))

func set_cells() -> void:
	terrain.set_cells_terrain_connect(ground_cells, 0, GRASS, false)
	front.set_cells_terrain_connect(front_cells, 0, GRASS, false)
	if not LAKES:
		return
	# A lake wherever no ground reaches the bottom: surface 33 on row 14, plain water 73
	# below (53 is only 33's second animation frame: under 33 it shows two wave lines).
	for x in range(2, W - 2):
		var cell := Vector2i(x, BOTTOM)
		if terrain.get_cell_source_id(cell) == -1 and front.get_cell_source_id(cell) == -1:
			if deco.get_cell_source_id(Vector2i(x, 14)) == -1:  # keep a waterfall's foam
				_tile(x, 14, 33)
			for y in range(15, BOTTOM + 1):
				_tile(x, y, 73)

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

## Tree branch tiles and the sides they are open on (unflipped): a side that is open
## must join a tile open toward it, or the branch looks cut off. 117 trunk open both
## sides, 136 trunk open left, 138 trunk open right, 116 trunk closed; 119 and 99
## (leaf on top) middle pieces open both sides; end pieces: 118 bare and 98 leaf tuft
## (open right: they end a branch on the left; flipped they end one on the right),
## 139 curl (open left: ends a branch on the right). The branch kinds below are all
## closed at both ends; tests/level_design_cases.gd checks every level.

## Ready-made trees, so a level mixes several shapes: tree(model, x, ground_row).
const TREE_MODELS := {
	"depth_full": ["canopy", 4, {1: "leafy_both"}, "both"],
	"depth_left": ["canopy", 5, {1: "leafy_left", 3: "bare_right"}, "left"],
	"depth_right": ["canopy", 3, {1: "curl_right"}, "right"],
	"depth_tall": ["canopy", 6, {1: "leafy_long_right", 3: "bare", 4: "curl_left"}, "both"],
	"round_bare": ["round", 4, {1: "bare", 3: "leafy_left"}],
	"round_tall": ["round", 6, {1: "leafy_right", 3: "long_bare_left", 5: "curl_right"}],
	"thin": ["thin", 3, {1: "leafy_right"}],
}

func tree(model: String, x: int, ground_row: int) -> void:
	var m: Array = TREE_MODELS[model]
	match m[0]:
		"canopy": canopy_tree(x, ground_row, m[1], m[2], m[3])
		"round": big_tree(x, ground_row, m[1], m[2])
		"thin": tall_tree(x, ground_row, m[2][1])

## A big tree: a 3x3 canopy, then trunk_len trunk tiles and its roots. branches maps
## a trunk row (0 = just under the canopy) to a branch kind (see _trunk).
func big_tree(x: int, ground_row: int, trunk_len: int, branches: Dictionary = {}) -> void:
	var top := ground_row - 1 - trunk_len - 3
	var canopy := [[17, 18, 19], [37, 38, 39], [57, 97, 59]]
	for r in 3:
		for k in 3:
			_tile(x - 1 + k, top + r, canopy[r][k])
	_trunk(x, top + 3, trunk_len, branches)
	_tile(x, ground_row - 1, 137)

## A tall thin tree: a 2-tile crown on a short leafy trunk with one branch, and roots.
func tall_tree(x: int, ground_row: int, branch: String) -> void:
	var top := ground_row - 6
	_tile(x, top, 36)
	_tile(x, top + 1, 56)
	_trunk(x, top + 2, 3, {1: branch})
	_tile(x, ground_row - 1, 137)

## Trunk rows from top: 96 (leaves) first, plain 116 below, and the branch kinds:
## bare (118 | 117 | 118F), bare_left (118 | 136), bare_right (138 | 118F),
## long_bare_left (118 | 119 | 136), long_bare_right (138 | 119 | 118F),
## leafy_both (98 | 117 | 98F), leafy_left (98 | 136), leafy_right (138 | 98F),
## leafy_long_left (98 | 99 | 136), leafy_long_right (138 | 99 | 98F),
## curl_left (139F | 136), curl_right (138 | 139).
func _trunk(x: int, top: int, length: int, branches: Dictionary) -> void:
	for k in length:
		var y := top + k
		match branches.get(k, ""):
			"bare":
				_tile(x - 1, y, 118); _tile(x, y, 117); _tile(x + 1, y, 118, FLIP)
			"bare_left":
				_tile(x - 1, y, 118); _tile(x, y, 136)
			"bare_right":
				_tile(x, y, 138); _tile(x + 1, y, 118, FLIP)
			"long_bare_left":
				_tile(x - 2, y, 118); _tile(x - 1, y, 119); _tile(x, y, 136)
			"long_bare_right":
				_tile(x, y, 138); _tile(x + 1, y, 119); _tile(x + 2, y, 118, FLIP)
			"leafy_both":
				_tile(x - 1, y, 98); _tile(x, y, 117); _tile(x + 1, y, 98, FLIP)
			"leafy_left":
				_tile(x - 1, y, 98); _tile(x, y, 136)
			"leafy_right":
				_tile(x, y, 138); _tile(x + 1, y, 98, FLIP)
			"leafy_long_left":
				_tile(x - 2, y, 98); _tile(x - 1, y, 99); _tile(x, y, 136)
			"leafy_long_right":
				_tile(x, y, 138); _tile(x + 1, y, 99); _tile(x + 2, y, 98, FLIP)
			"curl_left":
				_tile(x - 1, y, 139, FLIP); _tile(x, y, 136)
			"curl_right":
				_tile(x, y, 138); _tile(x + 1, y, 139)
			"":
				_tile(x, y, 96 if k == 0 else 116)
			var kind:
				push_error("unknown branch kind %s" % kind)

## A decoration tile by its index in the tile sheet (20 per row).
func _tile(x: int, y: int, index: int, flags: int = 0) -> void:
	deco.set_cell(Vector2i(x, y), 0, Vector2i(index % 20, index / 20), flags)

## A tuft belongs on a crown. Paint on a separate layer to preserve the outline.
func crown_leaf(x: int, y: int) -> void:
	var cell := Vector2i(x, y)
	for art in [deco, deco_back]:
		var tile: Vector2i = art.get_cell_atlas_coords(cell)
		if art.get_cell_source_id(cell) == 0 and tile.x in [17, 18, 19] and tile.y in [0, 1, 2]:
			var leaves := _layer("Canopy", terrain, 0)
			leaves.collision_enabled = false
			leaves.set_cell(cell, 0, Vector2i(16, 0))
			return
	push_error("Missing crown at %s" % cell)

func plant(x: int, ground_row: int, index: int = 124) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(index % 20, index / 20))

func small_mushroom(x: int, ground_row: int, index: int) -> void:
	plant(x, ground_row, index)

func fence(x: int, ground_row: int) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(5, 5))

func sign_right(x: int, ground_row: int) -> void:
	deco.set_cell(Vector2i(x, ground_row - 1), 0, Vector2i(5, 4))

# --- objects ------------------------------------------------------------------

const FLIP_V := TileSetAtlasSource.TRANSFORM_FLIP_V

## A jump-through cloud from x0 to x1 on row y (alternative 1 of the cloud tiles has
## one-way collision). One tile: 156; two: 153 155; longer: 153 154.. 155.
func cloud(x0: int, x1: int, y: int) -> void:
	_cloud_row(terrain, x0, x1, y)

## Keep one whole cell empty on every side of a sky platform.
func sky_cloud(x0: int, x1: int, y: int) -> void:
	for x in range(x0 - 1, x1 + 2):
		for row in range(y - 1, y + 2):
			var cell := Vector2i(x, row)
			if cell in ground_cells or cell in front_cells:
				return
			for layer in lvl.get_children():
				if layer is TileMapLayer and layer.get_cell_source_id(cell) != -1:
					return
	_cloud_row(sky, x0, x1, y)

func _cloud_row(layer: TileMapLayer, x0: int, x1: int, y: int) -> void:
	if y * 18 - 100 < lvl.get("camera_limit_top"):
		push_error("Move the cloud at %d, %d down to leave room for a full jump." % [x0, y])
		return
	for x in range(x0, x1 + 1):
		var index := 154
		if x0 == x1:
			index = 156
		elif x == x0:
			index = 153
		elif x == x1:
			index = 155
		layer.set_cell(Vector2i(x, y), 0, Vector2i(index % 20, index / 20), 1)

## A waterfall in column x from row top down into the lake (surface on row 14):
## 34 top, 54 falling water, 74 foam on the lake, each animated in the tileset (35, 55
## and 75 are their second frames, never placed). Put land on both sides of it: the
## hill it pours off, and a rock or the far shore (_ground(x - 1, x - 1, 13)).
func waterfall(x: int, top: int) -> void:
	_tile(x, top, 34)
	for y in range(top + 1, 14):
		_tile(x, y, 54)
	_tile(x, 14, 74)

## A plant hanging upside down (a vine) from the underside above row y.
func vine(x: int, y: int, index: int) -> void:
	_tile(x, y, index, FLIP_V)

## A tree with depth, as in Kenney's samples: a tall block of leaves behind
## (DecorationsBack), smaller blocks in front of its sides, lower down (sides: "both",
## "left", "right" or "none"), and a trunk with leaves at the top and branches (see _trunk).
func canopy_tree(x: int, ground_row: int, trunk_len: int, branches: Dictionary = {1: "leafy_both"}, sides: String = "both") -> void:
	var top := ground_row - 1 - trunk_len - 5
	var block := [[17, 18, 19], [37, 38, 39], [37, 38, 39], [37, 38, 39], [57, 97, 59]]
	for r in 5:
		for k in 3:
			deco_back.set_cell(Vector2i(x - 1 + k, top + r), 0, Vector2i(block[r][k] % 20, block[r][k] / 20))
	var side := [[17, 18, 19], [37, 38, 39], [57, 58, 59]]
	for r in 3:
		for k in 3:
			if sides in ["both", "left"]:
				_tile(x - 3 + k, top + 1 + r, side[r][k])
			if sides in ["both", "right"]:
				_tile(x + 1 + k, top + 2 + r, side[r][k])
	_trunk(x, top + 5, trunk_len, branches)
	_tile(x, ground_row - 1, 137)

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
