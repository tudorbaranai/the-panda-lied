Skills for this workspace only, one folder per skill (`<skill-name>/SKILL.md`). Claude Code loads them when a session runs in this folder.

| Skill | What it does |
| --- | --- |
| `finish-feature` | When a feature is done: checks, hindsight, code review, playtest, evidence, description, then one question before push, pull request and merge |
| `playtest-qa` | Plays a change like a player and a QA tester (headless runner + MCP), returns a pass/fail table |
| `game-evidence` | Before/after screenshots with numbered red boxes around what changed, published to the `pr-evidence` branch |
| `change-summary` | The pull request title and description, and the short summary before a push |

A backup copy lives in the user's `my-claude-skills` repo under `godot-games/`. Edit the skills here, then copy them over.

Read a downloaded skill fully before adding it.
