# Orchard Gate construction notes

Use the saved Level 4 as the style reference. Inspect the working copy first, including uncommitted changes. The user paints in Godot and may change or remove nodes between reviews. Keep their placements unless a requested correction needs a specific edit. Never regenerate their scene from a previous layout.

## What changed in the December 17 playtest

| Earlier recording | Hand-built example to follow |
| --- | --- |
| The opening clustered Pip, market and greenhouse. | The greenhouse sits behind the start, then Pip, a forked birch and a dip containing the scarecrow counter around column 16. Let each silhouette read from the approach. |
| At about 14 seconds a rectangular island and repeating plants dominated the skyline. | The lip above the start steps inward beneath the two chains. Other masses have their own outlines, ropes, pipes and asymmetric plantings. Compare the pipes and clouds above columns 16–30. |
| At about 23 seconds a greenhouse floated with a plant in the doorway. | Land the entire foundation, keep the opening clear and stage the plants around it. Inspect the windows on the way out of the pond. |
| Earlier runs carried eight coins and a checkpoint. | The revised route has seven coins. Preserve the user's spacing. Death costs a heart and respawns at the level start while any remain. |

## Read the atlas before painting

Use the shared `assets/tilesets/terrain_tileset.tres` on all tile layers, including quiet background layers. Terrain and TerrainFront are solid. Put season tops and jump-through beams on TerrainFrontTrim. Disable collision on Scenery, Rigging, DecorationsBack, Decorations and decorative prefabs. A decorative tile can carry collision when moved onto Terrain. Walk past both sides of any newly painted hut.

Numbers below are zero-based, row major. Base source 0 has 20 columns. Farm 1, Food 2 and Industrial 3 have 16 each. Convert with `(index % columns, floor(index / columns))`. Keep source, coordinates and alternative together. Godot flip flags are 4096 horizontal, 8192 vertical and 12288 both. A flipped tip changes its open side.

| Object | Pieces and sockets |
| --- | --- |
| Connected faces | Base grass 21 / 22 / 23, snow 101 / 102 / 103, core 121 / 122 / 123, foot 141 / 142 / 143. Use left / middle / right. Match neighbours on that row, including at a step. |
| Seasonal faces | Farm, Food and Industrial 17 / 18 / 19 stay open below. 16 is one column. Use 18 throughout the interior. 0–3 have closed bottoms and leave dark lines above dirt. Body 33 / 34 / 35 and foot 49 / 50 / 51. Match the edge of the base tile below each overlay. |
| Farm birch | Root 109 one cell above ground. Series of trunk 92, leafy shaft 76, branches 108 left, 110 right or 93 both. Use 78 on the left, 111 on the right, and 79 to extend a branch. Curl uses both flips on 108, 79 and 94. Each open side needs its matching socket. |
| Farm crown | Build a bordered block from 13–15, 29–31, 45–47. Substitute joint 77 in the lower edge above the shaft. Use 12 for a small accent. Layer smaller offset crowns in front. Keep the joint visible. |
| Greenhouse | For a four-wide glass house use 68–71, 84–87, 100–103. Keep a door column clear. Add windows, roof and plot details separately. |
| Hanging objects | Industrial 24 repeats as chain, 23 as rope. 8 is a mounting end, 40 a chain hook, 39 a rope hook. A continuous truss uses 53. Piece 37 starts a truss and has a cutaway top. Follow each line to a beam, an island or a mount. |
| Base pipe | 115 vertical and 133 horizontal. Elbow 93 opens right and down. Flip horizontally for left and down, vertically for right and up, both for left and up. Use inverted 95 for a downward spout. Cross runs on separate layers. |

For a new combination, inspect the atlas and a known working neighbour. Check which of the four sides are open. Paint a short sample in the studio, run F6 and zoom in on the outline. Check for air between a load and its support, dark seams in continuous soil and exposed branch ends. Save working groups as small native scenes with editable TileMapLayers. Use the same joint layout for another season and choose the matching art in that atlas.

## Compose a level

- Start by drawing the walkable height profile and choosing a landmark. Compare the first 20 columns, the first jump and the skyline with the other stages. Vary banks, landing widths and where the first obstacle occurs. The quay, snow steps, cake climb, crane basin, signal tower and sunken orchard each have a different approach. Avoid a chain-held ceiling at every spawn.
- Vary the middle too. Connect some foreground shelves into long stepped faces, leave others out. Break up pipe lengths, suspend only some roofs and use empty space around hazards. Stagger distant clouds. Small bats are scenery. Large bats are platforms.
- Plant one group at a time. Space repeated pumpkins and sunflowers apart. Use an occasional inverted crop, a single hanging plant or a bare lip. Give Pip a grounded Farm 27 bucket and center the fish roughly 31 pixels above the floor. Keep the interaction reachable from level ground.
- Give each market a clearing. Keep the current huts editable. Move its Market interaction marker with the counter. Reserve at most one right arrow for an actual decision.
- For reviews, open `scenes/levels/design_studio.tscn`. A–D are the user's trees from columns 11, 30, 50 and 93, E–G are the live market facades. Open the source scene via the instance icon to edit the tiles. Place a tree root at the ground line. Duplicate a prefab before making a one-off variation. The study trees leave the user's painted orchard independent.
- Render at gameplay scale and at the widest view. Run the terrain edge, tree, market, high-fall, water and route tests. The route must reach the flag from spawn with enemies active. When the land changes, retest takeoff and landing positions. Record the route and keep visual evidence local until the user authorizes publication.
