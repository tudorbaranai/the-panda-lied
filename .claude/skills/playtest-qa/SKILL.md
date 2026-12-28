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
| Native display | Check maximized and restored windows, integer scaling, cropping and pixel clarity |
| Web display and saves | Run the [Web export checks](references/web_export.md) on the candidate archive. Retest resize, touch, audio and a checkpoint in the target embed. Report physical-device results separately. |
| Output | No error or warning in the game's output while the cases run |
| Regression | Each neighbour from the charter still works |
| Performance | When the change adds many objects: the frame time stays steady (MCP `run_project` with `profiling: true`) |

## 3. Run it

Use both tools. The runner proves many cases fast and the same way every
time. MCP shows the real window and the live state.

### Headless runner (many cases, deterministic)

Each game keeps its regression tests in `games/<game>/tests/`, one
`<area>_cases.gd` per area (player, hazards, level, each menu, UI rules).
Each `case_<name>(t)` method is one case. Run them all from the workspace
root, first to see that nothing was already broken, then after the change:

```bash
godot --headless --fixed-fps 60 --path games/<game> \
  --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- \
  --cases res://tests [--only <part of a file or case name>] [--timeout 20]
```

**Every change adds tests.** Write the cases that prove what the change must
do into the matching `tests/` file (a new file for a new area), so a later
change that breaks it fails the suite. Then break the change on purpose once
(a wrong number, a skipped line), see the new case fail, and put it back: a
test that cannot fail proves nothing. A game without `tests/` yet starts from
`.claude/skills/playtest-qa/scripts/cases.example.gd`. Only one-off
experiments stay in the scratchpad.

A `tests/setup.gd` (extends RefCounted) with `func before_each(t) -> void` runs
before every case when the runner is given the folder. Use it for state every
case needs, such as pointing saved settings at a test file so a test run never
reads or writes the player's own. The optional `after_all(t)` runs once before
the suite exits. Use it to stop persistent playback and drain the audio mixer.

It prints a Markdown table (`<file>/<case>` per row when given a folder) and
exits 0 (all passed), 1 (a case failed) or 2 (a cases file is broken). A case fails when a check fails, when Godot logs
an error or warning while it runs, or when it does not finish within
`--timeout` game seconds. A case that times out stops the run (it would leak
into the next case); fix it or raise the timeout, then run again.

| `t.` | Does |
| --- | --- |
| `await open(path = "")` | Opens a scene fresh (empty = main scene), unpaused, inputs released |
| `node(path)` | A node relative to the scene, or null |
| `await place(path, pos, settle_frames = 10)` | Teleports a Node2D, zero velocity, no interpolation smear |
| `await hold(action, seconds)` | Holds an input action for game time, then releases it |
| `press(action)` / `release(action)` | Holds across several steps (sets the action state only) |
| `await tap_key(KEY_X)` | A real key press and release: reaches `_unhandled_input` (Esc to pause) and clicks the focused button |
| `await frames(n)` / `await seconds(s)` / `await t.physics_frame` | Waits |
| `await until(callable, timeout = 5.0)` | Waits until the callable returns true; returns whether it did |
| `check(condition, what)` | Records a check; a false one fails the case |
| `note(text)` | Adds a measured value to the table (jump height, time to goal) |
| `paused` | True while the death screen or a menu pauses the game |
| `scene` / `current_scene` | The scene `open()` opened / the one running now (differs after a reload) |

Rules for cases:

- Before you teleport, check that the spot is over solid ground and clear of
  hazards, or the case tests the wrong thing.
- Prefer real input (`hold`, `press`) over setting positions. Teleport only to
  reach the start of the section under test.
- Type every `var` that gets an `await` result (`var ok: bool = await ...`);
  GDScript cannot infer a type from it and refuses to compile the file.
- Static values (a deaths counter) live on across cases in one run: compare
  with their value at the start of the case.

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

For every bug: find the root cause, fix it, add a case to `tests/` that
failed before the fix, and run the whole suite again.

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
