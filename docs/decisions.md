# Decisions

Choices we made and options we turned down, so nobody reopens them without a new reason. Newest first. One short entry each: what, why, and what we rejected.

## 2026-12-05: Feature branches and pull requests

- **Decision:** each feature gets its own branch and a pull request, merged into main with a merge commit (`gh pr merge --merge`) after the user's OK. Docs, comments and typos may go straight to main. The `finish-feature` skill runs the checks, the playtest and the screenshots before every merge.
- **Why:** each feature gets a page on GitHub that shows what changed, why, what was checked, and before/after screenshots. The repo is also a record of building a game with Claude.
- **Rejected:** committing everything straight to main (no record per feature); squash merges (they hide the checkpoint commits).

## 2026-12-05: Evidence screenshots on a separate branch

- **Decision:** before/after screenshots go to the `pr-evidence` branch, one folder per feature, and the pull request links to them. They never go on main.
- **Why:** main stays free of generated files, and the screenshots still show how the game looked after every feature.
- **Rejected:** dragging images into the pull request by hand (Claude cannot do it); committing them to `docs/images/` (that folder is only for the README screenshots).

## 2026-12-05: Workspace skills stay in this project

- **Decision:** `finish-feature`, `playtest-qa`, `game-evidence` and `change-summary` live in `.claude/skills/`, so only sessions in this workspace load them. The user's `my-claude-skills` repo keeps a backup under `godot-games/`, outside the folders that Claude Code loads globally.
- **Why:** they only make sense for Godot work in this workspace.
- **Rejected:** installing them globally in `~/.claude/skills/`; installing a whole community skill pack as a plugin (GodotPrompter's start-up hook pushes its skills into every Godot task).
