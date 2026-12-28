# Godot Games workspace

A workspace of Godot 4.7 games built together by the user and Claude. The user keeps the Godot editor open, playtests, and sometimes edits scenes themself. Claude builds, checks, and plays the games through the command line and the MCP server.

## Workspace map

```
Godot Games/                  git repo root (private GitHub: godot-game)
├── .claude/
│   ├── CLAUDE.md             this file: rules for the whole workspace
│   └── skills/               Claude skills for this workspace only (see Workflow below)
├── .githooks/pre-push        repo-safe (blocks) + repo-quality (warns) on every push; core.hooksPath=.githooks
├── .mcp.json                 MCP servers (godot-mcp-runtime)
├── LICENSE                   MIT (code); art keeps its own license, see each game's assets/CREDITS.md
├── README.md                 what the repo is, screenshots, getting started
├── docs/                     how-to guides for the user (e.g. godot_terrain_painting.md)
│   ├── launch/               short desktop launch guides copied to README.txt inside each ZIP
│   ├── decisions.md          decisions we made and options we rejected, so nobody reopens them
│   └── images/               README screenshots (captured from the running game, 3x nearest)
├── games/
│   └── <game_name>/          one self-contained Godot project per game
│       ├── project.godot
│       ├── CLAUDE.md         notes for that game only
│       ├── scenes/  scripts/  assets/
│       └── tests/            regression tests (*_cases.gd) for the playtest runner
└── sprites_universal/        shared asset library (art, fonts, sound, music), one folder per downloaded pack
    └── <author>_<pack_name>/
```

Current games: `games/test_game/` (ten-level platformer, used to prove out the workflow).

## Organization rules (always follow)

1. **Everything has one obvious home.** Workspace-wide things live at the root or in `.claude/`; anything that belongs to one game lives inside `games/<game_name>/`. Never put game files at the workspace root.
2. **Names:** `snake_case` for every folder and file Claude creates (`player.gd`, `level_01.tscn`, `kenney_pixel_platformer/`). Names say what the thing is; no `new`, `test2`, `final`, `temp`. Exceptions: skill folders and git branch names use `kebab-case` (Claude Code requires it for skills).
3. **Each game is self-contained.** Godot can only load files inside its own project folder, so a game never references `sprites_universal/` directly. Copy the files a game actually uses from `sprites_universal/<pack>/` into `games/<game>/assets/<type>/<pack>/`, and add the pack to that game's `assets/CREDITS.md` (source, author, license).
4. **`sprites_universal/` stays as downloaded:** one folder per pack, named `<author>_<pack_name>`, original files and license kept. Don't edit files there; edited or combined versions go in the game's own `assets/`. Two allowed differences, each written in the folder's `License.txt`: a big duplicate format of the same files may be left out (the WAV copies of OGG music), and a download that came without a license file gets a `License.txt` with its source page and license.
5. **Inside a game:** `scenes/` (one folder per kind once there are several: `scenes/levels/`, `scenes/actors/`, `scenes/objects/`, `scenes/ui/`, `scenes/audio/`), `scripts/` mirroring the same folders, `assets/` split by type (`sprites/`, `tilesets/`, `audio/sfx/` and `audio/music/`, `fonts/`, `themes/` for UI Theme resources, `shaders/`). One scene per actor or object, composed by instancing, so the user and Claude rarely need the same file. `tests/` holds the game's regression tests.
6. **Clean repo:** no generated or machine files in git (`.godot/`, `.mcp/`, `.DS_Store`, exports); no one-off helper scripts or scratch output in the repo (use the session scratchpad); delete what is no longer used instead of keeping it "just in case". Commit messages say what changed and why.
7. When adding a new kind of thing (a new top-level folder, a new asset type), update the map above in the same change.

## Running and checking a game

- Godot binary: `/Applications/Godot.app/Contents/MacOS/Godot`, on PATH as `godot`.
- Error check: `godot --headless --path games/<game> --quit-after 60`. No output after the version banner means no errors (a game whose menu plays music also prints two lines about leaked audio at exit: a Godot quirk, explained in that game's `CLAUDE.md`). Godot exits 0 even after script errors, so read the output, never the exit code.
- Full check: `godot --headless --path games/<game> --script "$PWD/.claude/skills/finish-feature/scripts/check_project.gd" 2>/dev/null` loads every script, scene and resource, also the ones the short run never reaches.
- Tests: `godot --headless --fixed-fps 60 --path games/<game> --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- --cases res://tests` plays every case in the game's `tests/` folder (a few seconds) and exits 1 if any fails. Run it after every change; all must pass before a merge.
- After adding assets: `godot --headless --path games/<game> --import`.
- The user runs games from the editor with Cmd+B (macOS). Those runs log to `~/Library/Application Support/Godot/app_userdata/<config/name>/logs/godot.log`.

## MCP server: godot-mcp-runtime

- Pass `projectPath` = the absolute path of `games/<game>`.
- `run_project` injects a temporary `McpBridge` autoload into that game's `project.godot`; `stop_project` removes it. Always stop when done and check no `McpBridge` line is left before committing.
- `simulate_input` (use the game's input actions), `watch: ["/root/<Scene>/Player:position"]`, `run_script` for reading live state, `take_screenshot` (saved under the game's `.mcp/`, git-ignored).
- The first `run_project` after a fresh install can time out on a cold start. Retry once before debugging.
- If confirmation prompts get auto-cancelled by the client, set `GODOT_MCP_DISABLE_ELICITATION=true` in `.mcp.json`.
- Its scene-editing tools write files on disk, so the editor rules below apply to them too.

## README and gallery

Keep the README short and visual. Lead with the approved linked gameplay preview, then a collapsible gallery of real gameplay from several levels. Keep setup, controls and credits brief. Put technical notes in the game guide and marked comparisons on the evidence branch. Show a replacement trailer to the user before featuring it.

## Working with the user

- For mockups and approved changes, start from the actual scene, theme, sprites, models and latest approved reference. Reuse what exists and keep unrelated layout and art intact. Before presenting, compare with the original at game size and magnified. Explain any new artwork and the gap it fills. Fix accidental differences first.
- Change the game only when Tudor explicitly requests the change or approves a specific proposal. A bug report, a question, a review or a mockup request allows investigation and recommendations. Keep experiments and mockups separate from the playable game and use isolated saves. Explain any additional change and wait for approval before applying it, including changes to character placement, artwork, menus, controls, prices, rewards or progression.
- Before editing a scene, say which one so the user saves it and stays off it. When done, tell them to click Reload if Godot asks.
- Games run from what is saved on disk. Unsaved editor changes are invisible to `run_project`; ask the user to save (Cmd+S; Cmd+B also saves) before testing their changes.
- When the user says they changed something, re-read the file before editing it.
- Before moving or renaming project folders, or rewriting scenes/tilesets with scripts, make sure the Godot editor is closed (`pgrep -fl Godot.app`).
- The user is on macOS: give Mac shortcuts (Cmd, not Ctrl/F-keys).
- Scenes the user has edited are the source of truth. Change them in place (by hand or with a script that loads, edits and re-saves the scene with `GEN_EDIT_STATE_MAIN`), never by regenerating them from scratch.
- Verify gameplay changes with the MCP server and the playtest runner before handing them over (`playtest-qa`); the user playtests for feel.

## Verification

- **Prove it, never assume it.** Before stating a fact about the code, a scene or the game, check it: read the file, run the game, look at the output or the screenshot. When about to write "should work", "I think", "already has" or "is fine", run the check first.
- **Finish the flow.** "It loads" is not proof: play it to the end (reach the flag, die, retry, press the button).
- **Report outcomes as they are.** A failed check is reported with its output, a skipped one with its reason.
- **Stop after two or three failed tries** at the same problem: report what you tried and ask the user.

## Workflow: branches and pull requests

- **Each feature gets a branch** from an up-to-date main: `git switch main && git pull --ff-only && git switch -c <feature-name>`. Commit checkpoints on it freely.
- **When the work is done**, run `finish-feature`: checks, hindsight, code review, `playtest-qa`, `game-evidence`, `change-summary`, then one question to the user before it pushes, opens the pull request and merges it into main.
- **Small changes** (docs, comments, typos; nothing that changes the game) may go straight to main, with the same summary and question before the push.
- **Never push on your own:** show a short summary of the commits and what changed, ask with a clickable option, and push only after the user agrees.
- **Evidence images** live on the `pr-evidence` branch (one folder per feature), never on main.
- **Record decisions** the user makes, and options they reject, in `docs/decisions.md` (one short entry each).
- **"Ship it", "push it to main", "merge it"** mean `finish-feature` in this workspace. Never suggest the built-in `/ship`: it skips the playtest, the evidence and the question before the push.
- Workspace skills: `finish-feature`, `playtest-qa`, `game-evidence`, `change-summary`, `level-making` in `.claude/skills/`. A backup copy lives in the user's `my-claude-skills` repo under `godot-games/`; edit them here and copy them over.
- Installed from others (listed with what each is for in `.claude/skills/README.md`): `godot-audio`, `sfx-generator`, `godot-2d-movement`, `platformer`, `level-design`, `godot-ui-control`, `godot-animation`, `godot-resources`, `save-load`, `dialogue-system`, `particles-vfx`, `godot-export`, `itch-publish`. Each was read and vetted first and is kept unchanged; its `source.md` says where it came from and holds the notes for this workspace, which win over the skill (edit `source.md`, never the skill's own files). Workspace rules and the game's `CLAUDE.md` come first when a skill disagrees (stretch mode, tests folder, never publishing without asking). Before installing another, read every file of it. These stay in this project only: they go into the `my-claude-skills` backup only when the user says one has proved useful.

## Level design and testing

- **Making or changing a level:** follow `level-making` first. It holds the user's level preferences (add their playtest feedback there, dated) and the rules and budgets per level.
- Pixel-art tile levels paint ground with the tileset's terrains (auto-tiling), so edge pieces always match.
- Leave at least 2 tiles of headroom under anything the player should walk beneath.
- **Build every level to look complete on the biggest screen.** The view grows with the screen up to a cap (in `test_game`: 720x405, `PixelScreen.MAX_VIEW`), so a level must look finished in a view that big, wherever the camera can go: the level at least as wide as the cap (the camera stops at its ends), ground running down past the camera's lowest point, the background covering the whole width and height, nothing half-built just outside the 480x270 base view. Add the level to the game's `level_design_cases.gd` so a test checks it.
- Test gameplay the way a player plays: running jumps from several distances and both sides, not only teleports or straight drops. The `playtest-qa` runner (`.claude/skills/playtest-qa/scripts/playtest.gd`) runs many such cases headless.
- **Every feature adds tests.** Cases that prove what the feature must do go into the game's `tests/<area>_cases.gd` (one file per area: player, hazards, level, each menu, UI rules), so a later change that breaks it fails the suite. One-off experiments stay in the scratchpad.
- When teleporting in tests, check the spot is clear of hazards and pits first.

## Code conventions

- Typed GDScript (`var speed: float`, `-> void`); `@export` tunable values so the user can tweak them in the Inspector.
- Pixel-art games use nearest filtering and `viewport` stretch with integer scaling for native windows. Respect approved Web scaling in the browser and run the [Web export checks](skills/playtest-qa/references/web_export.md).
- Audio: volume sliders follow a curve, not a straight line, and every sound is leveled to a loudness target (at or under -23 LUFS, effects under the music, menu sounds lowest). `test_game`'s `CLAUDE.md` (Loudness) has the numbers and the method.
