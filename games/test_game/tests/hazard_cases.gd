extends RefCounted
## Things that kill or hurt: spikes, falling out of the level, walkers.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const PLAYER := "Player"


## Fall onto spikes: the player dies.
func case_spikes_kill(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place(PLAYER, spikes.global_position + Vector2(0, -40), 0)
	t.check(await t.until(func() -> bool: return player.is_dead, 2.0), "spikes kill the player")


## Falling below the camera limit kills the player.
func case_falling_out_kills(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	var level: Level = t.scene as Level
	await t.place(PLAYER, Vector2(300, level.camera_limit_bottom + 60), 0)
	t.check(await t.until(func() -> bool: return player.is_dead, 1.0), "falling out of the level kills")


## Drop onto the first walker from above: the walker is stomped, the player bounces.
func case_stomp_walker(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	var walker: Node2D = t.node("Enemies/EnemyWalker01")
	await t.place(PLAYER, walker.global_position + Vector2(0, -60), 0)
	var bounced: bool = await t.until(func() -> bool: return player.velocity.y < -100.0, 2.0)
	t.check(bounced, "player bounced off the walker")
	t.check(not player.is_dead, "player survived the stomp")
	await t.seconds(1.0)
	t.check(t.node("Enemies/EnemyWalker01") == null, "stomped walker is removed")


## Touching a walker from the side kills the player.
func case_walker_side_kills(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	var walker: Node2D = t.node("Enemies/EnemyWalker01")
	await t.place(PLAYER, walker.global_position + Vector2(-10, 0), 0)
	t.check(await t.until(func() -> bool: return player.is_dead, 1.0), "walking into a walker kills")
	t.check(t.node("Enemies/EnemyWalker01") != null, "the walker survives")


func case_fast_diagonal_drop(t) -> void:
	for offset in [69, 70]:
		await t.open(LEVEL_01)
		var walker: EnemyWalker = t.node("Enemies/EnemyWalker01")
		walker.speed = 0
		var player: Player = t.node(PLAYER)
		await t.place(PLAYER, walker.position + Vector2(-offset, -148), 0)
		t.press("move_right")
		var bounced: bool = await t.until(func(): return player.velocity.y < 0 or player.is_dead, 1.0)
		t.release("move_right")
		t.check(bounced and not player.is_dead and walker._is_squashed, "stomp at terminal velocity from %d" % offset)
