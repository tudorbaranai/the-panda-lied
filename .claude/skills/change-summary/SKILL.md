---
name: change-summary
description: Write the pull request title and description for a Godot Games feature branch, and the short summary shown before a push. Covers the whole branch, not only the last commit, in a fixed layout - what a player notices, before/after screenshots and the playtest table, why, what can break and how to undo it, the decisions made (hindsight, code review, the user's choices), and how the work was made with Claude. Use when finish-feature opens or updates a pull request, when more commits land on an open pull request, or when the user asks to "write the PR description", "summarize the changes", "what changed in this branch", "update the PR".
---

# change-summary

The description answers three things before any detail: **what a player
notices**, **why** it changed, and **how much can break**. It covers every
commit of the branch. The diff already lists the files, so the description
never does.

## 1. Gather

```bash
git fetch origin
git log --oneline origin/main..HEAD        # every commit of the branch
git diff --stat origin/main...HEAD         # every changed file
gh pr view --json number,title,body,url    # the live description, if a PR exists
```

Also collect: what the user asked for, the playtest table (playtest-qa), the
evidence Markdown (game-evidence `evidence.github.md`, or `evidence.md` before
publishing), and the hindsight and review results of finish-feature.

## 2. Write

**Title:** what changed, in plain words, under 70 characters:
`Add a second walker and a sand bridge to level 1`. Not "Update files", not
"WIP".

**Body:** these sections in this order. Leave out a section marked "if" when
it has nothing to say; never write an empty heading or "N/A".

```markdown
## Summary

- **<What a player notices>:** <one line, plain words>
- **<Second theme>:** <one line>

## Evidence

**Screenshot: <what this image proves; numbers refer to the red boxes>**
![<name>](<url>)

**Playtest** — <scene>, <how it ran>

| Check | Result |
| --- | --- |
| <flow, end to end> | ✅ |

## Why

- **Why:** <the problem or the wish, in the user's words>
- **What is true after the merge:** <the behaviour now>

## Tuning (if an exported value changed)

| Value | Before → after | Effect |
| --- | --- | --- |
| `Player.jump_velocity` | -340 → -320 | Full jump 3.7 → 3.3 tiles |

## Impact

**Risk: <Low / Medium / High>** — <why, one line>

- **If it is wrong:** <what a player would see>
- **Reach:** <which levels, scenes, games use the changed files>
- **Undo:** <plain revert / also delete a save file / ...>
- **Look closely at:** <the one or two places a reviewer should read>

## Decisions

| # | Decision |
| --- | --- |
| 1 | <decision> — because <reason> |

**Hindsight** — "Knowing what we know now, can it be simpler or cleaner?"

| # | Candidate | Outcome |
| --- | --- | --- |

**Code review**

| # | Finding | Outcome |
| --- | --- | --- |

## How this was made

- **AI assistance:** built with Claude Code (<model, as the session states it>);
  the user set the scope and approved the merge.
- **Claude ran:** <checks, code review, playtest, evidence; the tables above have the results>
- **User checked:** <what the user played or looked at, or "not yet">
- **Not verified:** <what nobody checked yet, or "none">
```

| Risk | When |
| --- | --- |
| Low | A revert undoes it; a mistake shows in one level or only in tooling |
| Medium | A mistake reaches every level or game that shares the changed script or scene |
| High | It changes a save file format, moves or renames folders, or changes project settings that every scene uses |

Writing rules:

- One idea per bullet; start a bullet with a bold label so the left edge
  reads as an index.
- Plain, active sentences. Name the thing a player sees ("the death screen"),
  not the code ("DeathScreen.open()"), except in Tuning and "Look closely at".
- Backticks around paths, node names, values and commands.
- Full links to issues and pull requests, never a bare `#12`.
- ✅ / ❌ / ⏭️ only in the check tables; no other emoji.
- "Not verified" is never empty by accident; write "none" only when every
  path was checked. Feel ("is the jump fun") is always the user's to check.
- Rows record what was done. Nothing goes "for later" without the user's yes.

## 3. Save

1. Write the body with the Write tool to the session scratchpad
   (`<scratchpad>/pr_body.md`). A shell heredoc can break backticks and
   code fences.
2. For an existing pull request, read the live description again right before
   the write. Keep every image and line the user added.
3. Create or update:

   ```bash
   gh pr create --base main --head "$(git branch --show-current)" \
     --title "<title>" --body-file <scratchpad>/pr_body.md
   gh pr edit <number> --title "<title>" --body-file <scratchpad>/pr_body.md
   ```

4. Check the result with `gh pr view <number>`: every table and code fence is
   intact and every image link is there.

## Push summary (the short version)

Before a push, finish-feature shows the user a short summary in chat. Use the
same facts, much shorter:

```markdown
**Branch `add-second-walker` → main** (3 commits)

- Level 1 has a second walker on the sand bridge, and the bridge is 2 tiles longer.
- The coin counter now counts the new coin (16 total).
- Checks passed · code review: 1 finding, fixed · playtest: 14 of 14 cases passed · 2 evidence images (shown below)
```
