# Source

Copied unchanged from [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills),
folder `skills/godot/godot-export`, commit `523eb36dee00ab9c4c1d7a5eff1406e49ea5bc10` (vetted 2026-12-05).
Apache License 2.0: see `LICENSE` and `NOTICE` in this folder.

Notes for this workspace (not part of the original):
- Export presets go in `games/<game>/export_presets.cfg`; built files never go into git (rule 6) and are written outside the repo or to an ignored folder.
- Installing export templates downloads files: ask the user first.
- Web builds use the Compatibility renderer; check the game there before publishing.
- Skills it names as related but that are not installed here are only pointers; ignore them.
- Before handoff, run the [Web export checks](../playtest-qa/references/web_export.md) on the extracted candidate. A native playtest misses browser resizing, storage denial and audio continuing after lock.
- For a multi-platform release, align the project, preset versions and icon. Extract each final archive to check the platform icon, Linux executable bit, matching data pack and a short OS-specific README beside the launcher. A clean export alone misses installation problems.
- Android and iOS currently use the Web build. When a native package is approved, include a short guide for its actual distribution channel, install, first launch and touch controls. Verify it on hardware. Record browser emulation and native launches separately.

### Local export lessons · December 2026

- Test a clean exported ZIP from a local server. Press the fullscreen control from outside the game, then use an arrow and Enter without a second click. Keep the shortcut inside the frame so it can focus the canvas. Check browser Escape, Options, and Play Again against the actual fullscreen state. Preserve the host’s landscape setting and avoid a second overlay competing for focus.
- Where a Web music sample blocks first input, time registration and first playback separately. For The Panda Lied, prepare the level sample once under loading, fade the menu during the closing slide, start the song while covered and draw the map before releasing physics. Verify the first jump, repeated Continue, and audio after backgrounding. Record the startup and memory costs. The streaming experiment crackled, so retain the approved sample path unless another comparison is approved.
- Run the [Web checks](../playtest-qa/references/web_export.md) in both a foreground browser and the target embed. Distinguish frame pacing in active play from covered transitions and first-use renderer work. Keep timing probes in a separate project with isolated saves. Ship only a fresh export from the reviewed source.
