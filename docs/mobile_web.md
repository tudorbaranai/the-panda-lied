# The Panda Lied · Web v1.2.0

[Open the game on itch.io](https://infertud.itch.io/the-panda-lied) and turn your phone sideways. Fullscreen is optional. [Desktop downloads](release.md) use the keyboard.

## How to play

| Gesture | Result |
| --- | --- |
| Hold a direction on the left, then slide to the opposite arrow | Move, stop in the gap, then reverse. |
| Tap or hold the up arrow with the other thumb | Hop or take a full jump. Keep moving with the first thumb. |
| Tap **Talk** or **Shop** above Jump | Interact with the nearby character or market. Lifting after walking out of range cancels the request. |
| Tap a button, drag a slider or swipe through Achievements | Use the current menu. A second finger cannot confirm the same purchase. |
| Tap the four arrows on Home or Play Again | Enter or leave fullscreen on supported browsers. |
| Tap the top plank or turn the phone upright | Pause active play. Return to landscape and tap **Resume**. An open conversation or menu stays open. |
| Use a keyboard with no movement fingers held | Return to keyboard prompts. Touch again to use the planks. |

Controls use the game's four-nail theme. The gameplay planks are 68% opaque at rest and 93% while held. The part over the player fades so the character stays visible. Touch menus darken the item under your finger by 10%. Keyboard selection stays gold. The HUD moves inward when the browser reports a cutout inside the canvas. On phone browsers the game uses Godot's [Web platform flags](https://docs.godotengine.org/en/stable/tutorials/export/feature_tags.html) and can also switch on the first touch.

## Build and check

Use Godot 4.7.2 and matching templates. From the repository root, build just Web into an empty folder.

```sh
set -eu
app=games/test_game
out="$(mktemp -d)"
mkdir "$out/web"
godot --headless --path "$app" --import
runner="$PWD/.claude/skills/playtest-qa/scripts/playtest.gd"
godot --headless --fixed-fps 60 --path "$app" --script "$runner" -- --cases res://tests
godot --headless --fixed-fps 60 --path "$app" --script "$runner" -- --cases res://tests/routes --timeout 600
godot --headless --path "$app" --export-release Web "$out/web/index.html"
echo "$out/web"
python3 -m http.server 8000 --directory "$out/web" --bind 127.0.0.1
```

Open http://127.0.0.1:8000 on the same computer. Use the [release guide](release.md) for the notices and ZIP layout. For a phone use an approved private HTTPS host with WebGL 2 support on the device. The Web loader checks for a secure context even with threads off. A plain HTTP address on the local network does not meet that check.

## Staging the 1.2.0 page

The game ZIP controls the canvas. The host page controls its launch scene, gallery, overlay and browser tab. Save the previous ZIP, theme and embed settings before an approved upload.

1. In a private preview, allow fullscreen for the game frame. Disable the optional itch.io **Fullscreen Button** overlay so it cannot cover the bottom-right shortcut inside the game. Keep Mobile Friendly and landscape. From a different field on the page, click the arrows once, then use Down and Enter to open Options. Toggle fullscreen both ways. Check physical Escape separately. On touch, check the top-right button on Home and Play Again.
2. Apply [the mobile page rules](itch.css) in the project theme if the account has [custom CSS access](https://itch.io/docs/creators/css-guide). Keep the existing launch artwork. Shorten the three link labels to **Download**, **Trailer** and **Help** without changing their destinations. The phone instruction is the second paragraph in the editor and comes first on small screens. Keep the story and level summary before the first controls heading. Verify a two-column grid below that text and the existing desktop sidebar above 1000 px. Check the actual visitor view in addition to the offline fixture.
3. The standalone export uses [the desktop panda](../games/test_game/assets/panda.png). The current itch.io page generates its tab icon from the project cover, which it also uses for shares. Preview the [630 × 500 panda cover](images/panda_cover.png) at listing size and the centered 32 px crop before replacing it. Keep the launch background unchanged. Google Search selects [one icon per hostname](https://developers.google.com/search/docs/appearance/favicon-in-search).

## Before release

Record device, OS, browser, build hash, screen orientation and result. Test iPhone Safari and Android Chrome separately. Include an iPad with a keyboard if available. The engine route tests exercise the game logic. Device testing covers browser behavior and how the controls feel.

1. **Start and finish.** Launch from the embed by touch, check first audio, play all ten levels without a keyboard and return Home. Check water death, Game Over, Retry, Continue, both New Run choices and two Exit game → Play Again cycles.
2. **Check reach.** Slide and jump together, release in both orders, then touch with a third finger. Verify ledges, spikes and walkers remain readable behind Jump. Check the smallest menu rows and the space between Jump and Talk. Try each direction of rotation, system gestures and browser bars. Inspect the counters and cutout on both sides.
3. **Interrupt a purchase.** With one heart and 30 coins, background the game while touching Buy. No purchase should land. A fresh tap should leave two hearts and 15 coins. With 14 coins and two hearts, collect one, buy a heart and retry. The spent pickup must stay spent.
4. **Check storage.** Reach a flag and reopen the same embed. Record checkpoint, hearts, deaths, wallet and badges before and after. Repeat with restricted browser storage. Continue uses checkpoints. Unsaved positions, pickups and conversations can disappear when the browser discards the tab. Godot describes [storage limitations in frames](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html#using-cookies-for-data-persistence).
5. **Measure smoothness.** Compare a cold and warm start. Try a long run through the ferries, bats and saws. Look at frame times as well as average FPS. Investigate sustained dips below 50 FPS, a 95th percentile above 25 ms or repeated stalls over 100 ms. These are investigation thresholds. If only an in-app browser falls behind, repeat at the same size in a regular browser. Compare the same route with and without nearby enemies before changing the game.
6. **Protect the release.** Preserve the working Web ZIP and existing settings. Record any untested devices. Replace only the approved uploads for this game. [itch.io's Mobile Friendly setting](https://itch.io/docs/creators/html5#support-for-mobile-html5-games) changes phone launch behavior. Recheck the live embed with touch and keyboard. Restore the previous Web package and settings if input, purchases, progress or level completion regress.
