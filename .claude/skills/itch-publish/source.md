# Source

Copied unchanged from [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
folder `skills/workflows/itch-publish`, commit `523eb36dee00ab9c4c1d7a5eff1406e49ea5bc10` (vetted 2026-12-05).
Apache License 2.0: see `LICENSE` and `NOTICE` in this folder.

Notes for this workspace (not part of the original):
- `butler push` publishes to the user's public page: never run it (or a real `butler push` in CI) without the user's yes in chat. `--dry-run` and `butler validate` are fine.
- Installing butler downloads an executable: ask first. `butler login` is the user's to run.
- Never read, print or copy `butler_creds` or `BUTLER_API_KEY`.
- Export with `godot-export` first.
- Skills it names as related but that are not installed here are only pointers; ignore them.
- Follow the [Web export checks](../playtest-qa/references/web_export.md) before and after an approved Web replacement. Record a save in the old embed, retain a rollback ZIP and compare the same profile on the updated page. Keep desktop uploads separate.
