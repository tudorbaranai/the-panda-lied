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

Studied from the user's 2 min 12 s screen recording: one frame a second cropped to the
game and laid out 9 to a sheet, plus 4-frames-a-second bursts on the water and the death.
The view is about the size of ours (one 480x270 screen, 18 px tiles).

**Route.** A grass start hill with an overhang, a lake with a big tree and the fish sign,
a cloud with a trampoline, a long ride on a bat over a sky stretch, then a snow biome that
climbs in steps to a hilltop with the big blue enemy, and a snow valley with a lever and a
moving plank up to a high cliff. The user lost all 3 hearts in the snow (the drill enemy)
and came back at the start.

| Thing | Seen in the video |
| --- | --- |
| Hearts | 3 hearts top left; a hit takes one (half-heart steps show while it empties). Not one-hit death |
| Death transition | Last heart gone: a stepped (staircase-edged) black wipe covers the screen in about 0.25 s, black holds about 0.75 s, the wipe opens the other way and the player stands at the start with full hearts. No death menu |
| Start | The player starts on top of a stepped hill. Left of the hill is open sky: the camera does not stop at the land's edge, the land just ends in a cliff with a lower shelf in front |
| Overhang | A big upside-down block of ground at the top left, 2 vines hanging from it, a rope pole from its underside down to the hill. Fills the top of the start screen |
| Ground in layers | The start hill is 3 shelves deep: each lower shelf in front has its own grass top and outline, at heights 1-2 tiles apart |
| Crate | A crate floats in the air; the player stands on it. Later a crate breaks into 4-5 flying pieces when hit from below or the side |
| Big tree | Trunk about 10 tiles tall with vine tufts, two short bare branches with leaf tufts at their ends, and a 3-block canopy. The player walks on the canopy and stands on a branch (both solid from above) |
| Sign | "Watch for fish!" types itself out letter by letter above the sign when the player comes near, and stays while they are in the area |
| Fish | An orange fish jumps out of the lake in an arc, over and over, near the sign |
| Water | A wave line over plain water along the whole bottom. In 4 frames over 1 s the wave line did not change: if it moves, it moves slowly. One wave line, never two |
| Trampoline | A red spring sits on a floating cloud; landing on it throws the player about 3x a jump's height, and the camera rises with them |
| Bat | Flies a slow wavy path; the player lands on its back and rides it about 2 screens over the sky, then steps off onto a snow hill. It does no damage |
| Big blue enemy | Box-shaped with teeth, stands on hilltops; the user was hit walking into its front and stood next to its back unhurt |
| Drill enemy | Small red walker with a spike on top: front and top hurt, can't be stomped. This is what took the last hearts |
| Snow biome | Snow-capped stepped hills (steps of 1-2 tiles, many in a row), penguins and small blue walkers, white sprouts spread out |
| Lever and plank | A lever on the valley floor; each flip sends a wooden plank (4 tiles) sliding the other way between two cliffs. Riding it is the way up the 5-tile cliff. The user needed several tries |
| Props | One prop per spot with 2+ empty tiles between (mushroom, arrow sign, pole on the start hill; sprouts far apart in the snow) |
| Sky | A cloud band with pale tree shapes at mid-height (like our `Background`), plain sky above it, a few small floating clouds as platforms. Up high it is mostly empty |

**What it teaches for our levels:**

1. Damage in hearts and a short wipe back to the start (no menu on every death) keep the
   game moving; our death screen could become the screen for the last heart or for a pause.
2. Every mechanic gets its own stretch and is shown before it is needed: the fish sign
   comes before the fish, the spring sits alone on its cloud, the lever sits right below
   the plank it moves.
3. Platforms are things: canopies, branches, crates, a bat, a plank. Our clouds and caps do
   this; tree canopies and branches could be solid from above too.
4. Long climbs are many small steps (1-2 tiles each), not a few big ones.
5. The start screen is the busiest: overhang, pole, layered hill, tree, sign, crate, all
   within the first screen, so the player sees the game's look at once.
