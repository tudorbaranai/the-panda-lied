extends RefCounted
## UI consistency rules (games/test_game/CLAUDE.md): one theme, one crisp pixel font,
## the same stats block in every menu, and every panel inside the screen.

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
	await t.open()
	var level: Level = t.scene as Level
	var theme: Theme = load(THEME_PATH)
	for root_name in ["HUD", "PauseMenu", "DeathScreen"]:
		for control in _text_controls(t.node(root_name)):
			var where := "%s/%s" % [root_name, t.node(root_name).get_path_to(control)]
			var size := control.get_theme_font_size("font_size")
			t.check(size % FONT_GRID == 0, "%s font size %d is a multiple of %d" % [where, size, FONT_GRID])
			t.check(control.get_theme_font("font") == theme.default_font, "%s uses the theme font" % where)
	t.check(level != null, "level loaded")


## Both menus and the HUD take their look from the one shared theme.
func case_menus_share_the_theme(t) -> void:
	await t.open()
	var theme: Theme = load(THEME_PATH)
	for path in ["PauseMenu/Center", "DeathScreen/Center", "HUD/CoinCounter", "HUD/MessageLabel"]:
		var control: Control = t.node(path)
		t.check(control != null and control.theme == theme, "%s uses ui_theme.tres" % path)


## Both menus show the stats with the same LevelStats scene.
func case_menus_share_the_stats_block(t) -> void:
	await t.open()
	for path in ["PauseMenu", "DeathScreen"]:
		var stats: Node = t.node(path).get_node_or_null("%LevelStats")
		t.check(stats is LevelStats and stats.scene_file_path == "res://scenes/ui/level_stats.tscn",
			"%s uses level_stats.tscn" % path)


## Opened menus fit inside the 480x270 screen (a bigger font or a new row must not push them off).
func case_menus_fit_the_screen(t) -> void:
	await t.open()
	await t.hold("move_right", 0.5)
	await t.tap_key(KEY_ESCAPE)
	await t.frames(3)
	var panels: Control = t.node("PauseMenu/Center/Panels")
	t.check(SCREEN.encloses(panels.get_global_rect()), "pause panels fit (%s)" % panels.get_global_rect())
	var left: Control = t.node("PauseMenu/Center/Panels/MenuPanel")
	var right: Control = t.node("PauseMenu/Center/Panels/StatsPanel")
	t.check(is_equal_approx(left.size.y, right.size.y), "both pause panels are the same height")
	await t.tap_key(KEY_ESCAPE)
	var player: CharacterBody2D = t.node("Player")
	var spikes: Node2D = t.node("Hazards/Spikes01")
	await t.place("Player", spikes.global_position + Vector2(0, -40), 0)
	await t.until(func() -> bool: return player.is_dead, 2.0)
	await t.until(func() -> bool: return t.paused, 3.0)
	await t.frames(3)
	var panel: Control = t.node("DeathScreen/Center/Panel")
	t.check(SCREEN.encloses(panel.get_global_rect()), "death panel fits (%s)" % panel.get_global_rect())
