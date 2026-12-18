# Bluewater Quay field notes

The saved Levels 4 and 5 belong to the author. Read them for examples. Preserve the files and their placements when applying feedback elsewhere.

## What changed in the Level 5 playthrough

| Earlier run | Saved map | Apply elsewhere |
| --- | --- | --- |
| The empty left bank was a short jump away. | Eight tiles of water separate it from the start, double the old gap. | Decorate the far shore. Test the return jump if the player can get there. |
| A crane framed the start like a gate. | One post supports a cantilever. Foreground shelves step inside the larger banks. | Compare the walkable edge and the visible edge separately. Vary starts, lengths and drops. |
| A low pickup covered a mushroom. | Seven coins remain. The dock pickup is gone and the first jump reads clearly. | Give a coin its own space. Check all spin frames at player height and on the way down. |
| One repeated pipe dominated the skyline. | Interleaved metal and blue routes have different bends, couplings and outlets. Small clouds break up the gaps. | Trace each line, including behind a crossing. Use a second layer to keep both runs intact. |

## Paint in depth

Read the scene tree in draw order and check z indices. At equal z, a prop in Scenery or Decorations behind a solid earth tile disappears. For flowers on a lower shelf use **Terrain → FrontDetails → TerrainFront → TerrainFrontTrim**. Give FrontDetails the common palette and disable collision. The root sits just above the shelf. Inspect the result in play with the editor grid off. Avoid duplicating entire painted layers.

## Check the joints

- Look up each socket in the atlas. Use the zero-based indices in [Orchard Gate](orchard.md). Ground trees, houses and tower feet. Put a back wall and a base behind lighthouse trim. Keep signs, doors, coins and spikes unobscured.
- Build striped arms from Industrial 87 on the left, 89 through the middle and 90 on the right. Tile 88 leaves the left side open. Leave one blank cell beside pipework. Place 26 directly above 42 to complete a warning sign. A free hook uses 40 upright below a 24 chain or 39 below a 23 rope. Attach the eye to the line. Connect a 53 post to a foundation. For a suspended orange beam use 4 / 5 / 6, with a clear 24 chain above each end. Follow the links up to a load-bearing arm or out of view. Leave the chain column clear of cables, railings and posts.
- For blue pipes use ropes on straight segments. Use Industrial metal runs and collars in machinery areas. Cross at different angles. Avoid tracing the same edge as a tree, ending against a canopy or hanging from an elbow. Change exits, heights and the number of bends independently.
- Food 72 / 73 / 74 form a pink cloud. Use alternative 1 for one-way landings. Base 153 / 154 / 155 and single 156 cover other skies. Keep each silhouette free of trees, roofs, hangers and other clouds. Distribute clouds in uneven gaps. Give every freestanding cloud one-way collision at full opacity. Test the takeoff, landing and return. A pair at the same height is fine. Keep snow on structures non-solid.
- In snow use Base 144 (4, 7) for white shoots and 145 for a snowman. Vary props by region. Check each trunk meets land. Mix bare undersides with one inverted plant and alternate the depth and width of each overhang.
- View each hazard from takeoff. Trace a plausible failed jump that hits it on otherwise safe ground and a successful route past it. Relocate any hazard that sits under a blocking platform, over water or behind food. Leave space to recover.

## Prove the change

Compare screenshots at normal and wide camera sizes. Use the regression cases in `tests/scenery_cases.gd` for Levels 6–10 and the shared ride and bat art. Run the entire campaign with enemies active through `tests/routes`. Keep saved edits even if they invalidate a recorded takeoff. Diagnose the failure in the game before adjusting the route.
