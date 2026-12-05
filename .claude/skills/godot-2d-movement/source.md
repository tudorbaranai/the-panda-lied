# Source

Copied unchanged from [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
folder `skills/godot/godot-2d-movement`, commit `523eb36dee00ab9c4c1d7a5eff1406e49ea5bc10` (vetted 2026-12-05).
Apache License 2.0: see `LICENSE` and `NOTICE` in this folder.

Notes for this workspace (not part of the original):
- Our player (`games/test_game/scripts/actors/player.gd`) already has coyote time, jump buffer and fall gravity; read it before changing movement, and keep the jump budget in the game's CLAUDE.md.
- Its headless test in `assets/` is run from this folder by absolute path (`--script "$PWD/.claude/skills/<skill>/assets/<file>.gd"`); do not copy it into a game's `tests/`, which holds only `*_cases.gd` for the playtest runner.
- Skills it names as related but that are not installed here are only pointers; ignore them.
