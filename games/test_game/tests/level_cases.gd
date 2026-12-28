extends RefCounted
## Level flow: coins count up, the flag ends the level and the next one starts,
## the timer and distance add up.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"
const LEVEL_02 := "res://scenes/levels/level_02.tscn"
const LEVEL_03 := "res://scenes/levels/level_03.tscn"
const MAIN_MENU := "res://scenes/ui/main_menu.tscn"

const PLAYER := "Player"


## Touching a coin collects it and the HUD counts it.
func case_coin_counts(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	var total := level.get_progress().coins_total
	t.check(total == 5, "level 1 has 5 coins (%d)" % total)
	var coin: Node2D = t.node("Coins/Coin01")
	await t.place(PLAYER, coin.global_position, 5)
	t.check(level.get_progress().coins == 1, "one coin collected")
	var label: Label = t.node("HUD/CoinCounter/CoinLabel")
	t.check(label.text == "1 / 5", "HUD shows 1 / 5 (%s)" % label.text)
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


func _current_is(t, path: String) -> bool:
	return t.current_scene != null and t.current_scene.scene_file_path == path


## Finishing level 1 saves level 2 as the place to continue from, and after
## "Level complete!" level 2 starts by itself: its own coins, distance 0, time 0,
## and the deaths count carried over.
func case_flag_starts_next_level(t) -> void:
	var profile := GameProgress.account()
	profile.deaths = 4
	GameProgress.store_account(profile)
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	t.check(level.next_level == LEVEL_02, "level 1 leads to level 2 (%s)" % level.next_level)
	var flag: Node2D = t.node("GoalFlag")
	await t.place(PLAYER, flag.global_position + Vector2(-4, -8), 0)
	t.check(await t.until(func() -> bool: return level._finished, 2.0), "flag reached")
	t.check(GameProgress.continue_level(LEVEL_01) == LEVEL_02, "level 2 is saved at once, so quitting during the wait still counts")
	await t.seconds(level.next_level_delay * 0.5)
	t.check(_current_is(t, LEVEL_01), "Level complete! stays on screen during the wait")
	var started: bool = await t.until(func() -> bool: return _current_is(t, LEVEL_02), level.next_level_delay + 1.0)
	t.check(started, "level 2 starts by itself")
	if not started:
		return
	await t.frames(5)
	var next: Level = t.current_scene as Level
	var progress := next.get_progress()
	var coins := next.get_tree().get_nodes_in_group("coins").size()
	t.check(progress.coins == 0 and progress.coins_total == coins, "level 2 counts its own coins (%d / %d)" % [progress.coins, progress.coins_total])
	t.check(next.get_node("HUD/CoinCounter/CoinLabel").text == "0 / %d" % coins, "the HUD shows level 2's coins")
	t.check(progress.distance_percent == 0, "distance starts at 0 %% (%d)" % progress.distance_percent)
	t.check(progress.time_seconds < 0.5, "time starts again (%.2f s)" % progress.time_seconds)
	t.check(progress.deaths == 4, "deaths carry over (%d)" % progress.deaths)
	t.check(not next.get_node("HUD/MessageLabel").visible, "no Level complete! message in the new level")


## The levels follow each other: 1, 2, 3.
func case_levels_in_order(t) -> void:
	await t.open(LEVEL_02)
	t.check((t.scene as Level).next_level == LEVEL_03, "level 2 leads to level 3 (%s)" % (t.scene as Level).next_level)


## The last level's flag goes back to the main menu, and the next Play starts from level 1.
func case_last_level_returns_to_menu(t) -> void:
	var last := Level.Campaign.MAP % Level.Campaign.count()
	GameProgress.save_level(last)
	var profile := GameProgress.account()
	profile.hoodie = true
	profile.outdanced = true
	profile.suit = 1
	profile.owned = [0, 1]
	GameProgress.store_account(profile)
	GameProgress.remember("A question")
	await t.open(last)
	var level: Level = t.scene as Level
	t.check(level.next_level.is_empty(), "last map ends the campaign")
	var flag: Node2D = t.node("GoalFlag")
	await t.place(PLAYER, flag.global_position + Vector2(-4, -8), 0)
	t.check(await t.until(func() -> bool: return level._finished, 2.0), "flag reached")
	var back: bool = await t.until(func() -> bool: return _current_is(t, MAIN_MENU), level.next_level_delay + 1.0)
	t.check(back, "the main menu opens after Level complete!")
	t.check(GameProgress.continue_level(LEVEL_01) == LEVEL_01, "the next Play starts from level 1")
	profile = GameProgress.account()
	t.check(not profile.hoodie and not profile.outdanced and not GameProgress.asked("A question"), "final flag clears run")
	t.check(profile.suit == 1 and profile.owned == [0, 1], "keep owned suits after finishing")



func case_covered_scene_changes(t) -> void:
	for advance in [true, false]:
		await t.open(LEVEL_01)
		await t.until(func(): return not t.root.has_node("SceneSlide"), 0.5)
		var stage_id: int = t.scene.get_instance_id()
		if advance:
			await t.place(PLAYER, t.node("GoalFlag").position, 0)
		else:
			t.node(PLAYER).die()
		if not t.check(await t.until(func(): return t.root.has_node("SceneSlide"), 2.5), "wipe starts"):
			return
		var slide = t.root.get_node("SceneSlide").get_child(0)
		await t.frames(5)
		t.check(slide._forward == advance and slide._amount > 0 and slide._amount < 1, "partial wipe in the right direction")
		t.check(t.current_scene.get_instance_id() == stage_id, "old scene under cover")
		await t.until(func(): return t.current_scene != null and t.current_scene.get_instance_id() != stage_id)
		t.check(slide._amount > 0.95, "new level starts covered")
		await t.seconds(0.35)
		t.check(not t.root.has_node("SceneSlide"), "wipe cleaned up")
