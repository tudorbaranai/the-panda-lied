# Reviewing a painted level

Start with the saved map and the author's screenshot. Compare the same spot in
play with the editor guides off. Note the level, cell and layer when a defect
can be reproduced. A screenshot may predate a correction. The page numbers below
refer to the 18 December review and the checks work without the pictures.

## What the player sees

| Pages | Example | Check before moving anything |
| --- | --- | --- |
| 1, 3 | Level 10 birches and the loose leaf in Level 3 | Farm 77 replaces part of the lower crown edge once at the trunk. Use 92 for plain bark. Trace each branch in both directions. A correct tip can still float if the middle stops short. Overlay Base 16 on foliage and inspect the gap at native scale. |
| 2, 11 | Two blue pipe crossings | At Level 3 (38, −1) the author added Base 133 over 115. Level 7 (79, 0) already has both tiles in the reverse draw order. Trace both lines before adding a tile. Check that the front run covers the crossing and the rear run resumes on both sides. Remove barrels from pipes even when there is ample room. The shape and scale look out of place. |
| 4–5 | Level 4 sunflower and shovel | Farm 20 above 36 at column 1, and 21 above 37 at column 25, must each read as one object. Move the entire visible assembly to the non-solid FrontDetails layer when the soil hides the top. Keep intentional emerging crops when the sprite already ends at the soil. |
| 6–7 | Level 4 bird, Level 5 sign and ladder | A foreground perch separates a bird from the route. A foreground sign needs its cap, face and post visible together. Inspect the complete columns 47 and 50 through all layers. Move the intended pieces once. Avoid copying a whole layer or suggesting a climb where none exists. |
| 8 | Level 6 tree | SnowCaps can overlap the crown. Judge clearance from the outer edge of the snow to the pipe. A watering can needs a flat contact. Keep barricades on firm ground. |
| 9 | Behind the Level 7 start | Walk and jump left from spawn. Reach the lower shelf, return and continue right. Also walk to the far left edge. Here the four-row rise was 72 px and the full jump rose about 67 px. Use a return step, dress the area and stop travel before the map ends. |
| 10–12 | Level 7 food and exit | Food 54 and 6 are interior tiles. Check both ends of strips, support below each dollop and the space behind the flag. Keep the lollipop in the gap. Separate the repeated burger and spike pairs. Check the left edge below the cream at (96, 15) and carry that edge down to the foot of the bank. Keep a landing readable at running speed. |

## Test where the player stands

1. Check the character's feet against opaque pixels while the animation plays.
   The author's Level 1 birds use FrontBanks. Level 5 uses a crate and pipe.
   A flat Terrain check misses these perches. Keep decorative supports non-solid.
2. Walk to Grandpa and stand on safe ground below each raised panda. The player
   must be able to stop, see the hint and press N without jumping. Reserve that
   spot outside enemy patrols and hazard paths. Check the name and message.
   Close the panel and walk away to check the hint clears. Try the other side of
   any wall or intervening floor too. Placing the player at the sprite hides
   unreachable conversations. In the reviewed scenes the vertical gaps in
   Levels 2, 5 and 7 were 53, 71 and 89 px. The 38 px check missed all three.
   Prefer a local talk point below each perch. Keep the shop and Grandpa's
   interaction ranges independent.
3. Check that a pigeon by itself offers no hint and N opens nothing. Count one
   or two bird instances. A lone Pigeon2 is valid even if Pigeon1 was removed.
4. For a missed jump, record the takeoff, apex, target and actual landing. Test
   a return from both sides before changing the layout or the recorded route.

Keep the planted beds, the fence at the step, the burger against the wall and the small gap beside the lollipop. Put reproducible failures into tests. Review cloud alignments, repeated plants,
fence spacing and foreground rhythm visually. A single aligned pair alone is
weak evidence for changing a hand-painted scene.

## Whole-map checklist

Use this list with the current preferences, numbered rules, biome notes and
the author's latest playtest. For each applicable item mark pass, fail or
unverified, with a screenshot, case name or exact cell. Explain exceptions.
Check both sides of spawn, off-route islands and the far side of the flag.
When a repeated fault turns up, scan the whole atlas family across all maps.

1. **Look through the player's camera.** Sweep overlapping views from left to
   right at native scale and at the largest view (720 × 405). Examine both
   background and foreground at the low and high extremes. Trace optional
   cloud chains, jump from the highest surface and check the apex with shake.
   Keep every freestanding cloud opaque and landable. Move or remove high
   steps that expose the set. Leave at least 100 px from a cloud top to the
   camera ceiling. For the current ceiling of −234 px, row −7 is the highest
   allowed. Extend incoming pipes and supports past the ceiling by a tile.
   Cap intentional exposed ends. Keep snow on scenery decorative.
2. **Trace each silhouette.** Scan both ends of each row on every terrain
   layer, including suspended soil. Inspect sidewalls down to the base,
   seasonal trim and the bank underneath. Inset foreground corners by at
   least one column where a matching corner above would make a shared wall.
   Include FrontBanks and TerrainFront2. Follow every crane, pipe, branch,
   crossing and anchor. Check clearance, scale, support and repetition.
3. **Check every assembly in draw order.** A Farm shovel is 21 above 37 and
   a sunflower is 20 above 36. Both halves must survive later draws. Use 38
   for one planted fence or 39, zero or more 40s and 41 for a joined run.
   Inspect both posts, signs and ladders even behind the spawn. Avoid hidden
   duplicates. Review props, wildlife, doors, prompts, market foundations
   and the flag at normal speed.
4. **Try to break the route.** Check coin and enemy budgets, ledge clearance,
   hazards, alternate jumps, perch conversations, ferry boarding, the return
   behind spawn, deaths, purchases and progression. Drop into each newly
   painted stretch of water, including both sides of layer boundaries.
   Confirm the player sinks on contact before reaching the bottom kill zone.
   The level indexes visible direct tile layers sharing the terrain tileset at
   load. Restart the scene after painting. Water on Terrain counts too.
5. **Check campaign continuity.** Follow the [run checks](run_flow.md).
   Record pickups and wallet separately. Compare the state before and after
   pausing, retrying and passing the flag. Mark proposed controls that do
   not exist yet as pending. Never implement them during a map review.
6. **Repeat after edits.** Run the project loader, smoke run, full tests
   folder (including map_review_cases) and separate routes folder. Use the
   folder setup for isolated saves. Review visual judgments separately and
   report the unverified ones. Keep a test for each reproducible failure.
