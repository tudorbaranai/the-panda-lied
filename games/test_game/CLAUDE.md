# Test Game

One-level 2D platformer used to prove out the Claude + Godot workflow. Workspace-wide rules are in `../../.claude/CLAUDE.md`.

## What's in it

- `scenes/ui/main_menu.tscn` (main scene, script `scripts/ui/main_menu.gd`): `Background` (an instance of `main_menu_background.tscn`, a still winter scene painted with the tileset, with its own fixed `Camera2D`), `Blur` (layer 9, `assets/shaders/menu_blur.gdshader`), `UI` (layer 10: title, Play / Options / Quit, the "Made by Infertud" credit in the bottom-right corner), `OptionsMenu`.
- `scenes/levels/level_01.tscn` (script `scripts/levels/level.gd`): `Background` (Parallax2D), `Decorations` and `Terrain` (TileMapLayer, 18 px tiles), `Coins`, `Hazards`, `Enemies`, `GoalFlag`, `Player`, `HUD`.
- `scenes/actors/`: `player.tscn`, `enemy_walker.tscn`. `scenes/objects/`: `coin.tscn`, `spikes.tscn`, `goal_flag.tscn`. `scenes/ui/hud.tscn`, `death_screen.tscn`, `pause_menu.tscn`, `options_menu.tscn`, `level_stats.tscn`. Each has a matching script under `scripts/`. Shared code: `scripts/ui/overlay_menu.gd` (base of the death screen and the pause menu), `scripts/ui/menu_buttons.gd` (button behaviour every menu shares), `scripts/levels/level_progress.gd` (the stats the menus show), `scripts/game_settings.gd` (the saved Options), `scripts/pixel_screen.gd` (sizes the game view to the window, no black bars), `scripts/actors/camera_shake.gd` (added under the player's camera by the level), `scripts/audio/sound_effects.gd` (plays every sound effect), `scripts/audio/music.gd` (plays the background music).
- `assets/themes/ui_theme.tres`: the one Theme for every menu and the HUD (BoldPixels font, paper panel, wood/gold buttons, label colours, progress bar, `TitleLabel`, `MenuTitleLabel`, `HintLabel` and `HudLabel` variations).
- `assets/fonts/yukipixels_bold_pixels/BoldPixels.ttf`: the game font (CC BY-SA 4.0, see `assets/CREDITS.md`). Imported with antialiasing, hinting and subpixel positioning off.
- `assets/sprites/ui/`: `checkbox_on.png`, `checkbox_off.png`, `slider_knob.png`, pixel art made for this game in the theme's colours.
- `default_bus_layout.tres`: audio buses `Master`, `Music`, `Effects` (the Options Volume / Music / Effects sliders set them).
- `scenes/audio/sound_effects.tscn`: one `AudioStreamPlayer` per sound effect (`Jump`, `Coin`, `Stomp`, `Death`, `Goal`, `MenuMove`, `MenuConfirm`, `MenuBack`), all on the `Effects` bus, each with its own volume and polyphony. Swap a sound or change its volume there. Sounds are from Juhani Junkala's CC0 512-sound pack (`assets/audio/sfx/subspaceaudio_512_sound_effects/`; the whole pack is in `sprites_universal/` to pick others from; which file plays for which event is in `assets/CREDITS.md`).
- `scenes/audio/music.tscn`: one `AudioStreamPlayer` (`Player`, on the `Music` bus) and the song loudness (`volume_db`, -10) and fade times. Songs are in `assets/audio/music/<author>_<song>/`, OGG with Loop on in the Import dock.
- `tests/`: regression tests, one `*_cases.gd` per area (player, hazards, level, level design, main menu, death screen, pause menu, options menu, screen shake, sound, music, display, UI rules). See Testing below.
- `assets/tilesets/terrain_tileset.tres`: terrain set 0 (Match Sides) with `Grass ground` (atlas rows 0, 1, 6, 7, solid), `Sand platform (jump-through)` (row 2, one-way collision) and `Snow ground` (rows 4, 5, and alternative 1 of the dirt rows 6, 7, solid); decoration tiles without collision (also water, snow tufts, the snowman, the snow cloud); solid gold blocks (9, 10). Paint ground with these terrains; see `../../docs/godot_terrain_painting.md`.
- `assets/sprites/kenney_pixel_platformer/sky_strip.png`: clouds + haze rows cut from `backgrounds_packed.png`; the `Background` sprites repeat it across the full level width (no runtime-only Parallax2D repeat), so the editor shows what the game shows.
- `assets/sprites/kenney_pixel_platformer/`: packed sheets copied from `sprites_universal/` (see `assets/CREDITS.md`). Tile index `i` in `tiles_packed.png` is at `Rect2((i % 20) * 18, (i / 20) * 18, 18, 18)`; characters are 24 px, 9 per row.

## Rules of the game

- Coins are counted through the `coins` group; the HUD shows collected / total.
- Enemies have a wide `StompArea` on the head and a smaller `HurtArea` on the body, checked every physics frame; the stomp wins when the player is falling (or barely rising) with feet above the enemy's head line. Walkers turn at walls and at ledges (`turns_at_ledges`, on by default). Spikes and falling below `camera_limit_bottom + 48` also kill.
- Death: after `death_screen_delay` the game pauses and the death screen opens (`level.gd` adds it and the pause menu to every level at runtime, so levels don't need their own copy). It shows the level stats block: this level's coins, distance (where the player is now between the start and the goal flag; 100 % once the flag is reached) with a bar, `Level.total_deaths` (a static counter of deaths across all levels for the play session, not saved to disk) and the level time. Retry reloads the level; Options opens Options; Main menu goes to the main menu. Buttons ignore input for `input_delay` (0.3 s) so mashing jump while dying doesn't retry.
- Pause: Esc (`ui_cancel`) pauses while the player is alive and the level isn't complete. One panel, the death screen's twin: "Paused", the stats block, Continue / Retry / Options / Main menu. Esc again or Continue resumes. The level time counts only while playing (not paused, dead or finished).
- Options (from the main menu, the pause menu or the death screen): Fullscreen, Volume / Music / Effects (0 to 100 % in steps of 10, arrow keys or mouse), Screen shake, Back, Reset to defaults. It replaces the menu that opened it (on the main menu it hides the title and buttons); Back or Esc shows that menu again with Options selected. Every change applies and saves at once to `user://settings.cfg` (`GameSettings`); the main menu (or a level started directly) loads it. Fullscreen off returns to the maximized window (retried for 2 s, since macOS ignores it during its leave-fullscreen animation).
- Main menu: the game opens on it, Play selected. Play starts `first_level` (level 1, set in the Inspector) and resets `Level.total_deaths`; Quit waits `quit_delay` (0.15 s, so its click is heard) and closes the game (`quit_game`, which tests swap). Main menu on the pause menu or the death screen unpauses and comes back here. Esc does nothing on the main menu.
- Screen shake: stomping an enemy shakes the camera (`stomp_shake_strength` 3 px, `stomp_shake_duration` 0.25 s, exported on the level under Screen shake), in whole pixels, unless Screen shake is off. The player emits `stomped` when it bounces off an enemy; nothing else shakes the camera (running and jumping are tested to stay still).
- Touching the flag freezes the player and shows "Level complete!". A frozen player can't die or jump (not even a jump pressed just before the flag).
- Music: each level has a `music` song in the Inspector. Normal levels keep the default, Napping on a Cloud; special levels get their own song. The main menu has its own `music` (none yet: picking one). `Music.play(song)` fades the old song out and the new one in; the same song keeps playing, so Retry, the pause menu, the death screen and the next normal level never restart it (going to the menu and straight back fades it back in). `Music` lives under the root like `SoundEffects` and runs while paused.
- Sounds: `SoundEffects.play(&"Coin")` plays a sound by its node name. The main menu and the level call `SoundEffects.start()`, which puts one sound node under the tree's root (outside the level, so the Retry sound isn't cut off by the reload). Events: jump (`Player.jumped`, not stomp bounces), coin, stomp, death, flag. Jump, coin and stomp vary their pitch a little (`pitch_variation`). Menus: moving the focus (keys or mouse) and moving a slider blip (`MenuMove`), buttons and checkboxes play `MenuConfirm`, Back and Esc play `MenuBack`. A menu gives its first focus with `MenuButtons.focus_quietly()`, so opening it makes no blip.

## UI consistency rules

- Every menu uses `assets/themes/ui_theme.tres` (set on its top `CenterContainer`; on the main menu, on `UI/Screen`). No per-scene colours, styles or font sizes: change the theme, or add a type variation there.
- Font: BoldPixels only, at multiples of 16 px (its pixel grid; any other size draws uneven pixels). Body text is the plain `Label` (ink, 16), titles `TitleLabel` (white, ink outline 8, 32), the main menu title `MenuTitleLabel` (the same at 64), helper text `HintLabel` (faded ink, 16), HUD text `HudLabel` (white, ink outline 4, 16). Buttons: white with outline 2 on wood, dark without outline on gold.
- The HUD uses the theme too (on `CoinCounter` and `MessageLabel`).
- Level stats are always an instance of `scenes/ui/level_stats.tscn`, filled with `show_progress(level.get_progress())`: same rows in the same order (coins, distance with its bar, deaths, time) everywhere. Add a stat there, never in one menu.
- Buttons: the main action comes first and gets the focus on open; gold means focused (the mouse moves the focus); wood means not focused. Only one button is ever gold: the theme's hover style is wood, so a button left under the mouse after the arrow keys moved the focus looks like the others. Wire them with `MenuButtons.setup()` and switch them off while the menu opens with `MenuButtons.set_enabled()`.
- An overlay menu is a `CanvasLayer` (layer 10, process mode Always) with the same dim colour behind it, pauses the game while open, and ignores input for a short `input_delay`.
- Panels: one paper panel per menu (theme style). The death screen and the pause menu are twins (`OverlayMenu`: title, stats block, buttons, 176 px wide); Options is 240 px wide.
- Options rows: a `PanelContainer` with the `OptionRow` variation holding name + control; the row turns `OptionRowFocused` (gold) while its control has the focus, and the mouse moves the focus. Checkboxes and sliders take their look from the theme (`CheckBox`, `HSlider`); every row is 16 px tall. Every CheckBox icon slot (also disabled and radio) holds the same 12 px art: Godot centres the box by its largest slot.

## Tuning

Player feel is set by exported values on `Player` (run speed 120, jump velocity -340, gravity 900 with 1.6x when falling, coyote 0.1 s, jump buffer 0.12 s). Max jump is about 3.5 tiles high and 4 tiles across; keep gaps and steps inside that, and leave 2 tiles of headroom under platforms. The character art faces left, so the sprite flips when moving right.

## Display and physics

- 480x270 base view, window starts maximized (1440x810 when restored), `viewport` stretch with integer scaling and `expand` aspect, nearest filtering, physics interpolation on.
- No black bars on any screen: `PixelScreen.watch()` (called by the main menu and the level) picks the largest whole scale at which 480x270 fits and grows the view to fill the window (512x320 at 7x in fullscreen on a 3584x2240 Mac, 683x384 at 2x on a 1366x768 laptop). Bigger screens see a bit more of the level, up to `PixelScreen.MAX_VIEW` (720x405); past that (a small window at 1x, a 32:9 screen) the view stops growing and thin bars appear. Menus stay centred. It checks the window size every frame, because on macOS the size_changed signal misses the end of a resize animation. Never place UI or gameplay assuming exactly 480x270 is visible.
- Levels are built to look complete at 720x405 anywhere the camera can go (workspace rule). `tests/level_design_cases.gd` checks every level in its `LEVELS` list: level wider than the view, clouds and haze covering the view at the start, middle and end, ground reaching below the camera's lowest point. Add each new level to that list. Embedded in the editor's Game workspace the window can be a few pixels short of the next scale and drop a size; the user can untick Embed Game on Next Play.
- Physics layers: 1 `world` (tiles), 2 `player`, 3 `enemies`. Pickups and hazards are Area2Ds with mask 2.

## Testing

Run all tests from the workspace root (a few seconds; exit 1 if any fails):

```bash
godot --headless --fixed-fps 60 --path games/test_game --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- --cases res://tests
```

Add `--only pause_menu` to run one file or case. `tests/setup.gd` runs before every case: it points `GameSettings` at `user://test_settings.cfg` with the defaults, so tests never read or change the player's own settings. Every feature adds its cases to the matching file. `t.open()` with no path opens the main menu (the main scene); level cases open `LEVEL_01`. `Level.total_deaths` is static and keeps counting across cases, so compare against its value at the start of a case. `ui_cases.gd` holds the UI consistency rules above as checks: change them together. The runner plays faster than real time while headless audio moves in real time, so music tests check that a song plays and never restarts (`Music.song_started`), not its playback position.

## Testing with the MCP server

- Node paths: `/root/MainMenu/UI/Screen/Column/PlayButton` (also `OptionsButton`, `QuitButton`), `/root/Level01/Player`, `/root/Level01/Enemies/EnemyWalker01`, `/root/Level01/HUD/CoinCounter/CoinLabel`, `/root/Level01/PauseMenu`, `/root/Level01/DeathScreen`.
- Pause with `simulate_input` action `ui_cancel` (or key `Escape`). Click menu buttons by full path (`/root/Level01/PauseMenu/Center/Panels/MenuPanel/Rows/RetryButton`): the bare name `RetryButton` finds the hidden death screen's button first. In a fullscreen 7x window `click_element` can aim at the wrong spot (it reported the pause menu's Main menu button covered by the distance bar); use the arrow keys and Enter there.
- In the headless runner, `press()` only sets the action state, which `_unhandled_input` never sees; use `await t.tap_key(KEY_ESCAPE)` to open the pause menu. Buttons fire on key release, which `tap_key` includes.
- Releasing jump early cuts the jump, so an `action` tap gives a short hop. Use `hold_ms` (about 250) for a full jump.
- To check a section, teleport with `run_script` (set `global_position`, zero `velocity`, call `reset_physics_interpolation()`, then `Camera2D.reset_smoothing()` after a physics frame). Pick spots over solid ground, or the player falls and the level restarts mid-test.
- Logs from the editor's Cmd+B runs: `~/Library/Application Support/Godot/app_userdata/Test Game/logs/godot.log`.
