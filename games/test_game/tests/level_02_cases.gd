extends RefCounted
## Level 2 (mushroom forest), played like a player: running jumps from two distances
## over every pit and between the mushroom caps, both ways, then the walkers on their
## platforms. Jump cases remove the enemies, so they test the level's shape only.

const LEVEL_02 := "res://scenes/levels/level_02.tscn"
const PLAYER := "Player"
const TILE := 18.0


func _player(t) -> Player:
	return t.node(PLAYER) as Player


## Opens level 2 without its enemies.
func _open_empty(t) -> void:
	await t.open(LEVEL_02)
	for enemy in t.node("Enemies").get_children():
		enemy.free()


## Stands the player on a surface: column col, standing on row surface_row.
func _stand(t, col: float, surface_row: int) -> void:
	await t.place(PLAYER, Vector2(col * TILE + TILE / 2.0, surface_row * TILE), 10)


## Runs toward dir from where the player stands, jumps at edge_x (holding jump for
## hold_jump seconds; a short hold is a short hop), lets go of the direction once
## above land_x, and returns once the player lands or dies.
func _run_jump(t, dir: int, edge_x: float, land_x: float, hold_jump: float = 1.0) -> void:
	var player := _player(t)
	var move := "move_right" if dir > 0 else "move_left"
	t.press(move)
	var jumped := false
	var jump_frame := 0
	var airborne := false
	for i in 300:
		await t.physics_frame
		var x := player.global_position.x
		if not jumped and (x - edge_x) * dir >= -2.0:
			t.press("jump")
			jumped = true
			jump_frame = Engine.get_physics_frames()
		if jumped and (x - land_x) * dir >= 0.0:
			t.release(move)
		if jumped and Engine.get_physics_frames() - jump_frame >= hold_jump * Engine.physics_ticks_per_second:
			t.release("jump")
		if jumped and not player.is_on_floor():
			airborne = true
		if player.is_dead or (airborne and player.is_on_floor()):
			break
	t.release(move)
	t.release("jump")
	await t.frames(10)


## Jumps from one surface to another from two run-up distances; checks the player
## lands alive on the target surface, between its columns x0 and x1.
func _check_jump(t, what: String, dir: int, from_col: int, from_row: int, edge_x: float,
		to_x0: int, to_x1: int, to_row: int) -> void:
	for run_up in [1, 2]:
		await _open_empty(t)
		await _stand(t, from_col - run_up * dir, from_row)
		var land_x := ((to_x0 + to_x1 + 1) / 2.0) * TILE
		await _run_jump(t, dir, edge_x, land_x)
		var player := _player(t)
		var pos := player.global_position
		var on_target := absf(pos.y - to_row * TILE) < 2.0 and pos.x >= to_x0 * TILE - 4.0 and pos.x <= (to_x1 + 1) * TILE + 4.0
		t.check(not player.is_dead and player.is_on_floor() and on_target,
			"%s, %d-tile run-up: lands at (%.0f, %.0f)%s" % [what, run_up, pos.x, pos.y, " (dead)" if player.is_dead else ""])


## The first pit (columns 31-33): over it both ways. The coin cap above it
## (columns 30-34) covers the whole pit, so a running jump lands on the cap.
func case_first_pit_both_ways(t) -> void:
	await _check_jump(t, "pit, left to right (onto the cap)", 1, 30, 13, 31 * TILE, 30, 34, 10)
	await _check_jump(t, "pit, right to left (onto the cap)", -1, 34, 13, 34 * TILE, 30, 34, 10)


## The mushroom climb: ground to cap 1, cap 1 to cap 2, cap 2 to the top cap (3 tiles up each).
func case_mushroom_climb(t) -> void:
	await _check_jump(t, "ground to cap 1", 1, 39, 13, 40 * TILE, 41, 45, 10)
	await _check_jump(t, "cap 1 to cap 2", 1, 45, 10, 46 * TILE, 47, 51, 7)
	await _check_jump(t, "cap 2 to the top cap", 1, 51, 7, 52 * TILE, 53, 59, 4)


## The spikes under the climb (columns 53-55) can be jumped on the ground, both ways.
func case_climb_spikes_both_ways(t) -> void:
	await _check_jump(t, "spikes, left to right", 1, 51, 13, 53 * TILE - 16.0, 56, 60, 13)
	await _check_jump(t, "spikes, right to left", -1, 57, 13, 56 * TILE + 16.0, 48, 52, 13)


## The stepping stones over the long pit, left to right, every cap.
func case_stepping_stones_forward(t) -> void:
	await _check_jump(t, "ground to stone 1", 1, 75, 13, 76 * TILE, 78, 80, 12)
	await _check_jump(t, "stone 1 to the wide cap", 1, 80, 12, 81 * TILE, 83, 89, 11)
	await _check_jump(t, "wide cap to stone 3", 1, 89, 11, 90 * TILE, 92, 94, 9)
	await _check_jump(t, "stone 3 to stone 4", 1, 94, 9, 95 * TILE, 96, 98, 11)
	await _check_jump(t, "stone 4 to the ground", 1, 98, 11, 99 * TILE, 100, 104, 13)


## Past the walker pair the ground comes back: a jump that falls short of stone 3
## lands on the spikes, and the floor beside them is safe.
func case_spikes_under_the_stones_matter(t) -> void:
	await _open_empty(t)
	var deaths := (t.current_scene as Level).get_progress().deaths
	await _stand(t, 95, 13)
	await t.seconds(0.3)
	t.check((t.current_scene as Level).get_progress().deaths == deaths, "the floor beside the spikes is safe")
	await _stand(t, 89, 11)
	await t.hold("move_right", 0.6)
	await t.seconds(0.5)
	t.check((t.current_scene as Level).get_progress().deaths == deaths + 1, "walking off the wide cap lands on the spikes")


## The stepping stones, right to left (going back for a missed coin).
func case_stepping_stones_back(t) -> void:
	await _check_jump(t, "ground to stone 4", -1, 100, 13, 100 * TILE, 96, 98, 11)
	await _check_jump(t, "stone 4 to stone 3", -1, 96, 11, 96 * TILE, 92, 94, 9)
	await _check_jump(t, "stone 3 to the wide cap", -1, 92, 9, 92 * TILE, 83, 89, 11)
	await _check_jump(t, "wide cap to stone 1", -1, 83, 11, 83 * TILE, 78, 80, 12)
	await _check_jump(t, "stone 1 to the ground", -1, 78, 12, 78 * TILE, 70, 75, 13)


## The finale: from the hill over the spikes (landing on the ground or the cap above
## them), back onto the hill, and up the flag hill.
func case_finale_both_ways(t) -> void:
	for run_up in [1, 2]:
		await _open_empty(t)
		await _stand(t, 116 - run_up, 11)
		await _run_jump(t, 1, 117 * TILE, 122 * TILE)
		var player := _player(t)
		var pos := player.global_position
		var safe := absf(pos.y - 13 * TILE) < 2.0 and pos.x >= 120 * TILE or absf(pos.y - 8 * TILE) < 2.0
		t.check(not player.is_dead and player.is_on_floor() and safe,
			"hill over the spikes, %d-tile run-up: lands at (%.0f, %.0f)" % [run_up, pos.x, pos.y])
	await _check_jump(t, "ground back onto the hill", -1, 121, 13, 120 * TILE + 16.0, 113, 116, 11)
	await _check_jump(t, "up the flag hill", 1, 126, 13, 128 * TILE - 8.0, 128, 131, 12)


## Every walker stands on its platform and keeps to it: none falls into a pit.
func case_walkers_stay_on_their_platforms(t) -> void:
	await t.open(LEVEL_02)
	await t.place(PLAYER, Vector2(4 * TILE + 9, 13 * TILE), 0)
	var walkers: Array = t.node("Enemies").get_children()
	t.check(walkers.size() == 7, "level 2 has 7 walkers (%d)" % walkers.size())
	var start_y := {}
	for walker: CharacterBody2D in walkers:
		start_y[walker.name] = walker.global_position.y
	await t.seconds(6.0)
	for walker: CharacterBody2D in walkers:
		t.check(walker.is_on_floor() and absf(walker.global_position.y - start_y[walker.name]) < 1.0,
			"%s keeps to its platform (y %.0f, started %.0f)" % [walker.name, walker.global_position.y, start_y[walker.name]])
