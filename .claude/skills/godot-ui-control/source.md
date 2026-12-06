# Source

Copied unchanged from [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
folder `skills/godot/godot-ui-control`, commit `523eb36dee00ab9c4c1d7a5eff1406e49ea5bc10` (vetted 2026-12-05).
Apache License 2.0: see `LICENSE` and `NOTICE` in this folder.

Notes for this workspace (not part of the original):
- Our games use `viewport` stretch, `expand` aspect and integer scaling at 480x270 with `PixelScreen` sizing the view; ignore its `canvas_items` / 1152x648 stretch advice.
- The game's UI rules (one theme, BoldPixels at multiples of 16 px, one gold button, `MenuButtons.setup()`) in `games/<game>/CLAUDE.md` come first; `ui_cases.gd` tests them.
- Its headless test in `assets/` is run from this folder by absolute path (`--script "$PWD/.claude/skills/<skill>/assets/<file>.gd"`); do not copy it into a game's `tests/`, which holds only `*_cases.gd` for the playtest runner.
- Skills it names as related but that are not installed here are only pointers; ignore them.
