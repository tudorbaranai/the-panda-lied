# Asset credits

| Asset | Author | License | Source | Files here |
|---|---|---|---|---|
| BoldPixels 1.6 | YukiPixels (yukipixels.itch.io/boldpixels) | CC BY-SA 4.0 (credit required; changed versions of the font must keep the license) | `sprites_universal/yukipixels_bold_pixels/` | `fonts/yukipixels_bold_pixels/BoldPixels.ttf` (unchanged) |
| UI checkbox and slider knob | Made for this game | Same as the code (MIT) | - | `sprites/ui/` |
| Pixel Platformer 1.2 | Kenney (kenney.nl) | CC0 1.0 | `sprites_universal/kenney_pixel_platformer/` | `sprites/kenney_pixel_platformer/` (packed tile, character, and background sheets; `sky_strip.png` is cut from the background sheet) |
| Sound effects (placeholders) | Made for this game with `make_sfx.py` (sfx-generator skill; the tool is MIT, the sounds are the game's own) | Same as the code (MIT) | - | `audio/sfx/` |

## How the sound effects were made

Each file is version 1 of `python3 -I .claude/skills/sfx-generator/scripts/make_sfx.py --preset <preset> --seed 1 --variations 3 --out <folder>/` (run from the workspace root), renamed for its event:

| File | Preset |
|---|---|
| `jump.wav` | jump |
| `coin.wav` | coin |
| `stomp.wav` | hit |
| `death.wav` | hurt |
| `goal.wav` | powerup |
| `menu_move.wav` | blip |
| `menu_confirm.wav` | confirm |
| `menu_back.wav` | cancel |
