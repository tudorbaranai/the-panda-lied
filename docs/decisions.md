# Decisions

Choices we made and options we turned down, so nobody reopens them without a new reason. Newest first. One short entry each: what, why, and what we rejected.

## 2026-12-29 · Beacon Bay low crossing

Tudor chose E for the title screen. At two-thirds of their previous size the characters leave more room for the bay. Two coins at 150% follow a lower jump toward the lighthouse. The menu layout and surrounding scenery stay fixed.

## 2026-12-29 · Check the browser before changing walkers

A local in-app browser ran at about 22 FPS with or without blue walkers. Regular Chrome at the same canvas size held 60. The ten-level Chrome route averaged 59.9 FPS, including 60 within four tiles of a walker. Keep the approved artwork and enemy behavior. Recommend opening itch.io in a regular browser. Measure the actual device before generalizing these results.

## 2026-12-29 · Beacon Bay

Tudor chose the winter harbor for Home. Keep the approved composition centered and extend the same scenery as the window grows. Use the actual Level 9 trees and lighthouse, with the Level 6 lodge on the outer shores. Check the original tile ends and the contact pixels under plants and perched birds before applying blur. The menu controls stay separate and sharp.

## 2026-12-28 · Prepare Web music before Play

Tudor chose the original sample playback after hearing intermittent crackling in the streaming preview. Preparing the four-minute track on the first jump blocked input. Registration now happens once during loading. Godot still copies the sample on playback, so fade the menu during the closing slide and start level music while the map is covered. Accept extra startup time and memory, then measure the first jump and check the sound on real devices. This replaces the earlier streaming decision.

## 2026-12-28 · Scenery beyond Last Light

Tudor wants the approved center to stay exactly where it is. Reveal a maple and firs first, then a mill and crane as the window widens. Taller views reveal stars and the riverbank. Keep the four extensions in one atlas at the original pixel scale so the game needs no extra scene nodes. Check landmarks at phone, ultrawide and tablet sizes. A plain strip of matching sky and soil passed the old edge check.

## 2026-12-28 · The full painting and a bounded camera

Fit all of Last Light proportionally. Extend the sky, hills and soil at the edges on screens with a different shape. The old native crop could hide Grandpa when a wider window selected a larger pixel scale. Check the exported painting as well as the editor view. A solid color can pass a test that only looks for black borders.

During play, keep the visible area within 720 × 405. A larger area can show unfinished terrain. Native gameplay keeps whole pixel steps where they fit. In extreme shapes we accept centered margins. This updates the December 5 sizing rule.

## 2026-12-28 · Web controls, music and the itch.io page

Let the game own the desktop fullscreen button. Focus the canvas in the click that requests fullscreen so the next key works. Focusing on resize took arrows away from other controls on the host page. Keep the existing touch shortcut.

Godot built a sample of the entire 248-second level track after the menu fade. That blocked the first jump. Stream music on Web and keep short effects as samples. Cover map setup with the existing slide until the level has drawn a frame. Check for audio dropouts on older phones.

Tudor chose two columns of screenshots after the introduction, before controls, downloads and comments. Keep the larger launch scene separate from the panda icon. The itch.io theme and game ZIP are separate release steps.

## 2026-12-28 · Count lives lost in one run

Tudor chose one death count for the whole run. Save it alongside hearts. Keep it through Retry, Home, Continue, new levels, relaunch and buying a heart. Show the final count on Game Over and start the next run at zero. Confirmed New Run and victory also reset it. A static counter used to forget deaths on Play and carry them across Start over. Older saves can recover only the number of missing hearts.

## 2026-12-28 · Feet at the tile edge

A grounded player on Orchard Gate could draw a pixel above a ledge when the camera scrolled. Align the sprite within the physics safety margin on stationary ground. Keep the collision body and jump trajectory intact. Test the camera between pixels, including both ledges from the phone report.

## 2026-12-28 · Mobile controls and playtest scope

Keep both movement planks at their windowed proportions. Subtracting the camera inset from both widths made fullscreen controls thinner. Shift the pair as a unit and fade only where it covers the player. Extend the movement and Jump targets to catch slips below and beside the wood. Leave a narrow neutral strip for reversals. Talk and Shop share Jump’s horizontal edges and the same outlined lettering as the arrows.

Reserve gold selection for keyboard navigation. Direct taps darken the pressed menu item by 10% and leave no selection behind. Confirm this in the rendered Web build, since hidden focus alone still painted gold. Keep the brown fullscreen shortcut on Home and Play Again, with arrow direction reflecting browser state.

Keep the one-session game free of a storage warning for now. Restricted storage can discard changes after the tab closes. Keep testing it with disposable profiles.

## 2026-12-24 · Two thumbs on mobile Web

Tudor chose A with translucent wooden planks. Keep left and right separate so a thumb can slide to reverse. Jump stays in place when Talk or Shop appears. Keep the keyboard, campaign and wallet rules. Mobile Web gets its own release check on real phones before changing the public game. Native downloads stay on v1.0.0.

## 2026-12-24 · Exit in a browser

Stopping Godot on itch.io leaves the last frame on screen. Keep a visible **Exit game** action on Web so players can end a session without closing the tab. It stops audio, clears temporary run state and shows **Play Again** over the title art. Play Again returns to the menu with the saved checkpoint and wallet intact. Desktop Quit still closes the game.

## 2026-12-22 · Spend pickups immediately

Tudor chose Option B after returning to the market with 14 saved coins and a fresh pickup that could not buy a 15-coin heart. Pause, shops and NPCs now count every available coin. Pay from savings first, then use pickups in collection order. Spent coins stay collected on this map and count toward both collection badges. Only unspent pickups return after a retry, a lost heart or quitting. This prevents free purchases while keeping the full map achievable.

Remaining hearts survive relaunch, including before the first flag. A new run, Game Over or victory restores three. Keep the Home label simply **Continue**.

## 2026-12-22 · Home and Pause

Use the original 20 px wooden buttons with 7 px gaps on Home. They leave more room below the title and keep the same spacing when Continue and New Run replace Play.

Reuse the game's scenes and artwork in previews. Rebuilding Pause introduced extra nails and unfamiliar icons. Tudor chose Pause A with one column of centered icons, a wallet and a numeric Distance percentage. Drop the yellow bar and keep local pickups in the HUD. Decide where the level name belongs later.

Last Light uses the stronger blur across the scenery and cast, with hooded Grandpa beside the right tree. Leave the valley open under the jump by removing the giant bat from the artwork. The menu stays sharp. Use C, Toward the Landing. Two coins lead down to the right bank and the trail shares the player’s blur. The same journal scene opens from Home and Pause so inspecting a badge never requires leaving the level.

## 2026-12-22 · Market replies

Keep the item selectable and show the exact shortfall without charging the player. Save these lines for implementation after approval.

| Situation | Reply |
| --- | --- |
| Extra life | Even the panda has better credit. |
| Suit | That buys you one sleeve. |
| Empty wallet | Are we just sightseeing today? |
| One coin short | So close. Still broke. |
| Repeat attempt | Checking again won't make you richer. |

## 2026-12-22 · Voluntary New Run

Tudor chose to clear the wallet after an explicit warning when abandoning an unfinished campaign. This prevents repeat banking through early restarts. Suits and earned badges stay. Finishing the campaign still preserves surplus. New Run appears with a saved checkpoint. Cancel has initial focus and leaves the profile untouched.

## 2026-12-22 · Approval before game changes

Tudor chooses which proposals become playable changes. Keep research, mockups and bug reproduction separate until he asks for a change or approves it. For this review, he approved the Options focus fix and its tests. The [game flow review](game_flow_review.md) records the remaining ideas for discussion.

## Interaction prompts and journal type

Grandpa, Red Panda and the market share the bottom HUD prompt so players can look in one place for the next action. The awning and arrow mark the shop from afar. This replaces the floating N and E keys.

Use the Options title style on the journal plank. Drawing BoldPixels at 28 px with a thin button outline left gaps around letters. The shared 32 px title keeps the pixel edges even.

## Journal navigation and The Italian Job

Achievement rows are for reading. A stray Enter used to close the journal and lose the reader’s place. Esc goes back from anywhere on this page. Tab jumps to Back and the button handles Enter or Space. Use the same four-nail wood as the menu for the header, scroll track and Grandpa’s N.

The Italian Job used to remember different fully collected maps across attempts. Missing only level 2 could make a later level 2 finish count as a complete campaign. Count each map once per run at the flag. Keep the credit through a lost heart or retry. Clear unfinished credit on game over, the final flag or closing the process. Preserve earned badges and the separate single-map award.

## Keyboard focus and readable conversations

A stationary pointer could change the selected action while someone was using the keys. Hide it without locking it to the game. Keep wheel and two-finger scrolling in the journal. Use the same wooden buttons and gold focus as Options. Q and Esc go back one layer in ordinary menus. The journal uses the more specific rule above.

The enlarged blink made Grandpa’s face jump against the hoodie. Keep the two open-eyed idle poses in the world and the portrait. The common speech row takes its gray ink from the theme, so player and NPC lines match. Give Grandpa one small N near his head.

A player who comes up short should get a joke without losing a dialogue choice. Keep the price and shortfall visible and write the response on the actor. Only a successful payment changes the wallet or triggers a deal.

## Achievement timing and campaign length

A payment can unlock several badges during the same exchange. Show them together for three seconds, using compact notices around active panels to protect the text. An unlock belongs to its scene. Carry the earned ID across the flag and discard unfinished notices. New maps or suits may raise a goal for new players. Previously earned badges stay earned.

Use the consecutive numbered scenes to find the finale. This keeps the finish text, checkpoint reset, final-flag awards and complete-map count together. The Collector follows the rest of the catalog, excluding itself. See the [interface review](ui_review.md) for the next design pass.

## Field Journal and the wallet

Use the striped awning with a single E at the counter. Keep the player portrait on the right, facing the speaker. Earned badges and player suits survive every run. Only a flag deposits pickups. A retry or quit drops unfinished pickups. Losing the last heart empties the wallet, while the last flag carries the surplus into level 1.

## 2026-12-19 · The Panda Lied

Use The Panda Lied on the trailer and README. Keep the author's chosen character art. The first deal earns trust with a real trail of stars. Later offers sell a faster ferry, help with a card debt and a swimming lesson. A player can decline each deal and still finish the game. The first heart lost after purchase ends the star trail. A new run resets the encounters.

Grandpa takes ten coins for clothes in level 6 or 9. His outfit, the dance, panda deals, hearts and used replies last for the current run. Clear them on game over, the final flag or closing the game. A relaunch resumes the saved stage with a fresh set of hearts. In level 7 the player can ask about the card game and still pay, walk away or steal the panda’s dance. The dance settles that encounter for free.

The last playtest found a third shovel, an open fence, a water seam and a climb past the pipe tops. Check whole families of tiles across the campaign and test vertical detours as well as the route to the flag. The camera stops inside the painted sky. The bat's artwork keeps the same deck height in both poses.

## 2026-12-18 · Studio and trail review

The author extended the review to all ten maps. Preserve the hand-painted scenes and work in place. Fit terrain to the entire shop footprint in both the studio and the game. Compare the foreground silhouette against the walkable edge. After reviewing the screenshots, the author chose opaque one-way platforms for every freestanding cloud and cake top. Snow resting on a tree or structure stays decorative. Keep multi-tile props together and check both terrain edges after painting the foreground.

Grandpa replaces the temporary fish. The red panda offers tall tales. Pigeons are scenery. The ferry and the large bat share dock motion, with independent artwork, collision scenes and animation controls. The narrower drill now has tests for a direct hit and a near miss.

## 2026-12-18 · The orchard and quay are reference maps

The initial pass kept Levels 4 and 5 intact. Apply new spacing, visibility and support rules to Levels 6–10. Keep Pip as the temporary guide and the current shop huts for the author to refine. Add a regression test when a repeatable problem appears in play.

## 2026-12-18 · A short README

The author approved the linked 30-second trailer above the gallery. Keep the playing instructions short and show the game through actual screenshots. Red-boxed review images belong on `pr-evidence`.

## 2026-12-05: Levels are built for the biggest view

- **Decision:** the game view grows with the screen up to 720x405 (1.5x the base), and every level must look complete at that size anywhere the camera can go. A test checks each level.
- **Why:** the user wants players on bigger screens to see a finished level, never undrawn space, without redesigning for every screen.
- **Rejected:** letting the view grow without limit (a small window at 1x or a 32:9 screen would show far more than any level is built for); a fixed 480x270 view with black bars.

## 2026-12-05: Fullscreen fills any screen, with no black bars

- **Decision:** the game view grows to fill the window at the largest whole pixel scale (`PixelScreen`), so there are no black bars in fullscreen or in a window, on any screen size. Pixels stay sharp and even; bigger screens show a little more of the level.
- **Why:** the user saw black bars in fullscreen and wants the game to adapt to other screens (Windows laptops, other monitors).
- **Rejected:** keeping the bars (integer scale on a fixed 480x270); fractional scaling (fills the screen but makes pixels uneven); Godot's `expand` aspect on its own (with integer scaling it still leaves borders); snapping 2D transforms to pixels (measured: more back-and-forth jitter).

## 2026-12-05: Distance shows where the player is now

- **Decision:** the distance stat and bar show the player's current position between the start and the flag (100% once the flag is reached), so walking back lowers it. The death screen shows where you died.
- **Rejected:** the furthest point reached (the user found it confusing that it stayed at 95% after walking back).

## 2026-12-05: Only the focused button is gold

The later keyboard focus decision supersedes mouse hover.

- **Decision:** the mouse moves the focus, and a hovered button that is not focused looks like any other wood button.
- **Why:** with the mouse resting on one button and the arrow keys moving the focus, two buttons were gold and the hovered one's text looked garbled.
- **Rejected:** hiding the mouse while the arrow keys are used; separate hover and focus colours.

## 2026-12-05: Options menu and a single-panel pause menu

- **Decision:** the pause menu is one panel, the death screen's twin (title, stats block, buttons). Options is one plain list in one tab: Fullscreen, Volume, Music, Effects, Screen shake, Back, Reset to defaults; settings are saved. Back returns to the menu that opened Options. Stomping an enemy shakes the screen (to be tuned after the user's playtest).
- **Why:** the user wants the pause menu and the death screen to look alike, and picked the cleanest Options layout.
- **Rejected:** the two-panel pause menu (built first, replaced); a compact pause layout with a 2x2 button grid; grouped or two-column Options layouts; tabs for now. A Controls page (list of keys) is wanted later, not now.

## 2026-12-05: Saved regression tests in every game

- **Decision:** each game keeps its tests in `games/<game>/tests/*_cases.gd`, run by the playtest-qa runner. Every feature adds cases for what it must do, and the whole suite must pass before a merge.
- **Why:** the user wants to know at once when a later change breaks something that used to work.
- **Rejected:** keeping cases only in the session scratchpad (they were lost after each session).

## 2026-12-05: BoldPixels as the game font

- **Decision:** BoldPixels (YukiPixels, CC BY-SA 4.0) is the font for every menu and the HUD, at 16 px text and 32 px titles (its 16 px pixel grid), with smoothing off.
- **Why:** the user found and liked it; it is sharp at full screen and fits the panels.
- **Rejected:** Jersey 10, VT323 and Micro 5 (mockups); Press Start 2P, Silkscreen and Pixelify Sans (earlier options); Godot's default font (blurry when scaled).

## 2026-12-05: Pause menu with two panels, one look for every menu

- **Decision:** Esc opens a two-panel pause menu: Continue / Retry / Options / Main menu on the left, the level name and its stats on the right. Every menu uses one shared theme (`assets/themes/ui_theme.tres`) and one stats block (`scenes/ui/level_stats.tscn`), so the death screen got the same distance bar and time.
- **Why:** the user liked the two-panel mockup best and wants the menus consistent.
- **Rejected:** a single-column pause panel and a slim top bar (the other two mockups); menus built from textured tiles (the user will look for a texture later); the font options shown so far (the user is picking a font).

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

## 2026-12-06: Placeholder sound effects for now

- **Decision:** 8 generated 8-bit sounds (jump, coin, stomp, death, flag, menu move / press / back), one player each in `scenes/audio/sound_effects.tscn` on the Effects bus. Menus blip when the focus moves but not when they open.
- **Why:** the game needed sound to judge feel and to make the volume sliders do something; the user accepts these for now but doesn't fully like them and will replace them later.
- **Rejected:** waiting for a final sound pack before wiring anything.

## 2026-12-06: Installed skills stay in this project

- **Decision:** the 10 vetted third-party skills (movement, platformer, UI, animation, resources, save-load, dialogue, particles, export, itch.io) live only in `.claude/skills/`, each with a `source.md`. One goes into the `my-claude-skills` backup only when the user says it has proved useful.
- **Why:** the user wants their own skills repo to hold only skills that earned their place.
- **Rejected:** copying every installed skill to the backup straight away (done once by mistake and undone); game-ui-ux (Unity/Roblox, 1920x1080), godot-shaders (its texture advice blurs pixel art), godot-gdscript (repeats our conventions), godot-tilemap (regenerates the TileSet; we edit in place), dialogue-systems (needs Ink or Yarn), tween-animation (godot-animation covers it), responsive-ui (fights our stretch setup), hud-system (needs other skills, fonts too big), ability-system (a parse bug), inventory-system (maybe later, for the zombie shooter).

## 2026-12-09: Winter main menu

- **Decision:** the game opens on a main menu: a still winter scene (snow ground, a pond, snowmen, pines, coins, a "!" block, the alien and a walker) made only for the menu, under an even soft blur, with the title and Play / Options / Quit in a column on the left and "Made by Infertud" in the bottom-right corner. Quit closes the game; Main menu on the pause menu and the death screen comes back here. Play resets the deaths count.
- **Why:** the user picked the left column and title of mockup B, the even blur of mockup A, and the Winter background from the three backgrounds after that; level 1 stays unchanged.
- **Rejected:** a centred paper panel (A) and a pixel-mosaic background (C); level 1 as the menu background; the Meadow and Two seasons backgrounds. The tile sheet has no ice block, so the pond uses the water tiles.

## 2026-12-10: Music per level, and CC0 sounds from one pack

- **Decision:** every level has its own song in the Inspector (`Level.music`). Normal levels play "Napping on a Cloud" (congusbongus, CC0); special levels get a different song. The main menu plays "Interstellar Fleet 1" (Zane Little, CC0), an energized track. Kept for later: "Starshooter" (Centurion_of_war) for a faster-paced level, and "Lost in the Snow Wave" (hatmix). The song keeps playing through pause, death and Retry, and fades when it changes. The 8 placeholder sound effects are replaced with Juhani Junkala's CC0 "512 Sound Effects (8-bit style)" pack (whole pack kept in `sprites_universal/`); the jump is the light, airy `jump8`. Effects default to 60 % (was 100 %).
- **Why:** the user wants chill music in levels, a different hype track on the menu that isn't Mario-like or drum-heavy, and real sounds instead of generated ones. At 100 % the effects were too loud over the music, and the first jump pick sounded like the old placeholder.
- **Rejected:** Flowerbed Fields and Chiptune Adventures Stage 1 for the levels; one song for menu and levels; a silent menu; Starshooter and Lost in the Snow Wave for the menu (kept for levels); the rising `jump1`, the soft `jump9` and the low `jump13` jumps; music packs whose authors ask not to be used with AI (Abstraction / Tallbeard "Three Red Hearts"); MP3 tracks (gaps when looping).

## 2026-12-10: A quieter mix, set by loudness numbers

- **Decision:** the volume sliders follow a curve (percentage squared), every sound and song is leveled to a loudness target (songs -23 LUFS; death and flag -23; gameplay sounds -25; menu sounds -28, with sliders at 100 %), and the defaults are Volume 80, Music 70, Effects 50 (the user picked Effects 50 after playtesting 70). Saved volumes from before go back to these defaults once (fullscreen and screen shake are kept).
- **Why:** the user found the game too loud on a laptop at full volume, and the effects (menu hover, Play click) louder than the music. Measured: at the old defaults the effects were 3 to 5 LU above the music, and the straight-line sliders barely changed anything until 10 to 30 %. Published references put game software at or under -23 LUFS (WHO/ITU safe listening), about -24 for home consoles and -18 for handhelds.
- **Rejected:** only lowering the default percentages (leaves the effects louder than the music, and the sliders still feel dead in their top half); leveling by peak or by ear (peaks put the menu song 2 dB too loud, and a 50 ms blip reads 9 dB too quiet in the standard window); keeping the player's old saved percentages (on the curve they would mean a different loudness); resetting the whole settings file (fullscreen and screen shake didn't change meaning).

## 2026-12-10: Level 2, and moving between levels

- **Decision:** level 2 is a mushroom forest full of decoration, a little harder than level 1 through more walkers placed on narrow mushroom caps, near pits and in pairs (the same enemy, no faster variant). Touching the flag shows "Level complete!" for a moment, then the next level starts by itself. Coins, distance and time count per level; deaths keep counting across levels. The game saves the level the player reached, and Play on the main menu continues from it. Finishing the last level returns to the main menu and the next Play starts again from level 1. The `level-design` skill (gamedev-skills, Apache-2.0) is installed for laying out levels.
- **Why:** the user wants more levels with a different biome, a quick flow from one level to the next, and to pick up where they left off.
- **Rejected:** a Level complete screen with Next level / Retry / Main menu buttons (the user chose auto-continue); a running coin total across levels; faster walkers; Play always starting at level 1; installing `godot-tilemap` again (still rejected for regenerating the TileSet, see 2026-12-06).

## 2026-12-10: Fewer coins, purposeful spikes, and level rules written down

- **Decision:** level 1 has 5 coins and level 2 has 7 (was 15 and 38): about 80 % where the player goes anyway, 20 % risky (over spikes), never very hard yet. Spikes go where a jump matters (a spiked pillar between two mushroom caps), and one spike replaces a strip the player just hops. Trees use their branch tiles. The user's level preferences, research on platformer level structure and the budgets per level live in the workspace skill `level-making`; a test keeps every level at 3 to 8 coins. After a playtest, what the user doesn't mention stays; what they name changes.
- **Why:** after playing level 2 the user found the coins far too many, the last spike strip pointless and the trees "chopped", and wants their feedback kept so later levels start from it. Counted collectibles in published platformers are 3-4 per level (Star Coins, KONG letters), not trails of dozens.
- **Rejected:** coin trails along the path (with 5-7 coins each one must have a job); a running coin total for now (the shop and spending coins are for later).

## 2026-12-10: Levels that look like Kenney's samples, and level 3

- **Decision:** levels follow what Kenney's own sample screens do, measured per screen and written into the `level-making` skill (`references/kenney_samples.md`): ground in layers (a `TerrainFront` layer for shelves drawn in front), trees with depth (a `DecorationsBack` layer for the back leaf block), jump-through clouds in three sizes, lakes instead of empty pits and waterfalls beside them, plants hanging upside down under overhangs, signs that show the way, and one prop per spot (a test keeps any two one-tile props apart; level 2's four crowded spots were spread out). Level 3, a lake and cloud level, is the example. Pieces that promise a mechanic the game doesn't have yet (ladders, ropes, doors, keys, levers, springs, breakable boxes) stay out of levels until it has them. The Farm and Food expansion packs are in `sprites_universal/` for later biomes.
- **Why:** the user found the levels too empty and asked to learn from Kenney's samples and plows537's itch.io demo "like a student viewing other students' homework", then show it in a level 3. The demo's download holds only Godot's engine, without the game data, so it can't be played; its screenshots were studied instead.
- **Rejected:** Kenney's showcase density as the target (about half reads as full in play; the samples have 7-14 props and 7-8 height changes per screen); decorating with ladders, doors or levers before they work; empty pits in level 3 (water fills them).

## 2026-12-10: Level 3 is the test level; no end caps there

- **Decision:** new level rules are tried in level 3 first, and the other levels are brought up to them after the user has played it. Level 3 has no end caps: the land goes on past both ends so the camera follows the player everywhere, the ground left of the start rises higher than a jump (no death on the start side), and an invisible wall past the flag stops a player who jumps over it. Every tree branch ends (a test checks every level), props stand 2+ tiles apart (level 3 for now), lakes have one wave line and the water tiles are animated, and a waterfall falls between two pieces of land.
- **Why:** after playing level 3 the user disliked the walls at the level ends, the camera stopping at the start, the open tree branches, props crowded together beside empty corners, the double wave line and the still water, and the waterfall standing beside one hill alone. plows537's demo, studied from the user's screen recording, starts with open land and the camera following.
- **Rejected:** a waterfall down a one-tile slot in a hill (a test showed a walking player drops into it and dies without a jump; it became a waterfall between the hill and a rock in the lake); a tall cliff right after the flag (it read as a wall).

## 2026-12-17 · Preserve the original three levels

The seven new stages follow the hand-edited lake. The original scenes and terrain tileset remain with their author. Level 3 links to level 4 in shared progression code. Guides, shops, checkpoint lives and water contact hazards start in the new stages. Blue walkers remain stompable, red drills are dangerous from above, and large transport creatures carry the player.

## 2026-12-17 · Orchard Gate review

The author's new Level 4 sets the standard for hand-painted terrain. Keep the original three level scenes intact. All new maps share a four-source terrain palette. The level-making skill records the tile joins, distinct start profiles and editable studio samples. The painted trees in the orchard remain independent of the study scenes.

Three hearts replace the earlier beacons and spare lives. Losing the last one ends the run. The bank and suits carry over so an unlocked colour stays usable. The market sells a missing heart for 15 coins and a suit for 30. Old saves start with three hearts and retain the bank and suits.
