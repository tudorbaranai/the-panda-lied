extends RefCounted
## UI consistency rules (games/test_game/CLAUDE.md): one theme, one crisp pixel font,
## the same stats block in every menu, pause and death panels alike, every panel on screen.

const LEVEL_01 := "res://scenes/levels/level_01.tscn"

const THEME_PATH := "res://assets/themes/ui_theme.tres"
const FONT_PATH := "res://assets/fonts/yukipixels_bold_pixels/BoldPixels.ttf"
## BoldPixels is drawn on a 16 px grid: only whole multiples stay sharp.
const FONT_GRID := 16
const SCREEN := Rect2(0, 0, 480, 270)


func _text_controls(root: Node) -> Array[Control]:
	var result: Array[Control] = []
	for node in root.find_children("*", "Control", true, false):
		if node is Label or node is Button:
			result.append(node)
	return result


## The shared theme uses BoldPixels with smoothing off, so text stays sharp at 3x.
func case_font_is_crisp(t) -> void:
	var theme: Theme = load(THEME_PATH)
	t.check(theme.default_font != null and theme.default_font.resource_path == FONT_PATH, "theme font is BoldPixels")
	var font := theme.default_font as FontFile
	t.check(font != null and font.antialiasing == TextServer.FONT_ANTIALIASING_NONE, "font antialiasing off")
	t.check(font != null and font.hinting == TextServer.HINTING_NONE, "font hinting off")
	t.check(font != null and font.subpixel_positioning == TextServer.SUBPIXEL_POSITIONING_DISABLED, "subpixel positioning off")


## Every text in the HUD, the pause menu and the death screen uses the theme font at a crisp size.
func case_all_text_uses_the_theme(t) -> void:
	await t.open(LEVEL_01)
	var level: Level = t.scene as Level
	var theme: Theme = load(THEME_PATH)
	for root_name in ["HUD", "PauseMenu", "DeathScreen", "OptionsMenu"]:
		for control in _text_controls(t.node(root_name)):
			var where := "%s/%s" % [root_name, t.node(root_name).get_path_to(control)]
			var size := control.get_theme_font_size("font_size")
			t.check(size % FONT_GRID == 0, "%s font size %d is a multiple of %d" % [where, size, FONT_GRID])
			t.check(control.get_theme_font("font") == theme.default_font, "%s uses the theme font" % where)
	t.check(level != null, "level loaded")


## Both menus and the HUD take their look from the one shared theme.
func case_menus_share_the_theme(t) -> void:
	await t.open(LEVEL_01)
	var theme: Theme = load(THEME_PATH)
	for path in ["PauseMenu/Center", "DeathScreen/Center", "OptionsMenu/Center", "HUD/CoinCounter", "HUD/MessageLabel"]:
		var control: Control = t.node(path)
		t.check(control != null and control.theme == theme, "%s uses ui_theme.tres" % path)


## Both menus show the stats with the same LevelStats scene.
func case_menus_share_the_stats_block(t) -> void:
	await t.open(LEVEL_01)
	for path in ["PauseMenu", "DeathScreen"]:
		var stats: Node = t.node(path).get_node_or_null("%LevelStats")
		t.check(stats is LevelStats and stats.scene_file_path == "res://scenes/ui/level_stats.tscn",
			"%s uses level_stats.tscn" % path)


## A panel fits the smallest game view (480x270) and sits inside the current view
## (PixelScreen makes the view bigger on some screens; menus stay centred in it).
func _fits(panel: Control) -> bool:
	var rect := panel.get_global_rect()
	return rect.size.x <= SCREEN.size.x and rect.size.y <= SCREEN.size.y \
		and panel.get_viewport_rect().encloses(rect)


## Opened menus fit inside the 480x270 screen (a bigger font or a new row must not push them off).
func case_menus_fit_the_screen(t) -> void:
	await t.open(LEVEL_01)
	await t.hold("move_right", 0.5)
	await t.tap_key(KEY_ESCAPE)
	await t.frames(3)
	var pause_panel: Control = t.node("PauseMenu/Center/Panel")
	t.note("game view %s" % pause_panel.get_viewport_rect().size)
	t.check(_fits(pause_panel), "pause panel fits (%s)" % pause_panel.get_global_rect())
	await t.seconds(0.3)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_DOWN)
	await t.tap_key(KEY_ENTER)
	await t.frames(3)
	var options_panel: Control = t.node("OptionsMenu/Center/Panel")
	t.check(_fits(options_panel), "options panel fits (%s)" % options_panel.get_global_rect())
	await t.tap_key(KEY_ESCAPE)
	await t.tap_key(KEY_ESCAPE)
	var player: CharacterBody2D = t.node("Player")
	# Only the final heart opens the game-over panel.
	t.scene._account.lives = 1
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place("Player", spikes.global_position + Vector2(0, -40), 0)
	await t.until(func() -> bool: return player.is_dead, 2.0)
	await t.until(func() -> bool: return t.paused, 3.0)
	await t.frames(3)
	var panel: Control = t.node("DeathScreen/Center/Panel")
	t.check(_fits(panel), "death panel fits (%s)" % panel.get_global_rect())


## The pause menu is the death screen's twin: same width, same title style, same stats block, buttons below.
func case_pause_and_death_panels_match(t) -> void:
	await t.open(LEVEL_01)
	var pause_panel: Control = t.node("PauseMenu/Center/Panel")
	var death_panel: Control = t.node("DeathScreen/Center/Panel")
	t.check(pause_panel.custom_minimum_size == death_panel.custom_minimum_size, "same panel width")
	for path in ["PauseMenu", "DeathScreen"]:
		var rows: Node = t.node(path + "/Center/Panel/Rows")
		var title: Label = rows.get_child(0) as Label
		t.check(title != null and title.theme_type_variation == &"TitleLabel", "%s starts with a TitleLabel" % path)
		var stats: LevelStats = t.node(path).get_node("%LevelStats")
		t.check(rows.get_child(1) == stats or rows.get_child(1).is_ancestor_of(stats),
			"%s shows the stats block under the title" % path)
		t.check(rows.get_child(-1) is Button, "%s ends with its buttons" % path)


## Every Options row is the same height, so the list reads evenly (a checkbox style with
## margins once made its rows taller than the slider rows).
func case_options_rows_are_even(t) -> void:
	await t.open(LEVEL_01)
	var options: OptionsMenu = t.node("OptionsMenu")
	options.show()
	await t.frames(3)
	var heights: Array[float] = []
	for row in options.get_node("Center/Panel/Rows").get_children():
		if row is PanelContainer:
			heights.append(row.size.y)
	t.note("row heights %s" % [heights])
	t.check(heights.size() == 5, "five option rows")
	t.check(heights.min() == heights.max(), "all rows the same height")
	options.hide()


## Checkboxes sit in the middle of their row. Godot centres a checkbox by its largest
## icon slot (disabled and radio ones too), so every slot holds the same 12 px art;
## a bigger default icon left in one slot pushed the box to the top of the gold row.
func case_checkboxes_are_centred_in_their_rows(t) -> void:
	await t.open(LEVEL_01)
	var options: OptionsMenu = t.node("OptionsMenu")
	options.show()
	await t.frames(3)
	for check_name in ["%FullscreenCheck", "%ShakeCheck"]:
		var check: CheckBox = options.get_node(check_name)
		var icon_size := check.get_theme_icon("checked").get_size()
		for slot in ["unchecked", "checked_disabled", "unchecked_disabled", "radio_checked",
				"radio_unchecked", "radio_checked_disabled", "radio_unchecked_disabled"]:
			t.check(check.get_theme_icon(slot).get_size() == icon_size, "%s %s icon is %s" % [check_name, slot, icon_size])
		var row: Control = check.get_parent().get_parent()
		var gap_above := check.get_global_rect().position.y + (check.size.y - icon_size.y) / 2.0 - row.get_global_rect().position.y
		var gap_below := row.get_global_rect().end.y - (check.get_global_rect().position.y + (check.size.y + icon_size.y) / 2.0)
		t.check(is_equal_approx(gap_above, gap_below), "%s box centred in its row (%.0f px above, %.0f below)" % [check_name, gap_above, gap_below])
	options.hide()
