# Godot Game

Godot 4.7 project (GDScript, 2D). Current goal: a one-level platformer that proves out the Claude + Godot workflow. Long-term goal: an angled top-down zombie wave shooter with weapons and upgrades.

## Layout

- `scenes/`: `.tscn` scenes. `test_level.tscn` is the main scene; `player.tscn` is the player.
- `scripts/`: GDScript files, one per scene root where possible.
- `assets/`: sprites, audio, fonts. Record the source and license of every third-party pack in `assets/CREDITS.md`.
- Input actions (Project Settings > Input Map): `move_left` (A, Left), `move_right` (D, Right), `jump` (Space, W, Up).

## Running and checking

- Godot binary: `/Applications/Godot.app/Contents/MacOS/Godot`, also on PATH as `godot`.
- Fast error check after editing scripts or scenes: `godot --headless --path . --quit-after 60`. No output after the version banner means no errors.
- New assets need importing before a headless run sees them: `godot --headless --path . --import`.
- When the user runs the game from the editor (F5), its log is in `~/Library/Application Support/Godot/app_userdata/Godot Game/logs/godot.log`.

## MCP server: godot-mcp-runtime (`.mcp.json`)

- `run_project` launches the game and injects a temporary `McpBridge` autoload into `project.godot`; `stop_project` removes it. Always call `stop_project` when done, then check `project.godot` has no `McpBridge` line left before committing.
- `simulate_input` with `action` uses the input actions above; `watch: ["/root/TestLevel/Player:position"]` samples values after each step. `run_script` reads anything in the live scene tree. `take_screenshot` saves to `.mcp/godot-runtime/screenshots/` (git-ignored).
- The first `run_project` after a fresh install can time out on a cold start. Retry once before debugging.
- If the confirmation prompts get auto-cancelled by the client, set `GODOT_MCP_DISABLE_ELICITATION=true` in `.mcp.json`.
- The scene-editing tools (`add_node`, `set_node_properties`...) write files on disk like a text edit does, so the editor rules below apply to them too.

## Working with the user

The user keeps the Godot editor open, playtests, and sometimes edits scenes themself.

- Before editing a scene, say which one ("editing `scenes/test_level.tscn`") so the user saves it and stays off it. When done, tell them to click Reload if Godot asks.
- The game always runs from what is saved on disk. Unsaved editor changes are invisible to `run_project`; ask the user to save (F5 also saves) before testing their changes.
- When the user says they changed something, re-read the file before editing it.
- Commit a checkpoint before each larger change, so an overwrite from the editor can be undone. Push to `origin` (private GitHub repo) at the end of each working session.
- Verify gameplay changes with the MCP server (input + screenshot) before handing them to the user; the user playtests for feel.

## Conventions

- Typed GDScript (`var speed: float`, `-> void`), `@export` for tunable values so the user can tweak them in the Inspector.
- Prefer small scenes composed by instancing over one large scene, so the user and Claude rarely need the same file at once.
