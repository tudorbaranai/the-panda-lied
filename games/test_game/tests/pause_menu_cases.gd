extends RefCounted
## Pause menu: Esc pauses and resumes, Retry reloads, it never opens over death or the finished level.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const PLAYER := "Player"


func _menu(t) -> PauseMenu:
	return t.node("PauseMenu") as PauseMenu


## Esc pauses: the menu shows, the player can't move, Continue has focus.
func case_esc_pauses(t) -> void:
	await t.open(LEVEL_01)
	await t.seconds(0.5)
	var player: CharacterBody2D = t.node(PLAYER)
	await t.tap_key(KEY_ESCAPE)
	t.check(t.paused, "Esc pauses the game")
	t.check(_menu(t).visible, "pause menu is shown")
	var x := player.global_position.x
	await t.hold("move_right", 0.5)
	t.check(is_equal_approx(player.global_position.x, x), "player doesn't move while paused")
	t.check(_menu(t).get_node("%ContinueButton").has_focus(), "Continue has the focus")


## The pause menu shows the same numbers as the level.
func case_shows_level_stats(t) -> void:
	GameProgress.save_level(LEVEL_01, 13)
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	await t.hold("move_right", 1.0)
	await t.tap_key(KEY_ESCAPE)
	var progress := level.get_progress()
	var stats := _menu(t).get_node("%LevelStats")
	t.check(stats.get_node("%CoinsValue").text == str(13 + progress.coins), "wallet includes local pickups")
	t.check(not stats.get_node("%DistanceBar").visible, "no progress bar")
	t.check(stats.get_node("%DistanceValue").text == "%d%%" % progress.distance_percent, "distance percentage")
	var axis: float = stats.get_node("CoinsRow/Icon").get_global_rect().get_center().x
	for row in ["CoinsRow", "DistanceRow", "DeathsRow", "TimeRow"]:
		var icon: TextureRect = stats.get_node(row + "/Icon")
		t.check(icon.get_global_rect().get_center().x == axis, "same icon column for " + row)
		t.check(icon.texture.get_image().get_used_rect().size.x <= 14, "icon fits " + row)
	t.check(stats.get_node("%TimeValue").text == progress.time_text(), "time matches (%s)" % progress.time_text())


## Esc again resumes, and the player can run again.
func case_esc_again_continues(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	await t.tap_key(KEY_ESCAPE)
	t.check(not t.paused, "second Esc unpauses")
	t.check(not _menu(t).visible, "menu hidden")
	var x := player.global_position.x
	await t.hold("move_right", 0.4)
	t.check(player.global_position.x - x > 30.0, "player runs after continuing")


## Space presses the focused Continue button and doesn't make the player jump.
func case_space_on_continue_no_jump(t) -> void:
	await t.open(LEVEL_01)
	await t.seconds(0.3)
	var player: CharacterBody2D = t.node(PLAYER)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	var start_y := player.global_position.y
	await t.tap_key(KEY_SPACE)
	t.check(not t.paused, "Space on Continue unpauses")
	var min_y := start_y
	for i in 30:
		await t.physics_frame
		min_y = minf(min_y, player.global_position.y)
	t.check(start_y - min_y < 1.0, "player didn't jump (rose %.1f px)" % (start_y - min_y))


## Down + Enter picks Retry: the level reloads unpaused with the timer back at zero.
func case_retry_reloads(t) -> void:
	await t.open(LEVEL_01)
	await t.seconds(1.2)
	var old_scene: Node = t.scene
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	await t.tap_key(KEY_DOWN)
	t.check(_menu(t).get_node("%RetryButton").has_focus(), "Down moves focus to Retry")
	await t.tap_key(KEY_ENTER)
	await t.frames(5)
	t.check(t.current_scene != old_scene and t.current_scene is Level, "level reloaded")
	t.check(not t.paused, "not paused after retry")
	t.check((t.current_scene as Level).get_progress().time_seconds < 0.5, "timer restarted")


## The timer doesn't run while paused.
func case_timer_stops_while_paused(t) -> void:
	await t.open(LEVEL_01)
	await t.seconds(1.0)
	var level: Level = t.scene as Level
	await t.tap_key(KEY_ESCAPE)
	var before := level.get_progress().time_seconds
	await t.seconds(1.0)
	t.check(is_equal_approx(before, level.get_progress().time_seconds), "timer doesn't run while paused")


## Esc does nothing while dying or over the death screen.
func case_no_pause_when_dead(t) -> void:
	await t.open(LEVEL_01)
	var player: CharacterBody2D = t.node(PLAYER)
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place(PLAYER, spikes.global_position + Vector2(0, -40), 0)
	await t.until(func() -> bool: return player.is_dead, 2.0)
	await t.tap_key(KEY_ESCAPE)
	t.check(not _menu(t).visible, "no pause menu while dying")
	await t.until(func() -> bool: return t.paused, 3.0)
	await t.tap_key(KEY_ESCAPE)
	t.check(not _menu(t).visible, "no pause menu over the death screen")


## After the flag, Esc doesn't pause.
func case_no_pause_after_goal(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	var flag: Node2D = t.node("GoalFlag")
	await t.place(PLAYER, flag.global_position + Vector2(-4, -8), 0)
	await t.until(func() -> bool: return level._finished, 2.0)
	await t.tap_key(KEY_ESCAPE)
	t.check(not t.paused and not _menu(t).visible, "no pause after the level is complete")


func case_pause_keyboard_focus(t) -> void:
	await t.open(LEVEL_01)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	var continue_button: Button = _menu(t).get_node("%ContinueButton")
	var retry_button: Button = _menu(t).get_node("%RetryButton")
	var motion := InputEventMouseMotion.new()
	motion.position = continue_button.get_global_rect().get_center()
	t.scene.get_viewport().push_input(motion, true)
	await t.frames(2)
	t.check(not continue_button.is_hovered() and continue_button.has_focus(), "pointer ignored")
	await t.tap_key(KEY_S)
	t.check(retry_button.has_focus(), "S focuses Retry")
	t.check(continue_button.get_theme_constant("outline_size") == 2, "unfocused wood has white outlined text")
	t.check(retry_button.get_theme_constant("outline_size") == 0, "focused Retry has dark text without outline")
	await t.tap_key(KEY_Q)
	t.check(not t.paused, "Q resumes")


## Closing and reopening fast: the earlier open's delay can't switch the buttons on early.
func case_reopening_fast_keeps_the_input_delay(t) -> void:
	await t.open(LEVEL_01)
	await t.tap_key(KEY_ESCAPE)
	await t.frames(2)
	await t.tap_key(KEY_ESCAPE)
	await t.frames(2)
	await t.tap_key(KEY_ESCAPE)
	t.check(_menu(t).visible, "the menu is open again")
	await t.seconds(_menu(t).input_delay - 0.05)
	var continue_button: Button = _menu(t).get_node("%ContinueButton")
	t.check(continue_button.focus_mode == Control.FOCUS_NONE, "buttons still off right after the first delay ends")
	await t.seconds(0.2)
	t.check(continue_button.has_focus(), "buttons on after the latest open's delay")


func case_journal_keeps_the_level_paused(t) -> void:
	for stage in [4, 6]:
		var map := Level.Campaign.MAP % stage
		GameProgress.save_level(map, 13)
		await t.open(map)
		if stage == 4:
			await t.place("Player", t.node("Coins").get_child(0).position, 4)
			t.check(t.scene.get_progress().coins == 1, "carry one spendable pickup")
		else:
			await t.place("Player", t.node("TransportBat/Deck").global_position + Vector2.UP * 24, 23)
			t.check(GameProgress.journal.earned("bat"), "riding a transport bat")
		await t.tap_key(KEY_ESCAPE)
		await t.seconds(0.3)
		var before: LevelProgress = t.scene.get_progress()
		var pos: Vector2 = t.node(PLAYER).position
		var bat := t.node("TransportBat") as Node2D
		var perch := bat.position if bat else Vector2.ZERO
		var pause := _menu(t)
		var page: Control = pause.get_node("Page")
		await t.tap_key(KEY_DOWN)
		await t.tap_key(KEY_DOWN)
		await t.tap_key(KEY_ENTER)
		t.check(t.paused and page.is_visible_in_tree() and not pause.get_node("Center").visible, "journal replaces Pause")
		for key in [KEY_END, KEY_ENTER, KEY_Q]:
			await t.tap_key(key)
		t.check(page.is_visible_in_tree() and t.paused, "ordinary rows never resume")
		if stage == 4:
			await t.tap_key(KEY_ESCAPE)
		else:
			await t.tap_key(KEY_TAB)
			await t.tap_key(KEY_ENTER)
		t.check(t.paused and pause.get_node("%AchievementsButton").has_focus(), "back restores journal button")
		var after: LevelProgress = t.scene.get_progress()
		t.check(t.scene == t.current_scene and t.node(PLAYER).position == pos, "same scene and player")
		t.check(not bat or bat.position == perch, "ride stays frozen")
		t.check(after.time_seconds == before.time_seconds and after.deaths == before.deaths, "time and deaths unchanged")
		t.check(after.coins == before.coins and after.wallet == before.wallet, "pickup and wallet unchanged")
		await t.tap_key(KEY_ESCAPE)
		t.check(not t.paused, "resume after journal")
