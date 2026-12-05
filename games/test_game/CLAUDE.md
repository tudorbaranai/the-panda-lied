# Test Game

One-level 2D platformer used to prove out the Claude + Godot workflow. Workspace-wide rules are in `../../.claude/CLAUDE.md`.

## What's in it

- `scenes/levels/level_01.tscn` (main scene, script `scripts/levels/level.gd`): `Background` (Parallax2D), `Decorations` and `Terrain` (TileMapLayer, 18 px tiles), `Coins`, `Hazards`, `Enemies`, `GoalFlag`, `Player`, `HUD`.
- `scenes/actors/`: `player.tscn`, `enemy_walker.tscn`. `scenes/objects/`: `coin.tscn`, `spikes.tscn`, `goal_flag.tscn`. `scenes/ui/hud.tscn`, `death_screen.tscn`, `pause_menu.tscn`, `level_stats.tscn`. Each has a matching script under `scripts/`; `scripts/ui/menu_buttons.gd` holds the button behaviour every menu shares and `scripts/levels/level_progress.gd` the stats the menus show.
- `assets/themes/ui_theme.tres`: the one Theme for every menu and the HUD (BoldPixels font, paper panel, wood/gold buttons, label colours, progress bar, `TitleLabel`, `HintLabel` and `HudLabel` variations).
- `assets/fonts/yukipixels_bold_pixels/BoldPixels.ttf`: the game font (CC BY-SA 4.0, see `assets/CREDITS.md`). Imported with antialiasing, hinting and subpixel positioning off.
- `tests/`: regression tests, one `*_cases.gd` per area (player, hazards, level, death screen, pause menu, UI rules). See Testing below.
- `assets/tilesets/terrain_tileset.tres`: terrain set 0 (Match Sides) with `Grass ground` (atlas rows 0, 1, 6, 7, solid) and `Sand platform (jump-through)` (row 2, one-way collision); decoration tiles without collision. Paint ground with these terrains; see `../../docs/godot_terrain_painting.md`.
- `assets/sprites/kenney_pixel_platformer/sky_strip.png`: clouds + haze rows cut from `backgrounds_packed.png`; the `Background` sprites repeat it across the full level width (no runtime-only Parallax2D repeat), so the editor shows what the game shows.
- `assets/sprites/kenney_pixel_platformer/`: packed sheets copied from `sprites_universal/` (see `assets/CREDITS.md`). Tile index `i` in `tiles_packed.png` is at `Rect2((i % 20) * 18, (i / 20) * 18, 18, 18)`; characters are 24 px, 9 per row.

## Rules of the game

- Coins are counted through the `coins` group; the HUD shows collected / total.
- Enemies have a wide `StompArea` on the head and a smaller `HurtArea` on the body, checked every physics frame; the stomp wins when the player is falling (or barely rising) with feet above the enemy's head line. Walkers turn at walls and at ledges (`turns_at_ledges`, on by default). Spikes and falling below `camera_limit_bottom + 48` also kill.
- Death: after `death_screen_delay` the game pauses and the death screen opens (`level.gd` adds it and the pause menu to every level at runtime, so levels don't need their own copy). It shows the level stats block: this level's coins, distance (furthest x reached between the player's start and the goal flag) with a bar, `Level.total_deaths` (a static counter of deaths across all levels for the play session, not saved to disk) and the level time. Retry reloads the level; Options and Main menu emit signals that nothing uses yet. Buttons ignore input for `input_delay` (0.3 s) so mashing jump while dying doesn't retry.
- Pause: Esc (`ui_cancel`) pauses while the player is alive and the level isn't complete. Left panel: Continue / Retry / Options / Main menu; right panel: `level_name` (exported on the level, default "Level 1"), the stats block and "Esc: continue". Esc again or Continue resumes. The level time counts only while playing (not paused, dead or finished).
- Touching the flag freezes the player and shows "Level complete!".

## UI consistency rules

- Every menu uses `assets/themes/ui_theme.tres` (set on its top `CenterContainer`). No per-scene colours, styles or font sizes: change the theme, or add a type variation there.
- Font: BoldPixels only, at multiples of 16 px (its pixel grid; any other size draws uneven pixels). Body text is the plain `Label` (ink, 16), titles `TitleLabel` (white, ink outline 8, 32), helper text `HintLabel` (faded ink, 16), HUD text `HudLabel` (white, ink outline 4, 16). Buttons: white with outline 2 on wood, dark without outline on gold.
- The HUD uses the theme too (on `CoinCounter` and `MessageLabel`).
- Level stats are always an instance of `scenes/ui/level_stats.tscn`, filled with `show_progress(level.get_progress())`: same rows in the same order (coins, distance with its bar, deaths, time) everywhere. Add a stat there, never in one menu.
- Buttons: the main action comes first and gets the focus on open; gold means focused (the mouse moves the focus); wood means not focused. Wire them with `MenuButtons.setup()` and switch them off while the menu opens with `MenuButtons.set_enabled()`.
- An overlay menu is a `CanvasLayer` (layer 10, process mode Always) with the same dim colour behind it, pauses the game while open, and ignores input for a short `input_delay`.
- Panels: paper style from the theme, at least 150 px wide; panels side by side are 8 px apart and the same height.

## Tuning

Player feel is set by exported values on `Player` (run speed 120, jump velocity -340, gravity 900 with 1.6x when falling, coyote 0.1 s, jump buffer 0.12 s). Max jump is about 3.5 tiles high and 4 tiles across; keep gaps and steps inside that, and leave 2 tiles of headroom under platforms. The character art faces left, so the sprite flips when moving right.

## Display and physics

- 480x270 viewport, window starts maximized (1440x810 when restored), `viewport` stretch with integer scaling, nearest filtering, physics interpolation on. Embedded in the editor's Game workspace the window can be a few pixels short of the next scale and drop a size; the user can untick Embed Game on Next Play.
- Physics layers: 1 `world` (tiles), 2 `player`, 3 `enemies`. Pickups and hazards are Area2Ds with mask 2.

## Testing

Run all tests from the workspace root (a few seconds; exit 1 if any fails):

```bash
godot --headless --fixed-fps 60 --path games/test_game --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- --cases res://tests
```

Add `--only pause_menu` to run one file or case. Every feature adds its cases to the matching file. `Level.total_deaths` is static and keeps counting across cases, so compare against its value at the start of a case. `ui_cases.gd` holds the UI consistency rules above as checks: change them together.

## Testing with the MCP server

- Node paths: `/root/Level01/Player`, `/root/Level01/Enemies/EnemyWalker01`, `/root/Level01/HUD/CoinCounter/CoinLabel`, `/root/Level01/PauseMenu`, `/root/Level01/DeathScreen`.
- Pause with `simulate_input` action `ui_cancel` (or key `Escape`). Click menu buttons by full path (`/root/Level01/PauseMenu/Center/Panels/MenuPanel/Rows/RetryButton`): the bare name `RetryButton` finds the hidden death screen's button first.
- In the headless runner, `press()` only sets the action state, which `_unhandled_input` never sees; use `await t.tap_key(KEY_ESCAPE)` to open the pause menu. Buttons fire on key release, which `tap_key` includes.
- Releasing jump early cuts the jump, so an `action` tap gives a short hop. Use `hold_ms` (about 250) for a full jump.
- To check a section, teleport with `run_script` (set `global_position`, zero `velocity`, call `reset_physics_interpolation()`, then `Camera2D.reset_smoothing()` after a physics frame). Pick spots over solid ground, or the player falls and the level restarts mid-test.
- Logs from the editor's Cmd+B runs: `~/Library/Application Support/Godot/app_userdata/Test Game/logs/godot.log`.
