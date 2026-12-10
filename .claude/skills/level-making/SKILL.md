---
name: level-making
description: Make or change a level of a Godot Games platformer the way the user likes it. Holds the user's level preferences (gathered from their playtests), research-backed rules for pacing, coins, enemies, spikes, pits and decoration with numbers per level, a builder template that paints a level from a layout (mushroom caps, branched trees, coins, walkers, spikes), a text view to check it, and the tests every level needs. Use when the user asks for a new level, a biome, "make level 3", "redesign this section", "too many coins", "move the enemies", or gives feedback after playing a level.
---

# level-making

A level is right when it plays well and the user likes it. Their taste is written
down below and grows with every playtest; the numbers come from published design
practice (see `references/research.md`) checked against what the user said.

## The user's preferences

Read these first. They win over every rule of thumb below.

- **Silence means fine.** After a playtest, what the user does not mention stays as
  it is; what they name gets changed. Add each new point here, dated.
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
  (98 on the left, 99 on the right) or the curl 139. Tile 119 is a middle piece:
  ending a branch on it looks cut off.
- **Liked** (2026-12-10): the mushroom forest, jumping up through mushroom caps,
  the next level starting by itself after the flag.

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
6. Easy coins sit on the path or one small detour away (on a low cap, at a jump's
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
    beside them), under a cap the player must cross, or as one spike that breaks a
    flat run. Never where the fall alone kills (in or over a death pit). No strips
    of 3+ on flat ground.
12. Required gaps up to 3 tiles; stepping-stone landings at least 3 tiles wide, each
    step up at most 3 tiles; safe ground after a stepping-stone run.
13. No leap of faith: the landing is on screen before the jump.

**Decoration** (Dead Cells and Shovel Knight art notes, Kenney's samples):
14. Group props in clusters of 2-4 with mixed heights, then leave 3-8 tiles bare.
    About one "hero" prop (a big tree, a giant mushroom) per 26 tiles.
15. Build trees from all their pieces: canopy, trunk with leaves (96), branches,
    plain trunk (116/136) between, roots (137). Vary trunk length (4-7). Branches,
    always closed at the end: bare 118 | 117 | 118 mirrored, long bare 118 | 117 |
    119 | 118 mirrored, leafy 98 | 99 | 117 (mirror both for the right side), curled
    138 | 139 (mirror for the left).
16. Anything red-capped and bright is a platform; decoration must never look like
    something to stand on in a spot where the player would try to.
17. Keep jump arcs and landing spots clear of busy decoration.

**Every level** (workspace rules):
18. At least as wide as the biggest view (720 px, `PixelScreen.MAX_VIEW`), ground below the camera's lowest point,
    sky strips as wide as the level, 2 tiles of headroom under anything to walk
    beneath. Add the level to `LEVELS` in `tests/level_design_cases.gd`.
19. Set `next_level` on the level before it; the last level's stays empty.

## Workflow

1. **Plan the beats** in chat as a table (part, columns, what happens), with the
   counts against the budget above. Say which rules you could not meet.
2. **Build** with the template: copy `scripts/level_builder_template.gd` to the
   scratchpad, set `OUT`, `NAME`, `NEXT_LEVEL`, `W`, write `_layout()` with its
   pieces (`_ground`, `cap`, `big_tree`, `tall_tree`, `bush`, `bush_wide`, `plant`,
   `small_mushroom`, `fence`, `sign_right`, `coin`, `spikes`, `walker`,
   `player_at`, `flag_at`), run it. Only for a new level: once the user has
   edited a level, change it in place (by hand in the scene or with a script that
   loads and re-saves it), never by re-running the builder.
3. **Check the text view**: `level_ascii.gd` prints the grid and the counts. Fix
   overlaps and spacing there before rendering.
4. **Look at it**: render 5-6 spots with game-evidence's `capture.gd` and read the
   images: trees complete, caps on stems, nothing floating, the path readable.
5. **Test it like a player**: a `tests/level_NN_cases.gd` with running jumps from
   two distances over every pit and between platforms, both ways (enemies removed),
   and a case that every walker keeps to its platform. Copy `level_02_cases.gd`.
   Run the whole suite.
6. **Hand it to the user** for a playtest, with 2-3 questions about feel.
7. **Write down their feedback** in "The user's preferences" above, dated, and change
   only what they named.

## References

- `references/research.md`: the research behind the rules (sources, what is sourced
  and what is a rule of thumb). Read it when a rule needs its reason, or when the
  user asks why.
- `scripts/level_builder_template.gd`, `scripts/level_ascii.gd`: see Workflow.
- The game's `CLAUDE.md`: tile indexes, terrains, jump budget, node layout.
