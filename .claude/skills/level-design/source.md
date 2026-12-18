# Source

Copied unchanged from [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
folder `skills/disciplines/level-design`, commit `38c4a0267b7fc7e454a53186992ba30d209f04ac` (vetted 2026-12-10).
Apache License 2.0: see `LICENSE` and `NOTICE` in this folder.

Notes for this workspace (not part of the original):
- Instructions only, no scripts. Its GDScript patterns are examples: a level's checks go into the game's `tests/` (`level_design_cases.gd`, `level_cases.gd`), never into a `tools/` folder in the game.
- Measure the jump with the playtest runner, not a new script; the game's jump budget is in `games/<game>/CLAUDE.md` (Tuning).
- Workspace rules win: build every level to look complete at the largest view (`PixelScreen.MAX_VIEW`), 2 tiles of headroom, test with running jumps from both sides.
- Blockout first, then dress: in this workspace the blockout is painted with the real terrains (auto-tiling), and decoration goes on the `Decorations` layer last.
- Skills it names as related but that are not installed here are only pointers; ignore them.
