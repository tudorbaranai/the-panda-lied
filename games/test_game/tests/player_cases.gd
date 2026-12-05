extends RefCounted
## Player movement: jump heights stay inside the level-design budget, running works.

const PLAYER := "Player"
const TILE := 18.0


## Hold jump on flat ground: the peak stays between 3 and 4 tiles (CLAUDE.md says about 3.5).
func case_full_jump_height(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	var start_y := player.global_position.y
	var peak_y := start_y
	t.press("jump")
	for i in 60:
		await t.physics_frame
		peak_y = minf(peak_y, player.global_position.y)
	t.release("jump")
	var tiles := (start_y - peak_y) / TILE
	t.note("full jump: %.2f tiles" % tiles)
	t.check(tiles > 3.0 and tiles < 4.0, "full jump is 3 to 4 tiles high")
	t.check(await t.until(func() -> bool: return player.is_on_floor(), 2.0), "player lands again")


## A tap gives a short hop, clearly lower than a held jump.
func case_tap_jump_is_short(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	var start_y := player.global_position.y
	var peak_y := start_y
	t.press("jump")
	await t.physics_frame
	await t.physics_frame
	t.release("jump")
	for i in 40:
		await t.physics_frame
		peak_y = minf(peak_y, player.global_position.y)
	var tiles := (start_y - peak_y) / TILE
	t.note("tap jump: %.2f tiles" % tiles)
	t.check(tiles > 0.3 and tiles < 2.0, "tap jump is a short hop")


## Run right from the start: the player moves and stays alive.
func case_run_right(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	var start_x := player.global_position.x
	await t.hold("move_right", 0.5)
	t.check(player.global_position.x - start_x > 40.0, "player ran right")
	t.check(not player.is_dead, "player is alive")


## Run left from the start: the level's left edge stops the player, nothing kills them.
func case_left_edge_blocks(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	await t.hold("move_left", 1.5)
	t.check(not player.is_dead, "player is alive at the left edge")
	t.check(player.is_on_floor(), "player still stands on the ground")
	t.check(player.global_position.x > 0.0, "player stays inside the level")
