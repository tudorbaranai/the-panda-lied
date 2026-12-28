extends RefCounted
## Player movement: jump heights stay inside the level-design budget, running works.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const PLAYER := "Player"
const TILE := 18.0


## Hold jump on flat ground: the peak stays between 3 and 4 tiles (CLAUDE.md says about 3.5).
func case_full_jump_height(t) -> void:
	await t.open(LEVEL_01)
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
	await t.open(LEVEL_01)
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
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	var start_x := player.global_position.x
	await t.hold("move_right", 0.5)
	t.check(player.global_position.x - start_x > 40.0, "player ran right")
	t.check(not player.is_dead, "player is alive")


## Run left from the start: the level's left edge stops the player, nothing kills them.
func case_left_edge_blocks(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	await t.hold("move_left", 1.5)
	t.check(not player.is_dead, "player is alive at the left edge")
	t.check(player.is_on_floor(), "player still stands on the ground")
	t.check(player.global_position.x > 0.0, "player stays inside the level")


## A jump pressed in the air just before the flag freezes the player must not
## fire on landing: a finished level never jumps (or plays the jump sound).
func case_no_buffered_jump_after_freeze(t) -> void:
	await t.open(LEVEL_01)
	var player: Player = t.node(PLAYER)
	var jumps := {"count": 0}
	player.jumped.connect(func() -> void: jumps.count += 1)
	# Two tiles up: falling takes about 0.22 s, so after 0.15 s the coyote time is
	# over and the 0.12 s jump buffer is still running when the player lands.
	await t.place(PLAYER, player.global_position + Vector2(0, -2 * TILE), 0)
	await t.seconds(0.15)
	t.check(not player.is_on_floor(), "player still in the air")
	t.press("jump")
	# physics_frame comes before the player's own step: wait two, so it has seen the press.
	await t.physics_frame
	await t.physics_frame
	t.check(not player.is_on_floor(), "jump pressed before landing")
	player.freeze()
	t.check(await t.until(func() -> bool: return player.is_on_floor(), 2.0), "player lands")
	await t.seconds(0.3)
	t.release("jump")
	t.check(jumps.count == 0, "no jump after the freeze (%d)" % jumps.count)
	t.check(player.is_on_floor(), "player stays on the ground")


## A frozen player (level complete) can't be killed: no death sound or death
## screen over "Level complete!".
func case_frozen_player_cannot_die(t) -> void:
	await t.open(LEVEL_01)
	var player: Player = t.node(PLAYER)
	player.freeze()
	player.die()
	await t.seconds(0.5)
	t.check(not player.is_dead, "a frozen player ignores die()")
	t.check(not t.paused, "no death screen")


## Sweep subpixel camera phases at the two Orchard Gate ledges in the phone report.
func case_grounded_feet(t) -> void:
	await t.open("res://scenes/levels/level_04.tscn")
	t.node("Enemies/Drill3").queue_free()
	var player: CharacterBody2D = t.node(PLAYER)
	var sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D")
	for ledge in [Vector2(2379, 180), Vector2(2547, 144)]:
		await t.place(PLAYER, ledge - Vector2(0, 40.36), 45)
		t.check(player.is_on_floor(), "grounded at %s" % ledge)
		var texture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
		var feet := sprite.global_position.y + sprite.offset.y + texture.get_height() * 0.5
		for i in 100:
			var scroll := i * 0.01
			if roundi(feet + scroll) != roundi(ledge.y + scroll):
				t.check(false, "feet at %f separate from %s at scroll %.2f" % [feet, ledge, scroll])
				break
	await t.hold("jump", 0.1)
	t.check(not player.is_on_floor() and is_zero_approx(sprite.offset.y), "jump clears floor correction")
