extends SceneTree
## Prints a level as text, to check a layout without opening the editor (level-making skill):
##   godot --headless --path games/<game> --script "$PWD/.claude/skills/level-making/scripts/level_ascii.gd" -- res://scenes/levels/level_NN.tscn
## # solid, = jump-through, % ground in front (TerrainFront, TerrainFront2), w water, d decoration (also
## DecorationsBack), c coin, ^ spikes, E walker, P player, F flag.
## The first line gives the size and counts.
func _initialize() -> void:
	var path: String = OS.get_cmdline_user_args()[0]
	var ps := load(path) as PackedScene
	if ps == null:
		quit(1)
		return
	var level: Node = ps.instantiate()
	var terrain: TileMapLayer = level.get_node("Terrain")
	var deco: TileMapLayer = level.get_node("Decorations")
	var fronts: Array[TileMapLayer] = []  # TerrainFront, TerrainFront2: ground in front
	for child in level.get_children():
		if child is TileMapLayer and child.name.begins_with("TerrainFront"):
			fronts.append(child)
	var back := level.get_node_or_null("DecorationsBack") as TileMapLayer
	var r := terrain.get_used_rect().merge(deco.get_used_rect())
	const WATER := [33, 34, 35, 53, 54, 55, 73, 74, 75]
	print("%s: %d tiles wide, coins %d, walkers %d, spikes %d, decoration tiles %d, camera_limit_bottom %d" % [path.get_file(), terrain.get_used_rect().size.x,
		level.get_node("Coins").get_child_count(), level.get_node("Enemies").get_child_count(),
		level.get_node("Hazards").get_child_count(), deco.get_used_cells().size(), level.camera_limit_bottom])
	var marks := {}
	for group in ["Coins", "Hazards", "Enemies"]:
		for n: Node2D in level.get_node(group).get_children():
			marks[terrain.local_to_map(n.position)] = {"Coins": "c", "Hazards": "^", "Enemies": "E"}[group]
	marks[terrain.local_to_map(level.get_node("Player").position)] = "P"
	marks[terrain.local_to_map(level.get_node("GoalFlag").position)] = "F"
	for y in range(r.position.y, r.end.y):
		var line := "%3d " % y
		for x in range(r.position.x, r.end.x):
			var c := Vector2i(x, y)
			if marks.has(c): line += marks[c]
			elif fronts.any(func(f: TileMapLayer) -> bool: return f.get_cell_source_id(c) != -1): line += "%"
			elif terrain.get_cell_source_id(c) != -1:
				var d := terrain.get_cell_tile_data(c)
				line += "=" if d.get_collision_polygons_count(0) > 0 and d.is_collision_polygon_one_way(0, 0) else ("#" if d.get_collision_polygons_count(0) > 0 else "t")
			elif deco.get_cell_source_id(c) != -1:
				var a := deco.get_cell_atlas_coords(c)
				line += "w" if a.y * 20 + a.x in WATER else "d"
			elif back != null and back.get_cell_source_id(c) != -1: line += "d"
			else: line += "."
		print(line)
	level.free()
	quit()
