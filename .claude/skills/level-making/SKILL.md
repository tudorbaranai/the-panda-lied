---
name: level-making
description: Make or change a level of a Godot Games platformer the way the user likes it. Holds the user's level preferences (gathered from their playtests), research-backed rules for pacing, coins, enemies, spikes, pits and decoration with numbers per level, the look of Kenney's own sample screens measured per screen (ground in layers, trees with depth, clouds, lakes and waterfalls, hanging plants, one prop per spot), a builder template that paints a level from a layout, a text view to check it, and the tests every level needs. Use when the user asks for a new level, a biome, "make level 3", "redesign this section", "too many coins", "move the enemies", or gives feedback after playing a level.
---

# level-making

A level is right when it plays well and the user likes it. Their taste is written
down below and grows with every playtest; the numbers come from published design
practice (see `references/research.md`) checked against what the user said.

## The user's preferences

Read these first. They win over every rule of thumb below.

- **Change only what Tudor requests or approves.** Investigate reports and
  questions first. A mockup, a playtest observation or a proposed rule does
  not authorize a game edit. Preserve hand edits and record choices here, dated.
- **Coins are scarce** (2026-12-10): about 5 in level 1 and 7 in level 2, a few more
  later; about 80 % where the player goes anyway, 20 % risky (over spikes, after a
  harder jump), never very hard yet. 38 in one level was far too many.
- **Spikes have a purpose** (2026-12-10): between platforms the player jumps across
  (a spiked pillar in the gap between two caps), not a strip on flat ground that
  the player just hops. One spike is enough where a strip would be filler.
- **Enemies** (2026-12-10): few in level 1 (3). Two walkers sharing one platform is
  good. Level 2's 7 walkers, on caps, near pits and in pairs, were placed well.
- **Decoration** (2026-12-10): levels full of life; trees use their branch pieces
  (bare, leafy, curled) and vary in height. Trunk and canopy alone look "chopped".
- **Hazards only where a fall would be safe** (2026-12-10, second playtest): no spikes
  or other hazards where missing the jump already kills (a spiked pillar in a pit is
  meaningless). Put spikes on a floor the player would otherwise survive landing on.
  `level_design_cases.gd` checks every spike has safe floor beside it.
- **Branches end in an end piece** (2026-12-10, second playtest): a branch that
  starts must finish: with the bare tip 118 (mirrored on the right), a leaf tuft
  (98 on the left, mirrored 98 on the right) or the curl 139. Tile 119 is a middle piece:
  ending a branch on it looks cut off.
- **Liked** (2026-12-10): the mushroom forest, jumping up through mushroom caps,
  the next level starting by itself after the flag.
- **Levels must not look empty** (2026-12-10, third round): learn from Kenney's sample
  screens and plows537's demo (`references/kenney_samples.md`). They liked: trees
  with a 3D look (blocks of leaves in front of each other, branches in front of the
  trunk); signs that show the way; "no two decorations one next to each other";
  platforms in front of platforms; upside-down hanging plants; waterfalls and water;
  clouds of different sizes to jump between. Wanted later, once the game has the
  mechanics: climbing trees, ropes and ladders, springs, breakable boxes, levers that
  move platforms, transport, pipes, fish jumping from water, spike-topped and big
  enemies, NPCs, keys and doors. Use every pack in `sprites_universal/` (Farm and
  Food expansions too).
- **Level 3 playtest** (2026-12-10, fourth round; level 3 is the test level: try new
  rules there first, then bring the others up to them):
  - *Every branch must end, enforced.* Level 3's trees had a branch running off the
    right side and a stub on the left going nowhere. A test must catch this.
  - *Trees all looked the same:* use several ready-made models, with more and fewer leaves.
  - *Props still too close:* a plant and a small pine one tile apart read as "next to
    each other", while four bare tiles beside them looked empty. Spread props across the scene and
    avoid crowding and empty corners beside busy ones.
  - *No end caps:* no wall at the level's ends; the camera keeps following the player
    at the start and end, and the land carries on there (higher and lower ground), so
    the level never looks finished off. Falling off that side must not kill.
  - *Water:* one wave line on top, then plain water (not two wave lines), animated;
    a waterfall pours between two pieces of land, and is animated too.
  - *More layers:* more ground in front of ground (three or four layers, not two),
    more overhanging (upside-down) ground through the level, not only at the start.
  - *The sky is too empty* (in Kenney's demo's snow area too): put things in it.
  - *Clouds sit higher above the ground.* The end of a piece of ground needs a better
    edge texture (the user will show it in their own edit of level 3).
  - *Liked:* the clouds (small ones too), the floating island and overhanging ground,
    the plants hanging upside down, the two walkers on the wide cloud, a harder coin.
    "A clear improvement on the first levels; more detail, more rules."
  - The user is rebuilding level 3 by hand to show what they mean. Review their edit
    (diff it against `level_03.tscn` in git) before changing that level again.

### 2026-12-17 · Orchard Gate and the user's level 4 rebuild

These newer preferences supersede the earlier sample rules. Read the
[orchard construction guide](references/orchard.md) before painting. Compare the
saved scene with the last commit first. Preserve the user's edits. Never rebuild a
hand-authored scene from the template.

- Give each level a distinct opening height profile, landmark and first jump.
  Compare the first screen and the middle banks side by side. Avoid a repeated
  chain-held island over spawn.
- Use the common terrain palette on **every** TileMapLayer. Keep decoration
  collision off. Remap source IDs when changing palettes and preserve alternative
  tiles, flips and animation frames.
- Match edges by their actual connections. The closed autumn slab leaves a dark seam
  on continuous dirt. Use open-bottom tiles there. Carry the sky colour through the
  cloud strip and tint the distant hills for the season.
- Vary tree silhouettes, branch joints and layered crowns. Use the user's four
  orchard examples as starting points. Carry structure across seasons and swap art.
- Vary the shape, rigging and planting of each hanging island. Avoid identical
  rectangles with two inverted leaves. Mix chains, ropes, stepped undersides,
  occasional upside-down crops, overlapping pipe routes and open sky. Scatter high
  clouds and a few small distant bats. Large bats are rides.
- Give the market its own clearing and change its hut by biome. Keep greenhouse
  foundations on land, the doorway empty and the approach clear. Spread props
  across several layers. Space repeated kinds apart, especially pumpkins and
  sunflowers. A connected multi-tile object counts as one composition.
- **At most one right arrow per level.** No extra-life checkpoints, heart signs or
  permanent bank or stage text. Three heart slots stay top right. Market prices
  are 15 for one missing heart and 30 for a suit. Test walking into the market,
  a high diagonal stomp, water sinking, same-stage respawn and last-heart reset.
- For important visual choices, put editable variants in
  `res://scenes/levels/design_studio.tscn`, render them, show the user the actual
  screenshots and offer keep, revise or edited-by-user choices. Re-read the scene
  after their changes. Avoid asking about each prop.

### 2026-12-18 · Bluewater Quay and the campaign review

Read [the quay comparison and tile joints](references/quay.md) before painting.
Preserve the author’s painted layouts. Make requested adjustments in the saved scenes.

- Compare openings side by side. Change the bank, first jump and landmark. A reachable
  left island needs a return route. Offset foreground ledges and keep their details
  in front of the earth on a non-solid layer.
- Stagger clouds in open sky. Keep them clear of trees, pipes and hanging soil.
  Use opaque one-way clouds, including pink Food clouds on candy maps.
  Ground every tree and vary plants by season. Use opaque bats and animate the
  swimmer's legs independently of its landing surface.
- Connect pipes in multiple runs with different bends and outlets. Rope supports
  belong on straight blue pieces. Use metal pipes in factories. Cap crane arms,
  ground posts and keep beam chains clear. Check both ends of each pastry.
- Make the player jump for a coin. Keep pickups, spikes and arrows clear of props.
  A spike needs a credible missed landing on otherwise safe ground. Try both routes.
- Preserve the hand-edited markets. Preview major
  alternatives in the studio and record the user's choices. Turn recurring mistakes
  into regression cases with a real jump or interaction wherever possible.

### 2026-12-18 · What the studio edits teach

Apply these choices across all maps. Start with the saved scene and the current
facade instances. Never run a fresh layout over a painted map.

- **Read the silhouette twice.** Trace the playable edge. Then hide it and trace the
  foreground alone. In Copper Works around columns 69–81 the front lip starts
  inside the island, drops before the main drop and runs past it. Vary all three
  decisions independently. Place a barrel or plant on a low step with its feet
  visible. Leave another step bare.
- **A building has a footprint.** In the studio and on site, project every bottom
  cell of every facade layer onto its foundation. Include outlying candy posts,
  rusty stock, fence and ladder. Leave standing room at the counter. Check the
  approach from spawn. Borrow the idea of a working yard, then design a different
  arrangement of stored beams, footings and warning lights for each site.
- **Make every freestanding cloud a platform.** Use alternative 1 on TerrainClouds
  or a solid terrain layer. Keep it fully opaque. The player can jump through
  from below and stand on top. Check the boarding arc at every ferry and bat.
  Leave an empty tile on all sides, including diagonals. Reserve room for moving
  bats, coins and rooflines before placing sky detail. On snow maps, overlap a
  crown, roof or ledge deliberately with non-solid SnowCaps. Preserve the quay’s
  hand-painted sprout planters as individual compositions.
- **Check the opaque edge at native scale.** Base 16 is a leaf on a crown.
  A sprite with transparent ground pixels floats on a bank. Decorate the front
  face too. Set occasional tools on straight blue tubing where the pixels meet.
  Keep metal pipes clear. Reserve at least one tile between a pipe and a crane.
- **Follow the load from the anchor.** A hook ends a line. Flipping the same
  dangling decoration used for roots places the hook’s eye at the bottom.
  Follow [the industrial joins](references/quay.md) and check the whole assembly
  in play, including the top three pixels of each danger sign.
- Grandpa gives reliable advice. The panda earns trust before making dubious offers.
  Separate swimming and flying rides in the scene tree.
- Run the scenery cases and the continuous campaign. A cloud that looks optional
  can set up the next two jumps. Compare takeoff heights before changing a test.
  Look at the first screen, both ends of a crossing and the landing in motion.

### 2026-12-18 · Reviewing the twelve marked screenshots

- **Place actors by role.** Give Grandpa a clear approach on the path. Set the
  panda higher on a branch, ledge or other convincing support. The player
  should be able to stop safely below it and press N without jumping. Check
  the feet in idle frames. Keep one or two pigeons per
  level on foreground islands, branches, crates or pipes away from the walking
  line. They should read as wildlife and never offer dialogue. Count birds by
  scene, regardless of numbering. Inspect the visible perch across layers.
- **Check the whole object.** Compare the editor with all layers opaque in play.
  Follow a flower from head to stem, a sign from cap to base and a branch from
  trunk to tip. Check both pipe runs through each crossing. See the
  [worked examples from the screenshot review](references/scene-review.md).
- **Protect the route.** Keep the flag, hazards and intended footholds easy to
  identify from the approach. Run left from spawn, descend every reachable
  drop, try the return jump and test the outer edge. A long bank can still
  strand the player.
- **Separate observations from preferences.** Compare the screenshot with the
  latest saved scene. Mark confirmed problems, already corrected details and
  optional spacing changes separately. Keep deliberate overlaps and hand edits.
  A dashed outline is a suggestion until the user decides.

### 2026-12-18 · Author decisions after the red marks

These decisions supersede earlier spacing and sky guidance.

- **Judge the result from the route.** Two clouds at the same height are fine.
  Break up a repeated grid across a screen. Recheck both directions after
  making clouds solid. Keep existing snow on trees and roofs as painted snow.
  The repeating horizon is background art. Give full cakes landable icing.
- **Give trees depth.** Overlap offset crowns on separate layers as in Levels
  4 and 5. Show which one is nearer. A gap or a shared border gives a flat
  result. Trace a branch from a matching trunk socket all the way to its tip.
  Inset the foliage joint into the bottom of the crown once per trunk.
- **Match the object to its support.** Leave barrels and barricades off pipes.
  Try a pigeon on a straight run, or a pumpkin or watering can on blue tubing.
  Verify the opaque pixels touch. A small visual gap between a pipe and tree
  is preferable. Preserve a deliberate fence against a bank or food in a corner.
- **Keep multi-tile props together.** Paint all parts on one layer by default.
  Split only for deliberate depth such as the orchard counter or crossing
  pipes. Check the resulting picture with terrain opaque. Give the flag its
  own silhouette. Keep props from touching a platform overhead.
- **Inspect both edges.** Follow the level material along both banks past
  the flag. Audit first and last tiles, including the trim and the vertical
  edge below. One tile of offset can distinguish two ledges. Keep that offset
  when the walking surface is clear.
- **Design behind spawn too.** Give an explorable bank its own small scene,
  foreground and way back. Test the outside boundary. A player walking left
  should see an intentional destination or a clearly marked water hazard.

### 2026-12-19 · Panda encounters

- Keep every offer optional. The first deal buys a real two-coin trail. Place
  the five-coin ferry pitch before the first crossing and keep the ride free.
  Remember a declined fare when writing the debt scene.
- Check N from both sides, a cloud above and the safe spot below. Test the
  shortfall, refusal, payment and return after a lost heart. The trail ends on
  the first heart lost after purchase. Used offers and the free dance outcome
  reset with Grandpa’s clothes and used replies on game over, the final
  flag or process exit. Keep the player’s suits. Check that the gold question
  appears only where the coat was bought. Reopen after each reply and check
  that only unused lines, available actions and the exit remain.
- Give the player a voice. Put optional replies on the actor, reveal the
  punchline after its setup, and keep the route advice available for free.
  Verify that asking questions never pays or hides an offer. Check the
  longest reply with the dressed portrait and a short wallet.
- When editing the snow shore, check the landing, run and dive points against
  the painted tiles. Watch the snow kick, callout and swim from the path.
  Keep the player in view and free to ignore the invitation. Edit the shared
  lighthouse from Design Studio shelf H so level 9 stays in sync.

### Conversation and UI consistency

- Before showing a mockup, compare it to the actual scene and Tudor's
  chosen reference. Reuse the game's theme, models, icons and effects.
  Explain any missing asset that required new art. Check the [layout
  checklist](references/run_flow.md) at native size and enlarged.
- Use one bottom-center `HUD/Hint` for nearby actions. Show `[N] Talk to`
  with the speaker’s name or `[E] Open the market`. Keep the striped awning
  visible from a distance. Separate floating keys can obscure character art.
  Center the awning on the stall. Check both approaches, opening, closing
  and walking away with both outfits. Wildlife never offers conversation.
- Write the setup, answer and callback together. Grandpa can complain and
  still give reliable advice. Let the panda’s pitch depend on what the
  player actually bought. Keep the joke optional so walking away always works.
- Set an in-character `shortfall_reply` on each paid encounter. Try paying
  with one coin too few. Leave the normal choice enabled, let the speaker
  respond, then verify the balance, questions, deal and awards are unchanged.
  Check exact payment separately.
- Use the shared speech row with the NPC on the left and the player on the
  right. Inherit gray body text and white outlined names. Use Grandpa’s
  open-eyed idle in both places so the enlarged portrait stays steady.
- Before adding text to a sign or menu, look up the four-nail
  wood in `ui_theme.tres`. Reuse it for new plaques, headers and controls.
  Use the shared `TitleLabel` for panel titles. BoldPixels needs multiples
  of 16 px for even edges. Keep a single gold focus. Test arrows, WASD and
  cancellation with the pointer hidden. Enter activates only a focused
  action. In the journal, Esc goes back and Tab reaches Back.
  Try the longest exchange at 480 × 270.
  Earn two badges during it. Keep choices visible, stack the awards and
  clear the notices at the flag. Earned badges persist.
- Add the next consecutive `level_NN.tscn` and a route for it. Verify the
  previous finale now leads forward. Only the new last flag ends a run and
  awards completion. Check full-map goals against the discovered stage count
  and The Collector against every other journal entry. For The Italian Job
  miss a map, finish, then bank that map on a new run. Credit cannot cross
  runs. An already earned badge must survive.

### 2026-12-22 · Pausing, retries and run boundaries

- Test a level as part of a campaign. Check what the player can inspect
  without losing their place, which rewards have reached the wallet, and
  what a retry, a lost heart, Game Over or the last flag will change.
  A level can play perfectly yet discard progress through its menus.
- Follow the [run checks](references/run_flow.md) with an isolated save.
  Separate current behavior from unimplemented proposals. Show the cost
  of a destructive action before confirmation. Check that the New Run
  warning selects Cancel and only explicit confirmation clears the wallet.
- For the earlier Last Light previews, use the stronger matching blur on the landscape,
  coins and cast. Keep the left menu and type sharp, the six trail sparks
  blurred with the player and two coins on the descending arc. Place hooded Grandpa by the right
  tree. Leave the valley below the jump open, without a giant bat in the
  title art. Check fresh and saved layouts. Overlap crowns, perch birds on
  solid pixels and keep the jump clear. Keep studies outside the game.

### 2026-12-29 · Beacon Bay and responsive scenery

- Keep the approved center composition at its original proportions. Extend the sides, sky and foreground with authored scenery as the view grows. Keep the title, credit and controls separate and sharp. Bound the gameplay camera to painted terrain even when the menu can expand farther.
- Check every decoration against a shipped level and its exact tile variant. Before blur, zoom in on fence ends, trees, snow caps, signs, plants and perched birds. Verify contact pixels on the surface beneath them. Inspect both joins of each extension at gameplay scale. Use the same artwork for Home and the rotation prompt.
- Review landmarks at 16∶9, 16∶10, tablet, landscape phone with and without browser bars, and 32∶9. A matching background color can hide a missing shore or a clipped building. Compare visible objects and proportions as well as blank edges.

### Final review of a saved map

Before calling a level complete, use [the whole-map checklist](references/scene-review.md#whole-map-checklist).
Review every applicable preference and numbered rule in this skill. Record the
level, evidence, exceptions and any check still open. Recheck after the last
edit. A completed route alone says nothing about a shortcut above it or a
different shovel near the flag. Keep the author's characters and compositions
unless they approve a replacement.

## Budgets per level

| | Level 1 | Level 2 | Later levels |
| --- | --- | --- | --- |
| Width (tiles) | 100-110 | 120-135 | up to about 150 |
| Coins | 5 (4 easy, 1 risky) | 7 (5-6 easy, 1-2 risky) | 7-9 |
| Walkers | 3 | 6-7 | 6-9 |
| Spikes | 3 | about 6 | a few more, always with a purpose |
| Widest required gap | 3 tiles | 3 tiles | 4 tiles only where a miss is not a death |
| Step up | 3 tiles | 3 tiles | 3 tiles (jump peak is about 3.5) |
| New ideas | the basics | one new element (mushroom caps) | one new element + one combination of known ones |

Per screen of ground (26 tiles; lakes and long cloud runs don't count), from
Kenney's samples at about half their showcase density:

| | Target | Kenney's samples | Level 1 / 2 | Level 3 |
| --- | --- | --- | --- | --- |
| Height changes of the solid ground | 3-5 | 7-8 | 2.2 / 0.7 | 3.2 |
| One-tile props (plants, mushrooms, signs, fences) | 5-7 | 9-14 | 5.1 / 4.6 | 5.6 |
| Shelves drawn in front (`TerrainFront`) | 1-2 | 4-5 | 0 / 0 | 1.5 |
| Things above the ground line (caps, clouds, islands; per screen of level) | about 2 | 9-14 | 0.5 / 2.0 | 1.8 |
| Hero pieces (a tree with depth, a big tree, a waterfall) | about 1 | 1-2 | not counted | 0.9 |

Measured on 2026-12-10 (Kenney's by tile matching, ours from the scenes). Level 2's
caps made its ground look varied while the ground itself stayed flat.

`tests/level_design_cases.gd` enforces 3-8 coins per level and that each coin is
within reach; widen it only with the user's yes.

## Rules

**Pacing** (Nintendo's four-step structure, Yacht Club's level deep dives):
1. Each level has one core idea, shown in about 4 beats: introduce it safely,
   develop it, twist it, conclude. A beat is 20-30 tiles.
2. Harder beats alternate with rests of 5-10 tiles (no enemies or hazards, some
   decoration, maybe an easy coin). Start calm: about 10-13 tiles before the first danger.
3. Introduce one new element per level, first where a mistake is cheap; later combine
   two known ones (a walker on a cap over a pit).
4. Leave a safe space before the flag; nothing that kills within about 6 tiles of it
   or of the start.

**Coins** (counted collectibles: Mario Star Coins and Donkey Kong KONG letters are 3-4 per level):
5. A coin teaches a jump, rewards a look off the path, or tempts a risk. With 5-7
   coins there are no coin trails.
6. Easy coins sit above the path or one short jump away (on a low cap, at a jump's
   peak about 3 tiles up). Risky coins are visible before the player commits,
   reachable with a normal jump, with a safe landing, never on the only way forward.
7. No hidden coins in early levels, none right at the flag.

**Enemies** (World 1-1, Yacht Club):
8. The first walker of a level stands alone on flat ground, fully visible, at least
   10 tiles from the start, with no pit or spike within 4 tiles.
9. Then vary the setup with the same walker: on a cap, in a pair on a platform at
   least 6-7 tiles wide, guarding a landing spot later in the level.
10. No threat the player can't see before it can hit them: check every landing at the
    480x270 base view (about 13 tiles ahead of the player), not only at 720x405.

**Spikes and pits**:
11. Spikes punish a missed jump; they don't make the jump. Put them on the floor
    under the gap between two platforms (where a short jump lands, with safe floor
    beside them) or as one visible spike that breaks a flat run. Keep the space
    above them open. Never under a cloud or platform, over water or in a lethal pit. No strips
    of 3+ on flat ground.
12. Required gaps up to 3 tiles; stepping-stone landings at least 3 tiles wide, each
    step up at most 3 tiles; safe ground after a stepping-stone run.
13. No leap of faith: the landing is on screen before the jump.

**Decoration** (Dead Cells and Shovel Knight art notes, Kenney's samples):
14. Space unrelated props apart. Reserve side-by-side placement for a coherent
    group such as a shovel and watering can. Break up three repeated accents
    in one view. Leave a spot empty if the alternative merely repeats a second
    motif. Vary height and spacing together. The early levels have stricter
    spacing tests in `level_design_cases.gd`.
15. Build trees from all their pieces: canopy, trunk with leaves (96), branches,
    plain trunk 116 between, roots (137). Use the ready-made models (`tree()`) and mix
    them. Every open side of a branch tile must join another branch tile: 117 trunk
    is open on both sides, 136 trunk on the left, 138 trunk on the right, 119 and 99
    are middle pieces (open both sides), and only 118, 98 (ends on the left; flipped,
    on the right) and 139 (ends on the right) close a branch. 136 is not a plain
    trunk: on its own it is a stub going nowhere. The template's branch kinds are
    all closed.
16. Anything red-capped and bright is a platform; decoration must never look like
    something to stand on in a spot where the player would try to.
17. Keep jump arcs and landing spots clear of busy decoration.

**The look of Kenney's samples** (`references/kenney_samples.md`; template pieces in brackets):
18. Ground in layers: 1-2 shelves per screen drawn in front of the ground behind
    them, each with its own grass top (`_front`, on the `TerrainFront` layer). A shelf
    lower than the ground behind it is a slab in front; one in the open is a real step.
19. The ground changes height every 3-8 columns: steps of 1-3 tiles, small hills of
    2-3 columns. A flat run longer than about 12 tiles is a rest area on purpose.
    A long climb is many small steps (1-2 tiles), as in the demo's snow hills.
20. Trees with depth: a tall block of leaves behind, two smaller ones in front of its
    sides, lower down, a trunk with leaves and a leafy branch (`canopy_tree`, on
    `DecorationsBack` and `Decorations`). Mix them with the branched `big_tree`.
21. Something at every height: jump-through clouds in three sizes (`cloud`: 1, 2 or
    3+ tiles), floating islands (`_island`) with plants hanging under them
    (`vine`: 124 or 125 flipped upside down), mushroom caps. Keep 2 tiles of headroom
    under each, 3 where a walker passes.
22. Water instead of an empty pit (`LAKES`): a lake fills every pit (it kills like a
    pit), and a waterfall pours down between two pieces of land into it. A lake is one
    wave line on top (33) and plain water below (73); 53 is the second animation
    frame of 33, not a water tile. The waterfall pairs 34/35 (top), 54/55 (middle),
    74/75 (bottom, with foam) are animation frames too. Water moves: the tileset
    animates 33, 34, 54 and 74 (`waterfall` places 34 / 54 / 74). A waterfall has land on
    both sides; never a one-tile slot in a walkway (a walking player drops in and dies).
23. The sky is never empty: clouds (some high, well above the ground), and things in
    the air over every screen. Keep room to jump onto clouds and continue from them.
24. Use zero or one direction arrow in the entire level. Save it for a real choice.
25. Pieces that promise a mechanic (ladders, ropes, doors, keys, locks, levers,
    springs, buttons, crates that look breakable) stay out until the game has the
    mechanic: a ladder the player can't climb looks broken.
    When a mechanic arrives, it gets its own stretch and is shown before it is
    needed (plows537's demo: the fish sign before the fish, the spring alone on its
    cloud, the lever right under the plank it moves).

**Every level** (workspace rules):
26. No end caps (level 3 first; levels 1 and 2 still have walls): the land goes on 20+
    columns past both ends (negative columns on the left keep the layout's numbers), so
    the camera never stops at an edge while the player can reach it. The player is
    stopped by ground higher than a jump (5+ tiles) or an invisible `EndWall`
    (`StaticBody2D`), never by a visible wall, and can't die on the start side. Sky strips
    start left of the land. At least as wide as the biggest view (720 px, `PixelScreen.MAX_VIEW`), ground below the camera's lowest point,
    sky strips as wide as the level, 2 tiles of headroom under anything to walk
    beneath. Confirm the new stage appears in `Campaign.paths()`.
27. Number maps consecutively from 01. Blank `next_level` links advance
    automatically. Keep any Inspector overrides in sequence and the last blank.

## Workflow

1. **Plan the beats** in chat as a table (part, columns, what happens), with the
   counts against the budget above. Say which rules you could not meet.
2. **Build** with the template: copy `scripts/level_builder_template.gd` to the
   scratchpad, set `OUT`, `NAME`, `NEXT_LEVEL`, `W`, `LAKES`, write `_layout()` with
   its pieces (ground: `_ground`, `_front`, `_island`, `cap`, `cloud`; look:
   `canopy_tree`, `big_tree`, `tall_tree`, `waterfall`, `vine`, `crown_leaf`, `sky_cloud`,
   `plant`, `small_mushroom`, `fence`, `sign_right`; play: `coin`, `spikes`, `walker`,
   `player_at`, `flag_at`), run it. Only for a new level: once the user has
   edited a level, change it in place (by hand in the scene or with a script that
   loads and re-saves it), never by re-running the builder.
3. **Check the text view**: `level_ascii.gd` prints the grid and the counts. Fix
   overlaps and spacing there before rendering (a prop under a `%` shelf is hidden).
   Count the per-screen table above for the new level.
4. **Look at it** during play. Render 5–6 spots with game-evidence's `capture.gd`,
   including the start, a layered foreground and the approach to the flag.
   Apply the [scene review](references/scene-review.md) at gameplay scale and
   zoom in on suspect joints.
5. **Test it like a player**: a `tests/level_NN_cases.gd` with running jumps from
   two distances over every pit and between platforms, both ways (enemies removed),
   and a case that every walker keeps to its platform. Copy `level_03_cases.gd`
   (clouds and lakes) or `level_02_cases.gd` (caps and pits).
   Run the whole suite.
6. **Complete the whole-map checklist** above. Reopen the saved map and run the campaign.
7. **Hand it to the user** for a playtest, with 2-3 questions about feel.
8. **Write down their feedback** in "The user's preferences" above, dated.
   Apply only explicitly requested or approved changes.

## Web export review

For a level headed to Web, run the [Web export checks](../playtest-qa/references/web_export.md) on the exported game. At the smallest and widest supported views, verify camera edges and that thumbs, browser bars and cutouts leave the next hazard, landing and exit visible. Repeat a moving jump after resize and rotation. On a tall ledge, sweep the camera through a pixel while grounded. Check both the collision state and the rendered feet. Camera rounding can hide a one-pixel gap in a still shot. A desktop route can pass while a player's thumb hides the landing.

## References

- `references/research.md`: the research behind the rules (sources, what is sourced
  and what is a rule of thumb). Read it when a rule needs its reason, or when the
  user asks why.
- `references/kenney_samples.md`: what Kenney's sample screens do, counted per screen,
  and which pieces need game code first. Read it before decorating a level.
- `scripts/level_builder_template.gd`, `scripts/level_ascii.gd`: see Workflow.
- The game's `CLAUDE.md`: tile indexes, terrains, jump budget, node layout.
