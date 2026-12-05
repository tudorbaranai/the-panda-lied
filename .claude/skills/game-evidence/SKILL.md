---
name: game-evidence
description: Before-and-after screenshots of a Godot game change, with a numbered red box around every changed area, so each feature shows at a glance what changed in that version. Runs a shots file against the feature branch and against main (a temporary worktree), scales the images up pixel-perfect, puts before and after side by side, and publishes them to the repo's pr-evidence branch for the pull request. Use in the Godot Games workspace when finish-feature runs it, or when the user says "show me what changed", "screenshots of the change", "before and after", "mark the changes in red", "add evidence to the PR", "picture of the new level".
---

# game-evidence

A reviewer (the user, later) must see what changed without running the game.
Each image shows the same spot of the game before and after the change, with
a red box and a number around each changed area, and a caption that says
what the image proves. The images of every feature stay on the `pr-evidence`
branch, one folder per feature, so the history of the game's look is kept.

## Rules

| Rule | Detail |
| --- | --- |
| Box every change | One box per changed thing; box the smallest node that shows it (the coin, not the level) |
| Number the boxes | With two or more boxes, number them and use the numbers in the caption |
| Before and after | Same shots file, same positions, on main and on the branch, so the two match |
| No fixed count | Enough images to show every visible change, no more; group changes on one screen |
| Crop small changes | `crop = true` for a small change; the full frame when the place in the level matters |
| Nothing visible | A change with nothing on screen (a fix in logic, a refactor) gets no image; the playtest table proves it |
| Outside the repo | Captures go to the session scratchpad, never into the working tree |
| Look before you publish | Open every final image and check it shows what the caption says |

## 1. Plan the shots

List each visible change from the diff (new or moved objects, changed tiles,
new UI, new art). Map each one to a spot in the game: the scene, where the
player stands, what is on screen.

## 2. Write the shots file

A GDScript in the scratchpad. `ctx` opens scenes, places the player, marks
things and saves shots. Example:

```gdscript
extends RefCounted


func shots(ctx) -> void:
	await ctx.open("res://scenes/levels/level_01.tscn")
	await ctx.place("Player", Vector2(1000, 120))
	ctx.mark("Coins/Coin11", "1")
	ctx.mark_cells("Terrain", Rect2i(54, 9, 4, 1), "2")
	await ctx.shot("01_new_ledge", "New ledge (2) with a coin on it (1)")

	ctx.clear_marks()
	ctx.mark("HUD/CoinCounter", "1")
	await ctx.shot("02_counter", "The coin counter now shows the total (1)", true)
```

| `ctx.` | Does |
| --- | --- |
| `await open(path)` | Opens a scene and lets it run a few frames |
| `await place(path, pos)` | Moves a Node2D (the player) and snaps its camera there |
| `await wait_frames(n)` / `await wait_seconds(s)` / `await press(action, s)` | Lets the game run, or plays an input |
| `mark(path, label = "")` | Box around a node: a Control, a sprite, or a body/area (its sprites, else its shapes) |
| `mark_cells(layer_path, Rect2i, label)` | Box around tiles of a TileMapLayer, in cell coordinates |
| `mark_world(Rect2, label)` / `mark_screen(Rect2, label)` | Box around a world rectangle, or a 480x270 screen rectangle |
| `clear_marks()` | Starts the next shot without boxes |
| `await shot(name, caption, crop = false)` | Saves the frame; `crop` cuts the final image to the boxes plus a margin |
| `node(path)`, `scene` | Direct access, to set up a state (open a menu, kill the player) |

A node that does not exist yet is simply missing in the "before" run; that is
normal for a new thing.

## 3. Capture after and before

From the workspace root (`S` = the session scratchpad). Each run opens a game
window for a few seconds; the headless renderer draws nothing.

```bash
CAP="$PWD/.claude/skills/game-evidence/scripts/capture.gd"
godot --path games/<game> --fixed-fps 60 --windowed --resolution 960x540 \
  --script "$CAP" -- --shots "$S/shots.gd" --out "$S/evidence/after"

git fetch origin
git worktree add --detach "$S/evidence/base" origin/main
godot --headless --path "$S/evidence/base/games/<game>" --import >/dev/null 2>&1
godot --path "$S/evidence/base/games/<game>" --fixed-fps 60 --windowed --resolution 960x540 \
  --script "$CAP" -- --shots "$S/shots.gd" --out "$S/evidence/before"
```

Each run writes raw PNGs and `shots.json`. A non-zero exit or a line starting
with `capture.gd:` on stderr names a problem (a typo in a path, a box off
screen, an error in the shots file): fix it and run again. One case is
expected: in the before run, a box around a thing that moved can be off
screen. Skip the "before" run for a brand new scene; there is nothing to
compare.

## 4. Compose

```bash
python3 .claude/skills/game-evidence/scripts/compose.py \
  --after "$S/evidence/after" --before "$S/evidence/before" --out "$S/evidence/final" \
  --before-label "Before: main $(git rev-parse --short origin/main)" \
  --after-label "After: $(git branch --show-current) $(git rev-parse --short HEAD)"
```

It scales 3x (nearest neighbour), draws the boxes on both sides (the before
side shows where a moved thing was), puts cropped shots side by side and
stacks full frames (before on top), and writes `<name>.png` plus
`evidence.md`. Lines starting with `compose.py: check:` need a look. Needs
Pillow (`python3 -m pip install --user pillow`).

## 5. Look at every image

Open each PNG in `final/` with the Read tool. The caption must match what the
image shows, every box must sit on its thing, and nothing unrelated may look
changed (an enemy in a different spot is fine if the caption says nothing
about it; a broken tile is not).

## 6. Publish (needs the user's yes to push)

Publishing pushes the `pr-evidence` branch to GitHub, so it waits for the
push approval of finish-feature, or a direct yes from the user. Without
`--push` the script only says what it would publish.

```bash
python3 .claude/skills/game-evidence/scripts/publish_github.py "$S/evidence/final" --push
```

It commits the images to `pr-evidence/<branch name>/` with git plumbing (no
checkout; the working tree and current branch stay as they are), pushes, and
prints the Markdown with links (also saved as `evidence.github.md`). Paste it
into the Evidence section of the pull request (change-summary).

## 7. Clean up and keep current

`git worktree remove --force "$S/evidence/base"` when done. When a later
commit changes a captured spot, capture and publish again: the same folder
gets the new images, and the caption says "updated after review".
