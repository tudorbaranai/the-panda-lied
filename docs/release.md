# The Panda Lied · v1.2.0

[Get the builds](https://github.com/tudorbaranai/the-panda-lied/releases/latest). Download the ZIP for your platform and extract the whole folder. Each desktop archive includes a short `README.txt`. The source archives are for Godot.

| Package | How to use it |
| --- | --- |
| Windows x86-64 | Extract the folder and open `The Panda Lied.exe`. Keep the matching PCK beside it. This build is unsigned. [Windows guide](launch/windows.txt) |
| Linux x86-64 | Extract the folder and run `./The_Panda_Lied.x86_64` alongside its PCK. If the file manager lost the executable permission, run `chmod u+x The_Panda_Lied.x86_64` in the extracted folder. [Linux guide](launch/linux.txt) |
| macOS Intel and Apple silicon | Extract and open `The Panda Lied.app`. This app is ad hoc signed. For an unverified developer warning, follow the [Mac guide](launch/mac.txt) and [Apple’s instructions](https://support.apple.com/en-us/102445) only if you trust the download. |
| Web | Open [itch.io](https://infertud.itch.io/the-panda-lied) in a WebGL 2 browser. Play with a keyboard or use [touch in landscape](mobile_web.md). |

Android and iPhone play in the browser. The Web ZIP is for hosting. To check a desktop download, match its SHA-256 digest against the release’s `SHA256SUMS.txt`.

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

Use a fresh directory per platform. Copy the matching [Windows](launch/windows.txt), [Linux](launch/linux.txt) or [Mac](launch/mac.txt) guide to the archive root as `README.txt`. Unpack the Mac ZIP first. Keep each desktop app with its resources. Include [credits](../games/test_game/assets/release_credits.txt), the [code license](../LICENSE) and [Godot notices](https://godotengine.org/license/) in each archive. On macOS put the notices beside the signed app. For Web, zip the contents so `index.html` is at the root.

Use the file names `the-panda-lied-v<version>-<target>.zip` with `windows-x86_64`, `linux-x86_64`, `macos-universal` and `web`. Keep the Linux executable permission and include `assets/panda.png` as `The Panda Lied.png` for desktop launchers. Create the manifest with `shasum -a 256 *.zip > SHA256SUMS.txt` in the folder containing only these four ZIPs.

## Check a build

```sh
runner="$PWD/.claude/skills/playtest-qa/scripts/playtest.gd"
godot --headless --fixed-fps 60 --path games/test_game --script "$runner" -- --cases res://tests
godot --headless --fixed-fps 60 --path games/test_game --script "$runner" -- --cases res://tests/routes --timeout 600
```

Run these in sequence. They share the same test profile. The second command plays all ten maps twice, once by keyboard and once by simulated touch. Each route checks that Play starts fresh. Check the exported game too, including audio, a heart purchase, Quit and Continue. Compare SHA-256 hashes with the release manifest. Check the extracted Windows icon and Mac bundle icon, verify the signature with `codesign --verify --deep --strict "The Panda Lied.app"`, then run the [browser checks](../.claude/skills/playtest-qa/references/web_export.md).

## Browser hosting

Test locally with `python3 -m http.server 8000 --bind 127.0.0.1 --directory "$out/web"`. Open http://127.0.0.1:8000 in a browser. Try Exit game → Play Again twice without refreshing, then check that Play or Continue opens the expected map.

- **itch.io** · Use the [HTML game upload](https://itch.io/docs/creators/html5), mark the Web ZIP as playable in the browser, and use click to play at 960 × 540 with fullscreen permission. For 1.2.0, follow the [embed, gallery and cover checks](mobile_web.md#staging-the-120-page). Enable Mobile Friendly and landscape. Keep the desktop download links in sync with GitHub.
- **Personal site** · Serve WebAssembly as `application/wasm` and the PCK as `application/octet-stream`. Compress large files on the server. Keep a stable origin and check that browser storage works after a reload.
- **Rendering** · Web uses [Compatibility and one thread](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html). The desktop renderer stays unchanged. Check performance on target hardware before promising a frame rate.

The display name changed for v1. The old data folder stays in place so existing Mac profiles can still load. Continue starts at a level checkpoint. NPC conversations and the player's exact coordinates are session state.
