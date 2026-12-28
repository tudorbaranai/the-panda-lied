extends RefCounted
## Level 3 (lake and clouds), played like a player: running jumps over the three
## lakes, cloud to cloud, both ways; up through a cloud to the floating island; the
## steps to the flag. Jump cases remove the enemies, so they test the level's shape only.

const LEVEL_03 := "res://scenes/levels/level_03.tscn"
const PLAYER := "Player"
const TILE := 18.0


func _player(t) -> Player:
	return t.node(PLAYER) as Player


## Opens level 3 without its enemies.
func _open_empty(t) -> void:
	await t.open(LEVEL_03)
	for enemy in t.node("Enemies").get_children():
		enemy.free()


## Stands the player on a surface: column col, standing on row surface_row.
func _stand(t, col: float, surface_row: int) -> void:
	await t.place(PLAYER, Vector2(col * TILE + TILE / 2.0, surface_row * TILE), 10)


## Runs toward dir, jumps at edge_x (holding jump for hold_jump seconds), lets go of
## the direction once above land_x, and returns once the player lands or dies.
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


## Jumps from one surface to another from each run-up in run_ups (tiles; a cloud two
## tiles wide only has room for 1); checks the player lands alive on the target
## surface, between its columns x0 and x1.
func _check_jump(t, what: String, dir: int, from_col: int, from_row: int, edge_x: float,
		to_x0: int, to_x1: int, to_row: int, run_ups: Array = [1, 2]) -> void:
	for run_up: int in run_ups:
		await _open_empty(t)
		await _stand(t, from_col - run_up * dir, from_row)
		var land_x := ((to_x0 + to_x1 + 1) / 2.0) * TILE
		await _run_jump(t, dir, edge_x, land_x)
		var player := _player(t)
		var pos := player.global_position
		var on_target := absf(pos.y - to_row * TILE) < 2.0 and pos.x >= to_x0 * TILE - 4.0 and pos.x <= (to_x1 + 1) * TILE + 4.0
		t.check(not player.is_dead and player.is_on_floor() and on_target,
			"%s, %d-tile run-up: lands at (%.0f, %.0f)%s" % [what, run_up, pos.x, pos.y, " (dead)" if player.is_dead else ""])


## The first lake: off the step, one cloud, onto hill B; and back.
func case_first_lake_both_ways(t) -> void:
	await _check_jump(t, "step to cloud 1", 1, 25, 12, 26 * TILE, 28, 30, 11)
	await _check_jump(t, "cloud to hill B", 1, 30, 11, 31 * TILE, 34, 36, 10)
	await _check_jump(t, "hill B to cloud", -1, 35, 10, 35 * TILE, 28, 30, 11, [0, 1])
	await _check_jump(t, "cloud 1 to the step", -1, 28, 11, 28 * TILE, 22, 25, 12)


## The floating island: a jump from below goes up through the cloud and lands on it
## (clouds are jump-through), then a jump left reaches the island and its coin.
func case_up_through_the_cloud_to_the_island(t) -> void:
	await _open_empty(t)
	await _stand(t, 52.5, 11)
	t.press("jump")
	await t.seconds(0.4)
	t.release("jump")
	var player := _player(t)
	t.check(await t.until(func() -> bool: return player.is_on_floor(), 2.0), "lands after the jump")
	t.check(absf(player.global_position.y - 8 * TILE) < 2.0,
		"a jump from below goes through the cloud and lands on top (y %.0f)" % player.global_position.y)
	await _check_jump(t, "cloud to the island", -1, 52, 8, 52 * TILE, 44, 50, 6, [1])
	await t.hold("move_left", 0.4)
	await t.seconds(0.3)
	var coins: int = (t.scene as Level).get_progress().coins
	t.check(coins == 1, "crossing the island picks up its coin (%d)" % coins)


## The second lake: over four clouds to the grove.
func case_second_lake_forward(t) -> void:
	await _check_jump(t, "shelf to cloud 1", 1, 62, 13, 63 * TILE, 65, 67, 11)
	await _check_jump(t, "cloud 1 to the wide cloud", 1, 67, 11, 68 * TILE, 70, 76, 10)
	await _check_jump(t, "wide cloud to cloud 3", 1, 76, 10, 77 * TILE, 79, 80, 11)
	await _check_jump(t, "cloud 3 to the grove", 1, 80, 11, 81 * TILE, 82, 86, 13, [1])


## The second lake the other way, back to the shelf.
func case_second_lake_back(t) -> void:
	await _check_jump(t, "grove to cloud 3", -1, 82, 13, 82 * TILE, 79, 80, 11)
	await _check_jump(t, "cloud 3 to the wide cloud", -1, 79, 11, 79 * TILE, 70, 76, 10, [1])
	await _check_jump(t, "wide cloud to cloud 1", -1, 70, 10, 70 * TILE, 65, 67, 11)
	await _check_jump(t, "cloud 1 to the shelf", -1, 65, 11, 65 * TILE, 57, 62, 13)


## The last lake and the steps up to the flag.
func case_last_lake_and_the_flag_steps(t) -> void:
	await _check_jump(t, "hill D to the cloud", 1, 115, 9, 116 * TILE, 118, 120, 9)
	await _check_jump(t, "cloud to the flag hill", 1, 120, 9, 121 * TILE, 124, 128, 11)
	await _check_jump(t, "flag hill to the cloud", -1, 124, 11, 124 * TILE, 118, 120, 9)
	await _check_jump(t, "cloud to hill D", -1, 118, 9, 118 * TILE, 109, 115, 9)
	await _check_jump(t, "up the first flag step", 1, 132, 11, 133 * TILE, 134, 137, 10)
	await _check_jump(t, "up to the flag", 1, 136, 10, 137 * TILE, 138, 141, 8)


## Falling into a lake kills, like a pit.
func case_the_lake_kills(t) -> void:
	await _open_empty(t)
	var deaths := (t.current_scene as Level).get_progress().deaths
	await t.place(PLAYER, Vector2(32 * TILE, 10 * TILE), 0)  # between the cloud and shore
	t.check(await t.until(func() -> bool: return (t.current_scene as Level).get_progress().deaths == deaths + 1, 3.0), "falling into the first lake kills")


## Every walker stands on its platform and keeps to it, the pair on the wide cloud too.
func case_walkers_stay_on_their_platforms(t) -> void:
	await t.open(LEVEL_03)
	await t.place(PLAYER, Vector2(4 * TILE + 9, 10 * TILE), 0)
	var walkers: Array = t.node("Enemies").get_children()
	t.check(walkers.size() == 7, "level 3 has 7 walkers (%d)" % walkers.size())
	var start_y := {}
	for walker: CharacterBody2D in walkers:
		start_y[walker.name] = walker.global_position.y
	await t.seconds(6.0)
	for walker: CharacterBody2D in walkers:
		t.check(walker.is_on_floor() and absf(walker.global_position.y - start_y[walker.name]) < 1.0,
			"%s keeps to its platform (y %.0f, started %.0f)" % [walker.name, walker.global_position.y, start_y[walker.name]])


## No end cap at the start: the ground left of the start is higher than a jump, so the
## player can't go on or fall there, and the camera still follows them (the land goes
## on past the biggest view's half width).
func case_the_start_has_no_edge(t) -> void:
	await _open_empty(t)
	var player := _player(t)
	var camera: Camera2D = t.node("Player/Camera2D")
	var half := PixelScreen.MAX_VIEW.x / 2.0
	t.check(camera.limit_left <= player.global_position.x - half,
		"at the start the camera is centred on the player, even at the biggest view (limit %d)" % camera.limit_left)
	var deaths := (t.current_scene as Level).get_progress().deaths
	t.press("move_left")
	await t.seconds(1.0)
	for i in 3:
		await t.hold("jump", 0.4)
		await t.seconds(0.4)
	t.release("move_left")
	await t.frames(10)
	var x := player.global_position.x
	t.check((t.current_scene as Level).get_progress().deaths == deaths and player.is_on_floor(), "running and jumping left from the start never dies")
	t.check(x > -2 * TILE and x < -1 * TILE, "the higher ground stops the player at column -2 (x %.0f)" % x)
	t.check(camera.limit_left <= x - half, "there the camera still shows land past the view's edge (limit %d, player %.0f)" % [camera.limit_left, x])


## No end cap past the flag: a player who jumps over the flag walks on to the
## invisible EndWall, and the camera still shows land beyond it.
func case_the_end_has_no_edge(t) -> void:
	await _open_empty(t)
	await _stand(t, 146, 8)
	var player := _player(t)
	var camera: Camera2D = t.node("Player/Camera2D")
	var deaths := (t.current_scene as Level).get_progress().deaths
	t.press("move_right")
	await t.seconds(1.0)
	for i in 3:
		await t.hold("jump", 0.4)
		await t.seconds(0.4)
	t.release("move_right")
	await t.frames(10)
	var x := player.global_position.x
	t.check((t.current_scene as Level).get_progress().deaths == deaths and player.is_on_floor(), "running and jumping right past the flag never dies")
	t.check(x > 151 * TILE and x < 152 * TILE, "the EndWall stops the player at column 151 (x %.0f)" % x)
	t.check(camera.limit_right >= x + PixelScreen.MAX_VIEW.x / 2.0,
		"there the camera still shows land past the view's edge (limit %d, player %.0f)" % [camera.limit_right, x])
