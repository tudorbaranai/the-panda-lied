extends RefCounted
## Death screen: opens paused after dying, shows the level stats, ignores early input, retries.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const PLAYER := "Player"


func _die(t) -> void:
	var player: CharacterBody2D = t.node(PLAYER)
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place(PLAYER, spikes.global_position + Vector2(0, -40), 0)
	await t.until(func() -> bool: return player.is_dead, 2.0)
	await t.until(func() -> bool: return t.paused, 3.0)


## After dying the game pauses and the death screen shows the same numbers as the level.
func case_shows_level_stats(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	var deaths_before := (t.current_scene as Level).get_progress().deaths
	await _die(t)
	var death: DeathScreen = t.node("DeathScreen")
	t.check(t.paused and death.visible, "death screen is shown and the game paused")
	var progress := level.get_progress()
	t.check((t.current_scene as Level).get_progress().deaths == deaths_before + 1, "the death is counted")
	var stats := death.get_node("%LevelStats")
	t.check(stats.get_node("%CoinsValue").text == "%d / %d" % [progress.coins, progress.coins_total], "coins match")
	t.check(stats.get_node("%DistanceValue").text == "%d%%" % progress.distance_percent, "distance text matches")
	t.check(int(stats.get_node("%DistanceBar").value) == progress.distance_percent, "distance bar matches")
	t.check(stats.get_node("%DeathsValue").text == str((t.current_scene as Level).get_progress().deaths), "deaths match")
	t.check(stats.get_node("%TimeValue").text == progress.time_text(), "time matches")


## Mashing a key right as the screen opens does nothing; after the delay Retry has focus.
func case_ignores_early_input(t) -> void:
	await t.open(LEVEL_01)
	var old_scene: Node = t.scene
	await _die(t)
	await t.tap_key(KEY_ENTER)
	await t.frames(5)
	t.check(t.current_scene == old_scene, "an early Enter doesn't retry")
	var death: DeathScreen = t.node("DeathScreen")
	await t.seconds(death.input_delay + 0.1)
	t.check(death.get_node("%RetryButton").has_focus(), "Retry has the focus after the delay")


## Start over begins a fresh run, even without visiting Home.
func case_retry_reloads(t) -> void:
	await t.open(LEVEL_01)
	await _die(t)
	await t.seconds(0.5)
	var old_scene: Node = t.scene
	await t.tap_key(KEY_ENTER)
	await t.frames(5)
	t.check(t.current_scene != old_scene and t.current_scene is Level, "level reloaded")
	t.check(not t.paused, "not paused after retry")
	t.scene = t.current_scene
	t.check(not t.node("DeathScreen").visible, "death screen hidden after retry")
	t.check(t.scene.get_progress().deaths == 0, "Start over clears deaths")
	await _die(t)
	t.check(t.scene.get_progress().deaths == 1, "only this run counts")
