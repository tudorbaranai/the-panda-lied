# The Panda Lied · Game flow review

Reviewed the ten-level campaign at `a47bdef` in Godot 4.7.2 on 22 December 2026. This review describes the original build. The artwork branch now implements the Options focus fix, Last Light, the Pause journal and wallet, and Continue and New Run. The exit warning and market replies remain proposals.

**Current rules for v1.1.0.** The first table reflects the shipped behavior. The original measurements below it explain the changes. [Option B](decisions.md#2026-12-22--spend-pickups-immediately) supersedes the old deposit and heart rules. Continue now has no level number.

| Player action | Spendable balance | Pickup locations, hearts and deaths |
| --- | --- | --- |
| Collect | Add one now | Increase the HUD count |
| Purchase | Use savings first, then local pickups | Keep HUD credit for every spent pickup |
| Retry or return Home | Drop unspent local coins | Restore only unspent locations. Keep hearts and deaths |
| Lose a heart | Same as Retry until Game Over | Save remaining hearts and add one death |
| Relaunch | Keep the saved balance after purchases | Keep spent locations, hearts and deaths |
| Reach the flag | Deposit unspent pickups once | Clear spent locations. Carry hearts and deaths to the next map |
| Win | Keep the surplus | Reset hearts and deaths and clear the checkpoint |
| Game Over or confirmed New Run | Clear the wallet | Clear the checkpoint, restore hearts and reset deaths |

## Original Main menu detour before the fixes

On Orchard Gate I collected one coin, paused, returned to the title, opened Achievements, backed out and pressed Play. The test began with a saved level 4 checkpoint, 13 banked coins, two hearts and one death. I used an isolated test profile.

| What I measured | Before opening the journal | After returning to the game |
| --- | ---: | ---: |
| Level | 4 | 4 at spawn |
| Coins picked up on this level | 1 | 0 |
| Spendable coins | 13 | 13 |
| Hearts | 2 | 2 |
| Deaths shown | 1 | 0 |

Leaving for the title discards the live level. The journal just happens to be behind that exit. [Pause](../games/test_game/scripts/ui/pause_menu.gd) has four actions. [MainMenu](../games/test_game/scripts/ui/main_menu.gd) owns the only journal page and resets the death counter whenever Play is pressed. [Level](../games/test_game/scripts/levels/level.gd) recreates the scene from a saved stage path. The same detour affects players who only want to check a badge after a difficult jump.

The [game-over panel](../games/test_game/scenes/ui/death_screen.tscn) already offers Start over. While the player has hearts, Retry reloads the current map and Play follows the saved level. I found no recorded reason for excluding a voluntary restart. This matters if a player passes a flag with one coin missing and wants another shot at The Italian Job.

## What other platformers put within reach

| Reference | What the player can do | What fits this game |
| --- | --- | --- |
| [Shovel Knight · Shovel of Hope manual](https://www.yachtclubgames.com/blog/shovel-knight-shovel-of-hope-instruction-manual/) | Feats appears at the title and in Pause. Leaving for the map rolls back the current stage. | Give Achievements both entry points. State the cost of leaving before discarding pickups. Keep our existing rule that purchases take effect immediately. |
| [Celeste · Accessible Games analysis](https://accessible.games/accessible-player-experiences/challenge-patterns/undo-redo/) and [developer changelog](https://www.celestegame.com/changelog.html) | Pause distinguishes a room retry from restarting the chapter. The developers also added a quick restart command and changed the wording of restart submenus. | Name the scope of each action. A fast retry is useful. A whole-run restart needs a deliberate choice. |
| [New Super Mario Bros. U · Nintendo manual, section 9](https://csassets.nintendo.com/noaext/image/private/t_KA_PDF/manual-WiiU-New_Super_Mario_Bros_U?_a=DATAg1AAZAA0#page=17) | The map pause panel places the Star Coins check at the upper left and separates it from returning to the main menu. | Put a read-only collection check near Resume, away from exits. The example is a map menu, so it does not establish in-level access. |
| [Shovel Knight Dig · instruction manual](https://www.yachtclubgames.com/blog/shovel-knight-dig-instruction-manual/) | Quick Restart returns to the well entrance. The manual specifies which equipment and gold the player forfeits. | Explain what happens to the wallet, run rewards and permanent outfits before confirmation. Its specific gold penalty belongs to that game's economy. |
| [Dead Cells · update 7](https://dead-cells.com/patchnotes/7) | The developers revised Pause to make Options, Restart and Quit easier to reach. | Keep the frequent action close. Here that is retrying one level. A player has much more to lose from a campaign reset. |

## Tier 1 · Prevent accidental loss and blocked controls

1. **Fix Options traversal. Approved and tested.** A single Down or S from Effects landed on Back. Up or W from Back correctly found Screen shake. In the test viewport, Effects ended at x=298 and the checkbox began at x=338. Back spanned x=130–350. Godot was [guessing the next control](https://docs.godotengine.org/en/stable/tutorials/ui/gui_navigation.html) by geometry. Explicit vertical neighbours now follow the visible order. The same test covers Home, Pause and Game Over. Left and right still adjust sliders.
2. **Open the same journal from Pause.** Proposed order is Resume, Retry Level, Achievements, Options, Main Menu. This preserves the existing one-step shortcut to Retry. Open the journal over the frozen level. Esc or focused Back returns to Pause with Achievements selected. An ordinary row ignores Enter. Keep the scroll position during that pause session. Use the same page and award data at both entrances. At 480 × 270, test the fifth button alongside the stat rows before accepting the layout.
3. **Make leaving explicit.** If leaving would discard pickups, show “Leave level 4? You’ll lose 1 unbanked coin. Your 13 saved coins stay.” Focus Stay. When there are no pickups, still state that returning will start the level at spawn. Preserve the death count on same-session Continue. A player should never have to leave to inspect an award.

**Acceptance check.** Repeat the Orchard Gate experiment from Pause. After closing Achievements and resuming, position, pickup, bank, hearts, timer, deaths and platform phase must match. Test again aboard the level 6 bat and with a notification already visible. A paused timer must stay frozen.

## Tier 2 · Make starting over a deliberate choice

Use the following decision tree to review button positions. The screenshots explore background art separately and retain today's four buttons.

| Situation | First selection | Other actions in order |
| --- | --- | --- |
| Fresh profile or after finishing | Play | Options, Achievements, Quit |
| Saved checkpoint | Continue · Level 4 | New Run, Options, Achievements, Quit |
| Playing | Resume | Retry Level, Achievements, Options, Main Menu |
| Out of hearts | Start Over · Level 1 | Options, Main Menu |

Use the actual saved level number. Show the stage name as a smaller detail when one exists. Levels 1–3 currently have no stage title. The game saves a map, so Continue opens that map at spawn. Keep the retained surplus after a win even if there is no checkpoint.

- **Retry Level** reloads the stage. Discard only unbanked coins. Keep the bank, current hearts, active trail, paid deals, answers and run challenge counters. Never refund a purchase or farm a second reward through Retry.
- **New Run** is available voluntarily from the title. Keep it separate from the quick retry. Offer a second route from Pause only if players repeatedly need it. A deliberate restart should still be possible at level 1 after run state changes.
- **Wallet decision, 22 December.** Tudor chose to clear the wallet after a warning for a voluntary New Run. Keeping it would allow players to bank the first few maps repeatedly. The proposed reset also clears the checkpoint, temporary perks, conversations, deaths and unfinished run challenges. Restore three hearts and keep owned suits, equipped suit and earned badges. Both tiers await review before implementation.
- **Confirm the real cost.** Example for the title screen with a checkpoint in level 4 — “Start again at level 1? You’ll lose 13 saved coins and this run’s progress. Your suits and badges stay.” Default to Cancel. Esc or Q cancels without writing anything. Require a new keypress after opening. If quitting the level already discarded a pickup, do not count it a second time.

### Keep these existing distinctions

| Event | What the current game does |
| --- | --- |
| Lose one heart | Reload this map, drop local pickups and sparkles, keep bank and run choices. One Take is no longer eligible. |
| Lose the last heart | Clear the wallet, checkpoint and run-only progress. Keep suits and earned badges. |
| Complete the last map | Deposit its coins before returning home. Keep surplus, suits and earned badges. Clear the checkpoint and run-only progress. |
| Close and relaunch | Keep checkpoint, wallet, suits and earned badges. Lose local pickups and in-memory state, including partial credit for The Italian Job. |
| Return home and press Play in the same process | Restart the saved map, retaining hearts and run-only history. The death counter alone resets, as reproduced above. |

The distinction between a saved checkpoint and a continuous attempt matters for completionists. A player continuing at level 6 after relaunch can finish the game, but cannot complete a fresh ten-map sweep from there. Give the journal a short “This run” note and an eligibility indicator. Keep already earned badges permanent.

## Tier 3 · Explain rewards before changing prices

I counted pickups in all ten running maps. These totals assume a fresh wallet, perfect collection and no spending. Only earlier flags contribute to the amount available at each shop.

| Market | Maximum spendable on first arrival | What that buys |
| --- | ---: | --- |
| 4 · Orchard Gate | 19 | A 15-coin heart if one is missing |
| 6 · Snowline Post | 33 | The first 30-coin suit if spending so far is at most 3 |
| 8 · Copper Works | 49 | A suit plus a missing heart with 4 left |
| 10 · Last Light | 65 | Two suits with 5 left |

There are 73 coins in all. The last eight arrive after the last shop. All three paid suits cost 90 combined. The wardrobe is naturally a multi-run goal. Buying the two-coin trail and the five-coin ferry leaves 26 at Snowline Post, four short of a suit. That is a meaningful consequence of trusting the panda.

**First shop test.** With 19 banked coins and full health, the selected button read “Hearts full.” Enter did nothing. Start on a useful row when possible. If nothing new is affordable, let the player preview Frost with “11 more coins” and show when pickups become spendable. Keep the prices and market locations for the next playtest. Ask the player how much they can spend before showing the balance. If they already understand the rule but still dislike waiting, revisit timing with Tudor.

**Make progress legible.** Use “This level 4/7” and “Wallet 13” in Pause and at the shop. Keep only the existing local counter during play. In the journal, show “6/10 complete this run” separately from a badge earned in a previous run. Add a final-flag recap of earned badges and the wallet carried into the next game. Let the player dismiss it immediately.

## Tier 4 · Test demand first

- Try an optional journal shortcut from Pause once the normal route is proven. Keep the binding visible and avoid inputs that also buy items, jump or confirm a reset.
- Consider a practice stage picker only after a clear. Keep its wallet, badge counters and checkpoint separate so practicing a tough jump cannot erase a campaign or award a full-run badge.
- Defer extra currencies, a new shop, additional difficulty modes and save slots. None is needed to resolve the three observed navigation and progression problems.

## Home screen art direction

**A · Orchard alibi.** The central menu separates Grandpa and the panda. The little question mark gives the player a role in the joke. Best at introducing the cast. Avoid adding a fifth action without checking the space above the water.

**B · Drift Harbour.** The player rides a bat past the lighthouse. Moonlight and warm windows separate the action from the left menu. Best at showing the world and the bat in one quiet frame. This is my pick for a first title screen.

**C · The missed connection.** The right menu leaves the jump, coins and bat readable on the left. Best at communicating the platforming mechanic. It echoes the trailer without showing the fall.

These are static Godot studies using the existing sprites, theme, typeface and credit. No title scene has been replaced. Pick the composition before deciding on motion. A small lighthouse sweep, an ear flick or one glint along the coin arc is enough for a first motion test.
