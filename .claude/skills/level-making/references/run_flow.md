# Campaign checks for a playable level

Record the map, trigger, expected result, observed result and test or capture.
Use an isolated profile. Keep the user's own save and painted maps untouched.
If a design and the game differ, report the gap and wait for approval to edit.

## Current rules to preserve

| Trigger | Verify |
| --- | --- |
| Pick up a coin | Increase both the HUD count and spendable wallet immediately. Verify the same total at Pause, the market and priced NPC offers. |
| Buy with mixed funds | Spend savings first, then pickups in collection order. Test 14 saved plus one found for a 15-coin heart. Keep coin node paths stable because they identify paid locations. |
| Pause and resume | Position, moving rides, pickups, time, hearts, death count and conversation state survive. Test a moving ride and a quiet bank. |
| Retry Level | Restart this map at spawn. Drop unspent local coins. Spent locations stay absent and count toward the HUD and badges. Keep remaining savings, hearts, active trail, purchases, used replies and run counters. A retry cannot duplicate a paid reward. |
| Lose one heart | Count the death. Reset the map and lose the trail. Keep earlier deposits and paid choices. A lost heart ends One Take eligibility. |
| Game Over | Clear checkpoint, wallet and run state. Keep suits, equipped suit and earned badges. Check the next start on the first map. |
| Intermediate flag | Deposit unspent pickups once and clear spent locations. Verify the next map, lives, wallet and active effects. Delay and scene transitions must not duplicate the deposit. |
| Last flag | Deposit before returning home. Retain surplus and permanent unlocks. Clear temporary progress and the checkpoint. |
| Relaunch | Continue from the saved map at spawn. Keep remaining hearts, savings, spent locations, suits and badges. Relaunch with one heart and verify the next loss ends the run. Do not infer a continuous clean run or a complete coin sweep from a checkpoint alone. |

Read level paths and totals from Campaign and the loaded level. For a new map,
verify the old finale now leads forward. Test a missed coin in one attempt and
that coin alone in another. An earned badge stays earned, but partial credit
for The Italian Job cannot cross attempts. Keep optional NPC deals optional.

## Menu checks

- **Pause journal.** With an unbanked pickup, a nonzero wallet and a previous death,
  open the journal from Pause, scroll, go back and resume. Check the same
  live scene and unchanged values. Try Esc, focused Back and Enter on a
  journal row. Restore focus to Achievements. Test while riding a bat.
- **Leaving (proposal only, pending approval).** Separate leaving for the title from checking the journal.
  Explain the spawn reset even with zero pickups. Use live counts, singular
  and plural. Stay is the default. Cancel must leave the frozen level intact.
  Same-session Continue should preserve deaths. The current Play path resets
  them, a known issue in the 22 December review.
- **Checkpoint.** Distinguish Resume here, Retry Level at this spawn, Continue
  from a saved map and New Run at the first map. Check a fresh save, a
  changed run still on map one, a later map, Game Over and a finished run
  with surplus. Use the plain Continue label. Verify it loads the right map even when the level has no name.
- **New Run policy chosen by Tudor.** Warn about the actual wallet and run
  progress first. Only explicit confirmation clears them. Keep permanent
  suits and earned achievements. Start with full hearts. Do not clear a
  winner's surplus on ordinary Play. Default to Cancel and require fresh
  input. Test holding Enter, Esc, Q and a zero balance. A cancelled reset
  must leave both the live state and the save file intact.
- **Layout.** Reuse the four-nail wood, paper, TitleLabel and one gold focus.
  Compare the original and proposed controls side by side. Inspect each
  corner, normal and focused, for stray nails or lines at both scales.
  In Pause, center the wallet, flag, empty heart and clock artwork on
  one vertical axis. Show spendable coins and label the flag row Distance
  with a numeric percentage only. Keep pickups in the HUD. Leave the map
  name for a separate placement decision.
  Verify the full order in both directions with arrows and WASD. Explicitly
  connect neighbours where a narrow control can be skipped. Check the real
  smallest and largest view, a two-digit level and long localized text.
