# The Panda Lied · v1.0.0

[Get the builds](https://github.com/tudorbaranai/the-panda-lied/releases/latest). The source archives are for Godot. Players want the ZIP for their platform.

| Package | How to use it |
| --- | --- |
| Windows x86-64 | Extract the folder and open `The Panda Lied.exe`. Keep the matching PCK beside it. The executable is unsigned. |
| Linux x86-64 | Extract the folder and run `./The_Panda_Lied.x86_64` alongside its PCK. The executable bit is in the ZIP. |
| macOS Intel and Apple silicon | Extract and open `The Panda Lied.app`. The app is ad hoc signed. macOS can block downloads that lack [Apple notarization](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html). |
| Web | Serve the unpacked files over HTTP locally or HTTPS on a site. Use a keyboard and a WebGL 2 browser. |

The [mobile Web candidate](mobile_web.md) is separate from these v1.0.0 packages. For that candidate run only the import and Web export commands. Use a new output directory.

## Build with Godot 4.7.2

Install the standard [editor and matching export templates](https://godotengine.org/download/archive/4.7.2-stable/). Run the commands below from the repo root on macOS. The output goes outside the project so the next export cannot pack a previous build.

```sh
set -eu
app=games/test_game
out="$(mktemp -d)"
echo "$out"
mkdir "$out/windows" "$out/linux" "$out/mac" "$out/web"
godot --headless --path "$app" --import
godot --headless --path "$app" --export-release "Windows Desktop" "$out/windows/The Panda Lied.exe"
godot --headless --path "$app" --export-release Linux "$out/linux/The_Panda_Lied.x86_64"
godot --headless --path "$app" --export-release macOS "$out/mac/The Panda Lied.zip"
godot --headless --path "$app" --export-release Web "$out/web/index.html"
```

Keep each desktop app with its resources. Include [credits](../games/test_game/assets/release_credits.txt), the [code license](../LICENSE) and [Godot notices](https://godotengine.org/license/) in each archive. On macOS put the notices beside the signed app. For Web, zip the contents so `index.html` is at the root.

## Check a build

```sh
runner="$PWD/.claude/skills/playtest-qa/scripts/playtest.gd"
godot --headless --fixed-fps 60 --path games/test_game --script "$runner" -- --cases res://tests
godot --headless --fixed-fps 60 --path games/test_game --script "$runner" -- --cases res://tests/routes --timeout 600
```

Run these in sequence. They share the same test profile. The second command plays all ten maps twice, once by keyboard and once by simulated touch. Each route checks that Play starts fresh. Check the exported game too, including audio, a heart purchase, Quit and Continue. Compare SHA-256 hashes with the release manifest.

## Browser hosting

Test locally with `python3 -m http.server 8000 --bind 127.0.0.1 --directory "$out/web"`. Open http://127.0.0.1:8000 in a browser. Try Exit game → Play Again twice without refreshing, then check that Play or Continue opens the expected map.

- **itch.io** · Use the [HTML game upload](https://itch.io/docs/creators/html5), mark the Web ZIP as playable in the browser, and use click to play at 960 × 540 with fullscreen available. Offer the other three archives as downloads.
- **Personal site** · Serve WebAssembly as `application/wasm` and the PCK as `application/octet-stream`. Compress large files on the server. Keep a stable origin and check that browser storage works after a reload.
- **Rendering** · Web uses [Compatibility and one thread](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html). The desktop renderer stays unchanged. Check performance on target hardware before promising a frame rate.

The display name changed for v1. The old data folder stays in place so existing Mac profiles can still load. Continue starts at a level checkpoint. NPC conversations and the player's exact coordinates are session state.
