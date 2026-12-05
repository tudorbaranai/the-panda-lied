extends RefCounted
## Starting point for a game that has no tests/ folder yet (written for
## games/test_game, level_01). Copy it to games/<game>/tests/player_cases.gd,
## keep the cases that fit, add new ones. games/test_game/tests/ has more.
## Run: godot --headless --fixed-fps 60 --path games/<game> \
##     --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- --cases res://tests

const PLAYER := "Player"
const TILE := 18.0


## Hold jump on flat ground: the peak must stay inside the level-design budget.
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
	t.check(tiles > 3.0 and tiles < 4.0, "full jump is 3 to 4 tiles high (CLAUDE.md says about 3.5)")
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


## Run right from the start: moves at run speed and collects nothing by accident.
func case_run_right(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	var start_x := player.global_position.x
	await t.hold("move_right", 0.5)
	t.check(player.global_position.x - start_x > 40.0, "player ran right")
	t.check(not player.is_dead, "player is alive")


## Drop onto the first walker from above: the walker is stomped, the player bounces.
func case_stomp_walker(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	var walker: Node2D = t.node("Enemies/EnemyWalker01")
	await t.place(PLAYER, walker.global_position + Vector2(0, -60), 0)
	var bounced: bool = await t.until(func() -> bool: return player.velocity.y < -100.0, 2.0)
	t.check(bounced, "player bounced off the walker")
	t.check(not player.is_dead, "player survived the stomp")
	await t.seconds(1.0)
	t.check(t.node("Enemies/EnemyWalker01") == null, "stomped walker is removed")


## Fall onto spikes: the player dies, then the death screen opens and pauses the game.
func case_spikes_kill_and_death_screen(t) -> void:
	await t.open()
	var player: CharacterBody2D = t.node(PLAYER)
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place(PLAYER, spikes.global_position + Vector2(0, -40), 0)
	t.check(await t.until(func() -> bool: return player.is_dead, 2.0), "spikes kill the player")
	t.check(await t.until(func() -> bool: return t.paused, 3.0), "the game pauses for the death screen")
