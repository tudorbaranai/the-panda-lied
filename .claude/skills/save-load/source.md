# Source

Copied unchanged from [jame581/GodotPrompter](https://github.com/jame581/GodotPrompter),
folder `skills/save-load`, commit `b24a33b742887c8001e9f7e35ce7db7c3f65a957` (vetted 2026-12-05). Only this skill folder was taken,
not the plugin (its session-start hook is not installed).
MIT License: see `LICENSE` in this folder.

Notes for this workspace (not part of the original):
- `games/test_game/scripts/game_settings.gd` already saves Options to `user://settings.cfg` with ConfigFile; game progress gets its own file, never mixed into settings.
- Tests must point any save path at a test file (see `tests/setup.gd`), never the player's own.
