extends RefCounted
## Level flow: coins count up, the flag ends the level, the timer and distance add up.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const PLAYER := "Player"


## Touching a coin collects it and the HUD counts it.
func case_coin_counts(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	var total := level.get_progress().coins_total
	t.check(total == 15, "level 1 has 15 coins (%d)" % total)
	var coin: Node2D = t.node("Coins/Coin01")
	await t.place(PLAYER, coin.global_position, 5)
	t.check(level.get_progress().coins == 1, "one coin collected")
	var label: Label = t.node("HUD/CoinCounter/CoinLabel")
	t.check(label.text == "1 / 15", "HUD shows 1 / 15 (%s)" % label.text)
	await t.seconds(0.4)
	t.check(t.node("Coins/Coin01") == null, "the collected coin is gone after its pickup animation")
	t.check(level.get_progress().coins == 1, "standing on the spot doesn't count the coin twice")


## Touching the flag completes the level: message shown, player frozen.
func case_flag_completes_level(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	var player: CharacterBody2D = t.node(PLAYER)
	var flag: Node2D = t.node("GoalFlag")
	await t.place(PLAYER, flag.global_position + Vector2(-4, -8), 0)
	t.check(await t.until(func() -> bool: return level._finished, 2.0), "flag reached")
	var message: Label = t.node("HUD/MessageLabel")
	t.check(message.visible and message.text.begins_with("Level complete!"), "completion message shown")
	await t.seconds(0.3)
	var x := player.global_position.x
	await t.hold("move_left", 0.4)
	t.check(is_equal_approx(player.global_position.x, x), "player can't move after the flag")
	t.check(level.get_progress().distance_percent == 100, "distance is 100%")


## The level timer counts play time, and distance follows where the player is now.
func case_timer_and_distance(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	await t.hold("move_right", 1.0)
	var progress := level.get_progress()
	t.note("after 1 s running: %s, %d%%" % [progress.time_text(), progress.distance_percent])
	t.check(progress.time_seconds > 0.9 and progress.time_seconds < 1.3, "about 1 s counted")
	t.check(progress.distance_percent > 0, "distance grew while running right")
	var furthest := progress.distance_percent
	await t.hold("move_left", 0.5)
	var after := level.get_progress().distance_percent
	t.note("after walking back: %d%%" % after)
	t.check(after < furthest, "walking back lowers the distance")
	await t.hold("move_right", 0.5)
	t.check(level.get_progress().distance_percent >= after, "walking forward raises it again")
