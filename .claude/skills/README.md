Skills for this workspace only, one folder per skill (`<skill-name>/SKILL.md`). Claude Code loads them when a session runs in this folder.

| Skill | What it does |
| --- | --- |
| `finish-feature` | When a feature is done: checks, hindsight, code review, playtest, evidence, description, then one question before push, pull request and merge |
| `playtest-qa` | Headless and MCP playtests plus [Web export checks](playtest-qa/references/web_export.md) for sizing, touch, audio, saves and real-device performance |
| `game-evidence` | Before/after screenshots with numbered red boxes around what changed, published to the `pr-evidence` branch |
| `change-summary` | The pull request title and description, and the short summary before a push |
| `level-making` | New or changed levels the way the user likes them: their preferences, rules and budgets per level, a builder template, level tests |

Installed from others, read and vetted first, kept unchanged (each has a `source.md`: where it came from, its license, and notes for this workspace that win over the skill):

| Skill | Use it for | From |
| --- | --- | --- |
| `godot-audio` | Sound players, buses, volume, looping music | gamedev-skills (Apache-2.0) |
| `sfx-generator` | Placeholder 8-bit sound effects as WAV files | haxqer/godot-skill (MIT; `SKILL.md` written here) |
| `godot-2d-movement` | CharacterBody2D movement: run, jump, slopes, one-way platforms | gamedev-skills (Apache-2.0) |
| `platformer` | Jump feel and platformer design: coyote time, buffering, wall jumps, checkpoints | gamedev-skills (Apache-2.0) |
| `level-design` | Laying out a level: measured jump metrics, pacing (rest before each spike), teach-then-test, reachability | gamedev-skills (Apache-2.0) |
| `godot-ui-control` | Menus and HUDs: anchors, containers, themes, focus, gamepad | gamedev-skills (Apache-2.0) |
| `godot-animation` | AnimationPlayer, AnimationTree, AnimatedSprite2D, tweens | gamedev-skills (Apache-2.0) |
| `godot-resources` | Data as `.tres` Resources: shop items, skill-tree nodes, enemy stats | gamedev-skills (Apache-2.0) |
| `save-load` | Saving game progress (coins, unlocks) with ConfigFile, JSON or Resources | GodotPrompter (MIT) |
| `dialogue-system` | Short branching dialogue without an addon | GodotPrompter (MIT) |
| `particles-vfx` | Particle effects: dust, sparkles, explosions, trails | GodotPrompter (MIT) |
| `godot-export` | Export presets and builds for desktop and web | gamedev-skills (Apache-2.0) |
| `itch-publish` | Uploading builds to itch.io with butler (only with the user's yes) | gamedev-skills (Apache-2.0) |

A backup copy lives in the user's `my-claude-skills` repo under `godot-games/`. Edit the skills here, then copy them over.

Read a downloaded skill fully before adding it.
