# 11.22 — the bridge sightline, the crossing, and what the probes found

## 1. Sight: what actually blocks the 8 m view

`qa_bridge_sight.gd` casts rays from the 12 / 8 / 4 m eyes on path 4 to the
bridge crown, near lantern and far lantern, and names every hit.

- The 4 m ray to the crown hits `FunPickup30` at `(-8, 14)`.
- The 12 m and 8 m rays hit an **unnamed static body at `(-7, 15)`**. The first
  run printed it as a `FunPickup`; the audit re-run prints it as an unnamed
  `Node3D` body, and the 8 m still shows a **tree trunk with round leaf pads** in
  front of the bridge. The blocker at 8 m is therefore recorded as unnamed and
  probably a tree, not as a pickup. Naming it by node path is the first step of
  the next pass.
- The white round object in the earlier 8 m stills is a collectible pickup
  model, but it heals inside a tree trunk's silhouette; both sit on the same
  line from that eye.
- **I did not move the pickups.** They are the fun pass the child walks through;
  moving two of them changes a gameplay chain, not scenery, so the count does
  not move and the blocker is recorded instead of quietly deleted.
- Bank rocks and reeds *were* cleared in the previous pass; the remaining
  blocker at 8 m is the pickup line.
- Answer: the bridge still **first reads as a bridge at 4 m**. To read at 8 m,
  the next pass must either lift the bridge crown and its lanterns above the
  pickup line (a model change, no collider change) or re-route the fun pass two
  steps off the sight line (a gameplay change, needs its own probe).

## 2. The crossing: a child cannot walk onto it

`qa_bridge_cross.gd` walks the child to the near end and holds forward.

- He walks to 5.8 m from the deck centre and **stops**: the ground there is the
  pond basin at **y = -1.51**, below the water at -1.72, and the deck top is
  -1.36. The child is in the water at the bridge foot, not on a bank.
- `velocity` stays zero under held forward input, 0 frames on the deck, no fall
  through, no parapet clip, camera jump 0.00 m. The deck itself is untested
  because the child never reaches it.
- So "a child walks over it" is **false today**. The bridge needs approach
  ramps (two short stone ramps from bank height to deck height) before the walk
  probe can pass. I did not build them in this pass; the probe is in the tree
  but **not** in `run_suite.sh` until it passes, so the suite stays honest.

## 3. Frame time on the walking line

90 frames at each spot, 1600x900, real GPU, the same code as the stamp:

| Spot | Average | Worst | Frames over 22.2 ms |
| --- | --- | --- | --- |
| 12 m | 16.68–16.75 ms | 22.16–22.62 ms | 0–1 |
| 8 m | 16.64–16.75 ms | 21.90–23.40 ms | 0–2 |
| 4 m | 16.56–16.74 ms | 22.70–22.99 ms | 2–3 |
| on the deck | 16.57–16.68 ms | 23.04–23.82 ms | 6–7 |

Two runs are shown as a range because they varied. No repeatable spike on the approach: 12 m had 0 over in one run and 1 in the other, 8 m 0 and 2. The deck view is
the busiest, 7 of 90 frames over budget, worst 23.82 ms. That is a view cost, not
a movement stall, and it is recorded rather than smoothed over.

## 4. Count

**Landmarks stay 6/10.** The bridge is authored and on the path, but it does not
read at 8 m (a pickup line in the way), and a child cannot reach the deck (the
basin at its foot). Both are named above with the next step for each.
