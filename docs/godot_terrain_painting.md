# Painting levels with Terrains (Godot 4.7)

A walkthrough using `games/test_game`. Labels are from Godot 4.7; if a button is named slightly differently on your version, the idea is the same.

## Why Terrains

Kenney's ground comes in pieces: a left edge, middle, right edge, top, bottom, a single column, a one-tile block, and so on. Each piece has the dark outline only on the sides that face open air. Place the wrong piece and you get an outline in the middle of solid ground, or a missing one at an edge. That's the gray strip you saw.

A **terrain** tells Godot which side of each piece connects to more ground. When you paint with a terrain, Godot looks at the neighbors and picks the right piece for every cell, re-picking the neighbors as well.

The test game's tileset (`assets/tilesets/terrain_tileset.tres`) has one terrain set (mode **Match Sides**) with two terrains:

| Terrain | Tiles | Collision |
|---|---|---|
| Grass ground | grass tops, dirt middles, dirt bottoms, floating grass blocks | solid |
| Sand platform (jump-through) | 1-tile-tall sand platforms | one-way: you can jump up through it |

## Part 1: paint ground

1. Open `scenes/levels/level_01.tscn` and select the **Terrain** node in the Scene tree.
2. The **TileMap** panel opens at the bottom. Click its **Terrains** tab.
3. In the list, click **Grass ground**. Leave the mode on **Connect**; it joins what you paint to the ground around it.
4. Pick a tool from the panel's toolbar: **Paint** (pencil, `D`), **Line** (`L`), **Rect** (`R`), or **Bucket** (`B`).
5. Left-click or drag in the level to paint. Right-click to erase; the neighbors re-pick their edges either way.

Try it: use **Rect** to draw a 4×2 block in the sky. You get rounded grass-top corners, dirt underneath, and outlines on the outside only. Then paint one more cell sticking out to the side and watch its neighbors change.

**Jump-through platforms:** pick **Sand platform (jump-through)** and draw a horizontal line. The ends get end caps automatically. Keep them one tile tall, because that's the only shape the art has.

### Tips

- **A piece still looks wrong after painting over it?** Godot keeps an existing tile if it already "almost" fits. Right-click to erase those cells, then paint them again.
- **Inner corners:** this pack has no inner-corner pieces, so where a step meets lower ground (like the stairs) the corner is approximated with the nearest piece. That's a limit of the art, not a mistake.
- **Level rules for this game:** the player jumps about 3.5 tiles high and 4 tiles across. Leave **at least 2 tiles of headroom** under anything the player should walk beneath.

## Part 2: place decoration tiles (no terrain)

Plants, signs, fences and mushrooms have no collision and go on the **Decorations** layer:

1. Select the **Decorations** node.
2. In the TileMap panel, open the **Tiles** tab. The tile sheet appears with the decoration tiles you can use.
3. Click a tile in the sheet, then click in the level to place it, usually on the row just above the ground. Right-click erases.

Coins, spikes, enemies and the flag are **scenes**, not tiles. Add them by dragging `scenes/objects/coin.tscn` (or another) from the FileSystem panel onto the **Coins**, **Hazards** or **Enemies** node, then move them into place. Each enemy has a **Turns At Ledges** checkbox in the Inspector; untick it on a walker you want to fall off ledges.

## Part 3: look inside the tileset (how terrains are defined)

1. Select the **Terrain** node, then click the **TileSet** tab in the bottom panel (next to TileMap).
2. On the left, click the atlas source (`tiles_packed.png`). The sheet shows in the middle.
3. Click **Paint** at the top of the atlas view, and choose **Terrains** in the property dropdown, then **Terrain Set 0**, then a terrain.
4. Every tile that belongs to the terrain now shows colored marks on its sides. A colored side means "this side connects to more ground". For example, the grass top-left piece is colored on its right and bottom sides only.

## Part 4: add a tile of your own

Suppose you want the gem (row 3, column 7 of the sheet) as a decoration:

1. In the **TileSet** panel with the atlas selected, click **Setup** at the top of the atlas view.
2. Click the gem in the sheet. Godot creates a tile for it; it now has a highlighted outline. Right-click a tile to delete it again.
3. Back on the **Decorations** node, in the **TileMap** panel's **Tiles** tab, the gem is now in the palette. Paint it into the level.

To make a new tile **solid**: select it in the TileSet panel's **Select** mode, open **Physics Layer 0**, and draw its collision shape (or press `F` in the polygon editor for a full square).

To make a new tile part of a **terrain** (say, another grass variant): in **Paint** mode with **Terrains** selected, first click the tile's center to give it the terrain, then click each side that should connect.

## Running the game

- **Cmd+B** runs the project from the editor (**Cmd+R** runs the open scene).
- The game starts maximized and scales its 480×270 pixels up by whole numbers (2×, 3×, 4×…), so pixels stay crisp. Any leftover space shows as thin black bars.
- By default, Godot plays the game inside the editor's **Game** workspace, sized to fit the editor. For the biggest picture, open the **Game** workspace (top center), open its **⋮** menu, and untick **Embed Game on Next Play**. The game then opens in its own window, maximized.
