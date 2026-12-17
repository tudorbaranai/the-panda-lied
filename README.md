# Godot Games

A small Godot 4 pixel platformer.

![The green alien mid-jump over a row of spikes toward two coins, with a blue walker enemy further along the grass](docs/images/hero.png)

<details>
<summary><b>More screenshots</b></summary>

<br>

| | |
|:-:|:-:|
| <img src="docs/images/stomp.png" alt="The alien bouncing off a walker it just stomped flat, on a raised grass ledge"><br>**Stomping a walker** | <img src="docs/images/platforms.png" alt="The alien jumping up through sand platforms over a gap, collecting a coin"><br>**Jump-through platforms** |
| <img src="docs/images/death_screen.png" alt="The Ouch! panel: coins 0 / 15, distance 35%, deaths, and Retry, Options and Main menu buttons"><br>**Death screen** | <img src="docs/images/level_complete.png" alt="Level complete! 15 / 15 coins, with the alien standing at the finish flag"><br>**Level complete** |

</details>

## Why I built this

My first years of gaming were mostly 2D platformers, a lot of them on the Game Boy, and I've made a few platformers of my own before. This one is an experiment: building one together with Claude Code as a pair programmer, to see how AI fits into my workflow and what it changes.

## Getting started

1. Install [Godot 4.7](https://godotengine.org/download) (the standard version).
2. Clone the repo:

   ```bash
   git clone https://github.com/tudorbaranai/godot-game.git
   ```

3. In Godot's Project Manager, click **Import**, pick `games/test_game/project.godot`, then press the **Run** button (Cmd+B on macOS).

Move with A / D or the arrow keys, jump with Space, W or Up. Land on walkers to stomp them, avoid the spikes, and reach the flag.

## Campaign

Each flag banks the coins you found and saves the next stage. Retry restarts the current stage. After level 10, Play starts at level 1 with your purchases and bank intact.

From level 4, press **N** near Pip for a hint. At the striped stall on levels 4, 6, 8 and 10, press **E** to spend banked coins. Use the arrows and Enter or the mouse to choose, and Esc to close. A spare life costs 3 coins. After you pass the heart marker, a death spends one spare life to bring you back there. A suit costs 6 coins and you can switch between owned suits for free.

| Stage | What to look for |
|---|---|
| 4 · Orchard Gate | Red drills hurt even from above. Try the higher route past the sunflowers. |
| 5 · Bluewater Quay | Wait at the edge for a blue giant. Jump on and release the movement keys. |
| 6 · Snowline Post | Ride the big bats across the lake and climb the clouds. |
| 7 · Sugar Stacks | Jump through the pastries to reach the upper shelves. |
| 8 · Copper Works | Run under a rising saw and jump through suspended orange beams. |
| 9 · Drift Harbour | Change from water to air at a small dock. |
| 10 · Last Light | Chain the rides together and take the high road above the last drill. |

## What's in the repo

| Folder | What's in it |
|---|---|
| `games/test_game/` | The platformer: a main menu, ten levels, coins, markets, guides, moving platforms, walkers, drills, saws, spikes, a death screen, a pause menu, Options and a finish flag, with its tests in `tests/` |
| `sprites_universal/` | Downloaded sprite packs shared by all games (each game copies what it uses) |
| `docs/` | How-to guides (start with `godot_terrain_painting.md`) and the screenshots above |
| `.claude/` | Workspace rules for Claude (`CLAUDE.md`) and local skills |
| `.mcp.json` | MCP server that lets Claude run, play, and screenshot the games |
| `.githooks/` | Pre-push check for secrets and personal data |

## Known limitations

- The death count resets when you close the game or press Play; the Options and the level reached are saved.
- One song for every level so far; special levels with their own music are planned.
- Keyboard only; no controller support.
- Only tested on macOS.

## License

The code is [MIT](LICENSE). The art is Kenney's [Pixel Platformer](https://kenney.nl/assets/pixel-platformer) pack, CC0, and the font is YukiPixels' [BoldPixels](https://yukipixels.itch.io/boldpixels), CC BY-SA 4.0. The sound effects are Juhani Junkala's [512 Sound Effects](https://opengameart.org/content/512-sound-effects-8-bit-style) and the music is congusbongus' [Napping on a Cloud](https://opengameart.org/content/napping-on-a-cloud) and Zane Little's [Interstellar Fleet 1](https://opengameart.org/content/interstellar-fleet-1), all CC0 (see [CREDITS](games/test_game/assets/CREDITS.md)).
