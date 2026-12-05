---
name: finish-feature
description: Finish a piece of work in the Godot Games workspace and get it onto main. Checks that every changed game loads cleanly, asks the hindsight question, runs the built-in code review, then the playtest-qa, game-evidence and change-summary skills, updates the game notes, commits, and asks the user once before it pushes the branch, opens the pull request and merges it into main. Use when the user says the feature or the work is done, "push it to main", "ship it", "merge it", "open a PR", "wrap this up", "finish this", "let's commit and push", or "get this ready". Use it instead of a plain git push in this workspace; the repo-safe pre-push hook still runs by itself.
---

# finish-feature

The work is done when it is proven, described and on main, not when the code
is written. This skill runs the gates in a fixed order, then asks the user
once, then pushes, opens the pull request and merges.

| # | Gate | How |
| --- | --- | --- |
| 0 | Context | § 0 |
| 1 | Checks | § 1, every changed game |
| 2 | Hindsight | § 2 |
| 3 | Code review | built-in `code-review` skill |
| 4 | Playtest | `playtest-qa` skill |
| 5 | Evidence | `game-evidence` skill (capture and compose; publish waits for § 8) |
| 6 | Notes | § 6 |
| 7 | Description | `change-summary` skill |
| 8 | Ask, push, PR, merge | § 8 |

After a fix in gates 2 to 5, run gate 1 again, and playtest again the flows
the fix touched. A gate that does not apply is reported as ⏭️ with its reason,
never skipped in silence.

## 0. Context

```bash
git fetch origin
git status --short
git branch --show-current
git log --oneline origin/main..HEAD
git diff --stat origin/main...HEAD
pgrep -fl Godot.app || echo "editor closed"
```

1. **Already an open pull request?** `gh pr view --json number,url,state`. If
   one is open for this branch (the user picked "Open PR only" earlier) and
   there are no commits since its gates ran, go straight to § 8 and ask about
   the merge. New commits: run the gates for what they changed, and update
   the description (change-summary).
2. **Size of the change.**

   | The change | Path |
   | --- | --- |
   | Gameplay, a level, a scene, art, a game script, a project setting | Feature: all gates, a branch and a pull request |
   | Workspace tooling: skills, helper scripts, CLAUDE.md, how-to docs | Feature path on a branch; gates 4 and 5 are ⏭️ unless a game changed |
   | Only docs, comments or a typo, nothing that changes the game | Small: gates 0, 1, 6, then a direct push to main after the same ask in § 8 |

3. **Branch.** A feature on `main` moves to a branch first:
   `git switch -c <short-feature-name>` (uncommitted work comes along). Name it
   for what it does: `second-walker`, `main-menu`, `jump-tuning`.
4. **What it must do.** Write the acceptance list from the user's request and
   the conversation. Gates 3 and 4 test against it.
5. **Editor open?** If the user may have unsaved scene changes, ask them to
   save (Cmd+S) before the checks; the checks read the files on disk.

## 1. Checks

For each game the change touches (`games/<game>/`), from the workspace root:

```bash
godot --headless --path games/<game> --import >/dev/null 2>&1      # only if assets changed
godot --headless --path games/<game> \
  --script "$PWD/.claude/skills/finish-feature/scripts/check_project.gd" 2>/dev/null
godot --headless --path games/<game> --quit-after 60 2>&1 | grep -v '^Godot Engine'
godot --headless --fixed-fps 60 --path games/<game> \
  --script "$PWD/.claude/skills/playtest-qa/scripts/playtest.gd" -- --cases res://tests
grep -n McpBridge games/<game>/project.godot || echo "no McpBridge"
git status --short
```

| Check | Pass when |
| --- | --- |
| `check_project.gd` | Ends with `0 problem(s)` and exits 0. It loads every script, scene and resource, also the ones the main scene never reaches |
| Short run | Prints nothing but a blank line. Godot exits 0 even after script errors, so read the output, not the exit code |
| Tests | Every case in the game's `tests/` passes (exit 0). A game change without new cases in `tests/` is not done: gate 4 adds them |
| McpBridge | No line left in `project.godot` |
| `git status` | No `.mcp/`, `.godot/`, `.DS_Store`, scratch scripts or screenshots about to be committed |

A failure: fix the root cause, then run the checks again.

## 2. Hindsight

Ask over the whole branch:

> **"Knowing what we know now, can it be simpler, cleaner, or easier to
> change?"**

Look for: the same logic in two places, a value hard-coded where an
`@export` belongs, a script doing two jobs, a node path that breaks when the
user moves a node, a name that drifted, code the change left unused.

| Candidate | Action |
| --- | --- |
| Inside this change, a revert undoes it | Fix it now |
| A one-way door (save format, folder moves, renaming scenes the user edits, project settings) | Ask the user in chat now |
| Costs more than it saves | One line why; a load-bearing reason goes to `docs/decisions.md` |

Record one row per candidate for change-summary, or one row naming what you
checked when there was nothing.

## 3. Code review

Commit the work in progress locally first (stage files by name), then run the
built-in `code-review` skill with the branch as the target, for example
`high <branch-name>`. Also check these Godot points:

- `get_node()` / `$Path` inside `_process` or `_physics_process` (use `@onready`)
- changing physics state inside a physics callback without `set_deferred` or `call_deferred`
- movement or timers that ignore `delta`; input read in `_physics_process` with `is_action_just_pressed` and lost
- a signal connected twice (in the scene file and in code), or never disconnected from a freed node
- untyped `var`, a tunable number that is not `@export`, `load()` in a hot path where `preload()` fits

For every finding: check it against the code first (a reviewer can be wrong),
then fix it or answer it with evidence. Record each as a row for
change-summary.

## 4. Playtest

Run the `playtest-qa` skill against the acceptance list of § 0, when the
change touches gameplay, a level, a scene or UI. It adds the change's cases to
the game's `tests/`; the whole suite passes before § 5. A docs-only or tooling-only
change gets ⏭️ with that reason.

## 5. Evidence

Run the `game-evidence` skill (plan, capture after and before, compose, look
at every image) when something on screen changed. Do not publish yet:
publishing pushes, and that waits for the user's yes in § 8.

## 6. Notes

Update in the same branch what the change made untrue:

- `games/<game>/CLAUDE.md`: what is in the game, rules, tuning, node paths
- `README.md`: Known limitations; ask before replacing the screenshots
- `docs/decisions.md`: a decision the user made, or an option they rejected
- `.claude/CLAUDE.md`: the workspace map, when a new kind of thing was added

## 7. Description

Run the `change-summary` skill: write the pull request body to the
scratchpad, and the short push summary for § 8.

## 8. Ask, push, open the pull request, merge

1. **Commit** what is left: stage files by name (never `git add .`), a
   message that says what changed and why, and the attribution lines your
   instructions give.
2. **Show, then ask once.** Show the push summary (change-summary) in chat,
   and send the composed evidence images to the user (SendUserFile, or their
   full paths) so they see them before anything is pushed. Then ask with
   clickable answers (the wrap_up question with buttons, or AskUserQuestion),
   never as plain text. Say in the question that the evidence images go to
   the `pr-evidence` branch too:
   - **Push and merge** — push, open the pull request, merge it into main
   - **Open PR only** — push and open the pull request, merge later
   - **Add something first** — stop here

   Never push before the user picks one. The user saying "push it to main" at
   the start does not skip this question: they still review the summary.
3. **On "Push and merge" or "Open PR only":**

   ```bash
   git push -u origin <branch>       # the pre-push hook runs repo-safe; a block stops here
   ```

   Publish the evidence (game-evidence § 6) and put its Markdown into the body
   file. Then create the pull request (change-summary § 3).
4. **On "Push and merge":**

   ```bash
   gh pr merge <number> --merge --delete-branch
   git switch main && git pull --ff-only
   ```

   If Godot is open, tell the user to click Reload if it asks.
5. **Small path** (§ 0): commit on main, the same question with "Push it" /
   "Add something first", then `git push`.
6. **Clean up:** remove the evidence worktree; delete scratch files you no
   longer need.

## 9. Report

- The pull request link (full URL) and whether it is merged.
- A table with one row per gate: `| Gate | Result |`, with ✅, ❌ or ⏭️ and
  the reason.
- What the user should playtest for feel.
- Open questions, numbered.

## Never

- Push, merge or publish evidence without the user's answer in § 8.
- Merge with a failed check or an open review finding.
- `--no-verify`, a force-push, or a rewrite of main's history.
- Claim a check, a playtest or an image that you did not run and look at.
