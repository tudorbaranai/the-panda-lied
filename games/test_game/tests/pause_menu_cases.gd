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
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	await t.hold("move_right", 1.0)
	await t.tap_key(KEY_ESCAPE)
	var progress := level.get_progress()
	var stats := _menu(t).get_node("%LevelStats")
	t.check(stats.get_node("%CoinsValue").text == "%d / %d" % [progress.coins, progress.coins_total], "coins match")
	t.check(int(stats.get_node("%DistanceBar").value) == progress.distance_percent, "distance bar matches")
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


## Mouse resting on Continue, then Down: only the focused Retry looks gold. Continue
## (hovered, not focused) looks like a plain wood button with white outlined text.
func case_mouse_and_arrows_show_one_gold_button(t) -> void:
	await t.open(LEVEL_01)
	await t.tap_key(KEY_ESCAPE)
	await t.seconds(0.3)
	var continue_button: Button = _menu(t).get_node("%ContinueButton")
	var retry_button: Button = _menu(t).get_node("%RetryButton")
	var motion := InputEventMouseMotion.new()
	motion.position = continue_button.get_global_rect().get_center()
	t.scene.get_viewport().push_input(motion, true)
	await t.frames(2)
	t.check(continue_button.is_hovered() and continue_button.has_focus(), "the mouse focuses Continue")
	t.check(continue_button.get_theme_color("font_hover_color") == continue_button.get_theme_color("font_focus_color"),
		"focused + hovered Continue keeps dark text")
	await t.tap_key(KEY_DOWN)
	t.check(retry_button.has_focus() and continue_button.is_hovered(), "Down focuses Retry, mouse still on Continue")
	t.check(continue_button.get_theme_stylebox("hover") == continue_button.get_theme_stylebox("normal"),
		"hovered Continue draws wood, not gold")
	t.check(continue_button.get_theme_color("font_hover_color") == continue_button.get_theme_color("font_color"),
		"hovered Continue keeps the white text")
	t.check(continue_button.get_theme_constant("outline_size") == 2, "hovered Continue keeps its text outline")
	t.check(retry_button.get_theme_constant("outline_size") == 0, "focused Retry has dark text without outline")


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
