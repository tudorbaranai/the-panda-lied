# Source

Copied unchanged from [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
folder `skills/godot/godot-ui-control`, commit `523eb36dee00ab9c4c1d7a5eff1406e49ea5bc10` (vetted 2026-12-05).
Apache License 2.0: see `LICENSE` and `NOTICE` in this folder.

Notes for this workspace (not part of the original):
- Keep `PixelScreen`, the 480 × 270 base, `viewport` stretch and nearest filtering. Preserve native integer scaling and the approved Web fit. Check UI and touch alignment after fractional browser resizing with the [Web export checks](../playtest-qa/references/web_export.md).
- The game's UI rules (one theme, BoldPixels at multiples of 16 px, one gold button, `MenuButtons.setup()`) in `games/<game>/CLAUDE.md` come first; `ui_cases.gd` tests them.
- Its headless test in `assets/` is run from this folder by absolute path (`--script "$PWD/.claude/skills/<skill>/assets/<file>.gd"`); do not copy it into a game's `tests/`, which holds only `*_cases.gd` for the playtest runner.
- Skills it names as related but that are not installed here are only pointers; ignore them.
- Only keyboard navigation preselects a gold button. Direct touch darkens wood while pressed. Keep the same reversible fullscreen shortcut on Home and Play Again so exiting a session never traps the player.
- Size both movement buttons together from the available width and height. Offset the pair around a cutout, preserve the thumb targets below the art and test the gap and simultaneous Jump again after fullscreen changes.
