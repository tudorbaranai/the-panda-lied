# The Panda Lied interface review

I checked the title screen, Options, pause, Game over, the journal, gameplay HUD, shop, both sides of conversations and the flag transition in Godot. I also checked Grandpa’s N on all ten maps and the awning at all four markets at 480 × 270. The campaign run used scripted input. The wheel and two-finger checks used injected Godot events. Physical trackpad feel still needs a Mac playtest.

## What to address next

1. **Home screen**. The first screen still reads “Test Game” over a blurred winter clearing. The trailer and README promise “The Panda Lied”. On the next branch, try the orchard with Grandpa on one side and the panda on a branch on the other. Keep the title and four actions over quiet sky. Let a bat pass in the distance as a hint at the joke.
2. **Talk cues**. Grandpa has a small N above him. The panda still gets a sentence at the bottom of the screen. A player looking up at his branch has to look away to see the key. Try the same N above his perch, with a fallback beside him near the top edge. Keep his existing interaction area.
3. **Wallet clarity**. The HUD and pause panel show pickups for this map. The market spends coins saved at earlier flags. A player can see five pickups and still be short on a five-coin deal. Try a small purse beside the spendable balance in the Market and priced conversations. Keep the level counter by the coin icon.
4. **Moving scenery**. A bat can graze the upper right of the level 6 awning. The level 8 awning covers part of the crane mast. Check a full patrol cycle before shifting either sign. Keep the counter and the interaction zone fixed.
5. **Journal focus**. Options, pause and Game over use the same paper panel and outlined title. The journal now shares the four-nail wood on the title bar, scroll track and Back button. Verify that Enter leaves a selected row in view and only activates a focused Back button.

## Controls to try after this pass

- **Home and End** could also reach the first and last choice in longer conversations and market lists. They already work in the journal.
- **R while paused** could focus Retry. Require Enter to confirm so a stray key cannot discard pickups.
- **Remapping** would let left-handed players place talk, shop and jump together. Keep Escape as a reliable way back and show the actual bindings on the signs.

## Checks for future changes

Walk up from both sides, talk, ask a follow-up, try paying while short, then try exact payment in a fresh run. Check a simultaneous unlock in a shop, a dialogue and a flag transition. At minimum size, verify that the speaker, reply and active action remain readable. At a large size, check that the prompts stay over their owners. Use the same wood, focus, ink and button behavior across screens.
