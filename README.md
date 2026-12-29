# The Panda Lied

https://github.com/user-attachments/assets/d093dfb1-bd6c-416d-8316-0f0493fb5095

<details>
<summary>More photos
  <a href="https://github.com/tudorbaranai/the-panda-lied/releases/tag/v1.2.1"><img align="right" alt="Release v1.2.1" src="https://img.shields.io/badge/Release-v1.2.1-blue"></a>
  <a href="https://github.com/tudorbaranai/the-panda-lied/actions/workflows/links.yml"><img align="right" alt="Links" src="https://github.com/tudorbaranai/the-panda-lied/actions/workflows/links.yml/badge.svg?branch=main"></a>
  <a href="https://github.com/tudorbaranai/the-panda-lied/actions/workflows/gameplay.yml"><img align="right" alt="Gameplay" src="https://github.com/tudorbaranai/the-panda-lied/actions/workflows/gameplay.yml/badge.svg?branch=main"></a>
</summary>

<table>
<tr><td width="33%"><a href="docs/images/home.png"><img width="100%" src="docs/images/home.png" alt="The Panda Lied at sunset"></a></td><td width="33%"><a href="docs/images/panda.png"><img width="100%" src="docs/images/panda.png" alt="A red panda waits in the branches"></a></td><td width="33%"><a href="docs/images/snowline.png"><img width="100%" src="docs/images/snowline.png" alt="Riding a giant bat over the ice"></a></td></tr>
<tr><td width="33%"><a href="docs/images/mushrooms.png"><img width="100%" src="docs/images/mushrooms.png" alt="Jumping toward a blue walker"></a></td><td width="33%"><a href="docs/images/waterfall.png"><img width="100%" src="docs/images/waterfall.png" alt="A coin above the waterfall"></a></td><td width="33%"><a href="docs/images/sugar.png"><img width="100%" src="docs/images/sugar.png" alt="Crossing the pastries in Sugar Stacks"></a></td></tr>
<tr><td width="33%"><a href="docs/images/guide.png"><img width="100%" src="docs/images/guide.png" alt="Grandpa wants to know who you are"></a></td><td width="33%"><a href="docs/images/advice.png"><img width="100%" src="docs/images/advice.png" alt="Five coins for a faster ferry"></a></td><td width="33%"><a href="docs/images/quay.png"><img width="100%" src="docs/images/quay.png" alt="Crossing Bluewater Quay on a ferry"></a></td></tr>
<tr><td width="33%"><a href="docs/images/copper.png"><img width="100%" src="docs/images/copper.png" alt="Running under a saw at Copper Works"></a></td><td width="33%"><a href="docs/images/harbour.png"><img width="100%" src="docs/images/harbour.png" alt="Jumping off a bat in Drift Harbour"></a></td><td width="33%"><a href="docs/images/last-light.png"><img width="100%" src="docs/images/last-light.png" alt="Suspended beams in Last Light"></a></td></tr>
<tr><td width="33%"><a href="docs/images/orchard.png"><img width="100%" src="docs/images/orchard.png" alt="The striped market awning"></a></td><td width="33%"><a href="docs/images/market.png"><img width="100%" src="docs/images/market.png" alt="Choosing a suit at the market"></a></td><td width="33%"><a href="docs/images/pause.png"><img width="100%" src="docs/images/pause.png" alt="Checking the wallet in Pause"></a></td></tr>
<tr><td width="33%"><a href="docs/images/missed-bat.png"><img width="100%" src="docs/images/missed-bat.png" alt="Missing the bat over the lake"></a></td><td width="33%"><a href="docs/images/harvest.png"><img width="100%" src="docs/images/harvest.png" alt="At the autumn flag"></a></td><td width="33%"><a href="docs/images/journal.png"><img width="100%" src="docs/images/journal.png" alt="The achievement journal"></a></td></tr>
</table>
</details>

## Getting started

A pixel art platformer about ten levels, a grumpy shopkeeper and a red panda who swears his cousin runs a faster ferry.

<a href="https://infertud.itch.io/the-panda-lied"><img src="docs/images/play-in-browser.svg" alt="Play in browser" align="absmiddle"></a> &nbsp; <br><br> **Download v1.2.1** · [Windows x64](https://github.com/tudorbaranai/the-panda-lied/releases/download/v1.2.1/the-panda-lied-v1.2.1-windows-x86_64.zip) · [macOS (Intel and Apple silicon)](https://github.com/tudorbaranai/the-panda-lied/releases/download/v1.2.1/the-panda-lied-v1.2.1-macos-universal.zip) · [Linux x64](https://github.com/tudorbaranai/the-panda-lied/releases/download/v1.2.1/the-panda-lied-v1.2.1-linux-x86_64.zip)

Extract the whole ZIP and keep the files together. [Launch help for Windows, macOS and Linux](docs/release.md).

<details>
<summary>Copy a prompt for your AI agent to download and launch the game</summary>

```text
Download and launch The Panda Lied on this computer.
Use the official release at https://github.com/tudorbaranai/the-panda-lied/releases/tag/v1.2.1

Detect my operating system and CPU. Choose the matching desktop ZIP
for Windows x64, Linux x64 or macOS (Intel or Apple silicon).
If there's no match, stop and tell me why.

Verify the ZIP against SHA256SUMS.txt from that release before opening it.
Extract everything into a new folder and keep the files together.
Launch The Panda Lied.exe on Windows, The Panda Lied.app on macOS
or ./The_Panda_Lied.x86_64 on Linux. Tell me where you saved the game.
If access or security settings block a step, stop and show me the message.
```

</details>

<details>
<summary>Controls</summary>

On [mobile Web](docs/mobile_web.md), turn your phone sideways. Hold a direction, tap Jump with your other thumb and tap the top plank to pause. Talk and Shop appear when you’re close enough.

| Action | Keys |
| --- | --- |
| Move | A / D or ← / → |
| Jump | Space, W or ↑ |
| Talk / Shop | N / E |
| Pause | Esc or Q |
| Navigate / Select / Back | WASD or arrows / Enter or Space / Esc |

</details>

<details>
<summary>Run from source</summary>

Open `games/test_game/project.godot` in [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) and press **F5**, or run this from the repo root.

```sh
godot --path games/test_game
```

</details>

**[Known limitations](docs/release.md)** · Windows is unsigned, macOS is ad hoc signed, and the browser version requires WebGL 2. Phones use landscape touch controls. For smoother play, open itch.io in a regular browser such as Chrome.

## Why I made it

I love platformers. I’m building this one with Claude Code and Codex to see how AI fits into my Godot workflow.

## License

Elthen drew the [red panda](https://elthen.itch.io/2d-pixel-art-red-panda-sprites) and [pigeon](https://elthen.itch.io/2d-pixel-art-pidgeon-sprites). Grandpa comes from Filimonov’s [Characters for TDS](https://filimonov.itch.io/characters-for-tds).

[MIT code license](LICENSE) · [Art, font and sound credits](games/test_game/assets/CREDITS.md)
