---
name: playtest-qa
description: Test a change to a Godot game the way a player and a QA tester would. Writes a short test charter from the diff, plays the changed parts through the godot MCP server (input, watched values, screenshots, live state) and through a headless playtest runner that runs many scripted cases fast (running jumps from several distances and both sides, deaths, retry, the goal), checks the game's output for errors and warnings, fixes what breaks, and returns a pass/fail table. Use in the Godot Games workspace after any gameplay, level, enemy, UI or scene change, when finish-feature runs it, or when the user says "playtest this", "QA this", "test it like a player", "does it work", "check the level", "try the jumps", "make sure nothing broke".
---

# playtest-qa

Prove that a change works in the running game, the way a player would meet
it, before the user playtests it for feel. A scene that loads is not a test;
a case that reaches the flag, dies on the spikes and retries is.

The user playtests for **feel** (is the jump nice, is the level fun). This
skill covers everything a script can prove, so the user's playtest is about
feel and not about bugs.

## 1. Write the test charter

From the diff (`git diff main...HEAD` plus uncommitted work) and the user's
request, write this before playing:

```text
Change:      <one line>
Must do:     <what the change must do, one per line>
Flows:       <each thing the player does that the diff touches, start to end>
Neighbours:  <scenes, objects and levels that share the changed scripts or scenes>
Risks:       <what a mistake would break, in a player's words>
```

## 2. Pick the checks

Run every row that applies to the change. Skip a row only with its reason.

| Area | Check |
| --- | --- |
| Happy path | Each "must do", played to the end (reach it, use it, see the result) |
| Approach | Both sides; standing and running starts; short, medium and longest jumps; from below and from above |
| Timing edges | Tap vs held jump, coyote time off a ledge, jump buffer before landing, two inputs at once |
| Geometry | Gaps and steps inside the jump budget (game notes), 2 tiles of headroom under platforms, no ceiling or wall to stick to, no hole to fall through |
| Hazards and death | Every way to die near the change; death during the goal; enemies at the edges of their patrol |
| State | Retry resets the level (coins, enemies, counters); pause and the death screen; counters add up |
| UI | Buttons work with mouse and keyboard; mashing jump while a screen opens does nothing bad; text fits at 480x270 |
| Display | Default window (maximized), restored size, integer scaling: nothing cut off, nothing blurry |
| Output | No error or warning in the game's output while the cases run |
| Regression | Each neighbour from the charter still works |
| Performance | When the change adds many objects: the frame time stays steady (MCP `run_project` with `profiling: true`) |

## 3. Run it

Use both tools. The runner proves many cases fast and the same way every
time. MCP shows the real window and the live state.

### Headless runner (many cases, deterministic)

Copy `.claude/skills/playtest-qa/scripts/cases.example.gd` to the session
scratchpad, keep the cases that fit, and add new ones. Each `case_<name>(t)`
method is one case. Run from the workspace root:

```bash
godot --headless --fixed-fps 60 --path games/<game> \
  --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- \
  --cases <scratchpad>/cases.gd [--only <part of a case name>] [--timeout 20]
```

It prints a Markdown table and exits 0 (all passed), 1 (a case failed) or
2 (the cases file is broken). A case fails when a check fails, when Godot logs
an error or warning while it runs, or when it does not finish within
`--timeout` game seconds. A case that times out stops the run (it would leak
into the next case); fix it or raise the timeout, then run again.

| `t.` | Does |
| --- | --- |
| `await open(path = "")` | Opens a scene fresh (empty = main scene), unpaused, inputs released |
| `node(path)` | A node relative to the scene, or null |
| `await place(path, pos, settle_frames = 10)` | Teleports a Node2D, zero velocity, no interpolation smear |
| `await hold(action, seconds)` | Holds an input action for game time, then releases it |
| `press(action)` / `release(action)` | Holds across several steps |
| `await frames(n)` / `await seconds(s)` / `await t.physics_frame` | Waits |
| `await until(callable, timeout = 5.0)` | Waits until the callable returns true; returns whether it did |
| `check(condition, what)` | Records a check; a false one fails the case |
| `note(text)` | Adds a measured value to the table (jump height, time to goal) |
| `paused` | True while the death screen or a menu pauses the game |

Rules for cases:

- Before you teleport, check that the spot is over solid ground and clear of
  hazards, or the case tests the wrong thing.
- Prefer real input (`hold`, `press`) over setting positions. Teleport only to
  reach the start of the section under test.
- Type every `var` that gets an `await` result (`var ok: bool = await ...`);
  GDScript cannot infer a type from it and refuses to compile the file.
- Cases stay in the scratchpad. If a set is worth keeping as a regression
  suite, ask the user before adding a `tests/` folder to the game.

### MCP server (the real window, live state)

1. `run_project` with `background: true`. Retry once if it times out.
2. `simulate_input` with the game's actions (`move_left`, `move_right`,
   `jump`) and `watch` on the values that matter
   (`/root/<Scene>/Player:position`). Use `hold_ms` about 250 for a full jump.
3. `take_screenshot` when the change is visible; look at it.
4. `run_script` to read state that `watch` cannot reach (counters, flags).
5. `get_debug_output` at the end: no errors, no warnings.
6. `stop_project`, then check that no `McpBridge` line is left in the game's
   `project.godot`.

## 4. Fix and test again

For every bug: find the root cause, fix it, add a case that failed before the
fix, and run the whole case file again.

## 5. Report

Return this table (finish-feature puts it in the pull request):

```markdown
**Playtest** — level_01, headless runner (12 cases) + MCP run

| Check | Result |
| --- | --- |
| Running jump over the new gap, from the left and from the right | ✅ |
| Full jump peaks at 3.73 tiles (budget 3–4) | ✅ |
| Spikes on the new ledge kill; death screen opens; retry resets coins | ✅ |
| No errors or warnings in the output | ✅ |
| Does the new section feel fair? | ⏭️ for the user's playtest |
```

✅ passed, ❌ failed (say what you saw), ⏭️ did not run (say why). Never write
✅ for something you did not run and look at. End with what the user should
playtest for feel.
