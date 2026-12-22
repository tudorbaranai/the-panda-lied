# Campaign checks for a playable level

Record the map, trigger, expected result, observed result and test or capture.
Use an isolated profile. Keep the user's own save and painted maps untouched.
If a design and the game differ, report the gap and wait for approval to edit.

## Current rules to preserve

| Trigger | Verify |
| --- | --- |
| Pick up a coin | The level counter changes immediately. Only a flag deposits pickups. Check purchases against the wallet available before this flag. |
| Pause and resume | Position, moving rides, pickups, time, hearts, death count and conversation state survive. Test a moving ride and a quiet bank. |
| Retry Level | Restart this map at spawn. Lose local pickups. Keep the wallet, hearts, active trail, purchases, used replies and run counters. A retry cannot duplicate a paid reward. |
| Lose one heart | Count the death. Reset the map and lose the trail. Keep earlier deposits and paid choices. A lost heart ends One Take eligibility. |
| Game Over | Clear checkpoint, wallet and run state. Keep suits, equipped suit and earned badges. Check the next start on the first map. |
| Intermediate flag | Deposit once. Verify the next map, lives, wallet and active effects. Delay and scene transitions must not duplicate the deposit. |
| Last flag | Deposit before returning home. Retain surplus and permanent unlocks. Clear temporary progress and the checkpoint. |
| Relaunch | Continue from the saved map at spawn. Keep banked coins, suits and badges. Do not infer a continuous clean run or a complete coin sweep from a checkpoint alone. |

Read level paths and totals from Campaign and the loaded level. For a new map,
verify the old finale now leads forward. Test a missed coin in one attempt and
that coin alone in another. An earned badge stays earned, but partial credit
for The Italian Job cannot cross attempts. Keep optional NPC deals optional.

## Review targets pending implementation

These are checks for a future menu change. They do not grant permission to
make that change. Mark unavailable paths as pending during a level review.

- **Tier 1.** With an unbanked pickup, a nonzero wallet and a previous death,
  open the journal from Pause, scroll, go back and resume. Check the same
  live scene and unchanged values. Try Esc, focused Back and Enter on a
  journal row. Restore focus to Achievements. Test while riding a bat.
- **Leaving.** Separate leaving for the title from checking the journal.
  Explain the spawn reset even with zero pickups. Use live counts, singular
  and plural. Stay is the default. Cancel must leave the frozen level intact.
  Same-session Continue should preserve deaths. The current Play path resets
  them, a known issue in the 22 December review.
- **Tier 2.** Distinguish Resume here, Retry Level at this spawn, Continue
  from a saved map and New Run at the first map. Check a fresh save, a
  changed run still on map one, a later map, Game Over and a finished run
  with surplus. Use the actual saved level number and allow unnamed maps.
- **New Run policy chosen by Tudor.** Warn about the actual wallet and run
  progress first. Only explicit confirmation clears them. Keep permanent
  suits and earned achievements. Start with full hearts. Do not clear a
  winner's surplus on ordinary Play. Default to Cancel and require fresh
  input. Test holding Enter, Esc, Q and a zero balance. A cancelled reset
  must leave both the live state and the save file intact.
- **Layout.** Reuse the four-nail wood, paper, TitleLabel and one gold focus.
  Compare the original and proposed controls side by side. Inspect each
  corner, normal and focused, for stray nails or lines at both scales.
  In Pause A, center the wallet, flag, empty heart and clock artwork on
  one vertical axis. Show spendable coins and label the flag row Distance
  with a numeric percentage only. Keep pickups in the HUD. Leave the map
  name for a separate placement decision.
  Verify the full order in both directions with arrows and WASD. Explicitly
  connect neighbours where a narrow control can be skipped. Check the real
  smallest and largest view, a two-digit level and long localized text.
