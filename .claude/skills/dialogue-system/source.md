# Source

Copied unchanged from [jame581/GodotPrompter](https://github.com/jame581/GodotPrompter),
folder `skills/dialogue-system`, commit `b24a33b742887c8001e9f7e35ce7db7c3f65a957` (vetted 2026-12-05). Only this skill folder was taken,
not the plugin (its session-start hook is not installed).
MIT License: see `LICENSE` in this folder.

Notes for this workspace (not part of the original):
- Its examples assume autoloads such as `GameState`, `ItemRegistry` and `Inventory`; our games have none of these. Build only what the dialogue needs.
- `ui_accept` handled in `_input` can fire again on a focused choice button; advance lines with the same press only once (test it).
- Text in the game's theme (BoldPixels at multiples of 16 px); boxes fit the 480x270 view.
