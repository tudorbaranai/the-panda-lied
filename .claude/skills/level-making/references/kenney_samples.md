<!-- Study of Kenney's own sample screens (2026-12-10), done at the user's request:
"look at the sprites and the pictures he provides ... our levels are too empty". -->

# What Kenney's sample screens do

Sources: `sprites_universal/kenney_pixel_platformer/SampleA.png` and `SampleB.png`,
`kenney_pixel_platformer_farm_expansion/Sample.png`, `kenney_pixel_platformer_food_expansion/Sample.png`,
and the three screenshots on plows537's itch.io demo page. (The demo's download holds only Godot's
engine, without the game data, so it can't be played.)

Each sample is drawn at 2x and is exactly one 480x270 screen: 25.5 x 14.3 tiles, the
game's base view. A matcher script (in the session scratchpad, one-off) turned A, B and Food back
into tile grids; 66-74 ground cells per screen matched exactly, so the counts below are
per screen and come from those grids, checked by eye. Farm's ground doesn't sit on the
18 px grid of the picture, so it was read by eye only.

## Counted per screen (26 x 14 tiles)

| | Sample A (grass, snow) | Sample B (sand, water) | Our level 2 | Our level 3 (built from this study) |
| --- | --- | --- | --- | --- |
| Ground height changes | 8 | 7 | 0.7 (its caps hide flat runs up to 42 tiles) | 3.2 |
| Layered ground (a lower ledge drawn over the dirt behind it) | 4 | 5 | 0 | 1.5 |
| Props standing on the ground | 14 | 9 | 4.6 | 5.6 |
| Things above the ground line (clouds, planks, blocks, vines, pipes) | 9 | 14 | 2.0 (caps) | 1.8 (clouds, an island) |
| Enemies | 7 | 8 | 1.4 | 1.1 |
| Ground materials mixed | 3 (grass, sand, snow) | 1 (sand) + water | 1 | 1 + water |

Our levels are counted per screen of ground (lakes and pits left out); enemies and things
above the ground per screen of level. The samples are showcases, denser than a playable
level should be: the budgets in SKILL.md aim at about half their density.

## The tricks

1. **Ground in layers.** A hill is built as shelves. Each lower shelf has its own grass or
   sand top and its own outlined side, and it is drawn in front of the dirt of the shelf
   behind it, so the steps look like separate slabs stacked toward the viewer. One auto-tiled
   layer can't do this (touching ground merges into one block): it needs a second ground
   layer drawn in front (`TerrainFront`).
2. **Trees with depth.** The canopy is three blocks of leaf tiles: a tall center block (3 wide,
   5 high: 17 18 19 / 38 / 38 / 57 97 59) and two 3x3 side blocks, 2 columns out and 1-2 rows
   lower, drawn in front of it. The side blocks' rounded corners show the center block through
   them, which reads as 3D. Needs a decoration layer behind (`DecorationsBack`). The trunk has
   leaf tufts near the top (96), a bare branch on one side, and a leafy branch that crosses in
   front of the trunk with tufts at both ends.
3. **Upside-down plants are vines.** Plants 124 and 125 flipped vertically hang under
   overhangs and mushroom caps. There is no separate vine tile.
4. **Overhangs.** Ground juts out over a lower path (A, top left), with vines and a rope pole
   hanging from it, so the top of the screen has something in it.
5. **Water instead of a void.** B has a lake along the whole bottom (53 under a wave line),
   and waterfalls (34 / 54 / 74 or 35 / 55) pour down slots in the ground into it.
6. **Something at every height.** Clouds in three sizes (156 single, 153 + 155, 153 + 154 + 155),
   floating planks (146), blocks (6, 9-11, 47-50), coins in a diagonal arc (A: 3 coins over
   a gap), pipes coming in from the screen edge (93-95, 113-115, 132-135).
7. **One prop per spot.** Props never stand side by side with one of the same kind; most
   have at least one empty tile between them, and each kind appears once or twice per screen.
8. **Signs point the way** (arrow signs 84-88 at the start, before a jump, on a block mid-air).
9. **Same palette, new pieces per biome.** Farm: autumn trees with pale trunks, rounded hills,
   sunflowers, wheat, hay bales, a greenhouse. Food: cake and cream platforms, sausage platforms,
   lollipop trees, candles. The ground, the player and the enemies keep the same look.

## What needs new game code (not in the game yet)

Ladders (51, 71) and rope poles (69, 89, 109) to climb, springs (108), breakable bricks (6),
keys (27) and lock blocks (28) or doors (130, 150), levers (64-66) that move platforms, moving
planks, flying enemies (bats), spike-top enemies you can't stomp, fish jumping from water,
signs that show a hint when you walk past, water that moves (animated tiles or a
shader; the lakes are still pictures now, and kill only because they fill a pit). Until they exist, levels use
none of these pieces as decoration: a ladder you can't climb or a door you can't open
looks like a broken promise.

## plows537's demo, as the user played it (2026-12-10)

From the user's description of their screen recording; the frames are still to be
studied (the recording has to be saved somewhere readable first).

| Thing | How it behaves |
| --- | --- |
| Lever | Flipping it sends a platform left and right; the player rides it |
| Big enemy | Hurts only from the front (its teeth); its back is safe to touch |
| Drill-head enemy (red) | Hurts from the front and when landed on (spike on top); its back is safe; can't be killed |
| Bat | Does no damage; the player rides it from place to place |
| Trampoline | Launches the player much higher than a jump |
| Fish | Jumps out of the water; a sign shows "Watch for fish" while the player is in its area |
| Water | The surface moves (animated) |
| Tree branches | The player can stand and walk on them |
| Level start | No wall: the camera follows from the very start and falling off that side doesn't kill |
| Look | Props spread out with space between them, ground in front of ground in 3-4 layers, overhanging ground; the sky is empty (a weakness) |
| Death | A transition plays when the player dies and returns to the start |
