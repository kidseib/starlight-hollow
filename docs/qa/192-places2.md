# 192 — the market turned to the path, and the far bank pays: the checks

Stills in `docs/qa/192-places2/`, 1920x1050, from `qa_191_places.gd`'s stands, one
run before the change and one after, taken back to back.

| File | What it shows |
|---|---|
| `191-market-before.png` | path at 12 m: the Star Tree's trunk takes the left half, both awnings sit behind it, the goods are three small orange marks, nothing draws the eye |
| `191-market-after.png` | the same stand: the trunk is the left frame, the blue and ochre awnings stand clear in the middle, the pennant row crosses the front, the warm pool sits under them |
| `191-market-near-before.png` | 5 m: the trunk and the fence, the counters behind |
| `191-market-near-after.png` | 5 m: the counters fill the frame, the flag row reads as separate colours, crates and sacks at knee height |
| `191-bridge-near-before.png` | the near end: deck and parapets to a dark hedge |
| `191-bridge-near-after.png` | the far bank now carries the lit post **and** the new paper lantern's warm globe at the end of the deck |
| `191-bridge-far-before.png` | the far bank from the deck, before |
| `191-bridge-far-after.png` | the far bank from the deck, after: the lantern's globe and cage |

Nine checks:

1. **The market moved, not the tree.** `VillageStalls.STALLS` and `PROPS` moved to
   the new square — the two front stalls at `(5.60, 3.40)` and `(6.60, 6.00)` —
   and the Star Tree did not move and still stands at `(0, 4)`.
2. **The counters now face the path:** every market stall yaw is `-1.15`.
3. **The pennant rope and its flags followed:** `(3.60, 9.20)` to
   `(3.60, 0.20)`, flag faces turned west with `Basis(UP, PI * 0.5)`.
4. **The pool light followed:** `MARKET_LAMP` is `(6.9, 4.4)`.
5. **The pennants were left as they were** because they read at 12 m and at 5 m;
   no size or count change was needed.
6. **The authored trail stays clear:** `first_sixty` is back to its baseline,
   37/40 waypoints, 31 interactions/minute, 4.6 s slowest gap. A first position
   3.6 m further east put a counter across the trail and stopped the walker at
   7/minute, which is why the square came back 2 m west.
7. **One save key only:** `meadow-bridge-lit`, whitelisted; nothing else in the
   save shape changed.
8. **New suite entries:** `bridge_lantern` (16 checks, 0 failures, proving fresh,
   old, carried and hostile saves) and `lantern_travel` (12 checks, 0 failures,
   proving the far-bank lantern hides and cannot be zapped on an island).
9. **No bell shipped:** no LUFS meter on this machine, and the rule says do not
   ship an unmeasured clip. `godot/ASSET_CREDITS.md` records the open slot.

Frame cost, 300 frames per stand, one valid adjacent pair: **+0.26 / +0.17 /
+0.11 / +0.14 ms** at the market, the near market, the bridge near end and the far
bank, with 0 frames over 22.2 ms. A second pair taken after the 2 m nudge was
discarded because the whole machine had drifted; it reported the bridge 1.7 ms
slower with no geometry changed there.
