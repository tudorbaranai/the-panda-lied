# Web export checks for a Godot platformer

Run these checks against the actual candidate ZIP before handing it to a player. Keep findings separate from game changes. Ask before changing gameplay, deploying or sharing a build outside the approved audience.

## Build and isolate

- Identify the source tree, revision, dirty files, Godot version and matching templates. Use the approved Web preset. For The Panda Lied use single-threaded Compatibility. Keep changes within the approved release targets.
- Export to an empty directory outside the repo. Check the ZIP has `index.html` at its root, all referenced files with exact case, required licences and no test hooks, credentials or save files. Record its hash. Test the extracted ZIP over HTTP on loopback or approved private HTTPS.
- Use isolated browser profiles. Keep private links, pairing codes and traces out of Git. Record browser version, CSS viewport, backing pixels, pixel ratio, game view, safe insets and fullscreen owner. Label each result as engine, browser emulation, physical device or live embed.

## Automate the regression

Run the game's engine tests first. Then run [web_export_check.cjs](../scripts/web_export_check.cjs) from the workspace root with a trusted, unpacked build. Use a separate QA installation of Node, Chrome, Playwright and pngjs. Tested with Playwright 1.66.1 and pngjs 7.0.0. The script starts a short-lived loopback server and launches fresh browser contexts. It has no install or upload step.

```sh
NODE_PATH="$QA_DIR/node_modules" node .claude/skills/playtest-qa/scripts/web_export_check.cjs "$WEB_DIR" --panda
NODE_PATH="$QA_DIR/node_modules" node .claude/skills/playtest-qa/scripts/itch_layout_check.cjs
```

Set `QA_DIR` to the external test installation and `WEB_DIR` to the extracted Web directory. Require exit status zero. Remove `--panda` for another game with a bright edge-to-edge title and a standard Godot canvas. Adapt the edge samples for intentional dark art. The base check samples the four title edges and compares backing size with CSS size × device pixel ratio. The Panda profile adds a first-map heart loss and tab reopen, plus three visible thumb glyphs through a height change. The R5 checks sample the painted planks during touch, keyboard navigation and cancellation. Check both the focus state and the pixels, since hidden focus can still paint gold. Enter and leave fullscreen from Home and Play Again. Press just outside Run and Jump simultaneously with simulated insets to catch targets that shrink with a camera cutout. The color samples assume the approved wooden theme and default camera. Review the saved-heart route and UI sample positions if the scene or theme changes. A failure needs visual inspection.

The Panda check compares the exported icon with the desktop source and looks for the player, panda and Grandpa on the painted title. When there is room, it also checks the west snow cap and east lantern, both snow lodges or the lower snowy ledge. Check the original center against a capture at the same size whenever extending title art. It checks the rendered camera after Home, including portrait desktop and 32:9. It starts with focus outside a cross-origin game frame and uses a single click followed by keyboard input. Calling focus on the canvas from a test would hide the original bug. The Web Audio probe checks that the level song was prepared during loading and starts by the first visible controls. Godot can copy a prepared sample again at playback. Compare the start with captured transition frames and check the first jump. Time a fresh load and a repeat entry separately. Listen for dropouts on real hardware. A browser loop flag alone is inconclusive because Godot can restart the source itself.

[The storefront check](../scripts/itch_layout_check.cjs) uses a small offline copy of the expected page structure with Chrome and Playwright WebKit. It checks the game frame, gallery order, desktop breakpoint and fullscreen behavior. Compare the host markup and creator CSS access before any approved page update.

Keep one known failing reference when fixing a bug. For example, The Panda Lied R2 left a 90 px strip in a 900 × 506 desktop frame. R3 cleared that check. Exercise 843 × 390 → 843 × 321 → 843 × 390 at pixel ratio 2.625 without reloading. These are stress cases, not a measured Redmi specification.

## Review on screen

1. **Fit.** Preserve nearest filtering. Keep native integer scaling. Web frames can fall between whole multiples, so check the approved fractional Web fit. The Panda Lied uses a 480 × 270 base, a full title background and a maximum 720 × 405 gameplay view. At extreme ratios look for deliberate symmetric margins beyond the authored world. Check the title, HUD, fog, foreground and last reachable tile at both camera edges. Never stretch sprites or expose out-of-bounds terrain to fill space.
2. **Controls.** Apply canvas bounds, margins and safe insets in the same coordinate system to artwork and touch targets. Move browser bars, rotate, resize, enter and exit fullscreen. Play with two thumbs, slide between directions, cancel one contact, release in both orders and interrupt an active jump. Verify the controls stay reachable and all held actions release. Repeat with a tablet, a small phone, a cutout and a keyboard.
3. **Fullscreen and audio.** Test standalone and embedded. Check actual fullscreen state after a request, browser exit or rejection. Exercise host-owned fullscreen separately. Start audio by gesture, switch apps, lock, return and resume. Expect silence while hidden, the correct pause backdrop and no stuck movement or doubled audio. Check Exit game → Play Again.
4. **Save.** Lose a heart, return Home, continue and check the same death count. Check that Start over clears it. Cross a flag and record deaths, wallet and hearts before collecting anything else. Close the tab and reopen the same origin and profile. Compare the next level, hearts and wallet. Verify one setting, an earned badge and an owned suit when available. Run again in a disposable storage-denied profile. Check for an honest warning, no crash and no destructive overwrite of a prior save. Report silent loss even when the game runs. A persistence flag alone cannot establish that a write survived. The preview and itch.io are separate storage contexts.
5. **Performance.** Time first playable input separately from gameplay. Compare three runs of the same busy segment on a phone, then repeat after 10–15 minutes. Record refresh mode, frame times, long stalls, missed inputs, heat and audio. Disable remote screencast during measurement. Desktop emulation cannot establish actual phone performance.
6. **Release.** Before an authorized update, save a checkpoint on the existing itch.io page using a test profile and retain the prior Web ZIP. Verify the exact project and browser upload. After an approved replacement, test that checkpoint in the same embed, a fresh visit, fullscreen return and a complete touch route. If a prior save disappears, stop and investigate the origin, storage policy and save schema. Keep the prior archive available for rollback.

For each failure keep steps, expected and actual results, a redacted screenshot or trace, and a repeatable case. List untested devices explicitly. A browser screenshot proves layout, while a two-contact run tests control behavior.

## Investigating an FPS report

- Use the same route at normal speed in a rendered release build. Log wall time between frames, stage, distance to the nearest live enemy, input, pickups, stomps, damage and transition state. Record resolution, renderer, focus and power limits. A fixed-step headless pass can check rules. Measure display smoothness in real time.
- Repeat near and far segments within each run. For walkers, use four tiles or less versus eight or more. Repeat the path with walkers removed in an isolated control, keeping matched positions, jumps and camera movement. Time a stomp and the following quarter second separately because the intentional camera shake can look like a missed frame.
- Report sample counts, average rate, p95 and worst frame times. Separate cold start, retries and scene slides. Repeat any suspicious run with the actual shipping ZIP and compare a visible browser with the original host. Never infer a physical phone result from a desktop viewport or a background browser.

## References

- [Godot scaling](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) and [Web persistence](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html#using-cookies-for-data-persistence)
- [Chrome Android debugging](https://developer.chrome.com/docs/devtools/remote-debugging/) and [frame analysis](https://developer.chrome.com/docs/devtools/performance/reference)
- [itch.io HTML5 uploads and mobile embedding](https://itch.io/docs/creators/html5) and [butler channels](https://itch.io/docs/butler/pushing.html)
