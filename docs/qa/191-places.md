# 191 — the market and the bridge: the stills and the checks

Probe `godot/tools/qa/qa_191_places.gd` (new, hand-run, not in the suite list),
1920x1050, HUD left on because the child sees it. Stills in
`docs/qa/191-places/`.

| File | What it shows |
|---|---|
| `191-market-before.png` | the market from the path at 12 m: the Star Tree's trunk across the left half, two awning tops behind it, small orange goods, no movement, no glow |
| `191-market-after.png` | the same stand: the awnings are brighter, the square sits in a warm pool, six pennants hang from a rope across it (one green one reads clearly at the right), and the three stall lanterns are pale warm blobs over the counters |
| `191-bridge-near-before.png` | the near end of the pond bridge: the deck and parapets lead away, the far bank is a dark hedge, several pale pickup halos fill the foreground |
| `191-bridge-near-after.png` | the same stand: a tall post with a bright warm head now stands on the far bank at the end of the deck, the only vertical warm note in that half of the frame |
| `191-bridge-far-after.png` | the far bank from the deck: the post's head and the hedge behind it |

Nine checks:

1. **Before, the market frame held no warm pool** and nothing moved: the eye went
   to the trunk, not the square.
2. **After, the square is the brightest thing in its quarter of the frame**: one
   `OmniLight3D` at 1.15 energy and 10.5 m range, plus three emissive lanterns.
3. **The pennants are one draw.** `PLACES191 ... pennants=6` printed at build, and
   the six transforms are rewritten each frame on one `MultiMesh`.
4. **The bridge's far side now has a lit vertical** at `(-17.6, 2.8)`, visible
   from the near end in the after frame; it carries no light of its own.
5. **Nothing on the path changed.** No collider, no walkable surface, no pad, no
   pickup and no station was moved; the props stand to the side of the square and
   on the far bank.
6. **No save key, no new system, no probe or metric change.**
7. **The paired frame cost** is +0.41 / +0.13 / -0.12 ms at the market, the near
   end and the deck, with **0 frames over 22.2 ms** in both runs.
8. **The market voice was not delivered**: every clip in the pack is speech, so a
   bell needs baking. Say so rather than shipping a coin line as a bell.
9. **The collectable reward was not delivered**: the Meadow hub has no pickup or
   relightable lantern type without a save change. The lit landmark is the reward
   for this pass; `docs/iterations/191-places.md` gives the cost of the honest fix.
