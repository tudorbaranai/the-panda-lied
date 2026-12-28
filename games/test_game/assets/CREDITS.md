# Asset credits

| Asset | Author | License | Source | Files here |
|---|---|---|---|---|
| BoldPixels 1.6 | YukiPixels (yukipixels.itch.io/boldpixels) | CC BY-SA 4.0 (credit required; changed versions of the font must keep the license) | `sprites_universal/yukipixels_bold_pixels/` | `fonts/yukipixels_bold_pixels/BoldPixels.ttf` (unchanged) |
| Winking panda app icon | Made for this game | Same as the code (MIT) | - | `panda.png` |
| UI checkbox and slider knob | Made for this game | Same as the code (MIT) | - | `sprites/ui/` |
| Pixel Platformer 1.2 | Kenney (kenney.nl) | CC0 1.0 | `sprites_universal/kenney_pixel_platformer/` | `sprites/kenney_pixel_platformer/` (packed tile, character, and background sheets; `sky_strip.png` is cut from the background sheet) |
| Pixel Platformer Farm, Food and Industrial expansions | Kenney (kenney.nl) | CC0 1.0 | Original expansion folders in `sprites_universal/` | Packed tilemaps in `sprites/kenney_farm/`, `sprites/kenney_food/` and `sprites/kenney_industrial/` |
| The Essential Retro Video Game Sound Effects Collection [512 sounds] | Juhani Junkala (SubspaceAudio), opengameart.org/content/512-sound-effects-8-bit-style | CC0 1.0 (credit not required) | `sprites_universal/subspaceaudio_512_sound_effects/` | `audio/sfx/subspaceaudio_512_sound_effects/` (8 files, unchanged; which event uses which is below) |
| Napping on a Cloud (level music) | congusbongus, opengameart.org/content/napping-on-a-cloud | CC0 1.0 (credit not required) | `sprites_universal/congusbongus_napping_on_a_cloud/` | `audio/music/congusbongus_napping_on_a_cloud/napping_on_a_cloud.ogg` (unchanged; Loop on in its import) |
| Interstellar Fleet 1 (main menu music) | Zane Little Music, opengameart.org/content/interstellar-fleet-1 | CC0 1.0 (credit not required) | `sprites_universal/zane_little_interstellar_fleet_1/` | `audio/music/zane_little_interstellar_fleet_1/interstellar_fleet_1_loop.ogg` (the pack's `Interstellar Fleet 1 [LOOP].ogg`, renamed; Loop on in its import) |

## Last Light and Pause

The title screen combines the Kenney platformer, farm and industrial sheets with the trail characters credited below, the in-game hoodie, and original scenery. The title lettering uses BoldPixels. The Pause sheet uses Kenney’s flag and heart alongside an original wallet and clock.

## Trail characters

The Panda Lied includes these sprites with permission to distribute them in the game and its public source repository. The MIT license covers the game code. The artists retain their rights to the artwork.

| Character | Artist and original pack | Artwork in this repository |
|---|---|---|
| Red panda | Elthen · [Red Panda Sprites](https://elthen.itch.io/2d-pixel-art-red-panda-sprites) | [Red panda sheet](sprites/elthen_red_panda/red_panda.png) |
| Pigeon | Elthen · [Pigeon Sprites](https://elthen.itch.io/2d-pixel-art-pidgeon-sprites) | [Pigeon sheet](sprites/elthen_pigeon/pigeon.png) |
| Grandpa | Filimonov · [Characters for TDS](https://filimonov.itch.io/characters-for-tds) | [Four idle frames](sprites/filimonov_characters/) from `Grandpa_idle.gif` |

For reuse in other projects, see [Elthen’s Common Sense License 1.0](https://www.patreon.com/elthen/posts/licensing-27430241) and the original pack pages above.

## Which sound plays for which event

Set in `scenes/audio/sound_effects.tscn`; the original folder in the pack is in brackets.

| Event (node) | File |
|---|---|
| Jump | `sfx_movement_jump8.wav` (Movement/Jumping and Landing) |
| Coin | `sfx_coin_double4.wav` (General Sounds/Coins) |
| Stomp | `sfx_damage_hit10.wav` (General Sounds/Simple Damage Sounds) |
| Death | `sfx_sounds_falling2.wav` (Movement/Falling Sounds) |
| Goal | `sfx_sounds_fanfare1.wav` (General Sounds/Fanfares) |
| MenuMove | `sfx_menu_move4.wav` (General Sounds/Menu Sounds) |
| MenuConfirm | `sfx_menu_select1.wav` (General Sounds/Menu Sounds) |
| MenuBack | `sfx_sounds_pause2_out.wav` (General Sounds/Pause Sounds) |
